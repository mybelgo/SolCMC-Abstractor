#!/bin/bash
# Uso: [AISLAR=0] [PARALELO=N] [SUFIJO=_x] [ECHIDNA_LIMITE=N] ./correr-states-echidna.sh <contrato> <estados> [precondiciones] [args extra...]
# Echidna como único motor, con podas sintácticas (args_states_solo_confirmar de correr-comun.sh).
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
estados=$2
precondiciones=$3

args="$args_states_solo_confirmar $args_aislar $args_invariante $args_debug$args_inciertas$args_motores --motores e $ECHIDNA_LIMITE $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_states_echidna$sufijo_echidna$SUFIJO estados-predefinidos/$estados.json $args "${@:4}"
