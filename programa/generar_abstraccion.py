"""Punto de entrada: genera la abstracción (EPA o de estados predefinidos) de un contrato.

Uso: python3 programa/generar_abstraccion.py <contrato.sol> <dir_salida> [<estados.json>] [flags]
"""
import json
import sys
import time

import graphviz

import consultador_transiciones
from consultador_transiciones import (
    MOTORES, combinar_parametros, consultar_transiciones, negar, registro)
from preparador_contratos import (
    aplicar_precondiciones_externas, obtener_funciones_mutadoras, preparar_contrato)
from tipos import Estado, Transición
from utilidades import (
    borrar_carpeta_consultas, filtrar, partes, reiniciar_carpeta_salidas, sanitizar_nombre)

# Las funciones con prefijo `f_` implementan los flags homónimos (p.ej. --verificar-invariante).

# Con un grafo muy grande, el layout de Graphviz puede tardar demasiado o colgarse: por encima de
# esta cantidad de líneas de fuente .dot no se genera el .pdf.
MAX_LINEAS_DOT_PARA_RENDERIZAR = 1000


def generar_abstraccion():
    """Procesa los argumentos, explora los estados abstractos y guarda el digrafo resultante."""
    global ruta_contrato_preparado, motores, aislar_consultas, invariante_activa

    ruta_archivo_contrato = sys.argv[1]
    ruta_archivos_salidas = sys.argv[2]
    reiniciar_carpeta_salidas(ruta_archivos_salidas)
    registro("")
    registro(f"Ruta archivo contrato: {ruta_archivo_contrato}")
    registro(f"Ruta archivos salidas: {ruta_archivos_salidas}")

    generación_explorativa = "--generación-explorativa" in sys.argv
    buscar_estado_inalcanzable = "--buscar-estado-inalcanzable" in sys.argv
    buscar_habilitación_obligada = "--buscar-habilitación-obligada" in sys.argv
    buscar_habilitación_impedida = "--buscar-habilitación-impedida" in sys.argv
    buscar_precondición_tautológica = "--buscar-precondición-tautológica" in sys.argv
    utilizar_estados_predefinidos = "--utilizar-estados-predefinidos" in sys.argv
    buscar_funciones_impedidas = (utilizar_estados_predefinidos
                                  and "--buscar-funciones-impedidas" in sys.argv)
    verificar_estados_disjuntos = (utilizar_estados_predefinidos
                                   and "--verificar-estados-disjuntos" in sys.argv)
    verificar_estados_completos = (utilizar_estados_predefinidos
                                   and "--verificar-estados-completos" in sys.argv)
    usar_invariante = "--usar-invariante" in sys.argv
    verificar_invariante = "--verificar-invariante" in sys.argv
    guardar_ast = "--guardar-ast" in sys.argv
    debug = "--debug" in sys.argv
    descartar_inciertas = "--descartar-inciertas" in sys.argv
    aislar_consultas = "--aislar-consultas" in sys.argv
    motores = [('s', 180)]
    if "--motores" in sys.argv:
        motores = []
        i = sys.argv.index("--motores") + 1
        while i < len(sys.argv) and not sys.argv[i].startswith("--"):
            motor = sys.argv[i]
            if motor not in MOTORES:
                sys.exit(f"--motores: motor desconocido '{motor}'. Válidos: "
                         + ", ".join(f"{c} ({n})" for c, n in MOTORES.items()))
            if i + 1 >= len(sys.argv) or not sys.argv[i + 1].isdigit():
                sys.exit(f"--motores: falta el presupuesto después de '{motor}' "
                         "(segundos para s y b, secuencias de transacciones para e)")
            motores.append((motor, int(sys.argv[i + 1])))
            i += 2
        if not motores:
            sys.exit("--motores: hay que indicar al menos un motor (p.ej. --motores s 180)")
    # Consultas aisladas en simultáneo. No pasarse de la cantidad de núcleos: el timeout
    # de solc es en segundos reales y con CPU saturada aparecen "sin decidir" espurios.
    if "--paralelo" in sys.argv:
        consultador_transiciones.PARALELO = max(1, int(sys.argv[sys.argv.index("--paralelo") + 1]))
    # Semilla de Echidna (motor e): con la misma semilla confirma las mismas consultas.
    if "--e-semilla" in sys.argv:
        consultador_transiciones.ECHIDNA_SEMILLA = int(sys.argv[sys.argv.index("--e-semilla") + 1])
    # Iteraciones con que BMC (motor b) desenrolla cada ciclo.
    if "--b-iteraciones-ciclos" in sys.argv:
        consultador_transiciones.BMC_ITERACIONES_CICLOS = max(
            1, int(sys.argv[sys.argv.index("--b-iteraciones-ciclos") + 1]))

    if utilizar_estados_predefinidos:
        registro(f"Ruta estados predefinidos: {sys.argv[3]}")
        with open(sys.argv[3]) as archivo_estados:
            datos = json.load(archivo_estados)
        estados_predefinidos = [Estado(e["nombre"], e["condicion"]) for e in datos]
        for estado in estados_predefinidos:
            registro("")
            registro(f" Estado: {estado.nombre}")
            registro(f"   Condición: {estado.condición}")
    registro("")

    precondiciones_externas = {}
    if "--precondiciones" in sys.argv:
        ruta_precondiciones = sys.argv[sys.argv.index("--precondiciones") + 1]
        with open(ruta_precondiciones) as archivo_precondiciones:
            precondiciones_externas = json.load(archivo_precondiciones)
        registro(f"Precondiciones externas: {ruta_precondiciones}")
        for nombre, condicion in precondiciones_externas.items():
            if not usar_invariante and nombre == "invariante":
                continue
            registro(f"  {nombre}: {condicion}")
    registro("")

    # Conjugar la invariante a los estados requiere estados predefinidos; sus demás usos no.
    invariante = precondiciones_externas.get("invariante", "true") if usar_invariante else "true"
    invariante_activa = invariante
    if utilizar_estados_predefinidos and invariante != "true":
        estados_predefinidos = [
            Estado(e.nombre, f"({e.condición}) && ({invariante})", e.parámetros)
            for e in estados_predefinidos]

    registro("Motores: " + " → ".join(
        f"[{MOTORES[m]}: {p} {'seq' if m == 'e' else 's'}]" for m, p in motores))
    if any(m == 'e' for m, _ in motores):
        registro(f"  Semilla de Echidna: {consultador_transiciones.ECHIDNA_SEMILLA}")
    if any(m == 'b' for m, _ in motores):
        registro(f"  Iteraciones de ciclos (BMC): "
                 f"{consultador_transiciones.BMC_ITERACIONES_CICLOS}")
    registro(f"Debug: {'sí' if debug else 'no'}")
    registro(f"Descartar inciertas: {'sí' if descartar_inciertas else 'no'}")
    registro(f"Generación explorativa: {'sí' if generación_explorativa else 'no'}")
    registro(f"Buscar estado inalcanzable: {'sí' if buscar_estado_inalcanzable else 'no'}")
    registro(f"Buscar habilitación obligada: {'sí' if buscar_habilitación_obligada else 'no'}")
    registro(f"Buscar habilitación impedida: {'sí' if buscar_habilitación_impedida else 'no'}")
    registro(f"Buscar precondición tautológica: "
             f"{'sí' if buscar_precondición_tautológica else 'no'}")
    registro(f"Aislar consultas: {'sí' if aislar_consultas else 'no'}")
    if aislar_consultas:
        registro(f"  Consultas aisladas en paralelo: {consultador_transiciones.PARALELO}")
    registro(f"Usar invariante: {'sí' if usar_invariante else 'no'}")
    registro(f"Utilizar estados predefinidos: {'sí' if utilizar_estados_predefinidos else 'no'}")
    if utilizar_estados_predefinidos:
        registro(f"  Buscar funciones impedidas: {'sí' if buscar_funciones_impedidas else 'no'}")
        registro(f"  Verificar estados completos: {'sí' if verificar_estados_completos else 'no'}")
        registro(f"  Verificar estados disjuntos: {'sí' if verificar_estados_disjuntos else 'no'}")
    registro("")

    ruta_contrato_preparado = preparar_contrato(
        ruta_archivo_contrato, ruta_archivos_salidas,
        valores_por_defecto=any(m[0] == 'b' for m in motores))
    funciones = obtener_funciones_mutadoras(ruta_contrato_preparado, guardar_ast)
    if precondiciones_externas:
        funciones = aplicar_precondiciones_externas(
            funciones, precondiciones_externas, usar_invariante)
    función_pasar_tiempo = [f for f in funciones if f.nombre == "_tiempo_"]
    función_constructora = [f for f in funciones if f.nombre == "_constructor_"][0]
    funciones_originales = filtrar(filtrar(funciones, función_pasar_tiempo), [función_constructora])

    registro("Funciones encontradas:")
    for función in funciones_originales:
        registro(f" Función: {función.nombre}({función.argumentos_con_tipos})")
        registro(f" Precondición: {función.precondición}")
        if función.es_pagable:
            registro(" (es pagable)")
        registro("")

    if guardar_ast:
        registro(f"AST guardado en {ruta_contrato_preparado}.ast.json")
    if verificar_invariante:
        if "invariante" in precondiciones_externas:
            f_verificar_invariante(funciones_originales, función_constructora,
                                   precondiciones_externas["invariante"])
        else:
            registro("No hay invariante para verificar en las precondiciones externas")
    if guardar_ast or verificar_invariante:
        return

    tiempo_inicial = time.time()

    funciones_tautológicas = []
    if buscar_precondición_tautológica:
        funciones_tautológicas = [f for f in funciones if f.precondición == "true || true"]

    funciones_deshabilitables = filtrar(funciones_originales, funciones_tautológicas)

    funciones_impedidas = {}
    if utilizar_estados_predefinidos:
        if verificar_estados_completos:
            f_verificar_estados_completos(estados_predefinidos, invariante)
        if verificar_estados_disjuntos:
            f_verificar_estados_disjuntos(estados_predefinidos)
    # Sin búsqueda de habilitaciones se precomputan todos los estados candidatos.
    elif not buscar_habilitación_obligada and not buscar_habilitación_impedida:
        estados_habilitación_funcional = []
        for deshabilitadas in partes(funciones_deshabilitables):
            habilitadas = filtrar(funciones_originales, deshabilitadas)
            estado = estado_habilitacion_funcional(habilitadas, deshabilitadas, funciones_impedidas)
            funciones_impedidas[estado].append(función_constructora)
            estados_habilitación_funcional.append(estado)
        if buscar_estado_inalcanzable:
            estados_inalcanzables = f_buscar_estados_inalcanzables(
                estados_habilitación_funcional, "estados-inalcanzables")
            estados_habilitación_funcional = filtrar(
                estados_habilitación_funcional, estados_inalcanzables)

    estado_inicial = Estado("init", "!construido")

    funciones_impedidas[estado_inicial] = filtrar(funciones, [función_constructora])

    estados_para_revisar = [estado_inicial]
    # Sin generación explorativa se revisan todos los estados desde el comienzo.
    if not generación_explorativa:
        if utilizar_estados_predefinidos:
            estados_para_revisar.extend(estados_predefinidos)
        else:
            estados_para_revisar.extend(estados_habilitación_funcional)
    estados_ya_revisados = set()
    transiciones_propuestas = list()
    transiciones_respondidas = dict()

    while estados_para_revisar:
        estado_partida = estados_para_revisar[0]
        estados_para_revisar = estados_para_revisar[1:]
        estados_ya_revisados.add(estado_partida)
        registro(f"Explorando desde ({estado_partida.nombre})")
        if estado_partida == estado_inicial:
            funciones_transición = [función_constructora]
        else:
            if utilizar_estados_predefinidos:
                funciones_impedidas[estado_partida] = []
                if buscar_funciones_impedidas:
                    registro(" Buscando funciones impedidas")
                    consultas = []
                    función_asociada = {}
                    for función in funciones_originales:
                        estado_función = Estado(f"{función.nombre} habilitada",
                                                función.precondición, función.argumentos_con_tipos)
                        función_asociada[estado_función] = función
                        consultas.append(Transición(estado_partida, estado_función, None))
                    respuestas = consultar_transiciones(
                        ruta_contrato_preparado, consultas,
                        f"funciones-impedidas-desde-{sanitizar_nombre(estado_partida.nombre)}",
                        motores, aislar_consultas)

                    for consulta in consultas:
                        if respuestas[consulta] is False:
                            función_impedida = función_asociada[consulta.estado_llegada]
                            funciones_impedidas[estado_partida].append(función_impedida)
                            registro(f"  {función_impedida.nombre} no puede ser invocada")

            funciones_transición = filtrar(
                funciones_originales, funciones_impedidas[estado_partida])
            funciones_transición.extend(función_pasar_tiempo)

        transiciones_propuestas_desde_estado = []
        for función_transición in funciones_transición:
            registro(f" Explorando mediante ---{función_transición.nombre}-->")
            if utilizar_estados_predefinidos:
                estados_llegada = estados_predefinidos
            else:
                if not buscar_habilitación_obligada and not buscar_habilitación_impedida:
                    estados_llegada = estados_habilitación_funcional
                else:
                    estados_llegada = []

                    siempre_deshabilitadas = []
                    if buscar_habilitación_impedida:
                        siempre_deshabilitadas = f_buscar_habilitacion_impedida(
                            estado_partida, función_transición, funciones_deshabilitables,
                            ruta_contrato_preparado)

                    deshabilitables_siempre_habilitadas = []
                    if buscar_habilitación_obligada:
                        deshabilitables_siempre_habilitadas = f_buscar_habilitacion_obligada(
                            estado_partida, función_transición,
                            filtrar(funciones_deshabilitables, siempre_deshabilitadas),
                            ruta_contrato_preparado)
                    siempre_habilitadas = []
                    for f in funciones_originales:
                        if f in funciones_tautológicas or f in deshabilitables_siempre_habilitadas:
                            siempre_habilitadas.append(f)

                    deshabilitables_dependientes = filtrar(
                        filtrar(funciones_deshabilitables, siempre_habilitadas),
                        siempre_deshabilitadas)
                    for deshabilitables_elegidas in partes(deshabilitables_dependientes):
                        habilitadas = filtrar(
                            filtrar(funciones_originales, siempre_deshabilitadas),
                            deshabilitables_elegidas)
                        deshabilitadas = filtrar(funciones_originales, habilitadas)

                        estado = estado_habilitacion_funcional(
                            habilitadas, deshabilitadas, funciones_impedidas)
                        funciones_impedidas[estado].append(función_constructora)
                        estados_llegada.append(estado)

                    if buscar_estado_inalcanzable:
                        estados_inalcanzables = f_buscar_estados_inalcanzables(
                            estados_llegada,
                            "estados-inalcanzables-nuevos-desde-"
                            f"{sanitizar_nombre(estado_partida.nombre)}")
                        estados_llegada = filtrar(estados_llegada, estados_inalcanzables)

            for estado in estados_llegada:
                transición_propuesta = Transición(estado_partida, estado, función_transición)
                transiciones_propuestas_desde_estado.append(transición_propuesta)

        if not generación_explorativa:
            transiciones_propuestas.extend(transiciones_propuestas_desde_estado)
        else:
            registro(" Consultando transiciones")
            transiciones_respondidas_nuevas = consultar_transiciones(
                ruta_contrato_preparado, transiciones_propuestas_desde_estado,
                f"desde-{sanitizar_nombre(estado_partida.nombre)}", motores, aislar_consultas)

            transiciones_respondidas.update(transiciones_respondidas_nuevas)

            for transición in transiciones_propuestas_desde_estado:
                respuesta = transiciones_respondidas_nuevas[transición]
                if respuesta in {True, None}:
                    if transición.estado_llegada not in estados_ya_revisados:
                        if transición.estado_llegada not in estados_para_revisar:
                            estados_para_revisar.append(transición.estado_llegada)
        registro("")

    if not generación_explorativa:
        transiciones_respondidas = consultar_transiciones(
            ruta_contrato_preparado, transiciones_propuestas, "consultas_simultaneas",
            motores, aislar_consultas)

    tiempo_final = time.time() - tiempo_inicial
    with open(f"{ruta_archivos_salidas}/tiempo.txt", 'w') as archivo_tiempo:
        archivo_tiempo.write(str(tiempo_final) + "\n")
    registro(f"\nTiempo (segundos): {tiempo_final}")

    # Se descartan recién al dibujar: durante la exploración sí se siguen sus estados de llegada.
    if descartar_inciertas:
        cantidad_inciertas = sum(r is None for r in transiciones_respondidas.values())
        transiciones_respondidas = {
            t: r for t, r in transiciones_respondidas.items() if r is not None}
        registro(f"Transiciones sin decidir descartadas: {cantidad_inciertas}")

    generar_digrafo(ruta_archivos_salidas, transiciones_respondidas)


def estado_habilitacion_funcional(habilitadas, deshabilitadas, funciones_impedidas):
    """Estado abstracto en el que exactamente las funciones `habilitadas` están habilitadas.

    Registra las `deshabilitadas` como impedidas desde ese estado en `funciones_impedidas`.
    """
    # Orden por nombre para que el nombre del estado sea determinista
    habilitadas_ordenadas = sorted(habilitadas, key=lambda f: f.nombre)
    deshabilitadas_ordenadas = sorted(deshabilitadas, key=lambda f: f.nombre)

    nombre = "-".join([f"{función.nombre}({función.argumentos_sin_tipos})"
                       for función in habilitadas_ordenadas])
    condiciones = [función.precondición for función in habilitadas_ordenadas]
    condiciones.extend([negar(función.precondición) for función in deshabilitadas_ordenadas])
    condición = " && ".join([f"({condición})" for condición in condiciones])
    todas_funciones = list(habilitadas_ordenadas) + list(deshabilitadas_ordenadas)
    parámetros = combinar_parametros(*[f.argumentos_con_tipos for f in todas_funciones])
    estado = Estado(nombre, condición, parámetros)
    funciones_impedidas[estado] = list(deshabilitadas_ordenadas)
    return estado


def generar_digrafo(ruta_archivos_salidas, transiciones_respondidas):
    """Dibuja con Graphviz las transiciones no descartadas y guarda `abstraccion.dot[.pdf]`."""
    # Agrupar transiciones entre estados iguales
    etiquetas = {}
    estados_usados = set()

    for transición in transiciones_respondidas:
        respuesta = transiciones_respondidas[transición]
        if respuesta is False:
            continue

        estados_usados.add(transición.estado_partida)
        estados_usados.add(transición.estado_llegada)

        estados = (transición.estado_partida.nombre, transición.estado_llegada.nombre)
        if estados not in etiquetas:
            etiquetas[estados] = []

        # Las funciones especiales se muestran sin underscores ni parámetros
        if transición.función_tomada.nombre == "_constructor_":
            etiqueta_función = "constructor"
        elif transición.función_tomada.nombre == "_tiempo_":
            etiqueta_función = "tiempo"
        else:
            etiqueta_función = (f"{transición.función_tomada.nombre}"
                                f"({transición.función_tomada.argumentos_sin_tipos})")

        if respuesta is True:
            etiquetas[estados].append(etiqueta_función)
        if respuesta is None:
            etiquetas[estados].append(etiqueta_función + "[¿?]")

    dot = graphviz.Digraph()
    dot.attr(rankdir='TB')
    dot.attr('node', shape='box')

    # Crear los nodos explícitamente: init primero, luego alfabéticamente
    estados_ordenados = sorted(estados_usados, key=lambda e: (e.nombre != 'init', e.nombre))

    for estado in estados_ordenados:
        etiqueta_estado = estado.nombre.replace("-", "\\n")
        dot.node(estado.nombre, etiqueta_estado)

    for (origen, destino), etiquetas_arista in etiquetas.items():
        dot.edge(
            origen,
            destino,
            label="\\n".join(etiquetas_arista),
            fontsize="10")

    if len(dot.source.splitlines()) > MAX_LINEAS_DOT_PARA_RENDERIZAR:
        dot.save(f"{ruta_archivos_salidas}/abstraccion.dot")
        registro(f"Digrafo guardado en {ruta_archivos_salidas}/abstraccion.dot "
                 f"(supera las {MAX_LINEAS_DOT_PARA_RENDERIZAR} líneas; no se generó el .pdf)")
    else:
        dot.render(f"{ruta_archivos_salidas}/abstraccion.dot")
        registro(f"Digrafo guardado en {ruta_archivos_salidas}/abstraccion.dot[.pdf]")


def f_buscar_habilitacion_impedida(estado_partida, función_transición, funciones_objetivo,
                                   ruta_contrato_preparado):
    """Funciones objetivo que nunca quedan habilitadas tras `función_transición`."""
    registro("  Buscando habilitaciones impedidas")
    siempre_deshabilitadas = []
    consultas = []
    función_asociada = {}
    for función_objetivo in funciones_objetivo:
        estado = Estado(f"{función_objetivo.nombre} habilitada",
                        función_objetivo.precondición, función_objetivo.argumentos_con_tipos)
        función_asociada[estado] = función_objetivo
        consultas.append(Transición(estado_partida, estado, función_transición))
    respuestas = consultar_transiciones(
        ruta_contrato_preparado, consultas,
        f"desde-{sanitizar_nombre(estado_partida.nombre)}"
        f"-deshabilitadas-mediante-{función_transición.nombre}",
        motores, aislar_consultas)
    for consulta in consultas:
        if respuestas[consulta] is False:
            siempre_deshabilitadas.append(función_asociada[consulta.estado_llegada])
    for función in siempre_deshabilitadas:
        registro(f"   {función.nombre} siempre deshabilitada")
    return siempre_deshabilitadas


def f_buscar_habilitacion_obligada(estado_partida, función_transición, funciones_objetivo,
                                   ruta_contrato_preparado):
    """Funciones objetivo que siempre quedan habilitadas tras `función_transición`."""
    registro("  Buscando habilitaciones obligadas")
    siempre_habilitadas = []
    consultas = []
    función_asociada = {}
    for función_objetivo in funciones_objetivo:
        estado = Estado(f"{función_objetivo.nombre} deshabilitada",
                        negar(función_objetivo.precondición),
                        función_objetivo.argumentos_con_tipos)
        función_asociada[estado] = función_objetivo
        consultas.append(Transición(estado_partida, estado, función_transición))
    respuestas = consultar_transiciones(
        ruta_contrato_preparado, consultas,
        f"desde-{sanitizar_nombre(estado_partida.nombre)}"
        f"-habilitadas-mediante-{función_transición.nombre}",
        motores, aislar_consultas)
    for consulta in consultas:
        if respuestas[consulta] is False:
            siempre_habilitadas.append(función_asociada[consulta.estado_llegada])
    for función in siempre_habilitadas:
        registro(f"   {función.nombre} siempre habilitada")
    return siempre_habilitadas


# Resultados de f_buscar_estados_inalcanzables reutilizados entre llamadas
inalcanzables_validados = []
inalcanzables_refutados = []
estado_tautológico = Estado("⊤", "true")


def f_buscar_estados_inalcanzables(estados_candidatos, nombre_archivo):
    """Estados candidatos que ningún estado concreto alcanzable satisface."""
    registro("Buscando estados inalcanzables")

    # Las precondiciones llevan la invariante conjugada: partir de ⊤ haría satisfacible ∅
    # con estados que la violan.
    estado_partida = (estado_tautológico if invariante_activa == "true"
                      else Estado("⊤ ∧ inv", invariante_activa))
    inalcanzables = []
    consultas = []
    for estado in estados_candidatos:
        if estado in inalcanzables_validados:
            inalcanzables.append(estado)
        elif estado not in inalcanzables_refutados:
            consultas.append(Transición(estado_partida, estado, None))

    respuestas = consultar_transiciones(
        ruta_contrato_preparado, consultas, f"{nombre_archivo}", motores, aislar_consultas)

    for consulta in consultas:
        if respuestas[consulta] is False:
            inalcanzables.append(consulta.estado_llegada)
            inalcanzables_validados.append(consulta.estado_llegada)
        if respuestas[consulta] is True:
            inalcanzables_refutados.append(consulta.estado_llegada)
    return inalcanzables


def conteo_estados_asociados(estados_predefinidos):
    """Expresión Solidity que cuenta cuántos estados predefinidos se satisfacen a la vez."""
    expresión = "0"
    for estado in estados_predefinidos:
        expresión += f" + (({estado.condición})?1:0)"
    return expresión


def f_verificar_invariante(funciones_originales, función_constructora, invariante):
    """Verifica que la invariante externa sea realmente una invariante del contrato.

    Usa consultas de un solo paso, que es donde BMC converge:
      establecimiento: require(!construido); _constructor_(); assert(invariante)
      preservación:    require(invariante);  f();             assert(invariante)
    El estado de llegada es ¬invariante, así que "confirmada" = la invariante se rompe.
    """
    registro("Verificando invariante:")
    estado_invariante = Estado("invariante", invariante)
    estado_violada = Estado("¬invariante", negar(invariante))
    consultas = [Transición(Estado("init", "!construido"), estado_violada, función_constructora)]
    consultas += [Transición(estado_invariante, estado_violada, f) for f in funciones_originales]
    respuestas = consultar_transiciones(
        ruta_contrato_preparado, consultas, "invariante", motores, aislar_consultas)

    rotas = [c for c in consultas if respuestas[c] is True]
    inciertas = [c for c in consultas if respuestas[c] is None]
    for consulta in rotas:
        registro(f" La invariante NO se preserva: {consulta.función_tomada.nombre}")
    for consulta in inciertas:
        registro(f" No se logró decidir: {consulta.función_tomada.nombre}")
    if not rotas and not inciertas:
        registro(" La invariante es inductiva")
    return rotas, inciertas


def f_verificar_estados_completos(estados_predefinidos, invariante="true"):
    """Verifica que todo estado concreto alcanzable satisfaga algún estado predefinido;
    si no, agrega el estado "complemento"."""
    registro("Verificando estados completos:")
    condición_complemento = conteo_estados_asociados(estados_predefinidos) + " == 0"
    estado_complemento = Estado("complemento", condición_complemento)
    # Partiendo de ⊤ toda valuación que viole la invariante cae en el complemento
    estado_partida = (estado_tautológico if invariante == "true"
                      else Estado("⊤ ∧ inv", invariante))
    consulta = Transición(estado_partida, estado_complemento, None)
    respuesta = consultar_transiciones(
        ruta_contrato_preparado, [consulta], "estados-completos",
        motores, aislar_consultas)[consulta]
    if respuesta is False:
        registro(" Todo estado concreto alcanzable está contemplado")
    else:
        registro(" No se logró decidir" if respuesta is None
                 else " Existe estado concreto alcanzable no contemplado")
        estados_predefinidos.append(estado_complemento)


def f_verificar_estados_disjuntos(estados_predefinidos):
    """Verifica que ningún estado concreto satisfaga dos estados predefinidos; si no, aborta."""
    registro("Verificando estados disjuntos:")
    condición_superpuestos = conteo_estados_asociados(estados_predefinidos) + " > 1"
    estado_superpuestos = Estado("superposición", condición_superpuestos)
    consulta = Transición(estado_tautológico, estado_superpuestos, None)
    respuesta = consultar_transiciones(
        ruta_contrato_preparado, [consulta], "estados-disjuntos",
        motores, aislar_consultas)[consulta]
    if respuesta is None:
        registro(" No se logró decidir")
    if respuesta is False:
        registro(" Los estados abstractos predefinidos son disjuntos")
    if respuesta is True:
        registro(" Los estados abstractos predefinidos NO son disjuntos")
        sys.exit()


if __name__ == "__main__":
    generar_abstraccion()
    if "--debug" not in sys.argv:
        borrar_carpeta_consultas(sys.argv[2])
