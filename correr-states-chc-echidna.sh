source ambiente/bin/activate
export LD_LIBRARY_PATH=./lib

contrato=$1
estados=$2
precondiciones=$3

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --utilizar-estados-predefinidos --buscar-funciones-impedidas --verificar-estados-disjuntos --verificar-estados-completos --aislar-consultas --motores e 30 s 180"
if [ -n "$precondiciones" ]; then
	args="$args --precondiciones precondiciones/$precondiciones.json"
fi

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/$contrato\_states_chc_echidna estados-predefinidos/$estados.json $args "${@:4}"

