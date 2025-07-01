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
./experimentos.sh
```
(Editar condiciones del los if para seleccionar el experimento)

#### Manejo de consultas SMT lentas

Algunas consultas SMT pueden tardar mucho tiempo o colgarse. Para esto se creó `experimentos-robusto.sh` que incluye:

- **Timeout automático**: Limita cada análisis a 5 minutos
- **Mejor logging**: Muestra progreso y resultados de cada contrato
- **Manejo de errores**: Continúa con el siguiente contrato si uno falla

```bash
# Usar el script robusto en lugar del original
./experimentos-robusto.sh
```


## Para ejecutar objetivos individuales
Entrar al ambiente virtual:
```
source ambiente/bin/activate
```
y ejecutar el abstractor:

# NUEVO FORMATO
(Pendiente de completar)

## Uso

Correr desde los scripts:
```
./correr-optimizando.sh azure/corregidos/HelloBlockchain
```
Ver experimentos.sh

O corer directamente con flags
```
python3 programa/generar_abstraccion.py contratos/azure/corregidos/HelloBlockchain.sol resultados/ejemplo --generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada --buscar-habilitación-impedida --buscar-precondición-tautológica
```


