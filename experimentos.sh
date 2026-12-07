#!/bin/bash
# Corre bloques de experimentos (benchmark completo × modo) delegando en ./correr.sh.
#
# Uso: ./experimentos.sh <benchmark>:<modo> [<benchmark>:<modo> ...]
#   benchmark: azure | smartpulse | otros | todos
#   modo:      cualquiera de los de ./correr.sh (epa_chc, states_chc, epa_chc_300, epa_chc_secuencial,
#              epa_chc_sin_aislar, epa_chc_echidna, epa_chc_explorativo, epa_echidna,
#              epa_chc_confirmadas, epa_echidna_confirmadas, epa_bmc y sus variantes states_*)
#
# Ejemplos:
#   ./experimentos.sh otros:epa_chc otros:states_chc otros:epa_chc_sin_aislar otros:states_chc_sin_aislar
#   ./experimentos.sh todos:epa_chc todos:states_chc
#
# Las variables TIMEOUT / PARALELO / SUFIJO / ECHIDNA_LIMITE / ECHIDNA_SEMILLA / BMC_ITERACIONES_CICLOS / DEBUG del entorno se respetan
# (p.ej. PARALELO=4 ./experimentos.sh ...). EXCLUIR_CONTRATOS=Foo,Bar omite esos contratos del
# lote por nombre. CARPETA=<carpeta> elige la variante de contratos/<benchmark>/ a correr en azure
# y smartpulse (default pasco; p.ej. CARPETA=adaptados ./experimentos.sh ...).
# Cada contrato deja una línea de inicio y fin (con duración y exit) en resultados/experimentos.log.

set -u
cd "$(dirname "$0")" || exit 1
LOG=resultados/experimentos.log
mkdir -p resultados

[ $# -gt 0 ] || { sed -n '2,15p' "$0"; exit 1; }

bitacora() { echo "$(date '+%F %T') $*" | tee -a "$LOG"; }

esta_excluido() {
	local candidato=$1 lista="${EXCLUIR_CONTRATOS:-}" excluido
	[ -n "$lista" ] || return 1
	local contratos_excluidos
	IFS=',' read -r -a contratos_excluidos <<< "$lista"
	for excluido in "${contratos_excluidos[@]}"; do
		excluido="${excluido//[[:space:]]/}"
		[ "$excluido" = "$candidato" ] && return 0
	done
	return 1
}

# correr_bloque <benchmark> <modo>
correr_bloque() {
	local benchmark=$1 modo=$2 carpeta prefijo_contrato
	case $benchmark in
		azure|smartpulse) carpeta="$benchmark/"; prefijo_contrato="$benchmark/${CARPETA:-pasco}/" ;;
		otros)            carpeta="";            prefijo_contrato="" ;;
		*) echo "benchmark desconocido: $benchmark"; return 1 ;;
	esac

	# Los modos states iteran por los estados predefinidos; los epa, por las precondiciones.
	local origen=precondiciones
	case $modo in states_*) origen=estados-predefinidos ;; esac

	bitacora "===== bloque $benchmark:$modo"
	for archivo in $origen/${carpeta}*.json; do
		[ -e "$archivo" ] || continue
		local nombre inicio estado
		nombre=$(basename "$archivo" .json)
		if esta_excluido "$nombre"; then
			bitacora "omitido $modo ${prefijo_contrato}$nombre (EXCLUIR_CONTRATOS)"
			continue
		fi
		inicio=$(date +%s)
		bitacora "inicio  $modo ${prefijo_contrato}$nombre"
		./correr.sh -m "$modo" "${prefijo_contrato}$nombre" "${carpeta}$nombre" "${carpeta}$nombre"
		estado=$?
		bitacora "fin     $modo ${prefijo_contrato}$nombre: $(( $(date +%s) - inicio )) s (exit $estado)"
	done
}

for pedido in "$@"; do
	benchmark=${pedido%%:*}
	modo=${pedido#*:}
	if [ "$benchmark" = "$pedido" ] || [ -z "$modo" ]; then
		echo "argumento inválido (esperaba benchmark:modo): $pedido"; exit 1
	fi
	if [ "$benchmark" = todos ]; then
		for b in azure smartpulse otros; do correr_bloque "$b" "$modo"; done
	else
		correr_bloque "$benchmark" "$modo"
	fi
done
bitacora "===== listo"
