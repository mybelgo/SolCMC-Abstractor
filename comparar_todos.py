#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
comparar_todos.py — Corre comparar_digrafos.py para los contratos de este repo
(variantes epa_chc/epa_bmc contra el .epa de PASCo, y states_chc/states_bmc
contra el .states de PASCo), saltando las carpetas k_1, y deja un RESUMEN.md
con tablas por categoría (Azure / SmartPulse / Otros) y modo (epa / states),
incluyendo el tiempo (tiempo.txt) de cada corrida. Cada comparación individual
queda también en comparaciones/ como .txt.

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

# Sufijo de carpeta -> (modo, motor). '_epa_chc_sin_aislar' debe listarse antes
# de que se la confunda con '_epa_chc' (no colisionan: endswith es exacto).
_SUFIJOS = {
    "_epa_bmc": ("epa", "bmc"),
    "_epa_chc_sin_aislar": ("epa", "chc_sin_aislar"),
    "_epa_chc": ("epa", "chc"),
    "_states_bmc": ("states", "bmc"),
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
    según la carpeta. Ignora respaldos históricos ('corrida_previa*')."""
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
    rutas_epa_chc = {}    # (categoria, contrato) -> {"chc": ruta_dot, "chc_sin_aislar": ruta_dot}

    for categoria, contrato, modo, motor, dot in dots:
        contrapartes = contrapartes_por_modo[modo]

        if modo == "epa" and motor in ("chc", "chc_sin_aislar"):
            rutas_epa_chc.setdefault((categoria, contrato), {})[motor] = dot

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
        destino = os.path.join(SALIDA, nombre)
        proc = subprocess.run(
            [sys.executable, COMPARADOR, dot, contraparte, "--modo", modo],
            capture_output=True, text=True,
        )
        with open(destino, "w", encoding="utf-8") as f:
            f.write(proc.stdout)
            if proc.stderr.strip():
                f.write("\n--- stderr ---\n" + proc.stderr)
        if proc.returncode == 0:
            veredicto = "MISMO ✔"
        elif proc.returncode == 1:
            veredicto = "DISTINTOS ✘"
        else:
            veredicto = "ERROR (código %d)" % proc.returncode

        clave = (categoria, modo)
        entrada = resultados.setdefault(clave, {}).setdefault(contrato, {"tipo": tipo, "stem": stem})
        entrada[motor] = (veredicto, tiempo_de(dot))

        if contrato not in hermanas:
            h = hermanas_de(stem, contrapartes)
            if h:
                hermanas[contrato] = (stem, h)

    # Comparación directa (sin PASCo) entre epa_chc aislando y epa_chc sin aislar,
    # para los contratos que tengan ambas variantes corridas.
    aislar_vs_sin_aislar = {}  # (categoria, contrato) -> veredicto
    for (categoria, contrato), rutas in rutas_epa_chc.items():
        if "chc" not in rutas or "chc_sin_aislar" not in rutas:
            continue
        nombre = f"{contrato}__epa_chc_aislando_vs_sin_aislar.txt"
        destino = os.path.join(SALIDA, nombre)
        proc = subprocess.run(
            [sys.executable, COMPARADOR, rutas["chc"], rutas["chc_sin_aislar"], "--modo", "epa"],
            capture_output=True, text=True,
        )
        with open(destino, "w", encoding="utf-8") as f:
            f.write(proc.stdout)
            if proc.stderr.strip():
                f.write("\n--- stderr ---\n" + proc.stderr)
        if proc.returncode == 0:
            veredicto = "MISMO ✔"
        elif proc.returncode == 1:
            veredicto = "DISTINTOS ✘"
        else:
            veredicto = "ERROR (código %d)" % proc.returncode
        aislar_vs_sin_aislar[(categoria, contrato)] = veredicto

    # ------------------------------------------------------------------ MARKDOWN
    L = []
    L.append("# Resumen de comparaciones")
    L.append("")
    L.append("Este repo (`epa_BMC` / `epa_CHC` / `states_BMC` / `states_CHC`) vs PASCo "
             "`.epa` / `.states` (sin `k_1`).")
    L.append("")

    total_comparaciones = 0
    for categoria in ["Azure", "SmartPulse", "Otros"]:
        for modo, titulo in [("epa", "epa"), ("states", "states")]:
            clave = (categoria, modo)
            if clave not in resultados:
                continue
            contratos_clave = resultados[clave]
            L.append(f"## {categoria} — {titulo}")
            L.append("")
            if modo == "epa":
                L.append(f"| Contrato | Tipo | Contraparte | {titulo} BMC | Tiempo (s) "
                          f"| {titulo} CHC (aislando) | Tiempo (s) "
                          f"| {titulo} CHC (sin aislar) | Tiempo (s) | Aislando vs sin aislar |")
                L.append("|---|---|---|---|---|---|---|---|---|---|")
            else:
                L.append(f"| Contrato | Tipo | Contraparte | {titulo} BMC | Tiempo (s) | {titulo} CHC | Tiempo (s) |")
                L.append("|---|---|---|---|---|---|---|")
            for contrato in sorted(contratos_clave):
                d = contratos_clave[contrato]
                v_bmc, t_bmc = d.get("bmc", ("—", None))
                v_chc, t_chc = d.get("chc", ("—", None))
                t_bmc_s = formato_es(t_bmc) if t_bmc is not None else "—"
                t_chc_s = formato_es(t_chc) if t_chc is not None else "—"
                if modo == "epa":
                    v_chc_sa, t_chc_sa = d.get("chc_sin_aislar", ("—", None))
                    t_chc_sa_s = formato_es(t_chc_sa) if t_chc_sa is not None else "—"
                    v_aislar = aislar_vs_sin_aislar.get((categoria, contrato), "—")
                    L.append(f"| {contrato} | {d['tipo']} | {d['stem']} | {v_bmc} | {t_bmc_s} "
                              f"| {v_chc} | {t_chc_s} | {v_chc_sa} | {t_chc_sa_s} | {v_aislar} |")
                    total_comparaciones += ("bmc" in d) + ("chc" in d) + ("chc_sin_aislar" in d)
                else:
                    L.append(f"| {contrato} | {d['tipo']} | {d['stem']} | {v_bmc} | {t_bmc_s} | {v_chc} | {t_chc_s} |")
                    total_comparaciones += ("bmc" in d) + ("chc" in d)
            L.append("")
            L.append(f"Total: {len(contratos_clave)}")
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
    L.append("- 'CHC (aislando)' = carpeta `_epa_chc` (`--aislar-consultas`); 'CHC (sin aislar)' = "
              "carpeta `_epa_chc_sin_aislar`. 'Aislando vs sin aislar' compara esos dos .dot entre sí "
              "(no contra PASCo); el .txt queda en `comparaciones/<contrato>__epa_chc_aislando_vs_sin_aislar.txt`.")

    with open(os.path.join(SALIDA, "RESUMEN.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")

    print("\n".join(L))
    print(f"\nTotal comparaciones: {total_comparaciones}")
    print(f"Archivos escritos en: {SALIDA}")


if __name__ == "__main__":
    main()
