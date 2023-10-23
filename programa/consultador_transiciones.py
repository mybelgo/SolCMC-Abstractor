import subprocess, re

def consultar_transiciones(ruta_archivo_base, transiciones_propuestas, ruta_archivo_consulta):
    respuestas = {}
    transiciones_inciertas = transiciones_propuestas
    
    # Generar archivo que incluye consultas
    ruta = ruta_archivo_consulta[:-4]+"-chc-smt-inicial.sol"
    archivo_consulta = open(ruta, 'w')
    archivo_consulta.write(extender_contrato_con_consultas(ruta_archivo_base, transiciones_inciertas))
    archivo_consulta.close()
    # Realizar consultas (chc smt)
    respuestas = consultar_transiciones_chc_smt(transiciones_inciertas, ruta, 3)
    transiciones_inciertas = [t for t in respuestas if respuestas[t] is None]
    
    
    # Generar archivo que incluye consultas
    ruta = ruta_archivo_consulta[:-4]+"-echidna.sol"
    archivo_consulta = open(ruta, 'w')
    archivo_consulta.write(extender_contrato_con_consultas(ruta_archivo_base, transiciones_inciertas))
    archivo_consulta.close()
    # Realizar consultas (echidna)
    respuestas.update(consultar_transiciones_echidna(transiciones_inciertas, ruta, 10))
    transiciones_inciertas = [t for t in respuestas if respuestas[t] is None]
    
    
    # Generar archivo que incluye consultas
    ruta = ruta_archivo_consulta[:-4]+"-chc-smt-final.sol"
    archivo_consulta = open(ruta, 'w')
    archivo_consulta.write(extender_contrato_con_consultas(ruta_archivo_base, transiciones_inciertas))
    archivo_consulta.close()
    # Realizar consultas (chc smt)
    respuestas.update(consultar_transiciones_chc_smt(transiciones_inciertas, ruta, 25))
    #respuestas.update(consultar_transiciones_chc_smt(transiciones_inciertas, ruta, 0))
    
    return respuestas


def consultar_transiciones_echidna(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    if len(transiciones_propuestas) == 0: return {}
    print(f"  Echidna: ({len(transiciones_propuestas)} consultas)")
    
    subproceso = subprocess.Popen(
        ['echidna', ruta_archivo_consulta,
        "--test-mode", "assertion",
        "--format", "text",
        "--shrink-limit", "0",
        "--timeout", f"{temporizador}"],
        stdout=subprocess.PIPE, text = True
    )
    
    consultas_respondidas = {}
    
    while True:
        nueva_linea = subproceso.stdout.readline()
        if not nueva_linea: break
        busqueda = re.search('Test consulta_(\d+).* falsified!', nueva_linea)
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



def consultar_transiciones_chc_smt(transiciones_propuestas, ruta_archivo_consulta, temporizador):
    if len(transiciones_propuestas) == 0: return {}
    print(f"  CHC SMT: ({len(transiciones_propuestas)} consultas)")
    
    salida_subproceso = subprocess.run(
        ['solc', ruta_archivo_consulta,
        "--model-checker-targets", "assert",
        "--model-checker-engine", "chc",
        "--model-checker-show-unproved",
        "--model-checker-timeout", f"{temporizador*1000}"],
        capture_output = True, text = True, check = True
    ).stderr
    
    consultas_respondidas = {}
    
    advertencias = salida_subproceso.split("Warning: ")
    for advertencia in advertencias:
        if advertencia.startswith("CHC: Assertion violation"):
            incertidumbre = advertencia.find("violation might happen") > -1
            indice_de_consulta = int(advertencia.splitlines()[-3].split()[-1])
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



def generar_funcion_de_consulta(indice, transicion):
    e_p = transicion.estado_partida
    e_l = transicion.estado_llegada
    f_t = transicion.funcion_tomada
    
    signatura = "\n\tfunction consulta_"+str(indice)+"("+f_t.argumentos_con_tipos+") consulta public {"
    dibujitos = "\n\t\t// ("+e_p.nombre+") ---"+f_t.nombre+"--> ("+e_l.nombre+")"
    condicion = "\n\t\trequire("+e_p.condicion+");"
    ejecucion = "\n\t\t"+f_t.nombre+"("+f_t.argumentos_sin_tipos+");"
    verificar = "\n\t\tassert(!("+e_l.condicion+"));  // Consulta "+str(indice)
    clausurar = "\n\t}\n"
    
    return signatura + dibujitos + condicion + ejecucion + verificar + clausurar

def imprimir_transicion(transicion, incertidumbre):
    e_p_n = transicion.estado_partida.nombre
    e_l_n = transicion.estado_llegada.nombre
    f_t_n = transicion.funcion_tomada.nombre
    if incertidumbre: f_t_n += "[¿?]"
    print("    ("+e_p_n+") ---"+f_t_n+"--> ("+e_l_n+")")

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
    	print(f"    ({confirmadas} confirmadas, {sin_decidir} sin decidir)")
    else:
    	print(f"    ({confirmadas} confirmadas, {descartadas} descartadas, {sin_decidir} sin decidir)")
    
