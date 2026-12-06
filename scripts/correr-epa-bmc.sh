#!/bin/bash
# Uso: [INVARIANTE=0] [TIMEOUT=N] [SUFIJO=_x] ./correr-epa-bmc.sh <contrato> [precondiciones] [args extra...]
# BMC no aísla consultas: AISLAR y PARALELO no aplican acá.
AISLAR=1; SUFIJO=${SUFIJO:-}; INVARIANTE_POR_DEFECTO=1
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
precondiciones=$2

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica $args_invariante $args_debug$args_inciertas$args_motores --motores b $TIMEOUT $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_epa_bmc$SUFIJO $args "${@:3}"
