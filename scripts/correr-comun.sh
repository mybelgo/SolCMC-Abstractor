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
#   ECHIDNA_LIMITE=N   secuencias de transacciones por campaña de Echidna (--test-limit; default
#                      el de Echidna). Solo modos *_echidna; agrega "_limiteN" a la carpeta.
#   ECHIDNA_TIMEOUT=N  segundos por campaña de Echidna (default 30). Echidna corta en lo primero
#                      que se cumpla: el límite o el timeout.
#
# Ejemplos (desde cualquier directorio; el script se ubica solo en la raíz del repo):
#   scripts/correr-epa-chc.sh Casino Casino                     -> resultados/Casino_epa_chc
#   AISLAR=0 scripts/correr-epa-chc.sh Casino Casino            -> resultados/Casino_epa_chc_sin_aislar
#   TIMEOUT=300 SUFIJO=_300 scripts/correr-epa-chc.sh Casino Casino -> resultados/Casino_epa_chc_300
#   INVARIANTE=0 SUFIJO=_sin_invariante scripts/correr-epa-bmc.sh Stack Stack -> resultados/Stack_epa_bmc_sin_invariante
#   ECHIDNA_LIMITE=100000 ECHIDNA_TIMEOUT=600 scripts/correr-epa-chc-echidna.sh Casino Casino -> resultados/Casino_epa_chc_echidna_limite100000

# Todas las rutas (contratos/, precondiciones/, resultados/, ambiente/) son relativas a la raíz del repo.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

source ambiente/bin/activate
export LD_LIBRARY_PATH=./lib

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

ECHIDNA_TIMEOUT=${ECHIDNA_TIMEOUT:-30}
args_echidna=""
sufijo_echidna=""
if [ -n "${ECHIDNA_LIMITE:-}" ]; then
	args_echidna="--echidna-limite $ECHIDNA_LIMITE"
	sufijo_echidna="_limite$ECHIDNA_LIMITE"
fi

# Agrega --precondiciones si el segundo nombre no está vacío.
args_precondiciones() {
	if [ -n "$1" ]; then echo "--precondiciones precondiciones/$1.json"; fi
}
