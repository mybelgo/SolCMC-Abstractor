"""Preparación del contrato Solidity a abstraer y extracción de sus funciones mutadoras."""
import json
import re
import subprocess

from tipos import Función


def buscar_inicio_ultimo_contrato(texto):
    """Posición de la última declaración `contract Nombre`, ignorando menciones sueltas."""
    coincidencias = list(re.finditer(r'contract\s+\w+\s*(?:is\s|{)', texto))
    return coincidencias[-1].start() if coincidencias else texto.rfind("contract ")


def preparar_contrato(ruta_archivo, ruta_salidas, valores_por_defecto=False):
    """Instrumenta el contrato (constructor como función común y control del tiempo)
    y lo guarda en `contrato-preparado.sol` dentro de la carpeta de salidas."""
    ruta_archivo_preparado = f"{ruta_salidas}/contrato-preparado.sol"
    with open(ruta_archivo) as archivo_original:
        texto_original = archivo_original.read()
    with open(ruta_archivo_preparado, 'w') as archivo_preparado:
        archivo_preparado.write(
            agregar_control_sobre_avance_temporal(
                convertir_constructor_en_funcion_comun(texto_original)))

    if valores_por_defecto:
        asignar_valores_por_defecto_en_constructor(ruta_archivo_preparado)

    return ruta_archivo_preparado


def _cargar_ast(ruta_al_archivo, guardar_ast=False):
    """Compila el archivo con solc y devuelve su AST en formato compact-json."""
    json_ast = subprocess.run(
        ['solc', '--ast-compact-json', ruta_al_archivo],
        capture_output=True, text=True, check=True
    ).stdout
    json_ast = ''.join(json_ast.splitlines()[4:])  # Recortar encabezado
    json_ast = json.loads(json_ast)
    if guardar_ast:
        with open(f"{ruta_al_archivo}.ast.json", 'w') as archivo_ast:
            json.dump(json_ast, archivo_ast, indent=2)
    return json_ast


def asignar_valores_por_defecto_en_constructor(ruta_archivo_preparado):
    """BMC deja el storage libre antes de _constructor_: una variable de estado que el
    constructor no asigna puede valer cualquier cosa, y en la cadena vale su default.
    Se resetea con `delete` en el modificador el_constructor, antes del cuerpo."""
    json_ast = _cargar_ast(ruta_archivo_preparado)
    contratos_por_id = {
        nodo["id"]: nodo
        for nodo in json_ast["nodes"]
        if nodo["nodeType"] == "ContractDefinition"
    }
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

    with open(ruta_archivo_preparado) as archivo:
        texto = archivo.read()
    # En el modificador y no en el cuerpo: otros modificadores del constructor (onlyOwner) se
    # ejecutan antes que el cuerpo y deben ver los defaults, no storage libre.
    coincidencia = re.search(
        r'modifier el_constructor \{ require\(!construido\); construido = true;', texto)
    if coincidencia is None:
        return
    reseteos = ''.join(f" delete {nombre};" for nombre in nombres)
    texto = texto[:coincidencia.end()] + reseteos + texto[coincidencia.end():]
    with open(ruta_archivo_preparado, 'w') as archivo:
        archivo.write(texto)


def _firma_funcion(json_funcion):
    """Firma para deduplicar overrides: nombre + tipos de los parámetros."""
    tipos = tuple(
        parametro.get("typeDescriptions", {}).get("typeString", "")
        for parametro in json_funcion["parameters"]["parameters"]
    )
    return (json_funcion["name"], tipos)


def obtener_arbol_sintactico_funciones(ruta_al_archivo, guardar_ast=False):
    """Nodos AST de las funciones implementadas del último contrato, incluidas las heredadas."""
    json_ast = _cargar_ast(ruta_al_archivo, guardar_ast)

    contratos_por_id = {
        nodo["id"]: nodo
        for nodo in json_ast["nodes"]
        if nodo["nodeType"] == "ContractDefinition"
    }
    json_contrato = json_ast["nodes"][-1]
    assert json_contrato["nodeType"] == "ContractDefinition"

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
    """True si la condición referencia algún parámetro de la función y ninguna otra variable.

    Esas guardas se satisfacen eligiendo los argumentos (∃ params. guarda), así que son
    tautológicas para la habilitación; conservarlas generaría estados "deshabilitados"
    espurios al negar la precondición. Las guardas mixtas (parámetro y estado) se conservan.
    """
    identificadores = []
    _recolectar_identificadores(json_condicion, identificadores)
    referencia_parametro = False
    for identificador in identificadores:
        if identificador.get("referencedDeclaration") in ids_parametros:
            referencia_parametro = True
        else:
            return False
    return referencia_parametro


def _es_saldo_propio(nodo):
    """True si `nodo` es `address(this).balance`."""
    if nodo.get("nodeType") != "MemberAccess" or nodo.get("memberName") != "balance":
        return False
    conversion = nodo.get("expression", {})
    argumentos = conversion.get("arguments") or []
    return (conversion.get("nodeType") == "FunctionCall"
            and conversion.get("kind") == "typeConversion"
            and len(argumentos) == 1 and argumentos[0].get("name") == "this")


def _referencia_msg_value_o_sender(nodo):
    """True si la expresión (AST compact-json) referencia un término que fija el entorno y no
    el estado del contrato: `msg.value`, `msg.sender` o `address(this).balance` (el saldo
    cambia con los envíos de la transacción y con envíos forzados, p.ej. `selfdestruct`)."""
    if isinstance(nodo, dict):
        if (nodo.get("nodeType") == "MemberAccess" and nodo.get("memberName") in ("value", "sender")
                and nodo.get("expression", {}).get("name") == "msg"):
            return True
        if _es_saldo_propio(nodo):
            return True
        return any(_referencia_msg_value_o_sender(valor) for valor in nodo.values())
    if isinstance(nodo, list):
        return any(_referencia_msg_value_o_sender(elemento) for elemento in nodo)
    return False


def _conjuntos_de_una_conjuncion(json_condicion):
    """Lista de los términos de una conjunción `a && b && ...` (AST compact-json)."""
    # Los paréntesis son un TupleExpression de un componente: se desenvuelven para ver el &&.
    if (json_condicion.get("nodeType") == "TupleExpression"
            and not json_condicion.get("isInlineArray")
            and len(json_condicion.get("components") or []) == 1
            and json_condicion["components"][0]):
        return _conjuntos_de_una_conjuncion(json_condicion["components"][0])
    if (json_condicion.get("nodeType") == "BinaryOperation"
            and json_condicion.get("operator") == "&&"):
        return (_conjuntos_de_una_conjuncion(json_condicion["leftExpression"])
                + _conjuntos_de_una_conjuncion(json_condicion["rightExpression"]))
    return [json_condicion]


def obtener_precondicion_funcion(json_funcion, texto_de_archivo):
    """Precondición de habilitación: conjunción de los `require` iniciales de la función."""
    ids_parametros = {
        parametro["id"]
        for parametro in json_funcion["parameters"]["parameters"]
    }
    requerimientos = []
    for json_declaracion in json_funcion["body"]["statements"]:
        # Solo mirar seguidilla de "require"s al inicio de la función
        if json_declaracion["nodeType"] != "ExpressionStatement":
            break
        if json_declaracion["expression"]["nodeType"] != "FunctionCall":
            break
        if "name" not in json_declaracion["expression"]["expression"]:
            break
        if json_declaracion["expression"]["expression"]["name"] != "require":
            break

        json_condicion = json_declaracion["expression"]["arguments"][0]
        if _condicion_depende_solo_de_parametros(json_condicion, ids_parametros):
            continue

        # La habilitación cuantifica existencialmente msg.value/msg.sender: negar esos
        # términos dejaría un estado "deshabilitado" que depende solo de la transacción.
        conjuntos = _conjuntos_de_una_conjuncion(json_condicion)
        if any(_referencia_msg_value_o_sender(c) for c in conjuntos):
            for c in conjuntos:
                if (not _referencia_msg_value_o_sender(c)
                        and not _condicion_depende_solo_de_parametros(c, ids_parametros)):
                    requerimientos.append(f"({fragmento_fuente(c['src'], texto_de_archivo)})")
            continue

        ubicacion_condicion = json_condicion["src"]
        fuente_require = fragmento_fuente(ubicacion_condicion, texto_de_archivo)
        requerimientos.append(f"({fuente_require})")

    precondicion = " && ".join(requerimientos)
    # "true" solo rompe Echidna (Slither): assert((true) && true)) falla, assert(true && true)) no.
    return precondicion if precondicion != "" else "true || true"


def obtener_funciones_mutadoras(ruta_al_archivo, guardar_ast=False):
    """Funciones públicas/externas que pueden modificar el estado (no view/pure)."""
    json_funciones = obtener_arbol_sintactico_funciones(ruta_al_archivo, guardar_ast)
    with open(ruta_al_archivo, 'rb') as archivo:
        texto_de_archivo = archivo.read()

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
            # Un comentario // dentro de la lista ocultaría el resto de la firma al unirla
            parametros_con_tipos = re.sub(
                r'//[^\n]*|/\*.*?\*/', '', parametros_con_tipos, flags=re.S)
            parametros_con_tipos = ' '.join(parametros_con_tipos.split())
            parametros_sin_tipos = ', '.join(
                [parametro["name"] for parametro in json_parametros["parameters"]])
            precondicion = obtener_precondicion_funcion(json_funcion, texto_de_archivo)
            es_pagable = json_funcion["stateMutability"] == "payable"
            funciones_mutadoras.append(Función(
                nombre, precondicion, parametros_con_tipos, parametros_sin_tipos, es_pagable))

    return funciones_mutadoras


def agregar_control_sobre_avance_temporal(texto_para_modificar):
    """Reemplaza block.number/block.timestamp por variables de estado que solo avanzan
    mediante la función agregada `_tiempo_`."""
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


def mover_inicializaciones_al_constructor(texto):
    """Mueve inicializaciones de variables de estado al inicio del body del constructor."""
    inicializaciones = []
    lineas = texto.split('\n')
    profundidad = 0
    nuevas_lineas = []

    for linea in lineas:
        if profundidad == 1 and '=' in linea and ';' in linea:
            linea_sin_espacios = linea.strip()
            if not any(linea_sin_espacios.startswith(palabra_clave) for palabra_clave in
                       ['function', 'constructor', 'event', 'enum', 'struct', 'modifier',
                        'mapping', 'using', '//', '/*', '*']):
                coincidencia = re.match(
                    r'^(\s*)(.*?)\b(\w+)\s*=\s*(.+?)\s*;\s*(//.*)?$', linea)
                if coincidencia:
                    tipo = coincidencia.group(2).strip()
                    nombre_variable = coincidencia.group(3)
                    valor_inicial = coincidencia.group(4)

                    if tipo and 'constant' not in tipo:
                        sangria = coincidencia.group(1)
                        comentario = coincidencia.group(5) or ''
                        sufijo_comentario = f" {comentario}" if comentario else ""
                        nuevas_lineas.append(
                            f"{sangria}{tipo} {nombre_variable};{sufijo_comentario}")
                        inicializaciones.append(f"\t\t{nombre_variable} = {valor_inicial};")
                        profundidad += linea.count('{') - linea.count('}')
                        continue

        profundidad += linea.count('{') - linea.count('}')
        nuevas_lineas.append(linea)

    if not inicializaciones:
        return texto

    resultado = '\n'.join(nuevas_lineas)
    coincidencia = re.search(r'(constructor[^{]*\{)', resultado)
    if coincidencia:
        punto_insercion = coincidencia.end()
        codigo_inicializacion = '\n' + '\n'.join(inicializaciones)
        resultado = (resultado[:punto_insercion] + codigo_inicializacion
                     + resultado[punto_insercion:])

    return resultado


def convertir_constructor_en_funcion_comun(texto_para_modificar):
    """Convierte el constructor en la función pública `_constructor_` y agrega los
    modificadores que obligan a invocarla una única vez, antes que cualquier otra."""
    contrato_desde = buscar_inicio_ultimo_contrato(texto_para_modificar)
    texto = texto_para_modificar[contrato_desde:]

    # Convertir fallback function de estilo viejo a sintaxis 0.8.x
    texto = re.sub(r'function\s*\(\s*\)\s*(external|public)\s+payable',
                   r'receive() external payable', texto)
    texto = re.sub(r'function\s*\(\s*\)\s*(external|public)', r'fallback() external', texto)

    if texto.find("constructor") == -1:
        texto = sacar_llave_de_cierre(texto)
        texto += "\n\tconstructor() {}"
        texto = poner_llave_de_cierre(texto)

    texto = mover_inicializaciones_al_constructor(texto)

    # Agregar a cada función (con nombre) el modificador "fue_construido"
    texto = re.sub(r'^(\s*)function(\s+\w+[^)]*)\)', r'\1function\2) fue_construido ',
                   texto, flags=re.MULTILINE)
    texto = re.sub(r'(receive\(\))', r'\1 fue_construido ', texto)
    texto = re.sub(r'(fallback\(\))', r'\1 fue_construido ', texto)

    # Transformar el constructor en función común, y agregar el modificador "el_constructor"
    texto = re.sub(r'\bconstructor\s*\(([^)]*)\)',
                   r'function _constructor_(\1) el_constructor public', texto)
    # Quitar doble public en caso de que el constructor original lo tuviera
    texto = re.sub(r'public public', r'public', texto)

    texto = sacar_llave_de_cierre(texto)
    texto += "\n\tbool construido = false;"
    texto += "\n\tmodifier fue_construido { require(construido); _; }"
    texto += "\n\tmodifier el_constructor { require(!construido); construido = true; _; }"
    texto = poner_llave_de_cierre(texto)

    return texto_para_modificar[:contrato_desde] + texto


def fragmento_fuente(json_ubicacion, texto_de_archivo):
    """Fragmento del archivo (bytes) indicado por una ubicación AST "inicio:largo"."""
    empieza = int(json_ubicacion.split(':')[0])
    termina = int(json_ubicacion.split(':')[1]) + empieza
    return texto_de_archivo[empieza:termina].decode('utf-8')


def sacar_llave_de_cierre(texto):
    """Quita la llave de cierre final del contrato."""
    return texto.rstrip().rstrip('}')


def poner_llave_de_cierre(texto):
    """Agrega la llave de cierre final del contrato."""
    return texto + "\n}"


def aplicar_precondiciones_externas(funciones, precondiciones, usar_invariante):
    """Conjuga a cada función la precondición externa del JSON (y la invariante, si se usa)."""
    resultado = []
    invariante = ""
    if usar_invariante and "invariante" in precondiciones:
        invariante = f" && ({precondiciones['invariante']})"
    for función in funciones:
        if función.nombre in precondiciones:
            condicion_externa = f"(({precondiciones[función.nombre]}){invariante})"
            if función.precondición == "true || true":
                nueva_precondicion = condicion_externa
            else:
                nueva_precondicion = f"{condicion_externa} && {función.precondición}"
            resultado.append(Función(
                función.nombre, nueva_precondicion, función.argumentos_con_tipos,
                función.argumentos_sin_tipos, función.es_pagable))
        else:
            resultado.append(función)
    return resultado
