"""Generación de consultas de alcanzabilidad sobre el contrato y su resolución con
solc (CHC/BMC) o Echidna."""
import hashlib
import os
import re
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor

# Deja lugar para los sufijos de índice/motor sin superar el límite de 255 bytes de macOS.
_MAX_NOMBRE_CONSULTA = 200

# Códigos de --motores <código> <timeout-s> ... y su nombre en el registro.
MOTORES = {
    's': 'CHC (solc)',
    'b': 'BMC (solc)',
    'e': 'Echidna',
}

# Consultas en simultáneo en consultar_transiciones_aisladas (--paralelo N).
PARALELO = 1

# Con semilla fija y solo --test-limit (sin --timeout), Echidna confirma lo mismo en cada corrida
# (--e-semilla N).
ECHIDNA_SEMILLA = 1

# BMC desenrolla los ciclos 1 vez por defecto y descarta lo que requiere más iteraciones
# (--b-iteraciones-ciclos N).
BMC_ITERACIONES_CICLOS = 1


def _truncar_nombre(nombre):
    """Acorta nombres de archivo largos conservando unicidad mediante un hash."""
    if len(nombre) <= _MAX_NOMBRE_CONSULTA:
        return nombre
    sufijo_hash = hashlib.md5(nombre.encode()).hexdigest()[:8]
    return nombre[:_MAX_NOMBRE_CONSULTA - 9] + '-' + sufijo_hash


def consultar_transiciones(ruta_archivo_base, transiciones_propuestas, nombre_archivo_consulta,
                           motores, aislar_consultas=False):
    """Decide cada transición propuesta probando los motores en orden.

    Devuelve {transición: True (alcanzable) | False (descartada) | None (sin decidir)};
    cada motor solo recibe las transiciones que los anteriores dejaron sin decidir.
    """
    if len(transiciones_propuestas) == 0:
        return {}
    ruta_archivos_salidas = sys.argv[2]
    nombre_archivo_consulta = _truncar_nombre(nombre_archivo_consulta)
    ruta_archivo_consulta = f"{ruta_archivos_salidas}/consultas/{nombre_archivo_consulta}.sol"
    respuestas = {t: None for t in transiciones_propuestas}
    transiciones_inciertas = transiciones_propuestas
    tiempo_inicial = time.time()

    if aislar_consultas:
        with open(ruta_archivo_consulta, 'w') as archivo_consulta:
            archivo_consulta.write(
                extender_contrato_con_consultas(ruta_archivo_base, transiciones_propuestas))
        respuestas = consultar_transiciones_aisladas(
            motores, transiciones_propuestas, ruta_archivo_consulta)
        registro(f"      Tiempo consultando: {time.time() - tiempo_inicial}")
        return respuestas

    for (índice, (motor, presupuesto)) in enumerate(motores):
        ruta = f"{ruta_archivo_consulta[:-4]}-{índice+1}-{motor}.sol"
        with open(ruta, 'w') as archivo_consulta:
            archivo_consulta.write(
                extender_contrato_con_consultas(ruta_archivo_base, transiciones_inciertas))

        if motor == "s":
            respuestas.update(
                consultar_transiciones_chc_smt(transiciones_inciertas, ruta, presupuesto))
        elif motor == "b":
            respuestas.update(consultar_transiciones_bmc(transiciones_inciertas, ruta, presupuesto))
        elif motor == "e":
            respuestas.update(
                consultar_transiciones_echidna(transiciones_inciertas, ruta, presupuesto))

        transiciones_inciertas = [t for t in respuestas if respuestas[t] is None]
        if not transiciones_inciertas:
            break

    registro(f"      Tiempo consultando: {time.time() - tiempo_inicial}")
    return respuestas


_PATRON_FUNCION_CONSULTA = re.compile(
    r'[ \t]*function consulta_(\d+)\(.*?\n[ \t]*\}\n', re.DOTALL)


def _aislar_consulta_unica(contenido, índice):
    """Copia de `contenido` con solo consulta_{índice} activa, renumerada a consulta_0.

    Las demás se comentan línea a línea porque los require() pueden contener comentarios
    /* */ que romperían un bloque /* */ envolvente."""
    def comentar_si_no_es(m):
        i = int(m.group(1))
        texto = m.group(0)
        if i == índice:
            return texto
        return '\n'.join(('// ' + línea if línea.strip() else línea)
                         for línea in texto.split('\n'))
    aislado = _PATRON_FUNCION_CONSULTA.sub(comentar_si_no_es, contenido)
    aislado = re.sub(rf'\bconsulta_{índice}\b', 'consulta_0', aislado)
    # El parseo de resultados indexa por el marcador "// Consulta N", aparte del identificador.
    return re.sub(rf'// Consulta {índice}\b', '// Consulta 0', aislado)


def consultar_transiciones_aisladas(motores, transiciones_propuestas, ruta_archivo_consulta):
    """Como consultar_transiciones_chc_smt/bmc/echidna, pero invoca el motor una vez por consulta.

    CHC infiere un único invariante para todas las funciones públicas del archivo, por lo
    que agrupar consultas puede degradar la precisión o provocar timeouts. Con Echidna el
    presupuesto de cada consulta deja de repartirse con las demás del lote."""
    registro(f"      Consultas aisladas: ({len(transiciones_propuestas)} consultas)")
    consultar_con = {
        's': consultar_transiciones_chc_smt,
        'b': consultar_transiciones_bmc,
        'e': consultar_transiciones_echidna,
    }
    with open(ruta_archivo_consulta) as archivo_agrupado:
        contenido_agrupado = archivo_agrupado.read()

    def consultar_aislada(índice_y_transición):
        índice, transición = índice_y_transición
        respuesta = {transición: None}
        # El registro se acumula por hilo y lo escribe el principal, para no mezclar consultas.
        _registro_local.líneas = []
        try:
            for motor, presupuesto in motores:
                ruta_aislada = f"{ruta_archivo_consulta[:-4]}-q{índice}-{motor}.sol"
                with open(ruta_aislada, 'w') as archivo:
                    archivo.write(_aislar_consulta_unica(contenido_agrupado, índice))
                try:
                    respuesta = consultar_con[motor]([transición], ruta_aislada, presupuesto)
                finally:
                    os.remove(ruta_aislada)
                if respuesta[transición] is not None:
                    break
        finally:
            líneas = _registro_local.líneas
            _registro_local.líneas = None
        return respuesta, líneas

    consultas_respondidas = {}
    trabajos = list(enumerate(transiciones_propuestas))
    if PARALELO > 1 and len(trabajos) > 1:
        with ThreadPoolExecutor(max_workers=PARALELO) as ejecutor:
            resultados = ejecutor.map(consultar_aislada, trabajos)  # conserva el orden por índice
            for respuesta, líneas in resultados:
                for línea in líneas:
                    registro(línea)
                consultas_respondidas.update(respuesta)
    else:
        for trabajo in trabajos:
            respuesta, líneas = consultar_aislada(trabajo)
            for línea in líneas:
                registro(línea)
            consultas_respondidas.update(respuesta)

    imprimir_resumen_respuestas(consultas_respondidas)
    return consultas_respondidas


def consultar_transiciones_echidna(transiciones_propuestas, ruta_archivo_consulta, secuencias):
    """Corre Echidna en modo assertion: una consulta falsificada es una transición
    alcanzable; el resto queda sin decidir (Echidna no puede descartar).

    `secuencias` es el límite de la campaña (--test-limit), que Echidna cuenta en
    transacciones, no en secuencias. Con --aislar-consultas cada
    invocación recibe una sola consulta, así que es el presupuesto por consulta."""
    if len(transiciones_propuestas) == 0:
        return {}
    registro(f"      {MOTORES['e']}: ({len(transiciones_propuestas)} consultas)")

    invocación = ['echidna', ruta_archivo_consulta,
                  "--test-mode", "assertion",
                  "--format", "text",
                  "--shrink-limit", "0",
                  "--seed", f"{ECHIDNA_SEMILLA}",
                  "--test-limit", f"{secuencias}"]
    consultas_respondidas = {}
    # Echidna (crytic-compile) escribe `crytic-export/` en el directorio de trabajo: uno
    # propio por invocación, dentro de consultas/, evita que las simultáneas se pisen.
    directorio_trabajo = f"{ruta_archivo_consulta[:-4]}-echidna"
    os.makedirs(directorio_trabajo, exist_ok=True)
    invocación[1] = os.path.abspath(ruta_archivo_consulta)
    try:
        _correr_echidna(invocación, directorio_trabajo, transiciones_propuestas,
                        consultas_respondidas)
    finally:
        _borrar_directorio(directorio_trabajo)

    for transicion in transiciones_propuestas:
        if transicion not in consultas_respondidas:
            consultas_respondidas[transicion] = None
            imprimir_transicion(transicion, True)

    imprimir_resumen_respuestas(consultas_respondidas, ignorar_descarte=True)
    return consultas_respondidas


def _borrar_directorio(carpeta):
    """Borra `carpeta` y todo su contenido."""
    for raiz, subcarpetas, archivos in os.walk(carpeta, topdown=False):
        for archivo in archivos:
            os.remove(os.path.join(raiz, archivo))
        for subcarpeta in subcarpetas:
            os.rmdir(os.path.join(raiz, subcarpeta))
    os.rmdir(carpeta)


def _correr_echidna(invocación, directorio_trabajo, transiciones_propuestas,
                    consultas_respondidas):
    """Ejecuta Echidna y completa `consultas_respondidas` con las consultas falsificadas."""
    subproceso = subprocess.Popen(invocación, stdout=subprocess.PIPE, text=True,
                                  cwd=directorio_trabajo)

    while True:
        nueva_linea = subproceso.stdout.readline()
        if not nueva_linea:
            break
        busqueda = re.search(r'Test consulta_(\d+).* falsified!', nueva_linea)
        if busqueda:
            indice_de_consulta = int(busqueda.group(1))
            transicion = transiciones_propuestas[indice_de_consulta]
            # Dos workers pueden resolver la misma consulta a la vez y reportarla dos veces.
            if transicion in consultas_respondidas:
                continue
            consultas_respondidas[transicion] = True
            imprimir_transicion(transicion, False)
            if len(consultas_respondidas) == len(transiciones_propuestas):
                subproceso.terminate()
    subproceso.wait()


def consultar_transiciones_bmc(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    """Resuelve las consultas del archivo con el motor BMC de solc."""
    if len(transiciones_propuestas) == 0:
        return {}
    registro(f"      {MOTORES['b']}: ({len(transiciones_propuestas)} consultas)")
    invocación = ['solc', ruta_archivo_consulta,
                  "--model-checker-targets", "assert",
                  "--model-checker-engine", "bmc",
                  "--model-checker-bmc-loop-iterations", f"{BMC_ITERACIONES_CICLOS}",
                  "--model-checker-show-unproved",
                  "--model-checker-timeout", f"{temporizador*1000}"]
    try:
        salida_subproceso = subprocess.run(
            invocación, capture_output=True, text=True, check=True
        ).stderr
    except subprocess.CalledProcessError:
        registro(f"Error al invocar: {' '.join(invocación)}")
        consultas_sin_decidir = {t: None for t in transiciones_propuestas}
        imprimir_resumen_respuestas(consultas_sin_decidir)
        return consultas_sin_decidir

    consultas_respondidas = interpretar_salida_smtchecker(
        salida_subproceso, "BMC", transiciones_propuestas)
    imprimir_resumen_respuestas(consultas_respondidas)
    return consultas_respondidas


def consultar_transiciones_chc_smt(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    """Resuelve las consultas del archivo con el motor CHC de solc."""
    if len(transiciones_propuestas) == 0:
        return {}
    registro(f"      {MOTORES['s']}: ({len(transiciones_propuestas)} consultas)")
    invocación = ['solc', ruta_archivo_consulta,
                  "--model-checker-targets", "assert",
                  "--model-checker-engine", "chc",
                  "--model-checker-show-unproved",
                  "--model-checker-timeout", f"{temporizador*1000}"]
    try:
        salida_subproceso = subprocess.run(
            invocación, capture_output=True, text=True, check=True
        ).stderr
    except subprocess.CalledProcessError:
        registro(f"Error al invocar: {' '.join(invocación)}")
        consultas_sin_decidir = {t: None for t in transiciones_propuestas}
        imprimir_resumen_respuestas(consultas_sin_decidir)
        return consultas_sin_decidir

    consultas_respondidas = interpretar_salida_smtchecker(
        salida_subproceso, "CHC", transiciones_propuestas)
    imprimir_resumen_respuestas(consultas_respondidas)
    return consultas_respondidas


_PATRON_MARCADOR_CONSULTA = re.compile(r'// Consulta (\d+)\b')
_PATRON_ANALISIS_FALLIDO = re.compile(r'analysis was not possible')


def interpretar_salida_smtchecker(salida, motor, transiciones_propuestas):
    """{transición: True | False | None} a partir del stderr de solc para `motor` (CHC/BMC).

    Una consulta sin advertencia se descarta solo si la salida es la esperada; si el solver
    no pudo correr o un marcador no corresponde a ninguna consulta, queda sin decidir."""
    consultas_respondidas = {}
    salida_inesperada = bool(_PATRON_ANALISIS_FALLIDO.search(salida))

    for advertencia in salida.split("Warning: "):
        if not advertencia.startswith(f"{motor}: Assertion violation"):
            continue
        marcador = _PATRON_MARCADOR_CONSULTA.search(advertencia)
        if marcador is None:  # assert propio del contrato
            continue
        if int(marcador.group(1)) >= len(transiciones_propuestas):
            salida_inesperada = True
            continue
        incertidumbre = "violation might happen" in advertencia
        transicion = transiciones_propuestas[int(marcador.group(1))]
        consultas_respondidas[transicion] = None if incertidumbre else True
        imprimir_transicion(transicion, incertidumbre)

    if salida_inesperada:
        registro(f"      Salida de {motor} inesperada: las consultas sin advertencia "
                 "quedan sin decidir")
    for transicion in transiciones_propuestas:
        if transicion not in consultas_respondidas:
            consultas_respondidas[transicion] = None if salida_inesperada else False
    return consultas_respondidas


def extender_contrato_con_consultas(ruta_archivo_base, transiciones):
    """Texto del contrato base con una función `consulta_N` por cada transición."""
    with open(ruta_archivo_base) as archivo_base:
        texto = archivo_base.read().rstrip().rstrip('}')  # Sacar llave de cierre
    for indice, transicion in enumerate(transiciones):
        texto += generar_funcion_de_consulta(indice, transicion)
    texto += "\n\tbool consultado = false;"
    texto += "\n\tmodifier consulta { require(!consultado); consultado = true; _; }"
    texto += "}\n"

    return texto


def combinar_parametros(*listas_de_parametros):
    """Une listas "tipo nombre, ..." sin repetir nombres, conservando el primer tipo visto."""
    nombres_vistos = set()
    resultado = []
    for lista in listas_de_parametros:
        if not lista:
            continue
        for parametro in [x.strip() for x in lista.split(',')]:
            if not parametro:
                continue
            nombre = parametro.split()[-1]
            if nombre not in nombres_vistos:
                nombres_vistos.add(nombre)
                resultado.append(parametro)
    return ', '.join(resultado)


def _nombres_de_parametros(param_string):
    """{nombre, ...} de una lista "tipo nombre, tipo nombre, ..."."""
    return {p.split()[-1] for p in [x.strip() for x in param_string.split(',')] if p}


def _patron_identificador(nombre):
    # \b no considera `$` parte de un identificador Solidity
    return rf'(?<![\w$]){re.escape(nombre)}(?![\w$])'


def _parametros_usados(parametros, condición):
    """Filtra de `parametros` los que no aparecen en `condición`."""
    return ', '.join(
        p for p in [x.strip() for x in parametros.split(',')]
        if p and re.search(_patron_identificador(p.split()[-1]), condición))


def _renombrar_parametros_colisionantes(parametros_estado, condición_estado, nombres_prohibidos):
    """Renombra los parámetros del estado de llegada que coinciden con los de la función
    tomada, para que el solver no los identifique con los argumentos de la llamada.

    No se compara contra el estado de partida: ahí un nombre compartido debe seguir atado
    al mismo testigo para no introducir incertidumbre espuria."""
    if not parametros_estado:
        return parametros_estado, condición_estado
    nuevos_parametros = []
    nueva_condición = condición_estado
    for parametro in [x.strip() for x in parametros_estado.split(',')]:
        if not parametro:
            continue
        tipo, _, nombre = parametro.rpartition(' ')
        if not tipo:
            nuevos_parametros.append(parametro)
            continue
        if nombre in nombres_prohibidos:
            nuevo_nombre = f"{nombre}_destino"
            nueva_condición = re.sub(_patron_identificador(nombre), nuevo_nombre, nueva_condición)
            nuevos_parametros.append(f"{tipo} {nuevo_nombre}")
        else:
            nuevos_parametros.append(parametro)
    return ', '.join(nuevos_parametros), nueva_condición


_PATRON_LITERAL_BOOLEANO_ENTRE_PARENTESIS = re.compile(r'\(\s*(true|false)\s*\)')


def sanear_literales_booleanos(condición):
    """Quita los paréntesis que envuelven a un literal booleano: Slither (y por ende Echidna)
    falla al plegar constantes como `((true)) && x` ("Invalid literal for Fraction: 'tru'")."""
    def reemplazar(m):
        anterior = m.string[:m.start()].rstrip()[-1:]
        if anterior and (anterior.isalnum() or anterior in '_$)]'):  # argumento: f(true)
            return m.group(0)
        return m.group(1)

    while True:
        saneada = _PATRON_LITERAL_BOOLEANO_ENTRE_PARENTESIS.sub(reemplazar, condición)
        if saneada == condición:
            return saneada
        condición = saneada


def generar_funcion_de_consulta(indice, transicion):
    """Función Solidity `consulta_<indice>` cuya aserción falla sii la transición es
    alcanzable: asume el estado de partida, invoca la función y niega el de llegada."""
    estado_partida = transicion.estado_partida
    estado_llegada = transicion.estado_llegada
    funcion_tomada = transicion.función_tomada

    es_pagable = ((funcion_tomada is not None and funcion_tomada.es_pagable)
                  or "msg.value" in estado_partida.condición
                  or "msg.value" in estado_llegada.condición)
    modificadores = "consulta public" + (" payable" if es_pagable else "")
    parametros_funcion = "" if funcion_tomada is None else funcion_tomada.argumentos_con_tipos

    nombres_prohibidos = _nombres_de_parametros(parametros_funcion)
    parámetros_llegada, condición_llegada = _renombrar_parametros_colisionantes(
        estado_llegada.parámetros, estado_llegada.condición, nombres_prohibidos)

    parametros = combinar_parametros(
        parametros_funcion,
        _parametros_usados(estado_partida.parámetros, estado_partida.condición),
        _parametros_usados(parámetros_llegada, condición_llegada))
    nombre_funcion = "" if funcion_tomada is None else funcion_tomada.nombre
    signatura = ("\n\tfunction consulta_" + str(indice) + "(" + parametros + ") "
                 + modificadores + " {")
    comentario_transicion = ("\n\t\t// (" + estado_partida.nombre + ") ---" + nombre_funcion
                             + "--> (" + estado_llegada.nombre + ")")
    condicion = ("\n\t\trequire(" + sanear_literales_booleanos(
        estado_partida.condición.replace("\n", " ")) + ");")
    ejecucion = ("" if funcion_tomada is None
                 else "\n\t\t" + funcion_tomada.nombre
                 + "(" + funcion_tomada.argumentos_sin_tipos + ");")
    verificar = ("\n\t\tassert(!(" + sanear_literales_booleanos(condición_llegada.replace("\n", " "))
                 + "));  // Consulta " + str(indice))
    clausurar = "\n\t}\n"

    return signatura + comentario_transicion + condicion + ejecucion + verificar + clausurar


def imprimir_transicion(transicion, incertidumbre):
    """Registra una transición como `(partida) ---función--> (llegada)`."""
    nombre_partida = transicion.estado_partida.nombre
    nombre_llegada = transicion.estado_llegada.nombre
    nombre_funcion = "" if transicion.función_tomada is None else transicion.función_tomada.nombre
    if incertidumbre:
        nombre_funcion += "[¿?]"
    registro(f"        ({nombre_partida}) ---{nombre_funcion}--> ({nombre_llegada})")


def imprimir_resumen_respuestas(respuestas, ignorar_descarte=False):
    """Registra cuántas transiciones quedaron confirmadas, descartadas y sin decidir."""
    confirmadas = 0
    sin_decidir = 0
    descartadas = 0
    for transicion in respuestas:
        if respuestas[transicion] is True:
            confirmadas += 1
        if respuestas[transicion] is None:
            sin_decidir += 1
        if respuestas[transicion] is False:
            descartadas += 1
    if ignorar_descarte:
        registro(f"        ({confirmadas} confirmadas, {sin_decidir} sin decidir)")
    else:
        registro(f"        ({confirmadas} confirmadas, {descartadas} descartadas, "
                 f"{sin_decidir} sin decidir)")


def negar(condicion):
    """Negación sintáctica de una condición Solidity."""
    return f"!({condicion})"


_registro_local = threading.local()


def registro(mensaje: str):
    """Agrega el mensaje a `registro.txt` de la carpeta de salidas y lo imprime."""
    # Dentro de un hilo de consultar_transiciones_aisladas solo se acumula.
    líneas = getattr(_registro_local, "líneas", None)
    if líneas is not None:
        líneas.append(mensaje)
        return
    ruta_archivos_salidas = sys.argv[2]
    with open(f"{ruta_archivos_salidas}/registro.txt", "a+") as archivo:
        archivo.write(mensaje + "\n")
    print(mensaje)
