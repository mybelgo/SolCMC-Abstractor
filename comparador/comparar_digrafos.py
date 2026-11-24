#!/usr/bin/env python3
"""
comparar_digrafos.py — Compara dos EPAs (grafos dirigidos etiquetados) producidos
en formatos distintos y decide si representan el MISMO digrafo, explicando las
diferencias cuando no lo son.

Formatos soportados (ambos son `digraph { ... }` de Graphviz):

  * .dot  (este repo, carpeta resultados/):
        - variante "epa_chc": el nombre del nodo es la lista de métodos
          habilitados unida por '-', y el label los separa con '\\n' literal.
        - variante "states_chc": el nombre/label del nodo es un nombre semántico
          (p.ej. "Sin transacciones"). Estos NO son comparables por conjunto de
          métodos contra un .epa (se reportarán como nodos distintos).
        - las aristas agrupan varios métodos en un label ("m1[¿?]\\nm2[¿?]").

  * .epa  (repo PASCo, results-by-contract/):
        - el nombre del nodo es una codificación ("1-2-3-"); la identidad real
          está en el LABEL (métodos habilitados, con newlines reales y ';').
        - una arista por método. Los nodos se redeclaran muchas veces.

Idea central
------------
La identidad de un nodo = CONJUNTO de nombres-base de los métodos habilitados
(tomado del label). Así el orden de los nodos y el orden de los métodos dentro
del nombre dejan de importar. La identidad de una arista = (nodo_origen,
método, nodo_destino), con los labels de varios métodos expandidos a una arista
por método. Se normalizan los nombres de método a su nombre base (lo anterior a
'('), descartando argumentos, ';' y marcadores '[¿?]'.

Dos digrafos son iguales sii coinciden el conjunto de nodos y el de aristas.

Uso:
    python3 comparar_digrafos.py A.dot B.epa
    python3 comparar_digrafos.py --ignorar-etiquetas A.dot B.epa
    python3 comparar_digrafos.py --insensible-mayusculas A.dot B.epa
    python3 comparar_digrafos.py --modo states A.dot B.states
"""

import argparse
import re
import sys

# Sentinela para el nodo inicial (aparece como `init` en ambos formatos).
INIT = ("<init>",)


# --------------------------------------------------------------------------- #
# Normalización de nombres de método
# --------------------------------------------------------------------------- #
def normalizar_metodo(token, insensible=False):
    """Reduce un token de método a su nombre base.

    'UploadDocuments( lockerIdentifier, image);' -> 'UploadDocuments'
    'deposit()[¿?]'                              -> 'deposit'
    'RequestLockerAccess(intendedPurpose)'       -> 'RequestLockerAccess'
    Devuelve '' si no queda nada.
    """
    t = token.strip()
    # Quitar marcadores tipo [¿?] o cualquier [...]
    t = re.sub(r"\[[^\]]*\]", "", t)
    t = t.split("(", 1)[0]
    t = t.replace(";", "").strip()
    if insensible:
        t = t.lower()
    return t


def dividir_tokens(label):
    """Divide un label en tokens de método.

    Contempla newline literal '\\n' (formato .dot), newline real (.epa) y ';'.
    """
    unificado = label.replace("\\n", "\n")
    tokens = []
    for linea in unificado.split("\n"):
        for pieza in linea.split(";"):
            if pieza.strip():
                tokens.append(pieza)
    return tokens


def label_a_conjunto(label, insensible=False):
    """Convierte el label de un NODO en su identidad (frozenset de métodos).

    Casos especiales: 'init' -> INIT; 'Vacio' -> conjunto vacío.
    """
    crudo = label.strip()
    if crudo == "init":
        return INIT
    if crudo == "Vacio":
        return frozenset()
    metodos = set()
    for tok in dividir_tokens(label):
        base = normalizar_metodo(tok, insensible)
        if base and base.lower() != "vacio":
            metodos.add(base)
    return frozenset(metodos)


def label_a_identidad_estado(label, insensible=False):
    """Identidad de un nodo en modo 'states': el label es un nombre semántico
    único (no una lista de métodos), así que se usa tal cual, sin partirlo por
    '(' ni tokenizarlo. Mismos casos especiales que label_a_conjunto."""
    crudo = label.strip()
    if crudo == "init":
        return INIT
    if crudo == "Vacio":
        return frozenset()
    nombre = crudo.lower() if insensible else crudo
    return frozenset({nombre}) if nombre else frozenset()


# --------------------------------------------------------------------------- #
# Parser de digrafos estilo Graphviz (.dot y .epa)
# --------------------------------------------------------------------------- #
def _quitar_comentarios(texto):
    """Elimina las líneas '// ...' del .epa (estos archivos no tienen comentarios /* */)."""
    lineas = [ln for ln in texto.splitlines() if not ln.lstrip().startswith("//")]
    return "\n".join(lineas)


def _partir_sentencias(texto):
    """Divide en sentencias respetando comillas y corchetes de atributos.

    Los labels .epa tienen newlines reales dentro de comillas, y los labels
    'bare' tipo `[label=Vacio\\n]` tienen un newline real dentro de '[...]';
    en ninguno de esos casos hay que partir la sentencia."""
    sentencias = []
    actual = []
    en_comillas = False
    profundidad = 0  # nivel de anidamiento de '[...]' fuera de comillas
    for ch in texto:
        if ch == '"':
            en_comillas = not en_comillas
            actual.append(ch)
        elif not en_comillas and ch == "[":
            profundidad += 1
            actual.append(ch)
        elif not en_comillas and ch == "]":
            profundidad = max(0, profundidad - 1)
            actual.append(ch)
        elif ch in "\n;" and not en_comillas and profundidad == 0:
            s = "".join(actual).strip()
            if s:
                sentencias.append(s)
            actual = []
        else:
            actual.append(ch)
    s = "".join(actual).strip()
    if s:
        sentencias.append(s)
    return sentencias


def _indice_flecha(s):
    """Índice del primer '->' fuera de comillas, o -1."""
    en_comillas = False
    i = 0
    while i < len(s) - 1:
        c = s[i]
        if c == '"':
            en_comillas = not en_comillas
        elif c == "-" and s[i + 1] == ">" and not en_comillas:
            return i
        i += 1
    return -1


def _quitar_comillas(nombre):
    """Quita las comillas dobles que rodean a un identificador, si las hay."""
    nombre = nombre.strip()
    if len(nombre) >= 2 and nombre[0] == '"' and nombre[-1] == '"':
        return nombre[1:-1]
    return nombre


def _extraer_label(attrs):
    """Extrae el valor de label= de la porción de atributos '[...]'.

    Soporta label="..." (con newlines reales) y label=palabra_suelta.
    """
    m = re.search(r"label\s*=", attrs)
    if not m:
        return None
    j = m.end()
    while j < len(attrs) and attrs[j] in " \t":
        j += 1
    if j < len(attrs) and attrs[j] == '"':
        k = j + 1
        buf = []
        while k < len(attrs) and attrs[k] != '"':
            buf.append(attrs[k])
            k += 1
        return "".join(buf)
    # Label suelto: hasta el próximo espacio (p.ej. 'constructor fontsize=10').
    m2 = re.match(r"([^\s\]]+)", attrs[j:])
    return m2.group(1) if m2 else None


def _porcion_attrs(s):
    """Devuelve el contenido entre el primer '[' y el último ']', o ''."""
    a = s.find("[")
    b = s.rfind("]")
    if a == -1 or b == -1 or b < a:
        return ""
    return s[a + 1:b]


class Digrafo:
    """Digrafo normalizado: nodos y aristas expresados por su identidad."""

    def __init__(self, ruta):
        self.ruta = ruta
        # nombre_de_nodo -> identidad (frozenset o INIT)
        self.id_por_nombre = {}
        self.nodos = set()
        # {(origen_id, metodo, destino_id)}
        self.aristas = set()
        # Subconjunto de aristas con la marca [¿?] (transición sin decidir).
        self.inciertas = set()
        self.avisos = []


def parsear(ruta, insensible=False, modo="epa"):
    """Parsea un .dot/.epa/.states a un Digrafo normalizado.

    modo='epa': identidad de nodo = conjunto de métodos del label.
    modo='states': identidad de nodo = label completo (nombre semántico único).
    """
    identidad_nodo = label_a_conjunto if modo == "epa" else label_a_identidad_estado
    with open(ruta, "r", encoding="utf-8") as f:
        texto = f.read()

    g = Digrafo(ruta)
    if not texto.strip():
        g.avisos.append("archivo vacío")
        return g

    texto = _quitar_comentarios(texto)
    sentencias = _partir_sentencias(texto)

    edge_stmts = []  # (nombre_origen, nombre_destino, label)
    for s in sentencias:
        st = s.strip()
        if not st:
            continue
        # Ignorar envoltura y preámbulo.
        if st.startswith("digraph") or st in ("{", "}"):
            continue
        low = st.lower()
        if low.startswith("rankdir") or low.startswith("node ") or low.startswith("node["):
            continue
        st = st.strip("{").strip("}").strip()
        if not st:
            continue

        idx = _indice_flecha(st)
        attrs = _porcion_attrs(st)
        label = _extraer_label(attrs)

        if idx != -1:
            # Arista.
            origen = _quitar_comillas(st[:idx])
            resto = st[idx + 2:]
            corte = resto.find("[")
            destino_raw = resto if corte == -1 else resto[:corte]
            destino = _quitar_comillas(destino_raw)
            edge_stmts.append((origen, destino, label or ""))
        else:
            # Definición de nodo.
            nombre_raw = st if attrs == "" else st[: st.find("[")]
            nombre = _quitar_comillas(nombre_raw)
            # El estado vacío se declara como `"" [label=""]` en .dot: un nombre vacío es
            # válido y su identidad es el conjunto vacío.
            base = label if label is not None else nombre
            ident = identidad_nodo(base, insensible)
            previa = g.id_por_nombre.get(nombre)
            if previa is not None and previa != ident:
                g.avisos.append(
                    f"nodo '{nombre}' redeclarado con identidad distinta "
                    f"({render_id(previa)} vs {render_id(ident)})"
                )
            g.id_por_nombre[nombre] = ident
            g.nodos.add(ident)

    # Colisión: dos nombres distintos con la misma identidad de conjunto.
    inverso = {}
    for nombre, ident in g.id_por_nombre.items():
        inverso.setdefault(ident, []).append(nombre)
    for ident, nombres in inverso.items():
        if len(nombres) > 1:
            g.avisos.append(
                f"varios nodos comparten la misma identidad {render_id(ident)}: "
                f"{', '.join(sorted(nombres))}"
            )

    for origen, destino, label in edge_stmts:
        oid = _resolver(g, origen, insensible)
        did = _resolver(g, destino, insensible)
        metodos = _metodos_de_arista(label, insensible)
        if not metodos:
            g.aristas.add((oid, "", did))
        for m in metodos:
            g.aristas.add((oid, m, did))
        for m in _metodos_inciertos(label, insensible):
            g.inciertas.add((oid, m, did))

    return g


def _resolver(g, nombre, insensible):
    """Identidad de un nodo referido por una arista."""
    if nombre in g.id_por_nombre:
        return g.id_por_nombre[nombre]
    # Nodo no declarado (no ocurre en archivos bien formados): se deriva del nombre y se avisa.
    ident = label_a_conjunto(nombre, insensible)
    g.avisos.append(f"arista refiere a nodo no declarado: '{nombre}'")
    g.id_por_nombre[nombre] = ident
    g.nodos.add(ident)
    return ident


def _metodos_de_arista(label, insensible):
    """Métodos (nombres base, sin repetir y en orden) del label de una arista."""
    crudo = (label or "").strip()
    if crudo == "constructor":
        return ["constructor"]
    metodos = []
    for tok in dividir_tokens(label or ""):
        base = normalizar_metodo(tok, insensible)
        if base:
            metodos.append(base)
    vistos = set()
    unicos = []
    for m in metodos:
        if m not in vistos:
            vistos.add(m)
            unicos.append(m)
    return unicos


def _metodos_inciertos(label, insensible):
    """Métodos del label de una arista que llevan la marca [¿?]."""
    inciertos = set()
    for tok in dividir_tokens(label or ""):
        if "[¿?]" in tok:
            base = normalizar_metodo(tok, insensible)
            if base:
                inciertos.add(base)
    return inciertos


# --------------------------------------------------------------------------- #
# Render y comparación
# --------------------------------------------------------------------------- #
def render_id(ident):
    """Representación legible de la identidad de un nodo."""
    if ident == INIT:
        return "init"
    if len(ident) == 0:
        return "∅"
    items = sorted(ident)
    if len(items) == 1:
        return f"({items[0]})"
    return "(" + "-".join(items) + ")"


def render_arista(a):
    """Representación legible de una arista (origen, método, destino)."""
    o, m, d = a
    etq = m if m else "(sin etiqueta)"
    return f"{render_id(o)} ---{etq}--> {render_id(d)}"


def comparar(ga, gb, ignorar_etiquetas=False):
    """Devuelve (iguales, informe_str)."""
    lineas = []
    lineas.append(f"A = {ga.ruta}")
    lineas.append(f"B = {gb.ruta}")
    lineas.append("")

    for etiqueta, g in (("A", ga), ("B", gb)):
        if g.avisos:
            lineas.append(f"Avisos de parseo en {etiqueta}:")
            for w in sorted(set(g.avisos)):
                lineas.append(f"  ! {w}")
            lineas.append("")

    # ---- Nodos ----
    solo_a = ga.nodos - gb.nodos
    solo_b = gb.nodos - ga.nodos
    comunes = ga.nodos & gb.nodos
    lineas.append(
        f"Nodos: A={len(ga.nodos)}  B={len(gb.nodos)}  "
        f"comunes={len(comunes)}  solo-A={len(solo_a)}  solo-B={len(solo_b)}"
    )
    if solo_a:
        lineas.append("  Nodos solo en A:")
        for n in sorted(solo_a, key=render_id):
            lineas.append(f"    - {render_id(n)}")
    if solo_b:
        lineas.append("  Nodos solo en B:")
        for n in sorted(solo_b, key=render_id):
            lineas.append(f"    - {render_id(n)}")
    nodos_iguales = not solo_a and not solo_b

    # ---- Aristas ----
    if ignorar_etiquetas:
        ea = {(o, d) for (o, _m, d) in ga.aristas}
        eb = {(o, d) for (o, _m, d) in gb.aristas}

        def render(par):
            return f"{render_id(par[0])}  -->  {render_id(par[1])}"
    else:
        ea, eb = ga.aristas, gb.aristas
        render = render_arista

    ea_solo = ea - eb
    eb_solo = eb - ea
    comunes_e = ea & eb
    lineas.append("")
    modo = "ignorando etiquetas" if ignorar_etiquetas else "con etiquetas"
    lineas.append(
        f"Aristas ({modo}): A={len(ea)}  B={len(eb)}  "
        f"comunes={len(comunes_e)}  solo-A={len(ea_solo)}  solo-B={len(eb_solo)}"
    )

    nodos_faltantes_a = ga.nodos - gb.nodos
    nodos_faltantes_b = gb.nodos - ga.nodos

    def anotar(arista, faltantes_otro):
        """Indica si la diferencia se debe a un nodo ausente en el otro grafo."""
        if ignorar_etiquetas:
            extremos = (arista[0], arista[1])
        else:
            extremos = (arista[0], arista[2])
        cascada = [render_id(x) for x in extremos if x in faltantes_otro]
        if cascada:
            return "   (por nodo ausente en el otro grafo: " + ", ".join(cascada) + ")"
        return ""

    if ea_solo:
        lineas.append("  Aristas solo en A:")
        for a in sorted(ea_solo, key=render):
            lineas.append(f"    - {render(a)}{anotar(a, nodos_faltantes_b)}")
    if eb_solo:
        lineas.append("  Aristas solo en B:")
        for a in sorted(eb_solo, key=render):
            lineas.append(f"    - {render(a)}{anotar(a, nodos_faltantes_a)}")
    aristas_iguales = not ea_solo and not eb_solo

    # ---- Veredicto ----
    lineas.append("")
    iguales = nodos_iguales and aristas_iguales
    if iguales:
        lineas.append("VEREDICTO: MISMO digrafo ✔")
    else:
        motivos = []
        if not nodos_iguales:
            motivos.append("difieren los nodos")
        if not aristas_iguales:
            motivos.append("difieren las aristas")
        lineas.append("VEREDICTO: DISTINTOS ✘  (" + "; ".join(motivos) + ")")
        # Misma conectividad, distintas etiquetas
        if not ignorar_etiquetas and nodos_iguales:
            ua = {(o, d) for (o, _m, d) in ga.aristas}
            ub = {(o, d) for (o, _m, d) in gb.aristas}
            if ua == ub:
                lineas.append(
                    "  Nota: la conectividad (ignorando etiquetas) SÍ coincide; "
                    "difieren solo los métodos de las aristas."
                )

    return iguales, "\n".join(lineas)


def main(argv=None):
    """CLI: devuelve 0 si los digrafos son iguales, 1 si difieren y 2 ante un error."""
    p = argparse.ArgumentParser(
        description="Compara dos EPAs (.dot / .epa) y dice si son el mismo digrafo."
    )
    p.add_argument("A", help="primer archivo (.dot o .epa)")
    p.add_argument("B", help="segundo archivo (.dot o .epa)")
    p.add_argument(
        "--ignorar-etiquetas",
        action="store_true",
        help="comparar solo la conectividad, sin los métodos de las aristas",
    )
    p.add_argument(
        "--insensible-mayusculas",
        action="store_true",
        help="tratar los nombres de método sin distinguir mayúsculas",
    )
    p.add_argument(
        "--modo",
        choices=["epa", "states"],
        default="epa",
        help="'epa' (default): identidad de nodo = conjunto de métodos habilitados. "
             "'states': identidad de nodo = nombre semántico completo, sin partir por '('.",
    )
    args = p.parse_args(argv)

    try:
        ga = parsear(args.A, insensible=args.insensible_mayusculas, modo=args.modo)
        gb = parsear(args.B, insensible=args.insensible_mayusculas, modo=args.modo)
    except (FileNotFoundError, IsADirectoryError, PermissionError) as e:
        print(f"Error: no se pudo leer un archivo: {e}", file=sys.stderr)
        return 2

    for etiqueta, g in (("A", ga), ("B", gb)):
        if "archivo vacío" in g.avisos:
            print(
                f"Error: {etiqueta} ({g.ruta}) está vacío; no hay digrafo que comparar "
                f"(los .states de PASCo suelen estar vacíos).",
                file=sys.stderr,
            )
            return 2

    iguales, informe = comparar(ga, gb, ignorar_etiquetas=args.ignorar_etiquetas)
    print(informe)
    return 0 if iguales else 1


if __name__ == "__main__":
    sys.exit(main())
