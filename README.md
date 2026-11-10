# SolCMC-Abstractor

## Antes de ejecutar

### Agregar enlaces a librería de z3
(Instalar la librería en caso de no ya tenerla)
```
apt install libz3-4
```

(https://docs.soliditylang.org/en/latest/smtchecker.html)
> If you are using z3 >=4.8.16 please use solc >=0.8.14, and conversely, only use older z3 with older solc releases.

En Debian, Ubuntu y posiblemente otros, se configura libz3.so.4, pero no libz3.so.4.x
```
ls /usr/lib/x86_64-linux-gnu/libz3.so*
```
(https://sources.debian.org/patches/z3/4.8.10-1/01-soname.patch/)
Las calles rumorean que por inestabilidad o incompatibilidad entre versiones, al z3 no respetar el versionado.

Es necesario crear el enlace para que el compilador solc pueda encontrar a libz3.
```
sudo ln --symbolic -T /usr/lib/x86_64-linux-gnu/libz3.so.4 /usr/lib/x86_64-linux-gnu/libz3.so.4.8
```
Notar que en caso de tener una versión de z3 >=4.8.16, se debe cambiar "solc-select" en "./preparar-ambiente.sh" de "0.8.13" a "0.8.14" (o "latest").

### Preparar ambiente de trabajo
Con conexión a Internet, ejecutar:
```
./preparar-ambiente.sh
```
(Genera un ambiente virtual para: descargar Echidna, sus dependencias de Python, y configurar el compilador)

### macOS
En macOS usar en cambio:
```bash
./preparar-ambiente-mac.sh
```
Crea el ambiente virtual, instala Echidna con Homebrew (y lo enlaza en `ambiente/bin`), instala las
dependencias de Python y descarga el binario de `solc` 0.8.13, enlazado como `ambiente/bin/solc`.
Los experimentos se corrieron con esa versión.

Para generar los diagramas hace falta GraphViz:
```bash
brew install graphviz
```

## Para ejecutar todo
```
./experimentos.sh <benchmark>:<modo> [...]
# p.ej.
./experimentos.sh otros:epa_chc otros:states_chc todos:epa_chc_echidna
```
`benchmark` es `azure`, `smartpulse`, `otros` o `todos`; `modo` es cualquiera de los de `./correr.sh`
(ver abajo). Cada contrato deja inicio, fin y duración en `resultados/experimentos.log`, y si uno
falla se sigue con el siguiente.

## Para ejecutar objetivos individuales

Correr uno o más modos sobre un contrato (los scripts activan el ambiente virtual solos):
```
./correr.sh -m epa_chc states_chc azure/corregidos/HelloBlockchain
./correr.sh -m epa_bmc epa_chc epa_chc_echidna Stack Stack
./correr.sh -m states_chc Stack Stack Stack
./correr.sh Casino            # sin -m: epa_chc_echidna
```
Argumentos posicionales: `<contrato> [<precondiciones>] [<estados>]`, relativos a `contratos/`,
`precondiciones/` y `estados-predefinidos/` y sin extensión. El tercero solo lo usan los modos
`states_*`. Si se omiten, precondiciones se deriva del contrato quitando `corregidos/` u
`originales/`, y estados toma el valor de precondiciones.

Modos: `epa_bmc`, `states_bmc`, `epa_chc`, `states_chc`, `epa_chc_300`, `states_chc_300`,
`epa_chc_secuencial`, `states_chc_secuencial`, `epa_chc_sin_aislar`, `states_chc_sin_aislar`,
`epa_chc_echidna`, `states_chc_echidna`, `epa_chc_explorativo`. Cada uno escribe en
`resultados/<contrato>_<modo>`. Los scripts por modo viven en `scripts/` y se parametrizan con
las variables `AISLAR`, `INVARIANTE`, `TIMEOUT`, `PARALELO` y `SUFIJO` (ver `scripts/correr-comun.sh`).
En los modos `*_echidna`, `ECHIDNA_LIMITE=N` fija las secuencias de transacciones por campaña de
Echidna (`--echidna-limite N`, carpeta `..._limiteN`) y `ECHIDNA_TIMEOUT=N` sus segundos (default 30);
Echidna corta en lo primero que se cumpla.
Por ejemplo:
```
INVARIANTE=0 SUFIJO=_sin_invariante ./correr.sh -m epa_bmc Stack
ECHIDNA_LIMITE=100000 ECHIDNA_TIMEOUT=600 ./correr.sh -m epa_chc_echidna Lottery
```

O correr directamente con flags, dentro del ambiente virtual (`source ambiente/bin/activate`):
```
python3 programa/generar_abstraccion.py contratos/azure/corregidos/HelloBlockchain.sol resultados/ejemplo --generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica --aislar-consultas --paralelo 6 --motores s 180
```
La lista completa de flags (motores, invariantes, precondiciones externas, etc.) está en
[DOCUMENTACION.md](DOCUMENTACION.md).

## Comparar con PASCo
```
python3 ./comparador/comparar_todos.py <ruta a PASCo>/results-by-contract
```
Compara cada resultado de `resultados/` contra la abstracción de PASCo correspondiente (el
argumento es la carpeta `results-by-contract` del repositorio de PASCo) y escribe un `.txt` por
comparación en `comparador/comparaciones/`, junto con el resumen `comparador/RESUMEN.md`
(veredicto y tiempo por contrato y variante).


