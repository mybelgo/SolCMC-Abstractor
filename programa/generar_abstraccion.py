import os, sys, json
from preparador_contratos import *
from consultador_transiciones import *
from tipos import *
import time
import graphviz
from itertools import combinations



def generar_abstraccion():
    print()
    
    # Procesar argumentos de entrada
    ruta_archivo = sys.argv[1]
    print("Ruta archivo:", ruta_archivo)
    
    ruta_salidas = sys.argv[2]
    print("Ruta salidas:", ruta_salidas)
    
    try: os.makedirs(os.path.join(ruta_salidas, "consultas"))
    except FileExistsError:  pass
    
    con_estados_manuales = len(sys.argv) > 4 and sys.argv[3] == "--estados-manuales"
    if (con_estados_manuales):
        ruta_estados_manuales = sys.argv[4]
        print("Ruta estados manuales:", ruta_estados_manuales)
    print()
    
    # Preprocesar contrato para abstraer
    ruta_archivo_preparado = preparar_contrato(ruta_archivo, ruta_salidas)
    funciones = obtener_funciones_mutadadoras(ruta_archivo_preparado)
    
    # Distinguir funciones especiales
    for funcion in funciones:
        if funcion.nombre == "_constructor_":
            constructor = funcion
        if funcion.nombre == "_tiempo_":
            tiempo = funcion
    
    estados = []
    funciones_deshabilitadas = {}
    
    # Incluir estados según habilitación funcional
    if not con_estados_manuales:
        for cardinal in range(len(funciones)):
            funciones_originales = funciones.copy()
            funciones_originales.remove(tiempo)
            funciones_originales.remove(constructor)
            for habilitadas in combinations(funciones_originales, cardinal):
                deshabilitadas = [f for f in funciones_originales if f not in habilitadas]
                estado = generar_estado_desde_habilitacion_funcional(habilitadas, deshabilitadas)
                estados.append(estado)
                deshabilitadas.append(constructor)
                funciones_deshabilitadas[estado] = deshabilitadas
    
    # Incluir estados definidos manualmente
    if con_estados_manuales:
        json_manuales = json.load(open(ruta_estados_manuales))
        for estado in json_manuales:
            estado = Estado(estado["nombre"], estado["condicion"])
            estados.append(estado)
            funciones_deshabilitadas[estado] = [constructor]
    
    # Agregar estado inical
    estado_inicial = Estado("inicio", "!construido")
    funciones_deshabilitadas[estado_inicial] = funciones.copy()
    funciones_deshabilitadas[estado_inicial].remove(constructor)
    
    explorativo = True
    
    # Exponer plan de trabajo
    print("Construcción explorativa:", "sí" if explorativo else "no")
    print()
    for funcion in funciones:
        if funcion in {constructor, tiempo}: continue
        print(f"Funcion: {funcion.nombre}({funcion.argumentos_con_tipos})")
        print(f"  Precondición: {funcion.precondicion}")
    print()
    print(f"Estado: (inicio)")
    for estado in estados:
        print(f"Estado: ({estado.nombre})")
        if con_estados_manuales:
            print(f"  Condición: {estado.condicion}")
    print()
    
    #Temporizar
    tiempo_inicial = time.time()
    
    print("Consultando ...")
    if explorativo:
        # Mediante una recorrida explorativa, construir la abstracción
        transiciones_respondidas = construir_explorativamente(
            funciones, estados, estado_inicial, funciones_deshabilitadas,
            ruta_archivo_preparado, ruta_salidas)
    else:
        transiciones_respondidas = construir_simultaneamente(
            funciones, estados, funciones_deshabilitadas,
            ruta_archivo_preparado, ruta_salidas)
    
    #Temporizar
    tiempo_final = time.time() - tiempo_inicial
    ruta_archivo_tiempo = os.path.join(ruta_salidas, "tiempo.txt")
    archivo_preparado = open(ruta_archivo_tiempo, 'w')
    archivo_preparado.write(str(tiempo_final)+"\n")
    archivo_preparado.close()
    print("\nTiempo (segundos):", tiempo_final)
    
    generar_digrafo(ruta_salidas, transiciones_respondidas)



def generar_estado_desde_habilitacion_funcional(habilitadas, deshabilitadas):
    nombre = ",".join([funcion.nombre for funcion in habilitadas])
    condiciones = [f"({funcion.precondicion})" for funcion in habilitadas]
    condiciones.extend([f"(!({funcion.precondicion}))" for funcion in deshabilitadas])
    condicion = " && ".join(condiciones)
    return Estado(nombre, condicion)


def transiciones_salientes(estado_partida, estados_llegada, funciones_transicion):
    transiciones = []
    for estado in estados_llegada:
         for funcion in funciones_transicion:
            transiciones.append(Transicion(estado_partida, estado, funcion))
    return transiciones


def construir_explorativamente(
        funciones, estados, estado_inicial, funciones_deshabilitadas,
        ruta_archivo_preparado, ruta_salidas):
    
    estados_para_revisar = [estado_inicial]
    estados_ya_revisados = []
    transiciones_respondidas = {}
    
    while len(estados_para_revisar) > 0:
        estado_partida = estados_para_revisar.pop()
        estados_ya_revisados.append(estado_partida)
        
        funciones_transicion = [f for f in funciones if f not in funciones_deshabilitadas[estado_partida]]
        transiciones_propuestas = transiciones_salientes(estado_partida, estados, funciones_transicion)
        # Pendiente: excluir transiciones a estados con funciones forzosamente deshabilitadas
        # (el diseño del programa ya está preparado para articular este cambio)
        
        print(f"Consultando desde ({estado_partida.nombre}):")
        nombre_archivo = estado_partida.nombre.replace(",","-")
        transiciones_respondidas_nuevas = consultar_transiciones(
            ruta_archivo_preparado, transiciones_propuestas,
            os.path.join(ruta_salidas, f"consultas/desde-{nombre_archivo}.sol"))
        
        transiciones_respondidas.update(transiciones_respondidas_nuevas)
        
        estados_alcanzados = []
        for transicion in transiciones_propuestas:
            respuesta = transiciones_respondidas_nuevas[transicion]
            if respuesta in {True, None}:
                if transicion.estado_llegada not in estados_ya_revisados:
                    if transicion.estado_llegada not in estados_para_revisar:
                        estados_para_revisar.append(transicion.estado_llegada)
    
    return transiciones_respondidas


def construir_simultaneamente(
        funciones, estados, funciones_deshabilitadas,
        ruta_archivo_preparado, ruta_salidas):
    
    transiciones_respondidas = {}
    transiciones_propuestas = []
    
    for estado in estados:
        funciones_transicion = [f for f in funciones if f not in funciones_deshabilitadas[estado]]
        transiciones_propuestas.extend(transiciones_salientes(estado, estados, funciones_transicion))
    
    transiciones_respondidas = consultar_transiciones(
        ruta_archivo_preparado, transiciones_propuestas,
        os.path.join(ruta_salidas, f"consultas/simultaneas.sol"))
    
    return transiciones_respondidas



def generar_digrafo(ruta_salidas, transiciones_respondidas):
    dot = graphviz.Digraph()
    flechas = {}

    for transicion in transiciones_respondidas:
        respuesta = transiciones_respondidas[transicion]
        tupla = (transicion.estado_partida.nombre, transicion.estado_llegada.nombre)
        if respuesta in {True, None}:
            if not tupla in flechas: flechas[tupla] = []
        if respuesta == True:
            flechas[tupla].append(transicion.funcion_tomada.nombre)
        if respuesta == None:
            flechas[tupla].append(transicion.funcion_tomada.nombre + "[¿?]")
    
    for flecha in flechas:
        dot.edge(
            flecha[0].replace(",", "\\n"),
            flecha[1].replace(",", "\\n"),
            label="\\n".join(flechas[flecha]),
            fontsize="10")
    dot.render(os.path.join(ruta_salidas, "abstraccion.dot"))



generar_abstraccion()
