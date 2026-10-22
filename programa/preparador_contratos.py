import os, subprocess, json
import re
from tipos import Función


def buscar_inicio_ultimo_contrato(texto):
    """Encuentra la posición del último 'contract NombreContrato' real (no en comentarios)."""
    matches = list(re.finditer(r'contract\s+\w+\s*(?:is\s|{)', texto))
    return matches[-1].start() if matches else texto.rfind("contract ")


def preparar_contrato(ruta_archivo, ruta_salidas, valores_por_defecto=False):
    ruta_archivo_preparado = f"{ruta_salidas}/contrato-preparado.sol"
    archivo_preparado = open(ruta_archivo_preparado, 'w')
    archivo_preparado.write(
        #agregar_registros_para_balance_propio(
        agregar_control_sobre_avance_temporal(
        convertir_constuctor_en_funcion_comun(
            open(ruta_archivo).read())))#)
    archivo_preparado.close()

    if valores_por_defecto:
        asignar_valores_por_defecto_en_constructor(ruta_archivo_preparado)
    
    return ruta_archivo_preparado


def _cargar_ast(ruta_al_archivo, guardar_ast=False):
    json_ast = subprocess.run(
        ['solc', '--ast-compact-json', ruta_al_archivo],
        capture_output = True, text = True, check = True
    ).stdout
    json_ast = ''.join(json_ast.splitlines()[4:])  # Recortar encabezado
    json_ast = json.loads(json_ast)  # Recuperar estructura
    if guardar_ast:
        json.dump(json_ast, open(f"{ruta_al_archivo}.ast.json", 'w'), indent=2)
    return json_ast


def asignar_valores_por_defecto_en_constructor(ruta_archivo_preparado):
    """BMC deja el storage libre antes de _constructor_: una variable de estado que el
    constructor no asigna puede valer cualquier cosa, y en la cadena vale su default.
    Se resetea con `delete` en el modificador el_constructor, antes del cuerpo."""
    json_ast = _cargar_ast(ruta_archivo_preparado)
    contratos_por_id = {n["id"]: n for n in json_ast["nodes"] if n["nodeType"] == "ContractDefinition"}
    json_contrato = json_ast["nodes"][-1]
    nombres = []
    for id_contrato in json_contrato.get("linearizedBaseContracts", [json_contrato["id"]]):
        contrato = contratos_por_id.get(id_contrato)
        if contrato is None:
            continue
        for nodo in contrato["nodes"]:
            if nodo["nodeType"] != "VariableDeclaration" or not nodo.get("stateVariable"):
                continue
            if nodo.get("mutability") != "mutable" or nodo.get("value") is not None:
                continue
            if (nodo.get("typeName") or {}).get("nodeType") == "Mapping":
                continue
            if nodo.get("visibility") == "private" and id_contrato != json_contrato["id"]:
                continue  # No accesible desde el contrato derivado
            nombres.append(nodo["name"])
    if not nombres:
        return

    texto = open(ruta_archivo_preparado).read()
    # En el modificador y no en el cuerpo: otros modificadores del constructor (onlyOwner) se
    # ejecutan antes que el cuerpo y deben ver los defaults, no storage libre.
    coincidencia = re.search(r'modifier el_constructor \{ require\(!construido\); construido = true;', texto)
    if coincidencia is None:
        return
    reseteos = ''.join(f" delete {nombre};" for nombre in nombres)
    texto = texto[:coincidencia.end()] + reseteos + texto[coincidencia.end():]
    open(ruta_archivo_preparado, 'w').write(texto)


def _firma_funcion(json_funcion):
    """Firma para deduplicar overrides: nombre + tipos de los parámetros."""
    tipos = tuple(
        parametro.get("typeDescriptions", {}).get("typeString", "")
        for parametro in json_funcion["parameters"]["parameters"]
    )
    return (json_funcion["name"], tipos)


def obtener_arbol_sintactico_funciones(ruta_al_archivo, guardar_ast = False):
    json_ast = _cargar_ast(ruta_al_archivo, guardar_ast)

    contratos_por_id = {
        nodo["id"]: nodo
        for nodo in json_ast["nodes"]
        if nodo["nodeType"] == "ContractDefinition"
    }
    json_contrato = json_ast["nodes"][-1]
    assert(json_contrato["nodeType"] == "ContractDefinition")

    # Recorrer la linearización C3 (del más derivado al más base) para que los
    # métodos heredados entren al alfabeto.
    linearizacion = json_contrato.get("linearizedBaseContracts", [json_contrato["id"]])

    funciones = []
    firmas_vistas = set()
    for id_contrato in linearizacion:
        contrato = contratos_por_id.get(id_contrato)
        if contrato is None:
            continue  # Base definida fuera del archivo: no hay AST para abstraer
        for nodo in contrato["nodes"]:
            if nodo["nodeType"] != "FunctionDefinition":
                continue
            # Los constructores de las bases no son parte del alfabeto; el del
            # último contrato ya fue convertido en _constructor_ por el preparador.
            if nodo.get("kind") == "constructor":
                continue
            # Métodos sin cuerpo (interfaces / abstract) no se pueden abstraer.
            if not nodo.get("implemented", True):
                continue
            # Al ir del más derivado al más base, el override gana y la base se descarta.
            firma = _firma_funcion(nodo)
            if firma in firmas_vistas:
                continue
            firmas_vistas.add(firma)
            funciones.append(nodo)

    return funciones


def _recolectar_identificadores(nodo, acumulador):
    """Junta todos los nodos Identifier dentro de una expresión (AST compact-json)."""
    if isinstance(nodo, dict):
        if nodo.get("nodeType") == "Identifier":
            acumulador.append(nodo)
        for valor in nodo.values():
            _recolectar_identificadores(valor, acumulador)
    elif isinstance(nodo, list):
        for elemento in nodo:
            _recolectar_identificadores(elemento, acumulador)


def _condicion_depende_solo_de_parametros(json_condicion, ids_parametros):
    """True si la condición referencia algún parámetro de la función y NINGUNA otra
    variable (de estado, global, otra función, this, msg, ...).

    Esas guardas dependen únicamente del input de la llamada, así que su habilitación
    es ∃ params. guarda, trivialmente satisfacible ⇒ tautológica. Mantenerlas en la
    precondición hace que al negarla (estado "deshabilitado") aparezcan estados gemelos
    espurios que PASCo no tiene. Las guardas mixtas (parámetro + estado) NO caen acá:
    ésas necesitarían eliminación de cuantificador (ruta 2) y se conservan tal cual."""
    identificadores = []
    _recolectar_identificadores(json_condicion, identificadores)
    referencia_parametro = False
    for identificador in identificadores:
        if identificador.get("referencedDeclaration") in ids_parametros:
            referencia_parametro = True
        else:
            return False  # Referencia algo que no es parámetro ⇒ no se descarta
    return referencia_parametro


def _referencia_msg_value_o_sender(nodo):
    if isinstance(nodo, dict):
        if (nodo.get("nodeType") == "MemberAccess" and nodo.get("memberName") in ("value", "sender")
                and nodo.get("expression", {}).get("name") == "msg"):
            return True
        return any(_referencia_msg_value_o_sender(valor) for valor in nodo.values())
    if isinstance(nodo, list):
        return any(_referencia_msg_value_o_sender(elemento) for elemento in nodo)
    return False


def _conjuntos_de_una_conjuncion(json_condicion):
    # Los paréntesis son un TupleExpression de un componente: se desenvuelven para ver el &&.
    if (json_condicion.get("nodeType") == "TupleExpression" and not json_condicion.get("isInlineArray")
            and len(json_condicion.get("components") or []) == 1 and json_condicion["components"][0]):
        return _conjuntos_de_una_conjuncion(json_condicion["components"][0])
    if json_condicion.get("nodeType") == "BinaryOperation" and json_condicion.get("operator") == "&&":
        return (_conjuntos_de_una_conjuncion(json_condicion["leftExpression"])
                + _conjuntos_de_una_conjuncion(json_condicion["rightExpression"]))
    return [json_condicion]


def obtener_precondicion_funcion(json_funcion, texto_de_archivo):
    ids_parametros = {
        parametro["id"]
        for parametro in json_funcion["parameters"]["parameters"]
    }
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

        # Guardas que dependen solo de parámetros de la llamada son tautológicas
        # para la habilitación (∃ input las satisface); descartarlas evita estados
        # "deshabilitados" espurios al negar la precondición.
        json_condicion = json_declaracion["expression"]["arguments"][0]
        if _condicion_depende_solo_de_parametros(json_condicion, ids_parametros):
            continue

        # La habilitación es ∃ msg.value / ∃ msg.sender. guarda; negarla con ese valor atado a la
        # transacción deja "deshabilitado" satisfacible solo por el valor o el emisor.
        conjuntos = _conjuntos_de_una_conjuncion(json_condicion)
        if any(_referencia_msg_value_o_sender(c) for c in conjuntos):
            for c in conjuntos:
                if not _referencia_msg_value_o_sender(c):
                    requerimientos.append(f"({fragmento_fuente(c['src'], texto_de_archivo)})")
            continue

        # Extraer condición
        ubicacion_condicion = json_condicion["src"]
        fuente_require = fragmento_fuente(ubicacion_condicion, texto_de_archivo)
        requerimientos.append(f"({fuente_require})")

    precondicion = " && ".join(requerimientos)
    print(requerimientos)
    return precondicion if precondicion != "" else "true || true" # Solo true rompe Echidna (Slither): assert((true) && true)) rompe, assert(true && true)) no



def obtener_funciones_mutadadoras(ruta_al_archivo, guardar_ast = False):
    json_funciones = obtener_arbol_sintactico_funciones(ruta_al_archivo, guardar_ast)
    texto_de_archivo = open(ruta_al_archivo, 'rb').read()
    
    funciones_mutadoras = []
    for json_funcion in json_funciones:
        if json_funcion.get("kind") in ["receive", "fallback"]:
            continue
        if json_funcion.get("visibility") in ["internal", "private"]:
            continue
        if json_funcion["stateMutability"] not in ["view", "pure"]:
            nombre = json_funcion["name"]
            json_parametros = json_funcion["parameters"]
            parametros_con_tipos = fragmento_fuente(json_parametros["src"], texto_de_archivo)[1:-1]
            # Los comentarios dentro de la lista se tragarían el resto de la firma al ponerla en una línea
            parametros_con_tipos = re.sub(r'//[^\n]*|/\*.*?\*/', '', parametros_con_tipos, flags=re.S)
            parametros_con_tipos = ' '.join(parametros_con_tipos.split())
            parametros_sin_tipos = ', '.join([parameter["name"] for parameter in json_parametros["parameters"]])
            precondicion = obtener_precondicion_funcion(json_funcion, texto_de_archivo)
            es_pagable = json_funcion["stateMutability"] == "payable"
            funciones_mutadoras.append(Función(nombre, precondicion, parametros_con_tipos, parametros_sin_tipos, es_pagable))
    
    return funciones_mutadoras



def agregar_control_sobre_avance_temporal(texto_para_modificar):
    if texto_para_modificar.find("block.number") == -1:
        if texto_para_modificar.find("block.timestamp") == -1:
            return texto_para_modificar
    
    contrato_desde = buscar_inicio_ultimo_contrato(texto_para_modificar)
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
    
    contrato_desde = buscar_inicio_ultimo_contrato(texto_para_modificar)
    texto = texto_para_modificar[contrato_desde:]
    
    texto = re.sub( r'address\(this\)\.balance', r'balance_propio', texto)
    
    # Agregar a cada función el modificador "balancear"
    texto = re.sub( r'function([^\{]*){', r'function\1 balancear {', texto)
    
    # Agregar lógica de modificadores
    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tuint balance_propio;"
    texto += "\n\tmodifier balancear { balance_propio = address(this).balance; _; balance_propio = address(this).balance; }"
    # (Lo anterior es redundante pero elimina algunos falsos positivos)
    texto = poner_llave_de_cierre(texto)
    
    return texto_para_modificar[:contrato_desde] + texto


def mover_inicializaciones_al_constructor(texto):
    """Mueve inicializaciones de variables de estado al inicio del body del constructor."""
    inicializaciones = []
    lineas = texto.split('\n')
    profundidad = 0
    nuevas_lineas = []
    
    for linea in lineas:
        if profundidad == 1 and '=' in linea and ';' in linea:
            stripped = linea.strip()
            if not any(stripped.startswith(kw) for kw in
                      ['function', 'constructor', 'event', 'enum', 'struct', 'modifier',
                       'mapping', 'using', '//', '/*', '*']):
                match = re.match(r'^(\s*)(.*?)\b(\w+)\s*=\s*(.+?)\s*;\s*(//.*)?$', linea)
                if match:
                    type_part = match.group(2).strip()
                    var_name = match.group(3)
                    init_value = match.group(4)
                    
                    if type_part and 'constant' not in type_part:
                        indent = match.group(1)
                        comment = match.group(5) or ''
                        comment_str = f" {comment}" if comment else ""
                        nuevas_lineas.append(f"{indent}{type_part} {var_name};{comment_str}")
                        inicializaciones.append(f"\t\t{var_name} = {init_value};")
                        profundidad += linea.count('{') - linea.count('}')
                        continue
        
        profundidad += linea.count('{') - linea.count('}')
        nuevas_lineas.append(linea)
    
    if not inicializaciones:
        return texto
    
    resultado = '\n'.join(nuevas_lineas)
    match = re.search(r'(constructor[^{]*\{)', resultado)
    if match:
        insert_point = match.end()
        init_code = '\n' + '\n'.join(inicializaciones)
        resultado = resultado[:insert_point] + init_code + resultado[insert_point:]
    
    return resultado


def convertir_constuctor_en_funcion_comun(texto_para_modificar):
    contrato_desde = buscar_inicio_ultimo_contrato(texto_para_modificar)
    texto = texto_para_modificar[contrato_desde:]
    
    # Convertir fallback function de estilo viejo a sintaxis 0.8.x
    texto = re.sub(r'function\s*\(\s*\)\s*(external|public)\s+payable', r'receive() external payable', texto)
    texto = re.sub(r'function\s*\(\s*\)\s*(external|public)', r'fallback() external', texto)
    
    # Si el constructor está implícito, explicitarlo
    if texto.find("constructor") == -1:
        texto = sacar_llave_de_cierre(texto)
        texto += "\n\tconstructor() {}"  # Constructor explícito
        texto = poner_llave_de_cierre(texto)
    
    # Mover inicializaciones de variables de estado al constructor
    texto = mover_inicializaciones_al_constructor(texto)
    
    # Agregar a cada función (con nombre) el modificador "fue_construido"
    texto = re.sub(r'^(\s*)function(\s+\w+[^)]*)\)', r'\1function\2) fue_construido ', texto, flags=re.MULTILINE)
    # Agregar también a receive/fallback
    texto = re.sub( r'(receive\(\))', r'\1 fue_construido ', texto)
    texto = re.sub( r'(fallback\(\))', r'\1 fue_construido ', texto)
    
    # Transformar el constructor en función común, y agregar el modificador "el_constructor"
    texto = re.sub(r'\bconstructor\s*\(([^)]*)\)', r'function _constructor_(\1) el_constructor public', texto)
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
    return texto_de_archivo[empieza:termina].decode('utf-8')


def sacar_llave_de_cierre(texto):
    return texto.rstrip().rstrip('}')

def poner_llave_de_cierre(texto):
    return texto + "\n}"


def aplicar_precondiciones_externas(funciones, precondiciones, usar_invariante):
    resultado = []
    invariante = ""
    if usar_invariante and "invariante" in precondiciones:
        invariante = f" && ({precondiciones["invariante"]})" 
    for f in funciones:
        if f.nombre in precondiciones:
            condicion_externa = f"(({precondiciones[f.nombre]}){invariante})"
            if f.precondición == "true || true":
                nueva_precondicion = condicion_externa
            else:
                nueva_precondicion = f"{condicion_externa} && {f.precondición}"
            resultado.append(Función(f.nombre, nueva_precondicion, f.argumentos_con_tipos, f.argumentos_sin_tipos, f.es_pagable))
        else:
            resultado.append(f)
    return resultado
