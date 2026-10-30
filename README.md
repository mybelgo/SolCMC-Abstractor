# Absractor EPA SolCMC Echidna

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

(En Ubuntu, parece haber un problema con las demostraciones de z3. (Pendiente a revisar))

### Preparar ambiente de trabajo
Con conexión a Internet, ejecutar:
```
./preparar-ambiente.sh
```
(Genera un ambiente virtual para: descargar Echidna, sus dependencias de Python, y configurar el compilador)

### Dependencias adicionales en macOS

#### Solidity Compiler (solc)
En macOS, si tienes problemas con solc-select (errores SSL como "certificate verify failed"), instala solc directamente con Homebrew y reemplaza el wrapper en el ambiente virtual:

```bash
# Instalar solc del sistema
brew install solidity

# Después de crear el ambiente virtual, reemplazar el wrapper problemático
source ambiente/bin/activate
mv ambiente/bin/solc ambiente/bin/solc-select-original

# Crear un wrapper que use el solc del sistema
cat > ambiente/bin/solc << 'EOF'
#!/bin/bash
# Wrapper to use system solc instead of solc-select
exec /opt/homebrew/bin/solc "$@"
EOF

chmod +x ambiente/bin/solc
```

#### GraphViz
Para generar los diagramas de estados, instala GraphViz:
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
Entrar al ambiente virtual:
```
source ambiente/bin/activate
```
y ejecutar el abstractor:

# NUEVO FORMATO
(Pendiente de completar)

## Uso

Correr uno o más modos sobre un contrato:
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
las variables `AISLAR`, `TIMEOUT`, `PARALELO` y `SUFIJO` (ver `scripts/correr-comun.sh`).

O corer directamente con flags
```
python3 programa/generar_abstraccion.py contratos/azure/corregidos/HelloBlockchain.sol resultados/ejemplo --generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica
```


