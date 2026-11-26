#!/bin/bash
# Uso: [INVARIANTE=0] [TIMEOUT=N] [SUFIJO=_x] ./correr-states-bmc.sh <contrato> <estados> [precondiciones] [args extra...]
# BMC no aísla consultas: AISLAR y PARALELO no aplican acá.
AISLAR=1; SUFIJO=${SUFIJO:-}; INVARIANTE_POR_DEFECTO=1
source "$(dirname "$0")/correr-comun.sh"

contrato=$1
estados=$2
precondiciones=$3

args="--generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --utilizar-estados-predefinidos --buscar-funciones-impedidas --verificar-estados-disjuntos --verificar-estados-completos $args_invariante $args_debug$args_motores --motores b $TIMEOUT $(args_precondiciones "$precondiciones")"

python3 programa/generar_abstraccion.py contratos/$contrato.sol resultados/${contrato}_states_bmc$SUFIJO estados-predefinidos/$estados.json $args "${@:4}"
