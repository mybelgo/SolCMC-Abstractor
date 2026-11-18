# SolCMC-Abstractor

Construye abstracciones de contratos Solidity basadas en la habilitación de funciones. En las
EPA (*Enabledness-Preserving Abstractions*) cada estado es el conjunto de funciones habilitadas;
en el modo `states` los estados son condiciones definidas por el usuario. Cada transición candidata
se codifica como una aserción sobre el contrato instrumentado y se decide con SolCMC, el model
checker de `solc` (motores CHC y BMC), y opcionalmente con el fuzzer Echidna. El resultado es un
grafo Graphviz por contrato.

El repositorio incluye los contratos de los benchmarks Azure y SmartPulse, los scripts que corren
los experimentos y un comparador contra las abstracciones de PASCo.
[DOCUMENTACION.md](DOCUMENTACION.md) describe el funcionamiento, los modos de ejecución, la
configuración, los formatos de entrada y salida y cómo reproducir los experimentos.

## Instalación

Hace falta Python 3 (y Homebrew en macOS):
```
./preparar-ambiente.sh
```
Si faltan Graphviz (el comando `dot`), `curl` o el módulo `venv` de Python, el script los instala
con `apt-get` (pide `sudo`) o con Homebrew. Después crea el ambiente virtual `ambiente/` con
Slither, z3 5.4.1 y los binarios oficiales de `solc` 0.8.38 y Echidna 2.4.0 para el sistema
(Linux o macOS, x86_64 o arm64). Las versiones están fijadas al principio del script.

Esta versión de `solc` no trae z3: SMTChecker usa el ejecutable `z3` del PATH (el paquete
`z3-solver` lo instala en `ambiente/bin`), y sin él CHC y BMC no pueden correr (todas las
consultas quedan sin decidir).

## Uso

Los scripts activan el ambiente virtual por su cuenta.

Un contrato, en uno o más modos:
```
./correr.sh -m <modo> [<modo> ...] <contrato> [<precondiciones>] [<estados>]

./correr.sh -m epa_chc states_chc azure/corregidos/HelloBlockchain
./correr.sh -m epa_bmc Stack
ECHIDNA_LIMITE=100000 ./correr.sh -m epa_chc_echidna Lottery
```
Las rutas son relativas a `contratos/`, `precondiciones/` y `estados-predefinidos/`, sin
extensión. Si se omiten, las precondiciones se derivan del contrato quitando `corregidos/` u
`originales/`, y los estados toman el mismo valor. Sin `-m` se usa `epa_chc_echidna`. Cada modo
escribe en `resultados/<contrato>_<modo>/`. `./correr.sh` sin argumentos lista los modos y las
variables de entorno.

Un benchmark completo (`azure`, `smartpulse`, `otros` o `todos`):
```
./experimentos.sh todos:epa_chc todos:states_chc
```
El inicio, el fin, la duración y el código de salida de cada contrato quedan en
`resultados/experimentos.log`.

Comparación con PASCo, a partir de la carpeta `results-by-contract` de su repositorio:
```
python3 comparador/comparar_todos.py <PASCo>/results-by-contract
```
Escribe un `.txt` por comparación en `comparador/comparaciones/` y la tabla resumen en
`comparador/RESUMEN.md`.


