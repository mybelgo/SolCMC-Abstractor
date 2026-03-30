source ambiente/bin/activate
export LD_LIBRARY_PATH=./lib

contrato=$1

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/$contrato\_optimizando_bmc --generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --motores b 180
