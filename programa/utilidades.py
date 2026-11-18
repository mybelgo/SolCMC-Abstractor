"""Helpers genéricos sin estado: nombres de archivo, carpeta de salidas y operaciones de listas."""
import glob
import os
import re
from itertools import combinations


def sanitizar_nombre(nombre):
    """Convierte un nombre de estado a un formato seguro para nombres de archivo."""
    nombre = nombre.replace(" && ", "_AND_")
    nombre = nombre.replace("&&", "_AND_")
    nombre = nombre.replace(" || ", "_OR_")
    nombre = nombre.replace("||", "_OR_")
    nombre = nombre.replace(">=", "GEQ")
    nombre = nombre.replace("<=", "LEQ")
    nombre = nombre.replace("!=", "NEQ")
    nombre = nombre.replace(">", "GT")
    nombre = nombre.replace("<", "LT")
    nombre = nombre.replace("==", "EQ")
    nombre = nombre.replace("=", "EQ")
    nombre = nombre.replace("!", "NOT_")
    nombre = nombre.replace("(", "")
    nombre = nombre.replace(")", "")
    nombre = nombre.replace(" ", "_")
    nombre = re.sub(r'[^\w\-.]', '', nombre)
    return nombre


def reiniciar_carpeta_salidas(ruta_archivos_salidas):
    """Borra consultas/, registro y grafo de una corrida previa para no mezclarlos con la nueva."""
    os.makedirs(f"{ruta_archivos_salidas}/consultas", exist_ok=True)
    previos = glob.glob(f"{ruta_archivos_salidas}/consultas/*")
    for nombre in ("registro.txt", "tiempo.txt", "abstraccion.dot", "abstraccion.dot.pdf"):
        ruta = f"{ruta_archivos_salidas}/{nombre}"
        if os.path.exists(ruta):
            previos.append(ruta)
    for ruta in previos:
        os.remove(ruta)
    if previos:
        print(f"Carpeta de salidas reiniciada: {len(previos)} archivos de una corrida "
              "previa borrados")


def borrar_carpeta_consultas(ruta_archivos_salidas):
    """Borra consultas/ y su contenido."""
    carpeta = f"{ruta_archivos_salidas}/consultas"
    if not os.path.isdir(carpeta):
        return
    for ruta in glob.glob(f"{carpeta}/*"):
        os.remove(ruta)
    os.rmdir(carpeta)


def filtrar(secuencia_original, elementos_filtrados):
    """Elementos de la secuencia que no están en elementos_filtrados, conservando el orden."""
    return [e for e in secuencia_original if e not in elementos_filtrados]


def partes(secuencia):
    """Todos los subconjuntos de la secuencia (como tuplas), por cardinal creciente."""
    resultado = []
    for cardinal in range(len(secuencia) + 1):
        resultado.extend(combinations(secuencia, cardinal))
    return resultado
