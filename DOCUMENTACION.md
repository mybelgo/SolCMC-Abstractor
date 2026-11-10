# Documentación — SolCMC-Abstractor (abstracciones EPA con SolCMC y Echidna)

## Índice

1. [¿Qué es este proyecto?](#qué-es-este-proyecto)
2. [Conceptos clave](#conceptos-clave)
3. [Arquitectura del proyecto](#arquitectura-del-proyecto)
4. [Estructura de archivos](#estructura-de-archivos)
5. [¿Cómo funciona? (Paso a paso)](#cómo-funciona-paso-a-paso)
6. [Modos de ejecución](#modos-de-ejecución)
7. [Guía de uso](#guía-de-uso)
8. [Archivos de salida](#archivos-de-salida)
9. [Ejemplo completo](#ejemplo-completo)

---

## ¿Qué es este proyecto?

Este repositorio implementa una herramienta de **generación automática de abstracciones EPA (Enabledness-Preserving Abstraction)** para smart contracts de Solidity.

**¿Qué significa eso en términos simples?** Dado un smart contract (un programa que corre en la blockchain de Ethereum), la herramienta:

1. Analiza qué funciones tiene el contrato y bajo qué condiciones se pueden ejecutar (precondiciones).
2. Genera un **grafo de estados abstractos** donde cada nodo representa una configuración del contrato (qué funciones están habilitadas y cuáles no) y cada arista representa la ejecución de una función que transiciona de un estado a otro.
3. Utiliza **verificación formal** (model checking con los motores CHC y BMC de SolCMC) y, opcionalmente, **fuzzing** (Echidna) para determinar qué transiciones son realmente posibles.

El resultado es un **diagrama de estados** (archivo `.dot` y `.pdf`) que visualiza todas las transiciones posibles del contrato, lo que es útil para auditoría de seguridad, comprensión del comportamiento del contrato, y verificación de propiedades.

### Herramientas de verificación utilizadas

| Herramienta | Código en `--motores` | Rol |
|---|---|---|
| **SolCMC, motor CHC** (`solc --model-checker-engine chc`) | `s` | Razona sobre los estados alcanzables desde el despliegue (Spacer/Z3). Confirma, descarta o deja sin decidir. Preciso cuando converge; puede agotar el timeout. |
| **SolCMC, motor BMC** (`solc --model-checker-engine bmc`) | `b` | Analiza cada función por separado desde un estado arbitrario. Rápido y completo para consultas de un paso, pero sobreaproxima los estados de partida (se corrige con invariantes). |
| **Echidna** (fuzzer) | `e` | Ejecuta secuencias de transacciones concretas. Solo puede **confirmar** transiciones (encontrando una ejecución); lo que no confirma queda sin decidir, nunca descartado. |

Los motores se combinan en cascada: cada uno recibe solo las consultas que el anterior dejó sin decidir (ver [Configuración de motores](#configuración-de-motores-de-verificación)).

---

## Conceptos clave

### EPA (Enabledness-Preserving Abstraction)
Una abstracción de un contrato donde los **estados** representan conjuntos de funciones habilitadas/deshabilitadas, y las **transiciones** representan la ejecución de funciones. En vez de rastrear cada variable concreta del contrato, se abstrae el estado a "¿qué funciones puedo llamar ahora?".

### Estado abstracto
Un estado definido por una **condición booleana** sobre las variables del contrato. Por ejemplo:
- `State == StateType.Active` (el contrato está en estado "Active")
- `address(this).balance > 0 && max_block > block_number` (tiene fondos y no venció el plazo)

### Transición
Una arista del grafo que dice: "estando en el estado A, si ejecuto la función F, puedo llegar al estado B". Se verifica formalmente si esto es posible, imposible, o indeterminado.

### Precondición
La condición que debe cumplirse para que una función pueda ejecutarse. Se extrae automáticamente de los `require(...)` al inicio de cada función del contrato, y se puede completar con **precondiciones externas** (archivo JSON en `precondiciones/`), por ejemplo para guardas escritas como `if (...) revert();`.

### Invariante
Una condición que el contrato cumple en todo estado alcanzable (clave `"invariante"` del JSON de precondiciones). Con `--usar-invariante` se conjuga en las precondiciones y en los estados, lo que le saca a BMC los estados de partida imposibles. Con `--verificar-invariante` se comprueba que sea inductivo (se establece en el constructor y lo preserva cada función).

---

## Arquitectura del proyecto

```
┌─────────────────────────────────────────────────────────┐
│                   Scripts de ejecución                   │
│  (correr.sh, experimentos.sh, scripts/correr-*.sh)      │
└────────────────────────┬────────────────────────────────┘
                         │ invoca
                         ▼
┌─────────────────────────────────────────────────────────┐
│            programa/generar_abstraccion.py               │
│            (Orquestador principal)                       │
│                                                         │
│  1. Prepara el contrato                                 │
│  2. Extrae funciones y precondiciones                   │
│  3. Genera estados candidatos                           │
│  4. Consulta transiciones (Echidna / CHC / BMC)         │
│  5. Genera el digrafo EPA                               │
└──────┬─────────────────┬────────────────────────────────┘
       │                 │
       ▼                 ▼
┌──────────────┐  ┌────────────────────────────┐
│ preparador_  │  │ consultador_transiciones.py │
│ contratos.py │  │                            │
│              │  │ - Genera archivos .sol con  │
│ - Convierte  │  │   funciones de consulta     │
│   constructor│  │ - Invoca solc (CHC / BMC)   │
│ - Agrega     │  │   y Echidna, en cascada     │
│   control    │  │ - Aísla consultas y las     │
│   temporal   │  │   corre en paralelo         │
│ - Extrae AST │  │ - Parsea resultados         │
│ - Obtiene    │  └────────────────────────────┘
│   funciones  │
└──────────────┘     ┌──────────────┐  ┌──────────────┐
                     │  tipos.py    │  │ utilidades.py│
                     │ Estado       │  │ nombres,     │
                     │ Función      │  │ carpetas,    │
                     │ Transición   │  │ subconjuntos │
                     └──────────────┘  └──────────────┘
```

---

## Estructura de archivos

```
abstractor-epa-solcmc-echidna/
│
├── programa/                          # Código Python principal
│   ├── generar_abstraccion.py         # Orquestador: genera la abstracción EPA
│   ├── preparador_contratos.py        # Preprocesa contratos Solidity
│   ├── consultador_transiciones.py    # Consulta transiciones vía CHC, BMC y Echidna
│   ├── tipos.py                       # Tipos de datos (Estado, Función, Transición)
│   └── utilidades.py                  # Nombres de archivo, carpetas de salida, subconjuntos
│
├── contratos/                         # Contratos Solidity de entrada
│   ├── azure/                         # Suite Azure Blockchain Workbench
│   │   ├── corregidos/                # Versiones corregidas (las que se comparan con PASCo)
│   │   └── originales/                # Versiones originales
│   ├── smartpulse/                    # Suite SmartPulse (corregidos/ y originales/)
│   └── Casino.sol, Lottery.sol,       # Contratos adicionales, sin contraparte en PASCo
│       Purchase.sol, Stack.sol
│
├── precondiciones/                    # Precondiciones externas e invariantes (JSON),
│                                      # misma estructura que contratos/
├── estados-predefinidos/              # Definiciones de estados abstractos (JSON),
│                                      # misma estructura que contratos/
│
├── resultados/                        # Carpeta de resultados generados
│   ├── azure/corregidos/              # <Contrato>_<modo>/ para Azure
│   ├── smartpulse/corregidos/         # <Contrato>_<modo>/ para SmartPulse
│   └── <Contrato>_<modo>/             # Contratos adicionales
│
├── comparador/                        # Carpeta con scripts de comparación
│   ├── comparaciones/                 # Un .txt por comparación contra PASCo
│   ├── RESUMEN.md                     # Tabla resumen de todas las comparaciones
│   ├── comparar_digrafos.py           # Compara dos grafos (.dot / .epa / .states)
│   └── comparar_todos.py              # Compara todos los resultados y regenera RESUMEN.md
│
├── ambiente/                          # Ambiente virtual Python + herramientas
│   └── bin/
│       ├── echidna                    # Fuzzer Echidna
│       ├── solc                       # Compilador Solidity 0.8.13 (con SMTChecker)
│       ├── slither                    # Analizador estático (dependencia de Echidna)
│       └── python3                    # Intérprete Python
│
├── correr.sh                         # Punto de entrada: ./correr.sh -m <modos> <contrato> [precondiciones] [estados]
├── experimentos.sh                   # Baterías: ./experimentos.sh <benchmark>:<modo> ...
├── scripts/
│   ├── correr-comun.sh               # Parte común (variables AISLAR / INVARIANTE / TIMEOUT / PARALELO / SUFIJO / ECHIDNA_*)
│   ├── correr-epa-chc.sh             # EPA con CHC (también sirve para _300, _secuencial, _sin_aislar)
│   ├── correr-epa-bmc.sh             # EPA con BMC
│   ├── correr-epa-chc-echidna.sh     # EPA con Echidna + CHC
│   ├── correr-epa-chc-explorativo.sh # EPA sin podas (línea de base)
│   ├── correr-states-chc.sh          # states con CHC
│   ├── correr-states-bmc.sh          # states con BMC
│   └── correr-states-chc-echidna.sh  # states con Echidna + CHC
├── preparar-ambiente.sh              # Prepara ambiente (Linux)
└── preparar-ambiente-mac.sh          # Prepara ambiente (macOS)
```

---

## ¿Cómo funciona? (Paso a paso)

### Paso 1: Preparación del contrato (`preparador_contratos.py`)

El contrato Solidity de entrada se **preprocesa** para hacerlo apto para el análisis:

1. **Conversión del constructor**: El `constructor()` se renombra a una función común `_constructor_()`. Se agrega una variable booleana `construido` y modificadores (`fue_construido`, `el_constructor`) para que:
   - `_constructor_()` solo pueda ejecutarse una vez (simula la deployment).
   - Todas las demás funciones requieran que el contrato ya haya sido "construido".

2. **Inicializaciones al constructor**: las inicializaciones en la declaración de variables de estado se mueven al `_constructor_()`, para que formen parte del estado inicial que ven las consultas.

3. **Valores por defecto (solo si se usa BMC)**: BMC parte de un estado arbitrario, incluso para el constructor. Se agrega `delete x;` en `el_constructor` para cada variable de estado mutable, así el constructor arranca con los valores por defecto que tendría en la cadena.

4. **Control temporal**: Si el contrato usa `block.number` o `block.timestamp`, estas se reemplazan por variables de estado (`block_number`, `block_timestamp`) y se agrega una función `_tiempo_(uint avance_numero, uint avance_tiempo)` que avanza ambas en una cantidad arbitraria positiva. Aparece en el grafo como la transición `tiempo`. Esto es necesario porque cada consulta es una sola transacción y el solver no ve pasar el tiempo entre transacciones.

5. **Extracción de funciones mutadoras**: Se compila el contrato con `solc --ast-compact-json` para obtener el AST (Árbol de Sintaxis Abstracta). Del AST se extraen:
   - Las funciones que modifican estado (no `view` ni `pure`).
   - Sus **precondiciones** (los `require(...)` al inicio de cada función), a las que se les suman las precondiciones externas de `precondiciones/<contrato>.json` si se pasa `--precondiciones`.
   - Sus parámetros y si son `payable`.

**Resultado**: Un archivo `contrato-preparado.sol` listo para ser consultado, y una lista de `Función` con nombre, precondición, parámetros, etc.

### Paso 2: Definición de estados candidatos

Según el modo de ejecución, los estados abstractos se definen de diferentes maneras:

- **Con estados predefinidos** (`--utilizar-estados-predefinidos`): Se leen de un archivo JSON que define manualmente los estados relevantes del contrato.
- **Sin estados predefinidos** (modos explorativo o EPA): Los estados se generan combinatoriamente como **estados de habilitación funcional**: para cada subconjunto de funciones, se crea un estado que representa "estas funciones están habilitadas y estas no", donde la condición es la conjunción de las precondiciones habilitadas y la negación de las deshabilitadas.

Opcionalmente se pueden aplicar optimizaciones:
- **Buscar estados inalcanzables** (`--buscar-estado-inalcanzable`): Elimina estados que nunca pueden ser alcanzados.
- **Buscar habilitación obligada** (`--buscar-habilitación-obligada`): Detecta funciones que siempre quedan habilitadas tras una transición.
- **Buscar habilitación impedida** (`--buscar-habilitación-impedida`): Detecta funciones que siempre quedan deshabilitadas.
- **Buscar precondición tautológica** (`--buscar-precondición-tautológica`): Detecta funciones sin precondición real (siempre habilitadas).

Estas optimizaciones **reducen drásticamente** la cantidad de consultas SMT necesarias al podar el espacio de estados.

- **Aislar consultas** (`--aislar-consultas`): Por defecto todas las `consulta_N` de un mismo origen/transición se agrupan en un único archivo `.sol` (ver Paso 3). El motor CHC infiere un único invariante de contrato para todas las funciones públicas del archivo, así que agregar más `consulta_N` puede degradar la precisión o el timeout de las demás consultas del mismo archivo, aunque no tengan relación lógica entre sí. Con este flag, cada consulta se compila y verifica en un archivo aparte (`...-q{i}.sol`, comentando las demás), a costa de una invocación de `solc` por consulta en vez de una por archivo. Aplica a CHC y BMC; Echidna siempre recibe el lote completo.
- **Consultas en paralelo** (`--paralelo N`, solo con `--aislar-consultas`): las consultas aisladas son independientes, así que se reparten entre `N` hilos, cada uno con su invocación de `solc`. El registro se escribe en el orden de las consultas, igual que en una corrida secuencial. No conviene pasar la cantidad de núcleos: el timeout de `solc` es en tiempo real y con la CPU saturada aparecen indecisiones espurias.

### Paso 3: Generación de consultas de transición

Para cada par `(estado_origen, estado_destino)` y cada función `F`, se genera una **consulta de transición** en forma de función Solidity:

```solidity
function consulta_0(/* parámetros de F */) consulta public {
    // (estado_A) ---F--> (estado_B)
    require(condición_estado_A);    // Partimos del estado A
    F(parámetros);                   // Ejecutamos la función F
    assert(!(condición_estado_B));   // ¿Es IMPOSIBLE llegar al estado B?
}
```

**La lógica clave**: Si el solver demuestra que el `assert` **puede ser violado** (es decir, la condición del estado B puede ser verdadera después de ejecutar F desde el estado A), entonces la transición **es posible**. Si el solver prueba que el assert **nunca se viola**, la transición **es imposible**.

Estas funciones de consulta se agregan al final del contrato preparado y se guardan como archivos `.sol` en la carpeta `consultas/`.

### Paso 4: Verificación (`consultador_transiciones.py`)

Las consultas se envían a los motores indicados en `--motores`, en orden. Cada motor recibe solo las consultas que el anterior dejó sin decidir. Por defecto: `--motores e 30 s 180` (Echidna y luego CHC).

#### Echidna (`e`)
```bash
echidna archivo_consulta.sol \
  --test-mode assertion --format text --shrink-limit 0 \
  --timeout 30 [--test-limit N]
```
- Cada línea `Test consulta_N ... falsified!` → la transición **existe** (confirmada con una ejecución concreta).
- Lo que no se falsifica queda **sin decidir**: el fuzzer no puede probar que una transición no existe.
- La campaña termina con lo primero que ocurra: se confirman todas las consultas, se llega al timeout o se llega a `testLimit` (50.000 secuencias por defecto en Echidna 2.2.6; se cambia con `--echidna-limite N`). En la práctica 50.000 secuencias tardan unos pocos segundos por lote, así que el timeout de 30 s casi nunca corta.
- No se fija semilla, así que las confirmaciones pueden variar entre corridas (no las aristas: Echidna nunca descarta).

#### SolCMC — CHC (`s`) y BMC (`b`)
```bash
solc archivo_consulta.sol \
  --model-checker-targets assert \
  --model-checker-engine chc \
  --model-checker-show-unproved \
  --model-checker-timeout 180000
```
(con `--model-checker-engine bmc` para BMC; el timeout se pasa en milisegundos).
- Si reporta **"Assertion violation happens here"** → la transición **existe** (confirmada).
- Si reporta **"Assertion violation might happen"** → resultado **incierto**.
- Si **no reporta nada** para esa consulta → la transición **no existe** (descartada).
- Si `solc` falla (error de compilación), todas las consultas del archivo quedan sin decidir y se registra la invocación.

### Paso 5: Construcción del grafo EPA

Con las respuestas de todas las consultas, se construye un **dígrafo dirigido**:

- **Nodos**: Cada estado abstracto alcanzable (incluyendo el estado especial `init` = contrato no construido).
- **Aristas**: Para cada transición confirmada o incierta, se agrega una arista etiquetada con el nombre de la función. Las transiciones inciertas se marcan con `[¿?]`.
- **Visualización**: Se genera un archivo `.dot` (Graphviz) y se renderiza a `.pdf`.

### Paso 6: Salida de resultados

Se guardan en la carpeta de resultados:
- El grafo EPA (`.dot` y `.pdf`)
- El contrato preparado (`.sol`)
- Un log detallado (`registro.txt`)
- El tiempo total de ejecución (`tiempo.txt`)
- Las consultas individuales (carpeta `consultas/`)

---

## Modos de ejecución

Todos los modos se lanzan con `./correr.sh -m <modo> [<modo> ...] <contrato> [precondiciones] [estados]`
(el tercer argumento solo lo usan los modos `states_*`; si se omite toma el valor de precondiciones).
Sin `-m`, corre `epa_chc_echidna`. Cada modo escribe en `resultados/<contrato>_<modo>/`.

| Modo EPA | Modo states | Qué corre |
|---|---|---|
| `epa_bmc` | `states_bmc` | BMC 180 s + invariante (si el JSON de precondiciones tiene `"invariante"`) |
| `epa_chc` | `states_chc` | CHC 180 s, consultas aisladas, 6 en paralelo |
| `epa_chc_300` | `states_chc_300` | ídem con 300 s |
| `epa_chc_secuencial` | `states_chc_secuencial` | ídem 180 s con `PARALELO=1` (control) |
| `epa_chc_sin_aislar` | `states_chc_sin_aislar` | CHC 180 s sin `--aislar-consultas` |
| `epa_chc_echidna` | `states_chc_echidna` | Echidna (30 s, 50.000 secuencias) y después CHC 180 s aislado en paralelo |
| `epa_chc_explorativo` | — | CHC 300 s, aislado en paralelo, **sin podas** (línea de base) |

- **Modos `epa_*`**: sin estados predefinidos. Los estados son conjuntos de funciones habilitadas y se descubren explorando desde `init`. Todos salvo `epa_chc_explorativo` usan las cuatro podas (estados inalcanzables, habilitación obligada e impedida, precondición tautológica).
- **Modos `states_*`**: usan un archivo JSON con **estados definidos manualmente** (p. ej. los valores de un `enum StateType`). Además de las podas, verifican:
  - **Completitud**: ¿los estados predefinidos cubren todos los estados concretos alcanzables? Si no, aparece el nodo `complemento`.
  - **Disjunción**: ¿son mutuamente excluyentes?
  - **Funciones impedidas**: para cada estado, qué funciones nunca pueden invocarse.
- **CHC vs BMC**: BMC es mucho más rápido y siempre decide las consultas de un paso, pero parte de estados arbitrarios y puede agregar aristas espurias (se corrigen con invariantes). CHC razona sobre estados alcanzables pero puede dejar transiciones sin decidir.

### Tabla comparativa

| Característica | `epa_chc_explorativo` | `epa_*` | `states_*` |
|---|:---:|:---:|:---:|
| Requiere estados predefinidos | No | No | Sí |
| Poda de inalcanzables | No | Sí | Sí |
| Habilitación obligada/impedida | No | Sí | Sí |
| Precondición tautológica | No | Sí | Sí |
| Funciones impedidas | No | No | Sí |
| Verificar completitud | No | No | Sí |
| Verificar disjunción | No | No | Sí |
| Exploración | Desde `init` | Desde `init` | Todos a todos |

### Variables de entorno de los scripts

Se respetan salvo que el modo las fije (p. ej. `epa_chc_300` fija `TIMEOUT` y `SUFIJO`):

| Variable | Efecto | Default |
|---|---|---|
| `AISLAR=0` | corre sin `--aislar-consultas` (carpeta `..._sin_aislar` si no hay `SUFIJO`) | 1 |
| `INVARIANTE=0\|1` | pasa o no `--usar-invariante` | 1 en BMC, 0 en CHC |
| `TIMEOUT=N` | segundos de CHC/BMC por consulta | 180 |
| `PARALELO=N` | consultas aisladas en simultáneo | 6 |
| `SUFIJO=_x` | sufijo extra de la carpeta de resultados | — |
| `ECHIDNA_LIMITE=N` | secuencias de transacciones por campaña de Echidna; agrega `_limiteN` a la carpeta (modos `*_echidna`) | default de Echidna (50.000) |
| `ECHIDNA_TIMEOUT=N` | segundos por campaña de Echidna (modos `*_echidna`) | 30 |

---

## Guía de uso

### Requisitos previos

- **Python 3.x**
- **Z3** (solver SMT) — se requiere `libz3.so.4.8` (Linux) o la versión de Homebrew (macOS)
- **Graphviz** (para renderizar los grafos)
- **Echidna** (solo para los modos `*_echidna`; los scripts de preparación lo instalan junto con Slither)

### Paso 1: Preparar el ambiente

**En Linux:**
```bash
# Instalar z3 y crear enlace simbólico
sudo apt install libz3-4
sudo ln --symbolic -T /usr/lib/x86_64-linux-gnu/libz3.so.4 /usr/lib/x86_64-linux-gnu/libz3.so.4.8

# Preparar ambiente virtual con herramientas
./preparar-ambiente.sh
```

**En macOS:**
```bash
brew install graphviz solidity
./preparar-ambiente-mac.sh
```

### Paso 2: Activar el ambiente virtual

```bash
source ambiente/bin/activate
```

### Paso 3: Ejecutar el análisis

**Opción A — Analizar un contrato individual:**
```bash
# Modo EPA CHC (recomendado para empezar)
./correr.sh -m epa_chc azure/corregidos/HelloBlockchain

# Modo con estados predefinidos
./correr.sh -m states_chc azure/corregidos/HelloBlockchain azure/HelloBlockchain

# Varios modos de una vez
./correr.sh -m epa_chc states_chc epa_chc_echidna azure/corregidos/HelloBlockchain

# BMC con invariante (Stack.json tiene "invariante")
./correr.sh -m epa_bmc Stack

# Echidna con otro presupuesto de fuzzing
ECHIDNA_LIMITE=100000 ./correr.sh -m epa_chc_echidna Lottery

# Modo explorativo
./correr.sh -m epa_chc_explorativo azure/corregidos/HelloBlockchain
```

> **Nota**: La ruta del contrato es relativa a la carpeta `contratos/` y sin extensión `.sol`. El segundo argumento (precondiciones) es relativo a `precondiciones/` y el tercero (estados, solo modos `states_*`) a `estados-predefinidos/`, ambos sin extensión `.json`. Si se omiten se derivan del contrato: `azure/corregidos/HelloBlockchain` usa `azure/HelloBlockchain` para los dos.

**Opción B — Ejecutar todos los experimentos:**
```bash
# <benchmark>:<modo>, tantos como se quiera; benchmark = azure | smartpulse | otros | todos
./experimentos.sh otros:epa_chc otros:states_chc
./experimentos.sh todos:epa_chc_echidna
```

Cada contrato deja inicio, fin, duración y código de salida en `resultados/experimentos.log`. Si un contrato falla se continúa con el siguiente.

**Opción C — Comparar con PASCo:**
```bash
python3 comparador/comparar_todos.py ~/projects/PASCo/results-by-contract   # regenera comparador/RESUMEN.md y un .txt por corrida
python3 comparador/comparar_digrafos.py A.dot B.epa
```

### Paso 4: Revisar resultados

Los resultados se guardan en `resultados/<ruta_contrato>_<modo>/`:

```bash
# Ver el grafo EPA generado
open resultados/azure/corregidos/HelloBlockchain_epa_chc/abstraccion.dot.pdf

# Ver el log de ejecución
cat resultados/azure/corregidos/HelloBlockchain_epa_chc/registro.txt

# Ver el tiempo total
cat resultados/azure/corregidos/HelloBlockchain_epa_chc/tiempo.txt
```

---

## Archivos de salida

Cada ejecución genera una carpeta con los siguientes archivos:

| Archivo | Descripción |
|---|---|
| `abstraccion.dot` | Grafo EPA en formato Graphviz DOT. |
| `abstraccion.dot.pdf` | Visualización PDF del grafo. |
| `contrato-preparado.sol` | Contrato preprocesado (constructor convertido, variables temporales, etc.). |
| `registro.txt` | Log detallado: configuración, funciones encontradas, precondiciones, cada consulta realizada con el motor que la decidió, confirmaciones/descartes/indecisiones y tiempo de cada lote. |
| `tiempo.txt` | Tiempo total de ejecución en segundos. |
| `consultas/` | Subcarpeta con archivos `.sol` de cada consulta enviada a los solvers. Útil para depuración. |

### Formato del grafo

En el grafo EPA resultante:
- **Nodos**: Representan estados abstractos. El nodo `init` es el estado previo a la construcción del contrato.
- **Aristas**: Etiquetadas con los nombres de las funciones que causan la transición. Las etiquetas entre el mismo par de estados se agrupan; `_constructor_` se muestra como `constructor` y `_tiempo_` como `tiempo`.
  - Sin marca: transición **confirmada** (contraejemplo de SolCMC o ejecución de Echidna).
  - Con `[¿?]`: transición **incierta** (no se pudo probar ni refutar). Se conserva para que la abstracción siga siendo una sobreaproximación.
- **Nodo `complemento`** (solo `states_*`): aparece si la completitud no se pudo probar, es decir, si puede haber estados concretos que no caen en ningún estado predefinido.

---

## Ejemplo completo

### Contrato: `HelloBlockchain` (Azure)

**1. Contrato de entrada** (`contratos/azure/corregidos/HelloBlockchain.sol`):
Un contrato simple con dos estados (`Request`, `Respond`) y funciones para enviar solicitudes y respuestas.

**2. Estados predefinidos** (`estados-predefinidos/azure/HelloBlockchain.json`):
```json
[
    {"nombre": "Request", "condicion": "State == StateType.Request"},
    {"nombre": "Respond", "condicion": "State == StateType.Respond"}
]
```

**3. Ejecución:**
```bash
./correr.sh -m states_chc azure/corregidos/HelloBlockchain azure/HelloBlockchain
```

**4. Resultado esperado** — un grafo con:
- Nodo `init` (contrato no construido)
- Nodo `Request` (esperando solicitud)
- Nodo `Respond` (esperando respuesta)
- Aristas: `init --constructor--> Request`, `Request --SendRequest--> Request`, `Request --SendResponse--> Respond`, etc.

**5. Consultar el resultado:**
```bash
open resultados/azure/corregidos/HelloBlockchain_states_chc/abstraccion.dot.pdf
```

---

## Detalles técnicos adicionales

### Configuración de motores de verificación

Por defecto: `motores = [('e', 30), ('s', 180)]`, es decir, Echidna 30 s y después CHC 180 s.

Se configura con `--motores` seguido de pares `<motor> <timeout-en-segundos>`, que se aplican en cascada:
- `s` = SolCMC con motor CHC
- `b` = SolCMC con motor BMC
- `e` = Echidna (fuzzing; solo confirma)

Ejemplos:
```
--motores s 180          # solo CHC
--motores b 180          # solo BMC
--motores e 30 s 180     # Echidna y después CHC con lo que quedó sin decidir (default)
--motores s 180 b 180    # CHC y después BMC con lo que quedó sin decidir
```

### Flags de `generar_abstraccion.py`

```
python3 programa/generar_abstraccion.py <contrato.sol> <dir_salida> [<estados.json>] [flags]
```

| Flag | Efecto |
|---|---|
| `--generación-explorativa` | descubre los estados explorando desde `init` |
| `--buscar-estado-inalcanzable` | poda estados insatisfacibles o inalcanzables |
| `--buscar-habilitación-obligada` / `--buscar-habilitación-impedida` | detecta funciones siempre habilitadas / deshabilitadas tras una transición |
| `--buscar-precondición-tautológica` | detecta funciones siempre habilitadas |
| `--utilizar-estados-predefinidos` | usa los estados del JSON (tercer argumento) |
| `--buscar-funciones-impedidas`, `--verificar-estados-disjuntos`, `--verificar-estados-completos` | verificaciones del modo states |
| `--precondiciones <archivo.json>` | precondiciones externas por función e invariante |
| `--usar-invariante`, `--verificar-invariante` | usa el invariante del JSON / verifica que sea inductivo |
| `--motores <m> <s> ...` | motores en cascada (ver arriba) |
| `--aislar-consultas` | una invocación de `solc` por consulta (CHC/BMC) |
| `--paralelo N` | consultas aisladas en simultáneo |
| `--echidna-limite N` | secuencias de transacciones por campaña de Echidna (`--test-limit`) |
| `--guardar-ast` | guarda el AST del contrato preparado |

### Complejidad

La cantidad de consultas crece con:
- El número de funciones del contrato (afecta la cantidad de estados y transiciones posibles).
- El modo de ejecución (con podas < explorativo < combinatorio completo).
- La complejidad de las precondiciones (afecta el tiempo por consulta).

Las optimizaciones (poda de inalcanzables, habilitaciones fijas, etc.) reducen significativamente el número de consultas, haciendo viable el análisis de contratos con varias funciones. En contratos de 2–3 funciones, en cambio, cuestan más de lo que ahorran.

### Limitaciones conocidas

- **Llamadas externas**: SolCMC asume reentrada y pierde lo que sabe del estado; produce estados y aristas espurios (EPXCrowdsale, ValidatorAuction).
- **Sumas sobre mappings**: no se pueden expresar, así que quedan estados imposibles (CrowdfundingT).
- **Ciclos, `keccak256` y aritmética no lineal**: CHC suele responder "might happen" (`[¿?]`), a veces en segundos y sin agotar el timeout.
- **Parámetros en la negación de precondiciones**: la deshabilitación se codifica con un valor existencial del parámetro, no con un ∀.

