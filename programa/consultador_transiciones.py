import subprocess, re, sys, os, time, hashlib, threading
from concurrent.futures import ThreadPoolExecutor
from preparador_contratos import usa_balance

_MAX_NOMBRE_CONSULTA = 200  # leave room for index/engine suffixes and stay under 255-byte macOS limit

# Códigos de --motores <código> <timeout-s> ... y su nombre en el registro.
MOTORES = {
    's': 'CHC (solc)',
    'b': 'BMC (solc)',
    'e': 'Echidna',
}

# Invocaciones a solc en simultáneo en consultar_transiciones_aisladas (--paralelo N).
PARALELO = 1

# Secuencias de transacciones por campaña de Echidna (--echidna-limite N); None = default de Echidna.
ECHIDNA_LIMITE = None

def _truncar_nombre(nombre):
    if len(nombre) <= _MAX_NOMBRE_CONSULTA:
        return nombre
    hash_suffix = hashlib.md5(nombre.encode()).hexdigest()[:8]
    return nombre[:_MAX_NOMBRE_CONSULTA - 9] + '-' + hash_suffix

def consultar_transiciones(ruta_archivo_base, transiciones_propuestas, nombre_archivo_consulta, motores, aislar_consultas=False):
    if len(transiciones_propuestas) == 0: return {}
    ruta_archivos_salidas = sys.argv[2]
    nombre_archivo_consulta = _truncar_nombre(nombre_archivo_consulta)
    ruta_archivo_consulta = f"{ruta_archivos_salidas}/consultas/{nombre_archivo_consulta}.sol"
    respuestas = { t:None for t in transiciones_propuestas }
    transiciones_inciertas = transiciones_propuestas
    tiempo_inicial = time.time()

    for (índice, (motor, tiempo)) in enumerate(motores):
        # Generar archivo que incluye consultas
        ruta = f"{ruta_archivo_consulta[:-4]}-{índice+1}-{motor}.sol"
        archivo_consulta = open(ruta, 'w')
        archivo_consulta.write(extender_contrato_con_consultas(ruta_archivo_base, transiciones_inciertas))
        archivo_consulta.close()

        # Realizar consultas
        if motor in ("s", "b") and aislar_consultas:
            respuestas.update(consultar_transiciones_aisladas(motor, transiciones_inciertas, ruta, tiempo))
        elif motor == "s": #sol-cmc
            respuestas.update(consultar_transiciones_chc_smt(transiciones_inciertas, ruta, tiempo))
        elif motor == "b": #sol-bmc
            respuestas.update(consultar_transiciones_bmc(transiciones_inciertas, ruta, tiempo))
        elif motor == "e": #echidna
            respuestas.update(consultar_transiciones_echidna(transiciones_inciertas, ruta, tiempo))

        transiciones_inciertas = [t for t in respuestas if respuestas[t] is None]
        if not transiciones_inciertas: break

    registro(f"      Tiempo consultando: {time.time() - tiempo_inicial}")
    return respuestas


_PATRON_FUNCION_CONSULTA = re.compile(r'[ \t]*function consulta_(\d+)\(.*?\n[ \t]*\}\n', re.DOTALL)

def _aislar_consulta_unica(contenido, índice):
    """Copia de `contenido` donde solo consulta_{índice} queda activa: el resto de las
    consulta_N se comentan línea a línea (no en bloque, porque los require() ya
    contienen comentarios /* */ inline que romperían un /* */ envolvente). La consulta
    que se mantiene se renumera a consulta_0 para reutilizar el parseo por índice de
    consultar_transiciones_chc_smt/bmc sobre una lista de un solo elemento."""
    def comentar_si_no_es(m):
        i = int(m.group(1))
        texto = m.group(0)
        if i == índice:
            return texto
        return '\n'.join(('// ' + línea if línea.strip() else línea) for línea in texto.split('\n'))
    aislado = _PATRON_FUNCION_CONSULTA.sub(comentar_si_no_es, contenido)
    aislado = re.sub(rf'\bconsulta_{índice}\b', 'consulta_0', aislado)
    # El parseo de resultados (consultar_transiciones_chc_smt/bmc) indexa por la
    # última palabra de la línea "// Consulta N", que es un marcador de texto
    # separado del identificador consulta_N y no lo toca el reemplazo anterior.
    return re.sub(rf'// Consulta {índice}\b', '// Consulta 0', aislado)


def consultar_transiciones_aisladas(motor, transiciones_propuestas, ruta_archivo_consulta, temporizador):
    """Como consultar_transiciones_chc_smt/bmc, pero invoca el solver una vez por
    consulta (comentando las demás) en vez de agruparlas todas en un único archivo.
    El motor CHC infiere un único invariante de contrato para todas las funciones
    públicas del archivo, así que agregar más consulta_N puede degradar la
    precisión/timeout de las demás consultas del mismo archivo (ver CHC-vs-BMC.md)."""
    if len(transiciones_propuestas) == 0: return {}
    registro(f"      {MOTORES[motor]} aislado: ({len(transiciones_propuestas)} consultas, una por vez)")
    consultar_una = consultar_transiciones_chc_smt if motor == "s" else consultar_transiciones_bmc
    contenido_agrupado = open(ruta_archivo_consulta).read()

    def consultar_aislada(índice_y_transición):
        índice, transición = índice_y_transición
        ruta_aislada = f"{ruta_archivo_consulta[:-4]}-q{índice}.sol"
        with open(ruta_aislada, 'w') as archivo:
            archivo.write(_aislar_consulta_unica(contenido_agrupado, índice))
        # El registro se acumula por hilo y lo escribe el principal, para no mezclar consultas.
        _registro_local.líneas = []
        try:
            respuesta = consultar_una([transición], ruta_aislada, temporizador)
        finally:
            líneas = _registro_local.líneas
            _registro_local.líneas = None
        os.remove(ruta_aislada)
        return respuesta, líneas

    consultas_respondidas = {}
    trabajos = list(enumerate(transiciones_propuestas))
    if PARALELO > 1 and len(trabajos) > 1:
        with ThreadPoolExecutor(max_workers=PARALELO) as ejecutor:
            resultados = ejecutor.map(consultar_aislada, trabajos)  # conserva el orden por índice
            for respuesta, líneas in resultados:
                for línea in líneas: registro(línea)
                consultas_respondidas.update(respuesta)
    else:
        for trabajo in trabajos:
            respuesta, líneas = consultar_aislada(trabajo)
            for línea in líneas: registro(línea)
            consultas_respondidas.update(respuesta)

    imprimir_resumen_respuestas(consultas_respondidas)
    return consultas_respondidas


def consultar_transiciones_echidna(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    if len(transiciones_propuestas) == 0: return {}
    registro(f"      {MOTORES['e']}: ({len(transiciones_propuestas)} consultas)")
    
    invocación = ['echidna', ruta_archivo_consulta,
        "--test-mode", "assertion",
        "--format", "text",
        "--shrink-limit", "0",
        "--timeout", f"{temporizador}"]
    if ECHIDNA_LIMITE is not None:
        invocación += ["--test-limit", f"{ECHIDNA_LIMITE}"]
    subproceso = subprocess.Popen(invocación, stdout=subprocess.PIPE, text = True)
    
    consultas_respondidas = {}
    
    while True:
        nueva_linea = subproceso.stdout.readline()
        if not nueva_linea: break
        busqueda = re.search(r'Test consulta_(\d+).* falsified!', nueva_linea)
        if busqueda:
            indice_de_consulta = int(busqueda.group(1))
            transicion = transiciones_propuestas[indice_de_consulta]
            consultas_respondidas[transicion] = True
            imprimir_transicion(transicion, False)
            if len(consultas_respondidas) == len(transiciones_propuestas):
                subproceso.terminate()
    
    for transicion in transiciones_propuestas:
        if transicion not in consultas_respondidas:
            consultas_respondidas[transicion] = None
            imprimir_transicion(transicion, True)
    
    imprimir_resumen_respuestas(consultas_respondidas, ignorar_descarte=True)
    return consultas_respondidas


def consultar_transiciones_bmc(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    if len(transiciones_propuestas) == 0: return {}
    registro(f"      {MOTORES['b']}: ({len(transiciones_propuestas)} consultas)")
    invocación = ['solc', ruta_archivo_consulta,
            "--model-checker-targets", "assert",
            "--model-checker-engine", "bmc",
            "--model-checker-show-unproved",
            "--model-checker-timeout", f"{temporizador*1000}"]
    try:
        salida_subproceso = subprocess.run(invocación,
            capture_output = True, text = True, check = True
        ).stderr
    except subprocess.CalledProcessError:
        registro(f"Error al invocar: {' '.join(invocación)}")
        consultas_sin_decidir = {t: None for t in transiciones_propuestas}
        imprimir_resumen_respuestas(consultas_sin_decidir)
        return consultas_sin_decidir
    
    consultas_respondidas = {}
    
    advertencias = salida_subproceso.split("Warning: ")
    for advertencia in advertencias:
        if advertencia.startswith("BMC: Assertion violation"):
            incertidumbre = advertencia.find("violation might happen") > -1
            linea_consulta = None
            for linea in advertencia.splitlines():
                if "// Consulta " in linea:
                    linea_consulta = linea
                    break
            if linea_consulta is None: continue
            indice_de_consulta = int(linea_consulta.split()[-1])
            transicion = transiciones_propuestas[indice_de_consulta]
            consultas_respondidas[transicion] = True if not incertidumbre else None
            imprimir_transicion(transicion, incertidumbre)
    
    for transicion in transiciones_propuestas:
        if transicion not in consultas_respondidas:
            consultas_respondidas[transicion] = False
    
    imprimir_resumen_respuestas(consultas_respondidas)
    return consultas_respondidas


def consultar_transiciones_chc_smt(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    if len(transiciones_propuestas) == 0: return {}
    registro(f"      {MOTORES['s']}: ({len(transiciones_propuestas)} consultas)")
    invocación = ['solc', ruta_archivo_consulta,
            "--model-checker-targets", "assert",
            "--model-checker-engine", "chc",
            "--model-checker-show-unproved",
            "--model-checker-timeout", f"{temporizador*1000}"]
    try:
        salida_subproceso = subprocess.run(invocación,
            capture_output = True, text = True, check = True
        ).stderr
    except subprocess.CalledProcessError:
        registro(f"Error al invocar: {' '.join(invocación)}")
        consultas_sin_decidir = {t: None for t in transiciones_propuestas}
        imprimir_resumen_respuestas(consultas_sin_decidir)
        return consultas_sin_decidir
    
    consultas_respondidas = {}
    
    advertencias = salida_subproceso.split("Warning: ")
    for advertencia in advertencias:
        if advertencia.startswith("CHC: Assertion violation"):
            incertidumbre = advertencia.find("violation might happen") > -1
            linea_chc = advertencia.splitlines()[-3]
            if not linea_chc:
                linea_chc = advertencia.splitlines()[-5]
            indice_de_consulta = int(linea_chc.split()[-1])
            transicion = transiciones_propuestas[indice_de_consulta]
            consultas_respondidas[transicion] = True if not incertidumbre else None
            imprimir_transicion(transicion, incertidumbre)
    
    for transicion in transiciones_propuestas:
        if transicion not in consultas_respondidas:
            consultas_respondidas[transicion] = False
    
    imprimir_resumen_respuestas(consultas_respondidas)
    return consultas_respondidas



def extender_contrato_con_consultas(ruta_archivo_base, transiciones):
    texto = open(ruta_archivo_base).read().rstrip().rstrip('}')  # Sacar llave de cierre
    for indice, transicion in enumerate(transiciones):            # Para cada transición
        texto += generar_funcion_de_consulta(indice, transicion)   # Agregar su consulta
    texto += "\n\tbool consultado = false;"
    texto += "\n\tmodifier consulta { require(!consultado); consultado = true; _; }"
    texto += "}\n"                                               # Poner llave de cierre
    
    return texto



def _merge_params(*param_strings):
    seen_names = set()
    result = []
    for ps in param_strings:
        if not ps:
            continue
        for p in [x.strip() for x in ps.split(',')]:
            if not p:
                continue
            name = p.split()[-1]
            if name not in seen_names:
                seen_names.add(name)
                result.append(p)
    return ', '.join(result)


def _nombres_de_parametros(param_string):
    """{nombre, ...} de una lista "tipo nombre, tipo nombre, ..."."""
    return {p.split()[-1] for p in [x.strip() for x in param_string.split(',')] if p}


def _renombrar_parametros_colisionantes(parametros_estado, condición_estado, nombres_prohibidos):
    """Renombra los parámetros del estado de llegada que coincidan por nombre con
    los de f_t, para que el solver no los trate como la misma variable que la
    usada en la llamada. Solo se compara contra f_t, no contra el estado de
    partida: si f_t es una función no relacionada, el nombre debe seguir atado
    al mismo testigo, o se introduce incertidumbre espuria."""
    if not parametros_estado:
        return parametros_estado, condición_estado
    nuevos_parametros = []
    nueva_condición = condición_estado
    for p in [x.strip() for x in parametros_estado.split(',')]:
        if not p:
            continue
        tipo, _, nombre = p.rpartition(' ')
        if not tipo:
            nuevos_parametros.append(p)
            continue
        if nombre in nombres_prohibidos:
            nuevo_nombre = f"{nombre}_destino"
            nueva_condición = re.sub(rf'\b{re.escape(nombre)}\b', nuevo_nombre, nueva_condición)
            nuevos_parametros.append(f"{tipo} {nuevo_nombre}")
        else:
            nuevos_parametros.append(p)
    return ', '.join(nuevos_parametros), nueva_condición


def generar_funcion_de_consulta(indice, transicion):
    e_p = transicion.estado_partida
    e_l = transicion.estado_llegada
    f_t = transicion.función_tomada

    es_pagable = (f_t is not None and f_t.es_pagable) or "msg.value" in e_p.condición or "msg.value" in e_l.condición
    modifican = "consulta public" + (" payable" if es_pagable else "") + (" balancear" if usa_balance() else "")
    parametros_ft = "" if f_t is None else f_t.argumentos_con_tipos

    nombres_prohibidos = _nombres_de_parametros(parametros_ft)
    parámetros_e_l, condición_e_l = _renombrar_parametros_colisionantes(
        e_l.parámetros, e_l.condición, nombres_prohibidos)

    parametros = _merge_params(parametros_ft, e_p.parámetros, parámetros_e_l)
    signatura = "\n\tfunction consulta_"+str(indice)+"("+parametros+") "+ modifican+" {"
    dibujitos = "\n\t\t// ("+e_p.nombre+") ---"+("" if f_t is None else f_t.nombre)+"--> ("+e_l.nombre+")"
    condicion = "\n\t\trequire("+e_p.condición.replace("\n"," ")+");"
    ejecucion = "" if f_t is None else "\n\t\t"+f_t.nombre+"("+f_t.argumentos_sin_tipos+");"
    verificar = "\n\t\tassert(!("+condición_e_l.replace("\n"," ")+"));  // Consulta "+str(indice)
    clausurar = "\n\t}\n"
    
    return signatura + dibujitos + condicion + ejecucion + verificar + clausurar


def imprimir_transicion(transicion, incertidumbre):
    e_p_n = transicion.estado_partida.nombre
    e_l_n = transicion.estado_llegada.nombre
    f_t_n = "" if transicion.función_tomada is None else transicion.función_tomada.nombre
    if incertidumbre: f_t_n += "[¿?]"
    registro(f"        ({e_p_n}) ---{f_t_n}--> ({e_l_n})")

def imprimir_resumen_respuestas(respuestas, ignorar_descarte=False):
    confirmadas = 0
    sin_decidir = 0
    descartadas = 0
    for transicion in respuestas:
        if respuestas[transicion] == True:
            confirmadas += 1
        if respuestas[transicion] == None:
            sin_decidir += 1
        if respuestas[transicion] == False:
            descartadas += 1
    if ignorar_descarte:
        registro(f"        ({confirmadas} confirmadas, {sin_decidir} sin decidir)")
    else:
        registro(f"        ({confirmadas} confirmadas, {descartadas} descartadas, {sin_decidir} sin decidir)")

def negar(condicion): return f"!({condicion})"


_registro_local = threading.local()

def registro(string: str):
    # Dentro de un hilo de consultar_transiciones_aisladas solo se acumula.
    líneas = getattr(_registro_local, "líneas", None)
    if líneas is not None:
        líneas.append(string)
        return
    ruta_archivos_salidas = sys.argv[2]
    archivo = open(f"{ruta_archivos_salidas}/registro.txt", "a+")
    archivo.write(string+"\n")
    archivo.close()
    print(string)
