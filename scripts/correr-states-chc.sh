#!/bin/bash
# Uso: [AISLAR=0] [INVARIANTE=1] [TIMEOUT=N] [PARALELO=N] [SUFIJO=_x] ./correr-states-chc.sh <contrato> <estados> [precondiciones] [args extra...]
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
estados=$2
precondiciones=$3

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --utilizar-estados-predefinidos --buscar-funciones-impedidas --verificar-estados-disjuntos --verificar-estados-completos $args_aislar $args_invariante $args_debug$args_motores --motores s $TIMEOUT $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_states_chc$SUFIJO estados-predefinidos/$estados.json $args "${@:4}"
