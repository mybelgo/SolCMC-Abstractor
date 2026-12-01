#!/usr/bin/env python3
"""
comparar_todos.py — Corre comparar_digrafos.py para los contratos de este repo
(variantes epa_* contra el .epa de PASCo y states_* contra el .states de PASCo),
saltando las carpetas k_1 y las de contrato terminadas en _<número>, y deja
comparador/RESUMEN.md con:
  - una tabla con el tiempo de cada variante (todos los contratos, incluso los que no
    tienen contraparte en PASCo);
  - una tabla, con las mismas filas, con la cantidad de transiciones [¿?] de cada variante;
  - una tabla por escenario (ESCENARIOS) con la diferencia de estados / transiciones
    de cada variante respecto de PASCo (+n, 0, -n = repo menos PASCo), marcada con (=) o (≠)
    según el veredicto de comparar_digrafos.py, y su tiempo. Solo incluye
    contratos con contraparte: quedan afuera 'Otros' y los que PASCo no tiene.
- al final, una tabla por variante con las rondas y consultas de cada corrida, contadas en
  su registro.txt (ver parsear_registro).
Cada comparación individual queda en comparador/comparaciones/ como .txt.

Uso:
    python3 comparador/comparar_todos.py <PASCo/results-by-contract>

Política de emparejamiento (una sola contraparte por contrato y modo):
  - Contraparte clara: la versión Fixed de PASCo (stem + 'Fixed') si existe; si no,
    la base (stem == nombre del contrato). ALIAS resuelve contratos renombrados.
  - Ambiguo (DIFICILES): varias contrapartes de alfabeto idéntico; no se compara y
    se listan los candidatos.
  - Sin contraparte: no hay archivo en PASCo; la fila solo informa tiempos.
De cada contrato comparado se listan también las 'hermanas' (otras contrapartes con
el mismo alfabeto).
"""

import argparse
import os
import re
import subprocess
import sys

import comparar_digrafos as cd

REPO = os.path.dirname(os.path.abspath(__file__))
RESULTADOS = os.path.join(os.path.dirname(REPO), "resultados")
SALIDA = os.path.join(REPO, "comparaciones")
RESUMEN = os.path.join(REPO, "RESUMEN.md")
COMPARADOR = os.path.join(REPO, "comparar_digrafos.py")

# Métodos de arnés (Echidna) que este repo agrega al alfabeto y PASCo no tiene.
METODOS_ARNES = {"remove", "t"}

# Contrapartes fijadas para que cada benchmark conserve la misma referencia entre ejecuciones.
ALIAS = {
    "AssetTransfer": "AssetTransferFixed",
    "Auction": "AuctionTime_Fix",
    "BasicProvenance": "BasicProvenanceFixed",
    "Crowdfunding": "CrowdfundingTime_BaseBalanceFix",
    "DefectiveComponentCounter": "DefectiveComponentCounterFixed",
    "DigitalLocker": "DigitalLockerFixed",
    "EPXCrowdsale": "EPXCrowdsale",
    "EscrowVault": "EscrowVault",
    "FrequentFlyerRewardsCalculator": "FrequentFlyerRewardsCalculator",
    "HelloBlockchain": "HelloBlockchainFixed",
    "RefundEscrow": "RefundEscrow",
    "RefrigeratedTransportation": "RefrigeratedTransportationFixed",
    "RockPaperScissors": "RockPaperScissors",
    "RoomThermostat": "RoomThermostat",
    "SimpleAuction": "SimpleAuctionTime",
    "SimpleMarketplace": "SimpleMarketplaceFixed",
    "ValidatorAuction": "ValidatorAuction",
}

# Contratos ambiguos aún sin contraparte elegida.
DIFICILES = set()

# Sufijo de carpeta de resultados -> (modo, motor).
_SUFIJOS = {
    "_epa_bmc": ("epa", "bmc"),
    "_epa_chc_secuencial": ("epa", "chc_secuencial"),
    "_epa_chc_sin_aislar": ("epa", "chc_sin_aislar"),
    "_epa_chc_explorativo": ("epa", "chc_explorativo"),
    "_epa_chc_echidna_limite50000": ("epa", "chc_echidna_limite50000"),
    "_epa_chc_echidna": ("epa", "chc_echidna"),
    "_epa_chc_300": ("epa", "chc_300"),
    "_epa_chc": ("epa", "chc"),
    "_states_bmc": ("states", "bmc"),
    "_states_chc_secuencial": ("states", "chc_secuencial"),
    "_states_chc_sin_aislar": ("states", "chc_sin_aislar"),
    "_states_chc_echidna_limite50000": ("states", "chc_echidna_limite50000"),
    "_states_chc_echidna": ("states", "chc_echidna"),
    "_states_chc_300": ("states", "chc_300"),
    "_states_chc": ("states", "chc"),
}


# Título de cada motor en RESUMEN.md. Los sufijos `_chc` y `_chc_sin_aislar` comparten
# timeout (180 s, el default de correr-comun.sh); `_chc_300` es la corrida histórica.
TITULOS = {
    "bmc": "BMC",
    "chc_echidna": "Echidna + CHC 180",
    "chc_echidna_limite50000": "Echidna 50k + CHC 180",
    "chc": "CHC 180",
    "chc_300": "CHC 300",
    "chc_secuencial": "CHC 180 (secuencial)",
    "chc_sin_aislar": "CHC 180 (sin aislar)",
    "chc_explorativo": "CHC 180 (explorativo)",
}

# Escenarios de RESUMEN.md: (título, motores, modos). Cada variante se compara contra PASCo.
# El explorativo no tiene versión states, así que su escenario solo lista modo epa.
ESCENARIOS = [
    ("BMC, CHC y Echidna + CHC", ["bmc", "chc", "chc_echidna"], ("epa", "states")),
    ("CHC 180 y CHC 300", ["chc", "chc_300"], ("epa", "states")),
    ("Echidna + CHC y Echidna 50k + CHC", ["chc_echidna", "chc_echidna_limite50000"],
     ("epa", "states")),
    ("CHC, CHC secuencial y CHC sin aislar", ["chc", "chc_secuencial", "chc_sin_aislar"],
     ("epa", "states")),
    ("CHC y CHC explorativo", ["chc", "chc_explorativo"], ("epa",)),
]


def _pasco_por_extension(ruta_pasco, extension):
    """stem -> ruta del archivo *_Mode.<extension> en PASCo.
    Se saltean las carpetas de contrato terminadas en _<número>: 
    son corridas con otra cota k que repiten el stem."""
    mapa = {}
    sufijo = f"_Mode.{extension}"
    for raiz, dirs, files in os.walk(ruta_pasco):
        dirs.sort()
        carpeta_contrato = os.path.relpath(raiz, ruta_pasco).split(os.sep)[0]
        if re.search(r"_\d+$", carpeta_contrato):
            continue
        for fn in sorted(files):
            if fn.endswith(sufijo):
                stem = fn[: -len(sufijo)]
                mapa[stem] = os.path.join(raiz, fn)
    return mapa


def dots_repo():
    """(categoria, contrato, modo, motor, ruta_dot) para cada variante de _SUFIJOS.
    categoria ∈ {Azure, SmartPulse, Otros} según la carpeta. Incluye solo 'pasco' en Azure y
    SmartPulse, y los resultados en la raíz para Otros. Ignora respaldos históricos."""
    salida = []
    base = RESULTADOS
    for raiz, dirs, files in os.walk(base):
        dirs[:] = [d for d in dirs if not d.startswith("corrida_previa")]
        relativo = os.path.relpath(raiz, base)
        partes = relativo.split(os.sep)
        if partes[0] in ("azure", "smartpulse"):
            if len(partes) == 1:
                dirs[:] = [d for d in dirs if d == "pasco"]
            elif partes[1] != "pasco":
                continue
        elif len(partes) > 1:
            dirs[:] = []
            continue
        if "abstraccion.dot" not in files:
            continue
        carpeta = os.path.basename(raiz)
        for sufijo, (modo, motor) in _SUFIJOS.items():
            if not carpeta.endswith(sufijo):
                continue
            contrato = carpeta[: -len(sufijo)]
            if relativo.startswith("azure" + os.sep):
                categoria = "Azure"
            elif relativo.startswith("smartpulse" + os.sep):
                categoria = "SmartPulse"
            else:
                categoria = "Otros"
            salida.append((categoria, contrato, modo, motor, os.path.join(raiz, "abstraccion.dot")))
            break
    return sorted(salida)


# Encabezado del paso de registro.txt -> tipo de sus consultas. Las podas (Sección de podas de la
# tesis) son las habilitaciones impedidas y obligadas, el descarte de estados inalcanzables y, en
# modo States, las funciones impedidas; las verificaciones de estados predefinidos van aparte.
_TIPO_DE_PASO = {
    "Buscando habilitaciones impedidas": "poda",
    "Buscando habilitaciones obligadas": "poda",
    "Buscando estados inalcanzables": "poda",
    "Buscando funciones impedidas": "poda",
    "Verificando estados completos": "verificacion",
    "Verificando estados disjuntos": "verificacion",
    "Consultando transiciones": "transicion",
}
_RE_TOTALES = re.compile(r"^\s*\((\d+) confirmadas, (\d+) descartadas, (\d+) sin decidir\)\s*$")
_RE_TIEMPO_RONDA = re.compile(r"^\s*Tiempo consultando: (\S+)\s*$")
_RE_DECLARADAS = re.compile(r"^\s*(?:Consultas aisladas|CHC \(solc\)|BMC \(solc\)|Echidna): "
                            r"\((\d+) consultas\)\s*$")
_RE_LIMITE = re.compile(r"^Motores: .*?(\d+) s\]\s*$")

# Una ronda agota el tiempo límite si dura más que el límite del último motor menos este margen
# (170 s con CHC 180, 290 s con CHC 300).
MARGEN_LIMITE = 10


def parsear_registro(ruta_registro):
    """(límite en s o None, [ronda]) de un registro.txt, o None si no existe.

    Cada ronda es una llamada a consultar_transiciones (un lote de consultas, aisladas o no) y
    termina en una línea "Tiempo consultando: <s>". La línea anterior es siempre la de totales
    "(c confirmadas, d descartadas, s sin decidir)" de la ronda (con consultas aisladas, la suma
    de las de cada consulta; sin aislar, la del único motor). El tipo de la ronda sale del último
    encabezado de paso visto (_TIPO_DE_PASO). Cada ronda es un dict con tipo, tiempo,
    confirmadas, descartadas y sin_decidir."""
    try:
        lineas = open(ruta_registro, encoding="utf-8").read().splitlines()
    except OSError:
        return None
    limite = None
    tipo = None
    declaradas = None
    previa = ""
    rondas = []
    for linea in lineas:
        texto = linea.strip()
        m = _RE_LIMITE.match(linea)
        if m:
            limite = int(m.group(1))
        if texto.rstrip(":") in _TIPO_DE_PASO:
            tipo = _TIPO_DE_PASO[texto.rstrip(":")]
        m = _RE_DECLARADAS.match(linea)
        if m and declaradas is None:
            declaradas = int(m.group(1))
        m = _RE_TIEMPO_RONDA.match(linea)
        if m:
            totales = _RE_TOTALES.match(previa)
            if totales is None or tipo is None:
                print(f"AVISO: ronda sin totales o sin paso en {ruta_registro}: {previa!r}",
                      file=sys.stderr)
            else:
                c, d, s = (int(x) for x in totales.groups())
                if declaradas is not None and c + d + s != declaradas:
                    print(f"AVISO: {ruta_registro}: totales {c + d + s} != {declaradas} "
                          f"consultas declaradas", file=sys.stderr)
                rondas.append({"tipo": tipo, "tiempo": float(m.group(1)), "confirmadas": c,
                               "descartadas": d, "sin_decidir": s})
            declaradas = None
        if texto:
            previa = linea
    return limite, rondas


def resumir_rondas(registros):
    """Totales de rondas y consultas sobre una lista de resultados de parsear_registro."""
    r = {"rondas": 0, "decididas": 0, "con_sin_decidir": 0, "al_limite": 0,
         "confirmadas": 0, "descartadas": 0, "sin_decidir": 0,
         "poda": 0, "transicion": 0, "verificacion": 0}
    for limite, rondas in registros:
        for ronda in rondas:
            consultas = ronda["confirmadas"] + ronda["descartadas"] + ronda["sin_decidir"]
            r["rondas"] += 1
            r["con_sin_decidir" if ronda["sin_decidir"] else "decididas"] += 1
            if limite is not None and ronda["tiempo"] > limite - MARGEN_LIMITE:
                r["al_limite"] += 1
            for k in ("confirmadas", "descartadas", "sin_decidir"):
                r[k] += ronda[k]
            r[ronda["tipo"]] += consultas
    r["consultas"] = r["confirmadas"] + r["descartadas"] + r["sin_decidir"]
    return r


def fila_rondas(r):
    """Celdas de la tabla de rondas y consultas para un resumen de resumir_rondas."""
    def n(x):
        return formato_es(x, 0)
    return (f"{n(r['rondas'])} | {n(r['decididas'])} | {n(r['con_sin_decidir'])} | "
            f"{n(r['al_limite'])} | {n(r['consultas'])} | "
            f"{n(r['confirmadas'])} / {n(r['descartadas'])} / {n(r['sin_decidir'])} | "
            f"{n(r['poda'])} / {n(r['transicion'])} / {n(r['verificacion'])}")


def rondas_de(ruta_dot):
    """parsear_registro del registro.txt junto al abstraccion.dot."""
    return parsear_registro(os.path.join(os.path.dirname(ruta_dot), "registro.txt"))


def tiempo_de(ruta_dot):
    """Contenido de tiempo.txt junto al abstraccion.dot, o None si no existe/no es numérico."""
    ruta_tiempo = os.path.join(os.path.dirname(ruta_dot), "tiempo.txt")
    try:
        return float(open(ruta_tiempo).read().strip())
    except (OSError, ValueError):
        return None


def formato_es(x, decimales=2):
    """Formatea un número con separador decimal ',' y de miles '.' (es-AR/es-ES)."""
    s = f"{x:,.{decimales}f}"
    return s.replace(",", "§").replace(".", ",").replace("§", ".")


def alfabeto(ruta):
    """Conjunto de métodos habilitados (nombres base, minúsculas) del grafo,
    quitando arnés (remove/t) y 'constructor'."""
    g = cd.parsear(ruta, insensible=True)
    metodos = set()
    for ident in g.nodos:
        if ident == cd.INIT:
            continue
        metodos.update(ident)
    metodos -= METODOS_ARNES
    metodos.discard("constructor")
    return metodos


def jaccard(a, b):
    """Índice de Jaccard entre dos conjuntos (1.0 si ambos son vacíos)."""
    u = a | b
    return len(a & b) / len(u) if u else 1.0


def contar(ruta, modo):
    """(estados, transiciones) del grafo normalizado (mismo criterio que comparar_digrafos.py:
    nodos = identidades de estado, transiciones = (origen, método, destino)), o None si el
    archivo está vacío (los .states de PASCo suelen estarlo)."""
    g = cd.parsear(ruta, modo=modo)
    if "archivo vacío" in g.avisos:
        return None
    return len(g.nodos), len(g.aristas)


def contar_inciertas(ruta, modo):
    """Cantidad de transiciones (origen, método, destino) marcadas con [¿?] en el grafo."""
    return len(cd.parsear(ruta, modo=modo).inciertas)


def diferencia(n):
    """Formatea una diferencia con signo: '+n', '0' o '-n'."""
    return "0" if n == 0 else f"{n:+d}"


def correr_comparador(dot_a, dot_b, modo, destino):
    """Corre comparar_digrafos.py, guarda su salida en destino y devuelve el veredicto."""
    proc = subprocess.run(
        [sys.executable, COMPARADOR, dot_a, dot_b, "--modo", modo],
        capture_output=True, text=True,
    )
    with open(destino, "w", encoding="utf-8") as f:
        f.write(proc.stdout)
        if proc.stderr.strip():
            f.write("\n--- stderr ---\n" + proc.stderr)
    if proc.returncode == 0:
        return "(=)"
    if proc.returncode == 1:
        return "(≠)"
    return "ERROR (código %d)" % proc.returncode


def elegir_stem(contrato, contrapartes):
    """(stem, tipo) de la ÚNICA contraparte clara, o (None, None).
    tipo ∈ {'alias','Fixed','base'}. Prioridad: ALIAS > Fixed > base."""
    if contrato in ALIAS:
        stem = ALIAS[contrato]
        return (stem, "alias") if stem in contrapartes else (None, None)
    if contrato + "Fixed" in contrapartes:
        return contrato + "Fixed", "Fixed"
    if contrato in contrapartes:
        return contrato, "base"
    return None, None


def candidatos(dot, contrapartes):
    """Ranking de contrapartes por Jaccard de alfabeto. Devuelve (mejor, empatados, siguientes)."""
    alfabeto_dot = alfabeto(dot)
    puntajes = [(jaccard(alfabeto_dot, alfabeto(r)), stem) for stem, r in contrapartes.items()]
    puntajes.sort(key=lambda x: (-x[0], x[1]))
    mejor = puntajes[0][0] if puntajes else 0.0
    empatados = [s for j, s in puntajes if j == mejor]
    siguientes = [(round(j, 2), s) for j, s in puntajes if j < mejor][:4]
    return mejor, empatados, siguientes


def hermanas_de(stem_elegido, contrapartes):
    """Otras contrapartes con el mismo alfabeto que la elegida (candidatas a confusión)."""
    objetivo = alfabeto(contrapartes[stem_elegido])
    fuera = []
    for stem, r in contrapartes.items():
        if stem == stem_elegido:
            continue
        if alfabeto(r) == objetivo:
            fuera.append(stem)
    return sorted(fuera)


def main():
    """Corre todas las comparaciones y escribe comparador/RESUMEN.md."""
    parser = argparse.ArgumentParser(
        description="Compara todos los resultados de este repo contra los de PASCo.")
    parser.add_argument("pasco", help="carpeta results-by-contract del repositorio de PASCo")
    args = parser.parse_args()
    ruta_pasco = os.path.expanduser(args.pasco)
    if not os.path.isdir(ruta_pasco):
        sys.exit(f"No existe la carpeta de PASCo: {ruta_pasco}")

    os.makedirs(SALIDA, exist_ok=True)
    for fn in os.listdir(SALIDA):
        if fn.endswith(".txt"):
            os.remove(os.path.join(SALIDA, fn))

    contrapartes_por_modo = {
        "epa": _pasco_por_extension(ruta_pasco, "epa"),
        "states": _pasco_por_extension(ruta_pasco, "states"),
    }
    dots = dots_repo()

    # resultados[(categoria, modo, contrato)] = {"tipo", "stem", "pasco": (estados, transiciones)
    # o None, <motor>: {"tiempo", "conteo": (estados, transiciones) o None}}
    resultados = {}
    pendientes = {}       # (modo, contrato) -> (mejor, empatados, siguientes)
    hermanas = {}         # contrato -> (stem_elegido, [hermanas])
    conteo_pasco = {}     # (modo, stem) -> (estados, transiciones) o None
    total_comparaciones = 0

    for categoria, contrato, modo, motor, dot in dots:
        contrapartes = contrapartes_por_modo[modo]

        if contrato in DIFICILES:
            clave_pend = (modo, contrato)
            if clave_pend not in pendientes:
                pendientes[clave_pend] = candidatos(dot, contrapartes)
            continue

        clave = (categoria, modo, contrato)
        stem, tipo = elegir_stem(contrato, contrapartes)
        if stem is None:
            entrada = resultados.setdefault(
                clave, {"tipo": "—", "stem": "sin contraparte", "pasco": None})
            entrada[motor] = {"tiempo": tiempo_de(dot), "conteo": contar(dot, modo),
                              "inciertas": contar_inciertas(dot, modo),
                              "rondas": rondas_de(dot)}
            continue

        contraparte = contrapartes[stem]
        nombre = f"{contrato}__{modo}_{motor}__vs__{stem}.txt"
        veredicto = correr_comparador(dot, contraparte, modo, os.path.join(SALIDA, nombre))
        total_comparaciones += 1
        if (modo, stem) not in conteo_pasco:
            conteo_pasco[(modo, stem)] = contar(contraparte, modo)

        entrada = resultados.setdefault(
            clave, {"tipo": tipo, "stem": stem, "pasco": conteo_pasco[(modo, stem)]})
        entrada[motor] = {"tiempo": tiempo_de(dot), "conteo": contar(dot, modo),
                          "inciertas": contar_inciertas(dot, modo), "veredicto": veredicto,
                          "rondas": rondas_de(dot)}

        if contrato not in hermanas:
            h = hermanas_de(stem, contrapartes)
            if h:
                hermanas[contrato] = (stem, h)

    claves = sorted(resultados, key=lambda k: ({"Azure": 0, "SmartPulse": 1, "Otros": 2}[k[0]],
                                               {"epa": 0, "states": 1}[k[1]], k[2]))

    # Resumen en Markdown
    md = []
    md.append("# Resumen de comparaciones")
    md.append("")
    md.append("Variantes de este repo vs PASCo `.epa` / `.states`.")
    md.append("")

    # Tabla de tiempos: todos los contratos, con o sin contraparte.
    motores = ("bmc", "chc_echidna", "chc_echidna_limite50000", "chc", "chc_300",
               "chc_secuencial", "chc_sin_aislar", "chc_explorativo")
    md.append("## Tiempos (s)")
    md.append("")
    md.append("| Benchmark | Modo | Contrato | " + " | ".join(TITULOS[m] for m in motores) + " |")
    md.append("|---" * (3 + len(motores)) + "|")
    for clave in claves:
        categoria, modo, contrato = clave
        d = resultados[clave]
        celdas = []
        for motor in motores:
            tiempo = d.get(motor, {}).get("tiempo")
            celdas.append(formato_es(tiempo) if tiempo is not None else "—")
        md.append(f"| {categoria} | {modo} | {contrato} | " + " | ".join(celdas) + " |")
    md.append("")

    # Tabla de transiciones sin decidir: todos los contratos, con o sin contraparte.
    md.append("## Transiciones sin decidir (`[¿?]`)")
    md.append("")
    md.append("Cantidad de transiciones (una por método) marcadas con `[¿?]` en el grafo de cada "
              "variante. El comparador ignora la marca, así que estas transiciones cuentan como "
              "presentes en las diferencias con PASCo. `—` indica que la variante no se corrió.")
    md.append("")
    md.append("| Benchmark | Modo | Contrato | " + " | ".join(TITULOS[m] for m in motores) + " |")
    md.append("|---" * (3 + len(motores)) + "|")
    for clave in claves:
        categoria, modo, contrato = clave
        d = resultados[clave]
        celdas = []
        for motor in motores:
            inciertas = d.get(motor, {}).get("inciertas")
            celdas.append(str(inciertas) if inciertas is not None else "—")
        md.append(f"| {categoria} | {modo} | {contrato} | " + " | ".join(celdas) + " |")
    md.append("")

    # Una tabla por escenario: diferencia de estados y de transiciones respecto de PASCo.
    md.append("## Diferencias con PASCo")
    md.append("")
    md.append("Para cada variante, Δ = valor de este repo − valor de PASCo: `+n` si el repo "
              "tiene `n` más, `0` si coinciden y `-n` si tiene `n` menos. Al lado, `(=)` si el grafo "
              "es el mismo que el de PASCo y `(≠)` si no lo es, según `comparar_digrafos.py` (igual "
              "cantidad de estados y de transiciones no implica el mismo grafo). Estados = nodos del "
              "grafo; transiciones = aristas (una por método), con el criterio de "
              "`comparar_digrafos.py`. Cada variante muestra también su tiempo. `—` indica que la "
              "variante no se corrió o que PASCo no tiene grafo para ese contrato. Solo se listan los contratos con contraparte "
              "en PASCo (sin `Otros`).")
    md.append("")
    for titulo, motores_esc, modos_esc in ESCENARIOS:
        md.append(f"### {titulo}")
        md.append("")
        encabezado = "| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) |"
        for motor in motores_esc:
            encabezado += f" {TITULOS[motor]}: Δ (estados / transiciones) | {TITULOS[motor]}: Tiempo (s) |"
        md.append(encabezado)
        md.append("|---" * (5 + 2 * len(motores_esc)) + "|")
        for clave in claves:
            categoria, modo, contrato = clave
            d = resultados[clave]
            if categoria == "Otros" or d["stem"] == "sin contraparte" or modo not in modos_esc:
                continue
            if not any(m in d for m in motores_esc):
                continue
            pasco = d["pasco"]
            fila = (f"| {categoria} | {modo} | {contrato} | {d['stem']} | "
                    f"{f'{pasco[0]} / {pasco[1]}' if pasco else '—'} |")
            for motor in motores_esc:
                datos = d.get(motor, {})
                conteo = datos.get("conteo")
                tiempo = datos.get("tiempo")
                delta = (f"{diferencia(conteo[0] - pasco[0])} / {diferencia(conteo[1] - pasco[1])}"
                         f" {datos.get('veredicto', '(?)')}"
                         if conteo and pasco else "—")
                fila += f" {delta} | {formato_es(tiempo) if tiempo is not None else '—'} |"
            md.append(fila)
        md.append("")

    if pendientes:
        md.append("## Pendientes de decisión")
        md.append("")
        md.append("Contratos ambiguos: hay que elegir manualmente la contraparte.")
        md.append("")
        for modo, contrato in sorted(pendientes):
            mejor, empatados, siguientes = pendientes[(modo, contrato)]
            md.append(f"- **{contrato}** ({modo}): empatadas (Jaccard {mejor:.2f}): "
                      f"{', '.join(empatados)}")
            if siguientes:
                sig = ", ".join(f"{s} ({j:.2f})" for j, s in siguientes)
                md.append(f"  siguientes: {sig}")
        md.append("")

    if hermanas:
        md.append("## Hermanas a revisar")
        md.append("")
        md.append("Se comparó por nombre exacto, pero hay otra contraparte de igual alfabeto.")
        md.append("")
        for contrato in sorted(hermanas):
            stem, h = hermanas[contrato]
            md.append(f"- **{contrato}**: elegí '{stem}'; mismo alfabeto que: {', '.join(h)}")
        md.append("")

    # Rondas y consultas de cada corrida, contadas en su registro.txt: una tabla por variante.
    md.append("## Rondas y consultas")
    md.append("")
    for motor in motores:
        if not any(resultados[c].get(motor, {}).get("rondas") for c in claves):
            continue
        md.append(f"### {TITULOS[motor]}")
        md.append("")
        md.append("| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | "
                  "Al límite | Consultas | Confirmadas / descartadas / sin decidir | "
                  "Poda / transición / verificación |")
        md.append("|---" * 10 + "|")
        grupo, registros_grupo = None, []
        for clave in claves + [None]:
            if clave is not None:
                registro = resultados[clave].get(motor, {}).get("rondas")
                if registro is None:
                    continue
            if grupo is not None and (clave is None or clave[:2] != grupo):
                md.append(f"| {grupo[0]} | {grupo[1]} | **Total** | "
                          f"{fila_rondas(resumir_rondas(registros_grupo))} |")
                registros_grupo = []
            if clave is None:
                break
            categoria, modo, contrato = clave
            grupo = (categoria, modo)
            registros_grupo.append(registro)
            md.append(f"| {categoria} | {modo} | {contrato} | "
                      f"{fila_rondas(resumir_rondas([registro]))} |")
        md.append("")

    with open(RESUMEN, "w", encoding="utf-8") as f:
        f.write("\n".join(md).rstrip() + "\n")

    print("\n".join(md))
    print(f"\nTotal comparaciones: {total_comparaciones}")
    print(f"Resumen: {RESUMEN}")
    print(f"Comparaciones individuales: {SALIDA}")


if __name__ == "__main__":
    main()
