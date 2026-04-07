import os, subprocess, json
import re
from tipos import Función


def preparar_contrato(ruta_archivo, ruta_salidas):
    ruta_archivo_preparado = f"{ruta_salidas}/contrato-preparado.sol"
    archivo_preparado = open(ruta_archivo_preparado, 'w')
    archivo_preparado.write(
        #agregar_registros_para_balance_propio(
        agregar_control_sobre_avance_temporal(
        convertir_constuctor_en_funcion_comun(
            open(ruta_archivo).read())))#)
    archivo_preparado.close()
    
    return ruta_archivo_preparado



def obtener_arbol_sintactico_funciones(ruta_al_archivo, guardar_ast = False):
    json_ast = subprocess.run(
        ['solc', '--ast-compact-json', ruta_al_archivo],
        capture_output = True, text = True, check = True
    ).stdout
    json_ast = ''.join(json_ast.splitlines()[4:])  # Recortar encabezado
    json_ast = json.loads(json_ast)  # Recuperar estructura
    if guardar_ast:
        json.dump(json_ast, open(f"{ruta_al_archivo}.ast.json", 'w'), indent=2)
    
    json_contrato = json_ast["nodes"][-1]
    assert(json_contrato["nodeType"] == "ContractDefinition")
    
    return [nodo for nodo in json_contrato["nodes"] if nodo["nodeType"] == "FunctionDefinition"]



def obtener_precondicion_funcion(json_funcion, texto_de_archivo):
    requerimientos = []
    for json_declaracion in json_funcion["body"]["statements"]:
        # Solo mirar seguidilla de "require"s al inicio de la función
        if(json_declaracion["nodeType"] != "ExpressionStatement"):
            break
        if(json_declaracion["expression"]["nodeType"] != "FunctionCall"):
            break
        if("name" not in json_declaracion["expression"]["expression"]):
            break
        if(json_declaracion["expression"]["expression"]["name"] != "require"):
            break
        
        # Extraer condición
        ubicacion_condicion = json_declaracion["expression"]["arguments"][0]["src"]
        fuente_require = fragmento_fuente(ubicacion_condicion, texto_de_archivo)
        requerimientos.append(f"({fuente_require})")
    
    precondicion = " && ".join(requerimientos)
    print(requerimientos)
    return precondicion if precondicion != "" else "true || true" # Solo true rompe Echidna (Slither): assert((true) && true)) rompe, assert(true && true)) no



def obtener_funciones_mutadadoras(ruta_al_archivo, guardar_ast = False):
    json_funciones = obtener_arbol_sintactico_funciones(ruta_al_archivo, guardar_ast)
    texto_de_archivo = open(ruta_al_archivo).read()
    
    funciones_mutadoras = []
    for json_funcion in json_funciones:
        if json_funcion["stateMutability"] not in ["view", "pure"]:
            nombre = json_funcion["name"]
            json_parametros = json_funcion["parameters"]
            parametros_con_tipos = fragmento_fuente(json_parametros["src"], texto_de_archivo)[1:-1]
            parametros_sin_tipos = ', '.join([parameter["name"] for parameter in json_parametros["parameters"]])
            precondicion = obtener_precondicion_funcion(json_funcion, texto_de_archivo)
            es_pagable = json_funcion["stateMutability"] == "payable"
            funciones_mutadoras.append(Función(nombre, precondicion, parametros_con_tipos, parametros_sin_tipos, es_pagable))
    
    return funciones_mutadoras



def agregar_control_sobre_avance_temporal(texto_para_modificar):
    if texto_para_modificar.find("block.number") == -1:
        if texto_para_modificar.find("block.timestamp") == -1:
            return texto_para_modificar
    
    contrato_desde = texto_para_modificar.rfind("contract ")
    texto = texto_para_modificar[contrato_desde:]
    
    texto = re.sub(r'block.number', r'block_number', texto)
    texto = re.sub(r'block.timestamp', r'block_timestamp', texto)
    
    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tuint block_number;"
    texto += "\n\tuint block_timestamp;"
    texto += "\n\tfunction _tiempo_(uint avance_numero, uint avance_tiempo) public {"
    texto += "\n\t\tif (avance_numero == 0 || avance_tiempo == 0) { revert(); }"
    texto += "\n\t\tblock_number += avance_numero;"
    texto += "\n\t\tblock_timestamp += avance_tiempo;"
    texto += "\n\t}"
    texto = poner_llave_de_cierre(texto)
    return texto_para_modificar[:contrato_desde] + texto

def usa_balance():
    global usa_balance
    return False#usa_balance

def agregar_registros_para_balance_propio(texto_para_modificar):
    global usa_balance
    if texto_para_modificar.find("address(this).balance") == -1:
        usa_balance = False
        return texto_para_modificar
    
    usa_balance = True
    
    contrato_desde = texto_para_modificar.rfind("contract ")
    texto = texto_para_modificar[contrato_desde:]
    
    texto = re.sub( r'address\(this\)\.balance', r'balance_propio', texto)
    
    # Agregar a cada función el modificador "fue_construido"
    texto = re.sub( r'function([^\{(returns)]*){', r'function\1 balancear {', texto)
    
    # Agregar lógica de modificadores
    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tuint balance_propio;"
    texto += "\n\tmodifier balancear { balance_propio = address(this).balance; _; balance_propio = address(this).balance; }"
    # (Lo anterior es redundante pero elimina algunos falsos positivos)
    texto = poner_llave_de_cierre(texto)
    
    return texto_para_modificar[:contrato_desde] + texto


def convertir_constuctor_en_funcion_comun(texto_para_modificar):
    contrato_desde = texto_para_modificar.rfind("contract ")
    texto = texto_para_modificar[contrato_desde:]
    
    # Agregar a cada función el modificador "fue_construido"
    texto = re.sub( r'function([^\)(returns)]*)\)', r'function\1) fue_construido ', texto)
    
    # Si el constructor está implícito, explicitarlo
    if texto.find("constructor") == -1:
        texto = sacar_llave_de_cierre(texto)
        texto += "\n\tconstructor() {}"  # Constructor explícito
        texto = poner_llave_de_cierre(texto)
    
    # Transformar el constructor en función común, y agregar el modificador "el_constructor"
    texto = re.sub(r'constructor(.*)\)', r'function _constructor_\1) el_constructor public', texto)
    # Quitar doble public en caso de que el constructor original lo tuviera
    texto = re.sub(r'public public', r'public', texto)
    
    # Agregar lógica de modificadores
    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tbool construido = false;"                  # Agregar variable centinela
    texto += "\n\tmodifier fue_construido { require(construido); _; }"  # Y modificadores
    texto += "\n\tmodifier el_constructor { require(!construido); construido = true; _; }"
    texto = poner_llave_de_cierre(texto)
    
    return texto_para_modificar[:contrato_desde] + texto




# Recibe inicio y largo de un rango en el archivo (con el formato del AST)
# Devuelve el fragmento correspondiente del archivo (como cadena de texto)
def fragmento_fuente(json_ubicacion, texto_de_archivo):
    empieza = int(json_ubicacion.split(':')[0])
    termina = int(json_ubicacion.split(':')[1]) + empieza
    return texto_de_archivo[empieza:termina]


def sacar_llave_de_cierre(texto):
    return texto.rstrip().rstrip('}')

def poner_llave_de_cierre(texto):
    return texto + "\n}"


def aplicar_precondiciones_externas(funciones, precondiciones):
    resultado = []
    for f in funciones:
        if f.nombre in precondiciones:
            condicion_externa = f"({precondiciones[f.nombre]})"
            if f.precondición == "true || true":
                nueva_precondicion = condicion_externa
            else:
                nueva_precondicion = f"{condicion_externa} && {f.precondición}"
            resultado.append(Función(f.nombre, nueva_precondicion, f.argumentos_con_tipos, f.argumentos_sin_tipos, f.es_pagable))
        else:
            resultado.append(f)
    return resultado
