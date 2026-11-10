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

Hace falta Python 3 y Graphviz instalado en el sistema (el comando `dot`). Los scripts de
preparación crean el ambiente virtual `ambiente/` con Echidna, Slither y `solc` 0.8.13, la
versión con la que se corrieron los experimentos.

**Linux.** `solc` busca `libz3.so.4.8`, pero Debian y Ubuntu instalan z3 como `libz3.so.4`
([parche de Debian](https://sources.debian.org/patches/z3/4.8.10-1/01-soname.patch/)), así que
hay que crear el enlace:
```
sudo apt install libz3-4 graphviz
sudo ln --symbolic -T /usr/lib/x86_64-linux-gnu/libz3.so.4 /usr/lib/x86_64-linux-gnu/libz3.so.4.8
./preparar-ambiente.sh
```
`preparar-ambiente.sh` descarga Echidna 2.2.1, instala Slither y selecciona `solc` 0.8.13 con
`solc-select`. Según la [documentación de SMTChecker](https://docs.soliditylang.org/en/latest/smtchecker.html),
z3 4.8.16 o posterior requiere `solc` 0.8.14 o posterior; en ese caso hay que cambiar la versión
en el script.

**macOS** (requiere Homebrew):
```
brew install graphviz
./preparar-ambiente-mac.sh
```
El script instala Echidna con Homebrew, las dependencias de Python y el binario oficial de `solc`
0.8.13 como `ambiente/bin/solc`.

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


