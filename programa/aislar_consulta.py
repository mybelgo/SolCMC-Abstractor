#!/usr/bin/env python3
"""Aísla una o más consulta_N de un archivo de consultas agrupadas, comentando el resto,
para comprobar si el resultado de CHC/BMC cambia por interferencia entre consultas
del mismo archivo."""
import argparse
import os
import re
import subprocess
import sys
import tempfile

from consultador_transiciones import BMC_ITERACIONES_CICLOS

PATRON_FUNCION = re.compile(r'([ \t]*)function consulta_(\d+)\(.*?\n[ \t]*\}\n', re.DOTALL)


def aislar(contenido, mantener):
    """Copia de `contenido` con todas las consulta_N comentadas salvo las de `mantener`."""
    def reemplazar(m):
        indice = int(m.group(2))
        texto = m.group(0)
        if indice in mantener:
            return texto
        return '\n'.join(
            ('// ' + linea if linea.strip() else linea) for linea in texto.split('\n')
        )
    return PATRON_FUNCION.sub(reemplazar, contenido)


def main():
    """CLI: genera el archivo aislado y, opcionalmente, corre solc sobre él."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archivo',
                        help='archivo .sol con consultas bundled (p.ej. desde-...-s.sol)')
    parser.add_argument('indices', nargs='+', type=int,
                        help='índice(s) de consulta_N a dejar activa(s)')
    parser.add_argument('--salida',
                        help='ruta de salida (default: archivo temporal en scratch)')
    parser.add_argument('--guardar', action='store_true',
                        help='no borrar el archivo generado al finalizar')
    parser.add_argument('--correr', action='store_true',
                        help='invocar solc directamente sobre el archivo generado')
    parser.add_argument('--motor', choices=['chc', 'bmc'], default='chc')
    parser.add_argument('--timeout', type=int, default=180000,
                        help='--model-checker-timeout en ms')
    args = parser.parse_args()

    with open(args.archivo) as archivo:
        contenido = archivo.read()
    mantener = set(args.indices)
    resultado = aislar(contenido, mantener)

    if args.salida:
        ruta_salida = args.salida
        with open(ruta_salida, 'w') as f:
            f.write(resultado)
        borrar_al_final = False
    else:
        base = os.path.basename(args.archivo)
        sufijo = '-solo-' + '-'.join(str(i) for i in sorted(mantener)) + '.sol'
        nombre = base[:-4] + sufijo if base.endswith('.sol') else base + sufijo
        fd, ruta_salida = tempfile.mkstemp(prefix='aislar-', suffix='-' + nombre)
        os.close(fd)
        with open(ruta_salida, 'w') as f:
            f.write(resultado)
        borrar_al_final = not args.guardar

    print(f"Archivo generado: {ruta_salida}", file=sys.stderr)

    try:
        if args.correr:
            invocacion = ['solc', ruta_salida,
                          '--model-checker-targets', 'assert',
                          '--model-checker-engine', args.motor,
                          '--model-checker-show-unproved',
                          '--model-checker-timeout', str(args.timeout)]
            if args.motor == 'bmc':
                invocacion += ['--model-checker-bmc-loop-iterations',
                               str(BMC_ITERACIONES_CICLOS)]
            subprocess.run(invocacion)
    finally:
        if borrar_al_final:
            os.remove(ruta_salida)
            print(f"Archivo temporal borrado: {ruta_salida}", file=sys.stderr)


if __name__ == '__main__':
    main()
