import os, subprocess, json
import re
from tipos import Funcion


def preparar_contrato(ruta_archivo, ruta_salidas):
    ruta_archivo_preparado = os.path.join(ruta_salidas, "contrato-preparado.sol")
    archivo_preparado = open(ruta_archivo_preparado, 'w')
    archivo_preparado.write(
        agregar_control_sobre_avance_temporal(
    	convertir_constuctor_en_funcion_comun(
            open(ruta_archivo).read())))
    archivo_preparado.close()
    
    return ruta_archivo_preparado



def obtener_arbol_sintactico_funciones(ruta_al_archivo):
    json_ast = subprocess.run(
        ['solc', '--ast-compact-json', ruta_al_archivo],
        capture_output = True, text = True, check = True
    ).stdout
    json_ast = ''.join(json_ast.splitlines()[4:])  # Recortar encabezado
    json_ast = json.loads(json_ast)  # Recuperar estructura
    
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
        if(json_declaracion["expression"]["expression"]["name"] != "require"):
            break
        
        # Extraer condición
        ubicacion_condicion = json_declaracion["expression"]["arguments"][0]["src"]
        fuente_require = fragmento_fuente(ubicacion_condicion, texto_de_archivo)
        requerimientos.append(f"({fuente_require})")
    
    precondicion = " && ".join(requerimientos)
    return precondicion if precondicion != "" else "true || true" # Solo true rompe Echidna (Slither): assert((true) && true)) rompe, assert(true && true)) no



def obtener_funciones_mutadadoras(ruta_al_archivo):
    json_funciones = obtener_arbol_sintactico_funciones(ruta_al_archivo)
    texto_de_archivo = open(ruta_al_archivo).read()
    
    funciones_mutadoras = []
    for json_funcion in json_funciones:
        if json_funcion["stateMutability"] not in ["view", "pure"]:
            nombre = json_funcion["name"]
            json_parametros = json_funcion["parameters"]
            
            parametros_con_tipos = fragmento_fuente(json_parametros["src"], texto_de_archivo)[1:-1]
            parametros_sin_tipos = ', '.join([parameter["name"] for parameter in json_parametros["parameters"]])
            precondicion = obtener_precondicion_funcion(json_funcion, texto_de_archivo)
            funciones_mutadoras.append(Funcion(nombre, precondicion, parametros_con_tipos, parametros_sin_tipos))
    
    return funciones_mutadoras



def agregar_control_sobre_avance_temporal(texto_para_modificar):
    texto = texto_para_modificar
    texto = re.sub(r'block.number', r'block_number', texto)
    texto = re.sub(r'block.timestamp', r'block_timestamp', texto)
    
    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tuint block_number;"
    texto += "\n\tuint block_timestamp;"
    texto += "\n\tfunction _tiempo_(uint avance_numero, uint avance_tiempo) public {"
    texto += "\n\t\tblock_number += avance_numero;"
    texto += "\n\t\tblock_timestamp += avance_tiempo;"
    texto += "\n\t}"
    texto = poner_llave_de_cierre(texto)
    return texto



def convertir_constuctor_en_funcion_comun(texto_para_modificar):
    # Agregar a cada función el modificador "fue_construido"
    texto = re.sub( r'function([^\)]*)\)', r'function\1) no_constructor ', texto_para_modificar)
    
    # Si el constructor está implícito, explicitarlo
    if texto.find("constructor(") == -1:
        texto = sacar_llave_de_cierre(texto)
        texto += "\n\tconstructor() public {}"  # Constructor explícito
        texto = poner_llave_de_cierre(texto)
        
    
    # Transformar el constructor en función común, y agregar el modificador "el_constructor"
    texto = re.sub(r'constructor(.*)\)', r'function _constructor_\1) el_constructor ', texto)
    
    # Agregar lógica de modificadores
    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tbool construido = false;"                  # Agregar variable centinela
    texto += "\n\tmodifier no_constructor { require(construido); _; }"  # Y modificadores
    texto += "\n\tmodifier el_constructor { require(!construido); construido = true; _; }"
    texto = poner_llave_de_cierre(texto)
    
    return texto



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
