# Parte común de los scripts/correr-*.sh. Se incluye con `source`, no se ejecuta.
# Normalmente no se invocan directo: ../correr.sh -m <modos> <contrato> [precondiciones] [estados]
# elige el script y las variables según el modo.
#
# Variables de entorno opcionales (todas con default; se pueden combinar):
#   AISLAR=0      corre sin --aislar-consultas. Si no se da SUFIJO, usa "_sin_aislar".
#   INVARIANTE=0|1  pasa o no --usar-invariante (default: 1 en BMC, 0 en CHC).
#   TIMEOUT=N     segundos de timeout para CHC/BMC (default 180).
#   PARALELO=N    consultas aisladas en simultáneo (default 6; solo con AISLAR=1).
#   SUFIJO=_x     sufijo extra de la carpeta resultados/<contrato>_<modo><SUFIJO>.
#   ECHIDNA_LIMITE=N   transacciones (no secuencias) por consulta de Echidna (default 5000): el
#                      --test-limit de cada invocación (una por consulta con AISLAR=1).
#                      Solo modos *_echidna; si se da, agrega "_limiteN" a la carpeta.
#   ECHIDNA_SEMILLA=N  semilla de Echidna, --seed (default 1). Solo con el motor e.
#   BMC_ITERACIONES_CICLOS=N  iteraciones con que BMC desenrolla cada ciclo (default 1).
#                      Solo con el motor b.
#   DEBUG=1       pasa --debug: conserva la carpeta consultas/ al terminar.
#   DESCARTAR_INCIERTAS=1  pasa --descartar-inciertas: no explora los destinos de las
#                      transiciones sin decidir ([¿?]) ni las incluye en el grafo.
#
# Ejemplos (desde cualquier directorio; el script se ubica solo en la raíz del repo):
#   scripts/correr-epa-chc.sh Casino Casino                     -> resultados/Casino_epa_chc
#   AISLAR=0 scripts/correr-epa-chc.sh Casino Casino            -> resultados/Casino_epa_chc_sin_aislar
#   TIMEOUT=300 SUFIJO=_300 scripts/correr-epa-chc.sh Casino Casino -> resultados/Casino_epa_chc_300
#   INVARIANTE=0 SUFIJO=_sin_invariante scripts/correr-epa-bmc.sh Stack Stack -> resultados/Stack_epa_bmc_sin_invariante
#   ECHIDNA_LIMITE=1000 scripts/correr-epa-chc-echidna.sh Casino Casino -> resultados/Casino_epa_chc_echidna_limite1000

# Todas las rutas (contratos/, precondiciones/, resultados/, ambiente/) son relativas a la raíz del repo.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

source ambiente/bin/activate
export LD_LIBRARY_PATH="$PWD/ambiente/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

AISLAR=${AISLAR:-1}
TIMEOUT=${TIMEOUT:-180}
PARALELO=${PARALELO:-6}
# Los scripts BMC fijan INVARIANTE_POR_DEFECTO=1 antes de incluir este archivo.
INVARIANTE=${INVARIANTE:-${INVARIANTE_POR_DEFECTO:-0}}

if [ "$AISLAR" = "1" ]; then
	args_aislar="--aislar-consultas --paralelo $PARALELO"
	SUFIJO=${SUFIJO:-}
else
	args_aislar=""
	SUFIJO=${SUFIJO:-_sin_aislar}
fi

args_invariante=""
[ "$INVARIANTE" = "1" ] && args_invariante="--usar-invariante"
args_debug=""
[ "${DEBUG:-0}" = "1" ] && args_debug="--debug"
args_inciertas=""
[ "${DESCARTAR_INCIERTAS:-0}" = "1" ] && args_inciertas=" --descartar-inciertas"

# Sin estas variables rigen los valores por defecto de programa/consultador_transiciones.py.
args_motores=""
[ -n "${ECHIDNA_SEMILLA:-}" ] && args_motores="$args_motores --e-semilla $ECHIDNA_SEMILLA"
[ -n "${BMC_ITERACIONES_CICLOS:-}" ] && args_motores="$args_motores --b-iteraciones-ciclos $BMC_ITERACIONES_CICLOS"

sufijo_echidna=""
[ -n "${ECHIDNA_LIMITE:-}" ] && sufijo_echidna="_limite$ECHIDNA_LIMITE"
ECHIDNA_LIMITE=${ECHIDNA_LIMITE:-5000}

# Opciones de los modos con podas sintácticas (*_echidna y *_confirmadas): solo las que no
# requieren que el motor pruebe que algo no ocurre, porque Echidna no puede. En epa, la poda de
# precondiciones tautológicas; en states, las verificaciones de los estados, sin la búsqueda de
# funciones impedidas.
args_epa_solo_confirmar="--generación-explorativa --buscar-precondición-tautológica"
args_states_solo_confirmar="--generación-explorativa --utilizar-estados-predefinidos --verificar-estados-disjuntos --verificar-estados-completos"

args_precondiciones() {
	if [ -n "$1" ]; then echo "--precondiciones precondiciones/$1.json"; fi
}
