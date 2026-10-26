#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
comparar_todos.py — Corre comparar_digrafos.py para los contratos de este repo
(variantes epa_chc/epa_bmc contra el .epa de PASCo, y states_chc/states_bmc
contra el .states de PASCo; 'states' solo se reporta para Azure y SmartPulse), saltando las
carpetas k_1, y deja un RESUMEN.md con tablas por categoría (Azure / SmartPulse
/ Otros) y modo (epa / states), incluyendo el tiempo (tiempo.txt) de cada
corrida. Cada comparación individual queda también
en comparaciones/ como .txt.

Política de emparejamiento (UNA sola contraparte por contrato, por modo):
  - CONTRAPARTE CLARA: si existe la Fixed en PASCo (stem + 'Fixed') se compara
    SOLO contra la Fixed; si no, contra la base (stem == nombre del contrato);
    ALIAS resuelve renombrados (p.ej. 'T' -> 'Time') ya decididos.
  - DIFÍCIL / AMBIGUO: contratos sin nombre exacto y con varias contrapartes de
    alfabeto idéntico. NO se comparan: se listan con sus candidatos para decidir
    luego cuál usar.
  - SIN CONTRAPARTE: no hay archivo razonable en PASCo; se listan aparte.
Además, de cada contrato que SÍ se compara se auto-detectan 'hermanas' (otras
contrapartes con el mismo alfabeto) para poder revisarlas.
"""

import os
import subprocess
import sys

import comparar_digrafos as cd

REPO = os.path.dirname(os.path.abspath(__file__))
PASCO = os.path.expanduser("~/projects/PASCo/results-by-contract")
SALIDA = os.path.join(REPO, "comparaciones")
COMPARADOR = os.path.join(REPO, "comparar_digrafos.py")

# Métodos de arnés (Echidna) que este repo agrega al alfabeto y PASCo no tiene.
HARNESS = {"remove", "t"}

# Renombrados / ambiguos ya DECIDIDOS por el usuario (se comparan directo contra
# este stem). El dir de resultados renombra 'T' -> 'Time'.
ALIAS = {
    "CrowdfundingT": "CrowdfundingTime_BaseBalanceFix",  # CrowdfundingFix+EPA+balance
    "AuctionT": "AuctionTime_Fix",                        # AuctionFix+EPA
    "SimpleAuctionT": "SimpleAuctionTime",                # SimpleAuction+EPA
    # FrequentFlyerRewardsCalculatorFixed.sol == FrequentFlyerRewardsCalculator.sol
    # (local): solo difieren en un comentario de cabecera; misma contraparte PASCo.
    "FrequentFlyerRewardsCalculatorFixed": "FrequentFlyerRewardsCalculator",
}

# Ambiguos sin decidir (ya no quedan: todos resueltos por el usuario).
DIFICILES = set()

# Sufijo de carpeta -> (modo, motor). Las variantes '..._sin_aislar' deben listarse
# antes que su prefijo corto (no colisionan: endswith es exacto).
_SUFIJOS = {
    "_epa_bmc": ("epa", "bmc"),
    "_epa_chc_sin_aislar": ("epa", "chc_sin_aislar"),
    "_epa_chc_explorativo": ("epa", "chc_explorativo"),
    "_epa_chc": ("epa", "chc"),
    "_states_bmc": ("states", "bmc"),
    "_states_chc_sin_aislar": ("states", "chc_sin_aislar"),
    "_states_chc": ("states", "chc"),
}


def _pasco_por_extension(extension):
    """stem -> ruta del archivo *_Mode.<extension> en PASCo (no k_1)."""
    mapa = {}
    sufijo = f"_Mode.{extension}"
    for raiz, _dirs, files in os.walk(PASCO):
        if os.sep + "k_1" + os.sep in raiz + os.sep:
            continue
        for fn in files:
            if fn.endswith(sufijo):
                stem = fn[: -len(sufijo)]
                mapa[stem] = os.path.join(raiz, fn)
    return mapa


def dots_repo():
    """(categoria, contrato, modo, motor, ruta_dot) para las variantes
    epa_chc/epa_bmc/states_chc/states_bmc. categoria ∈ {Azure, SmartPulse, Otros}
    según la carpeta. Ignora respaldos históricos ('corrida_previa*'). 'states'
    solo se reporta para Azure y SmartPulse."""
    salida = []
    base = os.path.join(REPO, "resultados")
    for raiz, dirs, files in os.walk(base):
        dirs[:] = [d for d in dirs if not d.startswith("corrida_previa")]
        if "abstraccion.dot" not in files:
            continue
        carpeta = os.path.basename(raiz)
        for sufijo, (modo, motor) in _SUFIJOS.items():
            if not carpeta.endswith(sufijo):
                continue
            contrato = carpeta[: -len(sufijo)]
            relativo = os.path.relpath(raiz, base)
            if relativo.startswith("azure" + os.sep):
                categoria = "Azure"
            elif relativo.startswith("smartpulse" + os.sep):
                categoria = "SmartPulse"
            else:
                categoria = "Otros"
            if modo == "states" and categoria not in ("Azure", "SmartPulse"):
                break
            salida.append((categoria, contrato, modo, motor, os.path.join(raiz, "abstraccion.dot")))
            break
    return sorted(salida)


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
    metodos -= HARNESS
    metodos.discard("constructor")
    return metodos


def jaccard(a, b):
    u = a | b
    return len(a & b) / len(u) if u else 1.0


def transiciones_literales(ruta_dot):
    """{(origen, método, destino): incierta} tal como figuran en el .dot, sin normalizar
    nombres; incierta = la etiqueta lleva la marca '[¿?]'."""
    with open(ruta_dot, encoding="utf-8") as f:
        texto = cd._quitar_comentarios(f.read())
    transiciones = {}
    for s in cd._partir_sentencias(texto):
        st = s.strip().strip("{").strip("}").strip()
        idx = cd._indice_flecha(st)
        if idx == -1:
            continue
        origen = cd._quitar_comillas(st[:idx])
        resto = st[idx + 2:]
        corte = resto.find("[")
        destino = cd._quitar_comillas(resto if corte == -1 else resto[:corte])
        label = cd._extraer_label(cd._porcion_attrs(st)) or ""
        for tok in cd.dividir_tokens(label):
            metodo = tok.replace("[¿?]", "").strip()
            transiciones[(origen, metodo, destino)] = "[¿?]" in tok
    return transiciones


def comparar_literal(dot_a, dot_b, destino, nombre_a, nombre_b):
    """Compara dos .dot transición por transición (incluida la marca [¿?]), escribe el
    detalle en destino y devuelve un dict con los conteos."""
    a = transiciones_literales(dot_a)
    b = transiciones_literales(dot_b)
    solo_a = sorted(t for t in a if t not in b)
    solo_b = sorted(t for t in b if t not in a)
    cambia = sorted(t for t in a if t in b and a[t] != b[t])

    def fmt(t, incierta):
        return f"({t[0]}) ---{t[1]}{'[¿?]' if incierta else ''}--> ({t[2]})"

    lineas = [f"A = {dot_a}  ({nombre_a})", f"B = {dot_b}  ({nombre_b})", "",
              f"Transiciones: A={len(a)}  B={len(b)}",
              f"Inciertas [¿?]: A={sum(a.values())}  B={sum(b.values())}", ""]
    for titulo, lista, fuente in [(f"Solo en A ({nombre_a})", solo_a, a),
                                  (f"Solo en B ({nombre_b})", solo_b, b)]:
        if lista:
            lineas.append(f"{titulo}:")
            lineas += [f"  - {fmt(t, fuente[t])}" for t in lista]
            lineas.append("")
    if cambia:
        lineas.append("Cambia la certeza:")
        lineas += [f"  - A: {fmt(t, a[t])}   B: {fmt(t, b[t])}" for t in cambia]
        lineas.append("")
    igual = not (solo_a or solo_b or cambia)
    lineas.append("VEREDICTO: " + ("MISMO (literal) ✔" if igual else "DISTINTOS (literal) ✘"))
    with open(destino, "w", encoding="utf-8") as f:
        f.write("\n".join(lineas) + "\n")
    return {"total_a": len(a), "inciertas_a": sum(a.values()),
            "total_b": len(b), "inciertas_b": sum(b.values()),
            "solo_a": len(solo_a), "solo_b": len(solo_b), "cambia": len(cambia),
            "veredicto": "MISMO ✔" if igual else "DISTINTOS ✘"}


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
        return "MISMO ✔"
    if proc.returncode == 1:
        return "DISTINTOS ✘"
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
    A = alfabeto(dot)
    puntajes = [(jaccard(A, alfabeto(r)), stem) for stem, r in contrapartes.items()]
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
    os.makedirs(SALIDA, exist_ok=True)
    for fn in os.listdir(SALIDA):
        if fn.endswith(".txt") or fn == "RESUMEN.md":
            os.remove(os.path.join(SALIDA, fn))

    contrapartes_por_modo = {
        "epa": _pasco_por_extension("epa"),
        "states": _pasco_por_extension("states"),
    }
    dots = dots_repo()

    # resultados[(categoria, modo)][contrato] = {"tipo":.., "stem":.., "bmc": (veredicto,tiempo), "chc": (...)}
    resultados = {}
    sin_contraparte = {}  # modo -> {contrato, ...}
    pendientes = {}       # (modo, contrato) -> (mejor, empatados, siguientes)
    hermanas = {}         # contrato -> (stem_elegido, [hermanas])

    for categoria, contrato, modo, motor, dot in dots:
        contrapartes = contrapartes_por_modo[modo]

        if contrato in DIFICILES:
            clave_pend = (modo, contrato)
            if clave_pend not in pendientes:
                pendientes[clave_pend] = candidatos(dot, contrapartes)
            continue

        stem, tipo = elegir_stem(contrato, contrapartes)
        if stem is None:
            sin_contraparte.setdefault(modo, set()).add(contrato)
            continue

        contraparte = contrapartes[stem]
        nombre = f"{contrato}__{modo}_{motor}__vs__{stem}.txt"
        veredicto = correr_comparador(dot, contraparte, modo, os.path.join(SALIDA, nombre))

        clave = (categoria, modo)
        entrada = resultados.setdefault(clave, {}).setdefault(contrato, {"tipo": tipo, "stem": stem})
        entrada[motor] = (veredicto, tiempo_de(dot))

        if contrato not in hermanas:
            h = hermanas_de(stem, contrapartes)
            if h:
                hermanas[contrato] = (stem, h)

    # Comparación literal (con [¿?]) entre CHC aislando y sin aislar, sin PASCo.
    rutas_chc = {}  # (categoria, modo, contrato) -> {motor: ruta_dot}
    for categoria, contrato, modo, motor, dot in dots:
        if motor in ("chc", "chc_sin_aislar"):
            rutas_chc.setdefault((categoria, modo, contrato), {})[motor] = dot
    aislar_vs_sin_aislar = {}
    for (categoria, modo, contrato), rutas in sorted(rutas_chc.items()):
        if "chc" in rutas and "chc_sin_aislar" in rutas:
            nombre = f"{contrato}__{modo}_chc_aislando_vs_sin_aislar"
            r = comparar_literal(
                rutas["chc"], rutas["chc_sin_aislar"], os.path.join(SALIDA, nombre + ".txt"),
                "aislando", "sin aislar")
            r["normalizado"] = correr_comparador(
                rutas["chc"], rutas["chc_sin_aislar"], modo,
                os.path.join(SALIDA, nombre + "_normalizado.txt"))
            aislar_vs_sin_aislar[(categoria, modo, contrato)] = r

    # ------------------------------------------------------------------ MARKDOWN
    L = []
    L.append("# Resumen de comparaciones")
    L.append("")
    L.append("Este repo (`epa_BMC` / `epa_CHC` / `states_BMC` / `states_CHC`) vs PASCo "
             "`.epa` / `.states`.")
    L.append("")

    total_comparaciones = 0
    for categoria in ["Azure", "SmartPulse", "Otros"]:
        for modo, titulo in [("epa", "epa"), ("states", "states")]:
            clave = (categoria, modo)
            if clave not in resultados:
                continue
            contratos_clave = resultados[clave]
            con_explorativo = any("chc_explorativo" in d for d in contratos_clave.values())
            L.append(f"## {categoria} — {titulo}")
            L.append("")
            encabezado = (f"| Contrato | Tipo | Contraparte | {titulo} BMC | Tiempo (s) "
                          f"| {titulo} CHC (aislando) | Tiempo (s) "
                          f"| {titulo} CHC (sin aislar) | Tiempo (s) |")
            separador = "|---|---|---|---|---|---|---|---|---|"
            if con_explorativo:
                encabezado += f" {titulo} CHC (explorativo) | Tiempo (s) |"
                separador += "---|---|"
            L.append(encabezado)
            L.append(separador)
            for contrato in sorted(contratos_clave):
                d = contratos_clave[contrato]
                v_bmc, t_bmc = d.get("bmc", ("—", None))
                v_chc, t_chc = d.get("chc", ("—", None))
                t_bmc_s = formato_es(t_bmc) if t_bmc is not None else "—"
                t_chc_s = formato_es(t_chc) if t_chc is not None else "—"
                v_chc_sa, t_chc_sa = d.get("chc_sin_aislar", ("—", None))
                t_chc_sa_s = formato_es(t_chc_sa) if t_chc_sa is not None else "—"
                fila = (f"| {contrato} | {d['tipo']} | {d['stem']} | {v_bmc} | {t_bmc_s} "
                        f"| {v_chc} | {t_chc_s} | {v_chc_sa} | {t_chc_sa_s} |")
                if con_explorativo:
                    v_exp, t_exp = d.get("chc_explorativo", ("—", None))
                    t_exp_s = formato_es(t_exp) if t_exp is not None else "—"
                    fila += f" {v_exp} | {t_exp_s} |"
                L.append(fila)
                total_comparaciones += ("bmc" in d) + ("chc" in d) + ("chc_sin_aislar" in d) + ("chc_explorativo" in d)
            L.append("")
            L.append(f"Total: {len(contratos_clave)}")
            L.append("")

    if aislar_vs_sin_aislar:
        L.append("## CHC aislando vs sin aislar")
        L.append("")
        L.append("| Categoría | Modo | Contrato | Inciertas (aislando) | Inciertas (sin aislar) "
                 "| Literal | Normalizado |")
        L.append("|---|---|---|---|---|---|---|")
        for (categoria, modo, contrato), r in aislar_vs_sin_aislar.items():
            L.append(f"| {categoria} | {modo} | {contrato} | {r['inciertas_a']} | {r['inciertas_b']} "
                     f"| {r['veredicto']} | {r['normalizado']} |")
        L.append("")

    if pendientes:
        L.append("## Pendientes de decisión")
        L.append("")
        L.append("Difíciles: elegí cuál usar y avisame.")
        L.append("")
        for modo, contrato in sorted(pendientes):
            mejor, empatados, siguientes = pendientes[(modo, contrato)]
            L.append(f"- **{contrato}** ({modo}): empatadas (Jaccard {mejor:.2f}): {', '.join(empatados)}")
            if siguientes:
                sig = ", ".join(f"{s} ({j:.2f})" for j, s in siguientes)
                L.append(f"  siguientes: {sig}")
        L.append("")

    if hermanas:
        L.append("## Hermanas a revisar")
        L.append("")
        L.append("Se comparó por nombre exacto, pero hay otra contraparte de igual alfabeto.")
        L.append("")
        for contrato in sorted(hermanas):
            stem, h = hermanas[contrato]
            L.append(f"- **{contrato}**: elegí '{stem}'; mismo alfabeto que: {', '.join(h)}")
        L.append("")

    if sin_contraparte:
        L.append("## Sin contraparte en PASCo")
        L.append("")
        for modo in sorted(sin_contraparte):
            contratos_sin = ", ".join(sorted(sin_contraparte[modo]))
            L.append(f"- **{modo}**: {contratos_sin}")
        L.append("")

    L.append("## Notas")
    L.append("")
    L.append("- Contraparte clara = Fixed si existe, si no la base; ALIAS ya decididos.")
    L.append("- Jaccard sobre alfabeto de métodos, sin arnés (remove/t), sin distinguir mayúsculas.")
    L.append("- Tiempo (s) = contenido de `tiempo.txt` junto al `abstraccion.dot` de este repo.")
    L.append("- 'states' solo se reporta para Azure y SmartPulse (los que tienen estados predefinidos).")
    L.append("- 'CHC (aislando)' = carpeta `..._chc` (`--aislar-consultas`); 'CHC (sin aislar)' = "
              "carpeta `..._chc_sin_aislar`.")
    L.append("- 'CHC aislando vs sin aislar': 'Literal' compara los dos .dot transición por transición "
              "sin normalizar y conservando la marca `[¿?]` (sin decidir); 'Normalizado' usa el mismo "
              "criterio que contra PASCo (ignora `[¿?]`). Detalle en "
              "`comparaciones/<contrato>__<modo>_chc_aislando_vs_sin_aislar[_normalizado].txt`.")
    L.append("- 'CHC (explorativo)' = carpeta `..._epa_chc_explorativo` (sin optimizaciones de poda; línea de base).")

    with open(os.path.join(SALIDA, "RESUMEN.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")

    print("\n".join(L))
    print(f"\nTotal comparaciones: {total_comparaciones}")
    print(f"Archivos escritos en: {SALIDA}")


if __name__ == "__main__":
    main()
