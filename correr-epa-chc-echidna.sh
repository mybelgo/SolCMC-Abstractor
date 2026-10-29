source ambiente/bin/activate
export LD_LIBRARY_PATH=./lib

contrato=$1
precondiciones=$2

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --aislar-consultas --motores e 30 s 300"
if [ -n "$precondiciones" ]; then
	args="$args --precondiciones precondiciones/$precondiciones.json"
fi

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/$contrato\_epa_chc_echidna $args "${@:3}"

