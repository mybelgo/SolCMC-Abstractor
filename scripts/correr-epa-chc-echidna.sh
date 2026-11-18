#!/bin/bash
# Uso: [AISLAR=0] [INVARIANTE=1] [TIMEOUT=N] [PARALELO=N] [SUFIJO=_x] [ECHIDNA_LIMITE=N] [ECHIDNA_TIMEOUT=N] ./correr-epa-chc-echidna.sh <contrato> [precondiciones] [args extra...]
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
precondiciones=$2

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica $args_aislar $args_invariante $args_debug --motores e $ECHIDNA_TIMEOUT s $TIMEOUT $args_echidna $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_epa_chc_echidna$sufijo_echidna$SUFIJO $args "${@:3}"
