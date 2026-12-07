#!/bin/bash
# Uso: [AISLAR=0] [PARALELO=N] [SUFIJO=_x] [ECHIDNA_LIMITE=N] ./correr-epa-echidna.sh <contrato> [precondiciones] [args extra...]
# Echidna como único motor, sin podas (Echidna no puede descartar candidatos).
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
precondiciones=$2

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica $args_aislar $args_invariante $args_debug$args_inciertas$args_motores --motores e $ECHIDNA_LIMITE $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_epa_echidna$sufijo_echidna$SUFIJO $args "${@:3}"
