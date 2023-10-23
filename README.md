# Absractor EPA SolCMC Echidna

Muy breve síntesis del estado actual de la herramienta en la [bitácora más reciente](bitacoras-varias/3_octubre-23.md).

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


## Para ejecutar todo
```
./correr-todo-y-abrir-resultados.sh
```
(Corre el abstractor contra los (actualmente 6) contratos de ejemplo, narrando la exploración, y va abriendo los diagramas a medida que los obtiene.)

## Para ejecutar objetivos individuales
Entrar al ambiente virtual:
```
source ambiente/bin/activate
```
y ejecutar el abstractor:
```
python3 programa/generar_abstraccion.py contratos/2_HelloBlockchain.sol resultados/ejemplo
```
o bien (para utilizar estados manuales):
```
python3 programa/generar_abstraccion.py contratos/2_HelloBlockchainFixed.sol resultados/ejemplo --estados-manuales estados-manuales/2_HelloBlockchainFixed.json
```
