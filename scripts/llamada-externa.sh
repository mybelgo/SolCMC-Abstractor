#!/bin/bash
# Analiza contratos/LlamadaExterna.sol con BMC y con CHC, con y sin --model-checker-ext-calls trusted.
# BMC informa una violación en cada assert; CHC prueba los dos.
#
# Uso: ./scripts/llamada-externa.sh
source ambiente/bin/activate

for motor in bmc chc; do
	for llamadas in untrusted trusted; do
		echo "===== $motor, --model-checker-ext-calls $llamadas"
		solc contratos/LlamadaExterna.sol --model-checker-targets assert \
			--model-checker-engine "$motor" --model-checker-ext-calls "$llamadas"
	done
done
