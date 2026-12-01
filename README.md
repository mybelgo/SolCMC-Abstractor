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

Hace falta Python 3 y, en macOS, Homebrew si hay que instalar Graphviz:
```
./preparar-ambiente.sh
```
En Linux, si faltan Graphviz (el comando `dot`), `curl` o el módulo `venv` de Python, el script
los instala con `apt-get` (pide `sudo`; si no está disponible, hay que instalarlos manualmente).
En macOS instala Graphviz con Homebrew; `curl` y Python con `venv` deben estar disponibles.
Después crea el ambiente virtual `ambiente/` con Slither y los binarios oficiales de `solc`
0.8.23 y Echidna 2.4.0 para el sistema (Linux x86_64 o macOS). Las versiones están fijadas al
principio del script.

En macOS, `solc` 0.8.23 trae z3 4.12.1 integrado (el binario es x86_64 y en Apple Silicon corre
con Rosetta 2). En Linux, `solc` carga z3 como biblioteca (`libz3.so.4.12`): el script instala el
paquete `z3-solver` 4.12.1 y la enlaza en `ambiente/lib`.

## Uso

Los scripts activan el ambiente virtual por su cuenta.

Un contrato, en uno o más modos:
```
./correr.sh -m <modo> [<modo> ...] <contrato> [<precondiciones>] [<estados>]

./correr.sh -m epa_chc states_chc azure/pasco/HelloBlockchain
./correr.sh -m epa_bmc Stack
ECHIDNA_LIMITE=1000 ./correr.sh -m epa_chc_echidna Lottery
ECHIDNA_SEMILLA=7 ./correr.sh -m epa_chc_echidna Lottery
BMC_ITERACIONES_CICLOS=5 ./correr.sh -m epa_bmc Stack
```
Las rutas son relativas a `contratos/`, `precondiciones/` y `estados-predefinidos/`, sin
extensión. Si se omiten, las precondiciones se derivan del contrato quitando `pasco/`,
`adaptados/` u `originales/`, y los estados toman el mismo valor. Sin `-m` se usa `epa_chc_echidna`. Cada modo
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
Solo toma las corridas de `pasco/` en Azure y SmartPulse, y las corridas en la raíz (Otros);
ignora las demás subcarpetas, como `adaptados/` y `originales/`. Escribe un `.txt` por comparación
en `comparador/comparaciones/` y genera `comparador/RESUMEN.md` con tablas de tiempos, transiciones
sin decidir, diferencias de estados y transiciones respecto de PASCo, y rondas y consultas.


