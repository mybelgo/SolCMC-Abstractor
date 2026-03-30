source ambiente/bin/activate
export LD_LIBRARY_PATH=./lib

contrato=$1
estados=$2

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/$contrato\_con_estados_bmc estados-predefinidos/$estados.json --generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --utilizar-estados-predefinidos --buscar-funciones-impedidas --verificar-estados-disjuntos --verificar-estados-completos --motores b 180
