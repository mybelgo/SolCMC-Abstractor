#!/bin/bash
# Uso: MOTOR=chc|echidna [TIMEOUT=N] [ECHIDNA_LIMITE=N] [AISLAR=0] [PARALELO=N] [SUFIJO=_x] ./correr-epa-confirmadas.sh <contrato> [precondiciones] [args extra...]
# Igual que correr-epa-echidna.sh, con el motor de MOTOR y --descartar-inciertas.
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
precondiciones=$2

case ${MOTOR:-} in
	chc)     args_motor="--motores s $TIMEOUT"; sufijo_motor="" ;;
	echidna) args_motor="--motores e $ECHIDNA_LIMITE"; sufijo_motor="$sufijo_echidna" ;;
	*) echo "MOTOR debe ser chc o echidna (recibido: '${MOTOR:-}')"; exit 1 ;;
esac

args="$args_epa_solo_confirmar --descartar-inciertas $args_aislar $args_invariante $args_debug$args_motores $args_motor $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_epa_${MOTOR}${sufijo_motor}_confirmadas$SUFIJO $args "${@:3}"
