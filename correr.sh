#!/bin/bash
# Corre uno o más modos sobre un contrato.
#
# Uso: ./correr.sh [-m <modo> [<modo> ...]] <contrato> [<precondiciones>] [<estados>]
#
#   contrato        ruta sin extensión dentro de contratos/ (p.ej. Stack, azure/pasco/AssetTransfer)
#   precondiciones  ruta sin extensión dentro de precondiciones/
#   estados         ruta sin extensión dentro de estados-predefinidos/ (solo lo usan los modos states_*)
#   Si se omiten, precondiciones se deriva del contrato quitando "pasco/", "adaptados/" u
#   "originales/" (azure/pasco/AssetTransfer -> azure/AssetTransfer) y estados toma el valor de
#   precondiciones.
#
# Modos (default sin -m: epa_chc):
#   modo epa                 modo states                 qué corre                              carpeta de salida
#   -----------------------  --------------------------  -------------------------------------  ----------------------
#   epa_bmc                  states_bmc                  BMC 180 s + invariante                 ..._bmc
#   epa_chc                  states_chc                  CHC 180 s aislado, en paralelo         ..._chc
#   epa_chc_300              states_chc_300              idem con 300 s                         ..._chc_300
#   epa_chc_secuencial       states_chc_secuencial       idem 180 s con PARALELO=1 (control)    ..._chc_secuencial
#   epa_chc_sin_aislar       states_chc_sin_aislar       180 s sin --aislar-consultas           ..._chc_sin_aislar
#   epa_chc_echidna          states_chc_echidna          Echidna 5000 tx + CHC 180 s            ..._chc_echidna
#   epa_echidna              states_echidna              Echidna 5000 tx, podas sintácticas     ..._echidna
#   epa_chc_explorativo      (no hay)                    CHC 180 s sin podas (linea de base)    ..._chc_explorativo
#   epa_chc_confirmadas      states_chc_confirmadas      CHC 180 s, podas sintácticas           ..._chc_confirmadas
#   epa_echidna_confirmadas  states_echidna_confirmadas  Echidna 5000 tx, podas sintácticas     ..._echidna_confirmadas
#
# Los modos con podas sintácticas solo usan las opciones que no requieren que el motor pruebe que
# algo no ocurre (Echidna no puede): en epa, la poda de precondiciones tautológicas; en states, las
# verificaciones de los estados, sin la búsqueda de funciones impedidas. Los *_confirmadas agregan
# --descartar-inciertas y usan las mismas opciones con ambos motores, para compararlos entre sí.
#
# Las variables TIMEOUT / PARALELO / SUFIJO / AISLAR / INVARIANTE del entorno se respetan salvo que el
# modo las fije (p.ej. epa_chc_300 fija TIMEOUT y SUFIJO). INVARIANTE=0|1 pasa o no --usar-invariante
# (default: 1 en BMC, 0 en CHC). En los modos *_echidna, ECHIDNA_LIMITE=N fija las transacciones
# (no secuencias) por consulta (default 5000; si se da, la carpeta es ..._chc_echidna_limiteN) y
# ECHIDNA_SEMILLA=N la semilla de Echidna (default 1). BMC_ITERACIONES_CICLOS=N fija las iteraciones
# con que BMC desenrolla cada ciclo (default 1). DEBUG=1 conserva la carpeta consultas/ al terminar.
# DESCARTAR_INCIERTAS=1 no explora ni grafica las transiciones sin decidir ([¿?]).
#
# Ejemplos:
#   ./correr.sh -m epa_bmc epa_chc epa_chc_echidna Stack Stack
#   ./correr.sh -m states_chc states_bmc Stack Stack Stack
#   ./correr.sh -m epa_chc_300 azure/pasco/AssetTransfer
#   INVARIANTE=0 SUFIJO=_sin_invariante ./correr.sh -m epa_bmc Stack
#   ECHIDNA_LIMITE=1000 ./correr.sh -m epa_chc_echidna Lottery
#   ECHIDNA_SEMILLA=7 ./correr.sh -m epa_chc_echidna Lottery
#   BMC_ITERACIONES_CICLOS=5 ./correr.sh -m epa_bmc Stack
#   DEBUG=1 ./correr.sh -m epa_chc azure/pasco/HelloBlockchain
#   DESCARTAR_INCIERTAS=1 SUFIJO=_sin_inciertas ./correr.sh -m epa_chc Stack
#   ./correr.sh Casino                      # modo por defecto

set -u
cd "$(dirname "$0")" || exit 1
SCRIPTS=scripts

uso() { sed -n '2,51p' "$0"; exit 1; }

# modo -> "script|VAR=valor VAR=valor"
configuracion_de_modo() {
	case $1 in
		epa_bmc)               echo "correr-epa-bmc.sh|" ;;
		states_bmc)            echo "correr-states-bmc.sh|" ;;
		epa_chc)               echo "correr-epa-chc.sh|" ;;
		states_chc)            echo "correr-states-chc.sh|" ;;
		epa_chc_300)           echo "correr-epa-chc.sh|TIMEOUT=300 SUFIJO=_300" ;;
		states_chc_300)        echo "correr-states-chc.sh|TIMEOUT=300 SUFIJO=_300" ;;
		epa_chc_secuencial)    echo "correr-epa-chc.sh|PARALELO=1 SUFIJO=_secuencial" ;;
		states_chc_secuencial) echo "correr-states-chc.sh|PARALELO=1 SUFIJO=_secuencial" ;;
		epa_chc_sin_aislar)    echo "correr-epa-chc.sh|AISLAR=0" ;;
		states_chc_sin_aislar) echo "correr-states-chc.sh|AISLAR=0" ;;
		epa_chc_echidna)       echo "correr-epa-chc-echidna.sh|" ;;
		states_chc_echidna)    echo "correr-states-chc-echidna.sh|" ;;
		epa_echidna)           echo "correr-epa-echidna.sh|" ;;
		states_echidna)        echo "correr-states-echidna.sh|" ;;
		epa_chc_explorativo)   echo "correr-epa-chc-explorativo.sh|" ;;
		epa_chc_confirmadas)        echo "correr-epa-confirmadas.sh|MOTOR=chc" ;;
		states_chc_confirmadas)     echo "correr-states-confirmadas.sh|MOTOR=chc" ;;
		epa_echidna_confirmadas)    echo "correr-epa-confirmadas.sh|MOTOR=echidna" ;;
		states_echidna_confirmadas) echo "correr-states-confirmadas.sh|MOTOR=echidna" ;;
		*) return 1 ;;
	esac
}

modos=()
if [ "${1:-}" = "-m" ]; then
	shift
	while [ $# -gt 0 ] && configuracion_de_modo "$1" > /dev/null; do
		modos+=("$1"); shift
	done
	[ ${#modos[@]} -gt 0 ] || { echo "falta al menos un modo después de -m"; uso; }
else
	modos=(epa_chc)
fi

[ $# -ge 1 ] || { echo "falta el contrato"; uso; }
[ $# -le 3 ] || { echo "demasiados argumentos: $*"; uso; }
contrato=$1
derivado=$(echo "$contrato" | sed -E 's#(^|/)(pasco|adaptados|originales)/#\1#')
precondiciones=${2:-$derivado}
estados=${3:-$precondiciones}

[ -f "contratos/$contrato.sol" ] || { echo "no existe contratos/$contrato.sol"; exit 1; }

estado_final=0
for modo in "${modos[@]}"; do
	IFS='|' read -r script variables <<< "$(configuracion_de_modo "$modo")"
	echo "### $modo: $contrato (precondiciones=$precondiciones, estados=$estados) ${variables:+[$variables]}"
	case $modo in
		states_*)
			[ -f "estados-predefinidos/$estados.json" ] || { echo "no existe estados-predefinidos/$estados.json"; estado_final=1; continue; }
			env $variables "$SCRIPTS/$script" "$contrato" "$estados" "$precondiciones" ;;
		*)
			env $variables "$SCRIPTS/$script" "$contrato" "$precondiciones" ;;
	esac
	[ $? -eq 0 ] || estado_final=1
done
exit $estado_final
