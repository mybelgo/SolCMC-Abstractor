#!/bin/bash
# Uso: [AISLAR=0] [INVARIANTE=1] [TIMEOUT=N] [PARALELO=N] [SUFIJO=_x] ./correr-epa-chc-explorativo.sh <contrato> [precondiciones] [args extra...]
# Línea de base sin podas. Timeout por defecto 300, se puede cambiar con TIMEOUT.
TIMEOUT=${TIMEOUT:-300}
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
precondiciones=$2

args="--generación-explorativa $args_aislar $args_invariante --motores s $TIMEOUT $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_epa_chc_explorativo$SUFIJO $args "${@:3}"
