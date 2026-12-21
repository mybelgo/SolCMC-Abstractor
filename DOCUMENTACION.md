# Documentación técnica — SolCMC-Abstractor

La instalación y el uso básico están en el [README](README.md). Este documento describe cómo se
construye la abstracción, los modos de ejecución, la configuración, los archivos de entrada y
salida, y cómo reproducir los experimentos.

1. [Conceptos](#1-conceptos)
2. [Componentes](#2-componentes)
3. [Funcionamiento](#3-funcionamiento)
4. [Modos de ejecución](#4-modos-de-ejecución)
5. [Referencia de `generar_abstraccion.py`](#5-referencia-de-generar_abstraccionpy)
6. [Archivos de salida](#6-archivos-de-salida)
7. [Comparación con PASCo](#7-comparación-con-pasco)
8. [Reproducción de los experimentos](#8-reproducción-de-los-experimentos)
9. [Limitaciones conocidas](#9-limitaciones-conocidas)

## 1. Conceptos

**EPA.** Una *Enabledness-Preserving Abstraction* agrupa los estados concretos de un contrato
según qué funciones están habilitadas, es decir, cuáles pueden invocarse sin que fallen sus
precondiciones. Cada estado abstracto es un conjunto de funciones habilitadas y cada arista es la
ejecución de una función. El modo `states` usa la misma construcción con estados definidos por
el usuario.

**Estado abstracto.** Un nombre y una condición Solidity sobre las variables del contrato, por
ejemplo `State == StateType.Active`. En una EPA la condición es la conjunción de las
precondiciones de las funciones habilitadas y la negación de las de las demás. El estado `init`
(`!construido`) representa el contrato antes del despliegue.

**Precondición.** Condición de habilitación de una función. Se extrae de los `require` iniciales
de la función y puede completarse con precondiciones externas, por ejemplo para guardas escritas
como `if (...) revert();` (sección 3.1).

**Invariante.** Propiedad que vale en todo estado alcanzable, provista en el JSON de
precondiciones. Restringe los estados de partida que considera BMC, que de otro modo son
arbitrarios.

**Consulta.** Cada transición candidata `(A) --f--> (B)` se codifica como una función Solidity
que asume `A`, invoca `f` y afirma `¬B`. Si un motor encuentra una violación de la aserción, la
transición queda **confirmada**; si prueba que no hay violación, queda **descartada**; si no
logra ninguna de las dos cosas, queda **sin decidir**. Las transiciones sin decidir se conservan
en el grafo, marcadas con `[¿?]`, para que la abstracción siga siendo una sobreaproximación.

## 2. Componentes

| Archivo | Rol |
|---|---|
| `programa/generar_abstraccion.py` | Punto de entrada. Procesa los flags, genera los estados candidatos, explora las transiciones y dibuja el grafo. |
| `programa/preparador_contratos.py` | Instrumenta el contrato y extrae del AST de `solc` las funciones mutadoras y sus precondiciones. |
| `programa/consultador_transiciones.py` | Genera los archivos de consultas, invoca los motores en cascada e interpreta su salida. |
| `programa/tipos.py`, `programa/utilidades.py` | Tipos `Estado`, `Función` y `Transición`, y funciones auxiliares. |
| `programa/aislar_consulta.py` | Herramienta de depuración: deja activas solo algunas `consulta_N` de un archivo de consultas y, opcionalmente, corre `solc` sobre el resultado. |
| `comparador/comparar_digrafos.py` | Compara dos grafos (`.dot`, `.epa` o `.states`). |
| `comparador/comparar_todos.py` | Compara todos los resultados con PASCo y genera `comparador/RESUMEN.md`. |
| `correr.sh`, `experimentos.sh`, `scripts/` | Ejecución por contrato o por benchmark (sección 4). |

| Carpeta | Contenido |
|---|---|
| `contratos/` | Contratos de entrada: `azure/` y `smartpulse/`, cada uno con `pasco/` (la versión adaptada para compilar con este programa, la que usan los experimentos por defecto; nombres y contenido según el repositorio de [PASCo](https://github.com/j-godoy/PASCo)), `adaptados/` (el contrato de `originales/` con los cambios mínimos para compilar con la versión de `solc` de este programa, sin otras correcciones) y `originales/` (copia exacta de la fuente oficial del benchmark, solo de referencia), y los contratos adicionales `Casino`, `Lottery`, `Purchase` y `Stack` en la raíz. |
| `precondiciones/` | Un JSON de precondiciones externas por contrato, con la misma organización que `contratos/` pero sin `pasco/`, `adaptados/` ni `originales/`. |
| `estados-predefinidos/` | Un JSON de estados por contrato para los modos `states`, organizado igual que `precondiciones/`. |
| `resultados/` | Una carpeta por contrato y modo (sección 6). |

## 3. Funcionamiento

### 3.1 Preparación del contrato

Se instrumenta el último contrato del archivo y el resultado se guarda como
`contrato-preparado.sol`:

- El constructor, explícito o implícito, pasa a ser la función pública `_constructor_`. La
  variable `construido` y los modificadores `el_constructor` y `fue_construido` garantizan que se
  ejecute una sola vez y antes que cualquier otra función. Las inicializaciones de variables de
  estado se mueven a su cuerpo, y las funciones fallback sin nombre de versiones viejas de
  Solidity se convierten a `receive`/`fallback`.
- Si algún motor es BMC, `el_constructor` reinicia con `delete` las variables de estado mutables
  sin inicializador (salvo los mappings), porque BMC no asume que el storage previo al despliegue
  esté en cero.
- Si el contrato usa `block.number` o `block.timestamp`, se reemplazan por variables de estado y
  se agrega `_tiempo_(avance_numero, avance_tiempo)`, que las incrementa en cantidades positivas
  arbitrarias. Cada consulta es una sola transacción, así que esta función es la única forma de
  que avance el tiempo. En el grafo aparece como `tiempo`.

Del AST (`solc --ast-compact-json`) se toman las funciones `public` o `external` que no son
`view` ni `pure`, incluidas las heredadas (ante un override gana el más derivado) y excluidas
`receive` y `fallback`. La precondición de cada una es la conjunción de sus `require` iniciales,
con dos excepciones: se descartan las guardas que solo referencian parámetros de la función, y
en las que mencionan `msg.value`, `msg.sender` o `address(this).balance` se descartan esos
términos de la conjunción. En
ambos casos la habilitación cuantifica existencialmente esos valores, y negar la guarda
produciría estados "deshabilitados" espurios. Si no queda ninguna guarda, la precondición es
`true || true`, porque `true` sola hace fallar el análisis de Slither que usa Echidna. Las
precondiciones externas se conjugan con las extraídas.

### 3.2 Estados candidatos y exploración

Con estados predefinidos, los candidatos son los del JSON. Sin ellos, son **estados de
habilitación funcional**, uno por cada subconjunto de funciones habilitadas. Cada uno lleva los
parámetros de las funciones involucradas, que en las consultas quedan como argumentos libres.

Con `--generación-explorativa`, la exploración parte de `init`, cuya única transición es el
constructor. Desde cada estado alcanzado se consultan las transiciones por las funciones que no
están impedidas en él, más `_tiempo_`, y se encolan los destinos confirmados o sin decidir. Con
`--descartar-inciertas` solo se encolan los confirmados, como con un oráculo que solo puede
confirmar (por ejemplo, Echidna solo, que de otro modo encolaría casi todos los candidatos). Sin
`--generación-explorativa`, todos los candidatos se toman como estados de partida y las consultas
se resuelven en un único lote.

Sin estados predefinidos, las siguientes podas reducen la cantidad de consultas (en contratos con
pocas funciones cuestan más de lo que ahorran):

- `--buscar-estado-inalcanzable` descarta los candidatos que el motor prueba que ningún estado
  alcanzable satisface.
- `--buscar-habilitación-impedida` y `--buscar-habilitación-obligada` determinan, para cada
  estado de partida y función, qué funciones quedan siempre deshabilitadas o siempre habilitadas
  después de ejecutarla, y solo generan los destinos compatibles.
- `--buscar-precondición-tautológica` considera siempre habilitadas a las funciones cuya
  precondición final es vacía (`true || true`).

Con estados predefinidos (modos `states`) se hacen en cambio tres verificaciones:

- `--verificar-estados-completos` consulta si existe un estado alcanzable que no satisface ningún
  estado predefinido. Si no puede descartarse, se agrega el estado `complemento`.
- `--verificar-estados-disjuntos` consulta si algún estado satisface más de un estado
  predefinido. Si es así, la ejecución termina.
- `--buscar-funciones-impedidas` descarta, para cada estado de partida, las funciones cuya
  precondición no puede cumplirse en él.

Con `--usar-invariante`, el invariante se conjuga con las precondiciones externas de las
funciones que figuran en el JSON y con cada estado predefinido, y reemplaza a `true` como estado
de partida en la búsqueda de estados inalcanzables y en la verificación de completitud.
`--verificar-invariante` comprueba que el constructor lo establezca y que cada función lo
preserve, informa el resultado en el registro y termina sin construir la abstracción.

### 3.3 Consultas

Las consultas de un lote se agregan al final del contrato preparado:

```solidity
function consulta_0(<parámetros>) consulta public {
    // (A) ---f--> (B)
    require(<condición de A>);
    f(<argumentos>);
    assert(!(<condición de B>));  // Consulta 0
}
```

Las podas y las verificaciones usan consultas sin llamada a función. La consulta es `payable` si
`f` lo es o si alguna de las condiciones menciona `msg.value`. Los parámetros del estado de
llegada que coinciden con los de `f` se renombran con el sufijo `_destino` para que no se
identifiquen con los argumentos de la llamada. El modificador `consulta` permite ejecutar una
sola consulta por instancia del contrato. Cada lote se guarda en
`consultas/<lote>-<i>-<motor>.sol`, donde `i` es la posición del motor en la cascada (con
`--aislar-consultas`, en `consultas/<lote>.sol`, ver 3.4). La carpeta `consultas/` se borra al
terminar, salvo con `--debug`.

### 3.4 Motores

Los motores de `--motores` se aplican en cascada: cada uno recibe solo las consultas que los
anteriores dejaron sin decidir. Por defecto se usa `s 180`. Se puede generar una cadena de motores,
por ejemplo anteponiendo Echidna (`e 5000 s 180`). El número de cada motor es su presupuesto:
segundos por consulta para CHC y BMC, transacciones por consulta para Echidna.

| Código | Motor | Puede |
|---|---|---|
| `s` | SolCMC, motor CHC | confirmar, descartar o dejar sin decidir |
| `b` | SolCMC, motor BMC | confirmar, descartar o dejar sin decidir |
| `e` | Echidna | confirmar o dejar sin decidir |

CHC razona sobre los estados alcanzables desde el despliegue sintetizando invariantes inductivos
(Spacer, de Z3). Es preciso cuando converge, pero puede agotar el timeout o responder "might
happen". BMC analiza cada consulta desde un estado arbitrario que solo cumple el `require`: en
consultas de un paso es rápido y suele decidirlas todas, pero puede confirmar transiciones desde
estados inalcanzables, que el invariante permite descartar.

SolCMC se invoca como
`solc <archivo> --model-checker-targets assert --model-checker-engine {chc|bmc} --model-checker-show-unproved --model-checker-timeout <ms>`.
Con BMC se agrega `--model-checker-bmc-loop-iterations 1` (constante `BMC_ITERACIONES_CICLOS` de
`consultador_transiciones.py`, configurable con `--b-iteraciones-ciclos`): por defecto BMC recorre cada ciclo una sola vez y descarta sin
aviso las transiciones que requieren más iteraciones.
Un aviso "Assertion violation happens here" confirma la consulta, "might happen" la deja sin
decidir y la ausencia de aviso la descarta. Si `solc` falla, todas las consultas del archivo
quedan sin decidir y la invocación se registra.

Echidna se invoca como
`echidna <archivo> --test-mode assertion --format text --shrink-limit 0 --seed <semilla> --test-limit <T>`,
desde un directorio propio dentro de `consultas/`, borrado al terminar (Echidna escribe
`crytic-export/` en el directorio de trabajo).
Cada `consulta_N` falsificada se confirma y el resto queda sin decidir. El presupuesto
`--motores e <N>` es el `--test-limit` (`T = N`) de cada invocación. La campaña termina al
confirmar todas las consultas o al llegar a `T` transacciones; no tiene límite de tiempo, porque
Echidna no acepta `--seed` junto con `--timeout`. Con la semilla fija (la constante
`ECHIDNA_SEMILLA` de `consultador_transiciones.py`, configurable con `--e-semilla`) Echidna confirma las mismas consultas en cada
corrida. Las que no confirma pasan al motor siguiente.

`--test-limit` cuenta **transacciones**, no secuencias. Echidna arma secuencias de
hasta 100 transacciones (`--seq-len`, que no se cambia), así que el presupuesto por defecto de
5000 transacciones equivale a unas 50 secuencias por consulta, y 50000, a unas 500.

Sin `--aislar-consultas`, Echidna recibe el lote completo y reparte las `N` transacciones entre las
funciones del lote al azar, así que el presupuesto de cada consulta es menor cuanto mayor es el
lote. Con `--aislar-consultas`, cada invocación tiene una sola consulta y `N` es su presupuesto.

Con `--aislar-consultas`, cada consulta recorre la cascada de motores por su cuenta: se escribe en
un archivo aparte (`...-q<i>-<motor>.sol`, con las demás consultas comentadas y borrado al
terminar), se la prueba con el primer motor y, si este no la decide, con el siguiente. CHC infiere un único invariante para todas las
funciones públicas del archivo, así que agrupar consultas no relacionadas puede degradar su
precisión o provocar timeouts; con Echidna, el presupuesto de cada consulta deja de repartirse con
las del lote. `--paralelo N` procesa hasta `N` consultas en simultáneo. El registro conserva el
orden de las consultas. El timeout de `solc` es en tiempo real, así que no
conviene superar la cantidad de núcleos: con la CPU saturada aparecen consultas sin decidir
espurias.

### 3.5 Grafo

Los nodos son los estados que participan de alguna transición confirmada o sin decidir, con
`init` primero. Cada arista agrupa las funciones que llevan de un estado a otro; las transiciones
sin decidir llevan la marca `[¿?]` (con `--descartar-inciertas` se omiten). `_constructor_` se
muestra como `constructor` y `_tiempo_` como `tiempo`. El grafo se guarda en formato DOT y se
renderiza a PDF.

## 4. Modos de ejecución

```
./correr.sh -m <modo> [<modo> ...] <contrato> [<precondiciones>] [<estados>]
```

`correr.sh` elige el script de `scripts/` y las variables de entorno de cada modo; los
argumentos se describen en el README. Cada modo escribe en `resultados/<contrato>_<modo>/` y
todos pasan el JSON de precondiciones con `--precondiciones`.

| Modo EPA | Modo states | Motores |
|---|---|---|
| `epa_bmc` | `states_bmc` | BMC 180 s con invariante, sin aislar consultas |
| `epa_chc` | `states_chc` | CHC 180 s, consultas aisladas, 6 en paralelo |
| `epa_chc_300` | `states_chc_300` | ídem con 300 s |
| `epa_chc_secuencial` | `states_chc_secuencial` | ídem con 180 s y una consulta a la vez (control del paralelismo) |
| `epa_chc_sin_aislar` | `states_chc_sin_aislar` | CHC 180 s sin aislar consultas |
| `epa_chc_echidna` | `states_chc_echidna` | Echidna 5000 transacciones por consulta y después CHC 180 s, ambos aislados y en paralelo |
| `epa_chc_explorativo` | — | CHC 180 s, aislado y en paralelo, sin podas (línea de base) |
| `epa_echidna` | `states_echidna` | Echidna 5000 transacciones por consulta como único motor, aislado y en paralelo, con podas sintácticas |
| `epa_chc_confirmadas` | `states_chc_confirmadas` | CHC 180 s, aislado y en paralelo, con podas sintácticas y `--descartar-inciertas` |
| `epa_echidna_confirmadas` | `states_echidna_confirmadas` | Echidna 5000 transacciones por consulta, aislado y en paralelo, con podas sintácticas y `--descartar-inciertas` |

Los modos `epa` exploran desde `init` y usan las cuatro podas de la sección 3.2, salvo
`epa_chc_explorativo`, que no usa ninguna. Los modos `states` agregan los estados predefinidos y
sus tres verificaciones, sin pasar los flags de las podas, que no se aplican a esos modos. El
invariante de los modos BMC solo se aplica si el JSON de precondiciones tiene la clave
`invariante`.

Los modos con podas sintácticas (`epa_echidna`, `states_echidna` y los cuatro `*_confirmadas`)
solo usan las opciones que no requieren que el motor pruebe que algo no ocurre, porque Echidna no
puede probarlo y esas consultas no descartarían nada. En modo EPA usan solo
`--buscar-precondición-tautológica`, que no consulta al motor; con Echidna, los candidatos son los
mismos que con las cuatro podas, pero sin sus consultas. En modo states omiten
`--buscar-funciones-impedidas` y conservan las verificaciones de los estados, porque Echidna sí
puede confirmar una superposición o un estado no contemplado (si no la confirma, se agrega el
complemento). Los modos `*_confirmadas` agregan `--descartar-inciertas` y corren con
`scripts/correr-{epa,states}-confirmadas.sh` y `MOTOR=chc|echidna`, de modo que CHC y Echidna
usan exactamente las mismas opciones y solo difieren en el oráculo. Se usan para la comparación
con los enfoques previos.

Los scripts respetan estas variables de entorno, salvo que el modo las fije (por ejemplo,
`epa_chc_300` fija `TIMEOUT` y `SUFIJO`):

| Variable | Efecto | Por defecto |
|---|---|---|
| `AISLAR=0` | Corre CHC sin `--aislar-consultas`; si no hay `SUFIJO`, la carpeta termina en `_sin_aislar`. | 1 |
| `INVARIANTE=0\|1` | Pasa o no `--usar-invariante`. | 1 en BMC, 0 en el resto |
| `TIMEOUT=N` | Segundos por invocación de CHC o BMC. | 180 |
| `PARALELO=N` | Consultas aisladas en simultáneo. | 6 |
| `SUFIJO=_x` | Sufijo de la carpeta de resultados. | — |
| `ECHIDNA_LIMITE=N` | Transacciones por consulta de Echidna (`--test-limit`), no secuencias; si se da, agrega `_limiteN` a la carpeta. | 5000 |
| `ECHIDNA_SEMILLA=N` | Semilla de Echidna (`--e-semilla N`); solo con el motor `e`. | 1 |
| `BMC_ITERACIONES_CICLOS=N` | Iteraciones con que BMC desenrolla cada ciclo (`--b-iteraciones-ciclos N`); solo con el motor `b`. | 1 |
| `DEBUG=1` | Pasa `--debug`: conserva `consultas/` al terminar. | 0 |
| `DESCARTAR_INCIERTAS=1` | Pasa `--descartar-inciertas`: no explora los destinos de las transiciones sin decidir ni las incluye en el grafo. | 0 |

## 5. Referencia de `generar_abstraccion.py`

Los scripts de la sección 4 cubren los experimentos. Para otras combinaciones, dentro del ambiente
virtual (`source ambiente/bin/activate`):

```
python3 programa/generar_abstraccion.py <contrato.sol> <dir_salida> [<estados.json>] [flags]
```

El tercer argumento posicional solo se usa con `--utilizar-estados-predefinidos`. Por ejemplo,
`epa_chc` sobre HelloBlockchain equivale a:

```
python3 programa/generar_abstraccion.py contratos/azure/pasco/HelloBlockchain.sol \
    resultados/azure/pasco/HelloBlockchain_epa_chc \
    --generación-explorativa --buscar-estado-inalcanzable --buscar-habilitación-obligada \
    --buscar-habilitación-impedida --buscar-precondición-tautológica \
    --aislar-consultas --paralelo 6 --motores s 180 \
    --precondiciones precondiciones/azure/HelloBlockchain.json
```

Y `states_bmc` sobre Stack, que usa el invariante de su JSON de precondiciones y verifica que
los estados predefinidos sean disjuntos y completos, equivale a:

```
python3 programa/generar_abstraccion.py contratos/Stack.sol resultados/Stack_states_bmc \
    estados-predefinidos/Stack.json \
    --generación-explorativa --utilizar-estados-predefinidos --buscar-funciones-impedidas \
    --verificar-estados-disjuntos --verificar-estados-completos \
    --usar-invariante --motores b 180 --precondiciones precondiciones/Stack.json
```

| Flag | Efecto |
|---|---|
| `--motores <m1> <n1> <m2> <n2> ...` | Motores en cascada (`s`, `b`, `e`), cada uno con su presupuesto: segundos para `s` y `b`, transacciones por consulta para `e` (no secuencias: ver 3.4). Por defecto, `s 180`. |
| `--generación-explorativa` | Explora desde `init` en lugar de tomar todos los candidatos como estados de partida. |
| `--buscar-estado-inalcanzable`, `--buscar-habilitación-impedida`, `--buscar-habilitación-obligada`, `--buscar-precondición-tautológica` | Podas (sección 3.2). |
| `--utilizar-estados-predefinidos` | Usa los estados del JSON pasado como tercer argumento. |
| `--verificar-estados-completos`, `--verificar-estados-disjuntos`, `--buscar-funciones-impedidas` | Verificaciones de estados predefinidos (sección 3.2); requieren el flag anterior. |
| `--precondiciones <archivo.json>` | Precondiciones externas e invariante. |
| `--usar-invariante` | Usa el invariante del JSON de precondiciones (sección 3.2). |
| `--verificar-invariante` | Comprueba que el invariante del JSON de precondiciones sea inductivo y termina, sin construir la abstracción. |
| `--aislar-consultas` | Una invocación del motor por consulta (CHC, BMC y Echidna). |
| `--paralelo N` | Consultas aisladas en simultáneo; por defecto 1. |
| `--e-semilla N` | Semilla de Echidna (`--seed`); por defecto 1. Solo afecta al motor `e`. |
| `--b-iteraciones-ciclos N` | Iteraciones con que BMC desenrolla cada ciclo (`--model-checker-bmc-loop-iterations`); por defecto 1, mínimo 1. Solo afecta al motor `b`. |
| `--guardar-ast` | Guarda el AST del contrato preparado en `contrato-preparado.sol.ast.json` y termina, sin construir la abstracción. |
| `--debug` | Conserva `consultas/` al terminar; sin él se borra. |
| `--descartar-inciertas` | Descarta las transiciones sin decidir (`[¿?]`): con `--generación-explorativa` no se exploran sus destinos, y no aparecen en el grafo. La abstracción deja de ser una sobreaproximación. |

Ejemplos de `--motores`: `s 180` (solo CHC), `b 180` (solo BMC), `s 180 b 180` (BMC decide lo que
CHC dejó sin decidir).

**Precondiciones externas.** Un objeto que asocia nombres de funciones con condiciones Solidity,
más la clave opcional `invariante`. Por ejemplo, `precondiciones/azure/HelloBlockchain.json`:

```json
{
    "SendRequest": "State == StateType.Respond",
    "SendResponse": "State == StateType.Request"
}
```

**Estados predefinidos.** Una lista de estados con nombre y condición. Por ejemplo,
`estados-predefinidos/azure/HelloBlockchain.json`:

```json
[
    {"nombre": "Request", "condicion": "State == StateType.Request"},
    {"nombre": "Respond", "condicion": "State == StateType.Respond"}
]
```

## 6. Archivos de salida

Al empezar, cada corrida borra las salidas de una corrida anterior en la misma carpeta.

| Archivo | Contenido |
|---|---|
| `abstraccion.dot`, `abstraccion.dot.pdf` | El grafo (sección 3.5). El `.pdf` no se genera si la fuente `.dot` supera las 1000 líneas (el layout de Graphviz puede tardar demasiado o colgarse). |
| `contrato-preparado.sol` | El contrato instrumentado (sección 3.1). |
| `consultas/` | Los archivos de consultas de cada lote y motor. Solo con `--debug` (`DEBUG=1` en los scripts). |
| `registro.txt` | La configuración, las funciones y precondiciones extraídas y, para cada lote y motor, las transiciones confirmadas, descartadas y sin decidir, con el tiempo de cada lote. |
| `tiempo.txt` | Segundos de análisis: desde que terminó la extracción de funciones hasta la última consulta. No incluye la preparación del contrato ni el dibujo del grafo. |

Por ejemplo, `./correr.sh -m states_chc azure/pasco/HelloBlockchain` produce en
`resultados/azure/pasco/HelloBlockchain_states_chc/` un grafo con las transiciones
`init --constructor--> Respond`, `Respond --SendRequest--> Request` y
`Request --SendResponse--> Respond`.

## 7. Comparación con PASCo

`comparar_digrafos.py` compara dos grafos:

```
python3 comparador/comparar_digrafos.py [--modo epa|states] [--ignorar-etiquetas] \
    [--insensible-mayusculas] <A> <B>
```

Decide si los dos grafos (`.dot` de este repositorio, `.epa` o `.states` de PASCo) son el mismo y
lista los nodos y aristas exclusivos de cada uno. Con
`--modo epa` (por defecto) un nodo se identifica por el conjunto de nombres de funciones
habilitadas, sin argumentos; con `--modo states`, por su nombre completo. Una arista se
identifica por origen, función y destino, y se ignora la marca `[¿?]`. `--ignorar-etiquetas`
compara solo la conectividad e `--insensible-mayusculas` no distingue mayúsculas. Termina con
código 0 si los grafos son iguales, 1 si difieren y 2 ante un error. Por ejemplo, la EPA de
HelloBlockchain generada con `epa_chc` contra la de PASCo:

```
python3 comparador/comparar_digrafos.py \
    resultados/azure/pasco/HelloBlockchain_epa_chc/abstraccion.dot \
    <PASCo>/results-by-contract/HelloBlockchainFixedConfig/k_8/to_600/HelloBlockchainFixed_Mode.epa
```

`comparar_todos.py` aplica esa comparación a todos los resultados:

```
python3 comparador/comparar_todos.py <PASCo>/results-by-contract
```

Compara los resultados de `resultados/`
contra su contraparte de PASCo (`<nombre>_Mode.epa` o `<nombre>_Mode.states`). En Azure y
SmartPulse incluye solo las corridas de `pasco/`; en `Otros`, las corridas que están directamente
en `resultados/`. Ignora las demás subcarpetas, como `adaptados/` y `originales/`. La tabla
`ALIAS` del script fija la contraparte elegida para cada contrato con referencia. Cada comparación queda en
`comparador/comparaciones/` y el resumen en
`comparador/RESUMEN.md`, que tiene:

- una tabla con el tiempo de `tiempo.txt` de cada variante, para todos los contratos, incluidos
  los que no tienen contraparte en PASCo;
- una tabla con las mismas filas y la cantidad de transiciones `[¿?]` de cada variante;
- una tabla por escenario (`ESCENARIOS` en el script) con la diferencia de estados y de
  transiciones de cada variante respecto de PASCo, calculada como repo − PASCo y escrita como
  `+n / -m` (`0` si coinciden), seguida de `(=)` si el grafo es el mismo que el de PASCo y `(≠)` si
  no lo es (igual cantidad no implica el mismo grafo), junto con el tiempo de la variante. Los
  escenarios son: BMC, CHC y Echidna + CHC; CHC 180 y CHC 300; Echidna + CHC
  y Echidna 50k + CHC; CHC, CHC secuencial y CHC sin aislar; y CHC y CHC explorativo (solo modo
  `epa`). Las tablas listan solo los contratos con contraparte en PASCo, así que no incluyen
  `Otros`. Un `—` indica que la variante no se corrió o que PASCo no tiene grafo (los `.states`
  de PASCo suelen estar vacíos);
- al final, la sección "Rondas y consultas": una tabla por variante con las rondas y consultas
  del `registro.txt`, agrupadas por benchmark y modo.

Estados y transiciones se cuentan con el criterio de `comparar_digrafos.py`: un estado es una
identidad de nodo y una transición es una terna (origen, función, destino).

| Columna de `RESUMEN.md` | Carpeta |
|---|---|
| BMC | `..._bmc` |
| Echidna + CHC 180 | `..._chc_echidna` |
| Echidna 50k + CHC 180 | `..._chc_echidna_limite50000` |
| CHC 180 | `..._chc` |
| CHC 300 | `..._chc_300` |
| CHC 180 (secuencial) | `..._chc_secuencial` |
| CHC 180 (sin aislar) | `..._chc_sin_aislar` |
| CHC 180 (explorativo) | `..._epa_chc_explorativo` |
| CHC 180 (confirmadas) | `..._chc_confirmadas` |
| Echidna (confirmadas) | `..._echidna_confirmadas` |

## 8. Reproducción de los experimentos

`experimentos.sh` corre un modo sobre un benchmark (`azure`, `smartpulse`, `otros` o `todos`):
recorre los JSON de `precondiciones/` (modos `epa`) o de `estados-predefinidos/` (modos `states`)
y corre el contrato correspondiente, de `pasco/` en Azure y SmartPulse por defecto;
`CARPETA=<carpeta>` corre otra variante (p.ej. `CARPETA=adaptados ./experimentos.sh todos:epa_chc`).
`EXCLUIR_CONTRATOS=ValidatorAuction,EPXCrowdsale` omite esos nombres de contrato en todos los
bloques del lote; solo afecta a `experimentos.sh`, no a ejecuciones directas con `correr.sh`.
Las variantes de `resultados/` se regeneran con:

```
./experimentos.sh todos:epa_bmc todos:states_bmc todos:epa_chc todos:states_chc \
    todos:epa_chc_echidna todos:states_chc_echidna todos:epa_chc_explorativo \
    todos:epa_chc_300 todos:states_chc_300 todos:epa_chc_secuencial todos:states_chc_secuencial \
    todos:epa_chc_sin_aislar todos:states_chc_sin_aislar
ECHIDNA_LIMITE=50000 ./experimentos.sh todos:epa_chc_echidna todos:states_chc_echidna
./experimentos.sh \
    azure:epa_chc_confirmadas smartpulse:epa_chc_confirmadas \
    azure:states_chc_confirmadas smartpulse:states_chc_confirmadas \
    azure:epa_echidna_confirmadas smartpulse:epa_echidna_confirmadas \
    azure:states_echidna_confirmadas smartpulse:states_echidna_confirmadas
python3 comparador/comparar_todos.py <PASCo>/results-by-contract
```

Los timeouts de CHC y BMC son en tiempo real, así que las consultas sin decidir dependen de la máquina y de `PARALELO`.

## 9. Limitaciones conocidas

- **Llamadas externas.** SolCMC asume reentrada y pierde lo que sabe del estado, lo que produce
  estados y aristas espurios (EPXCrowdsale, ValidatorAuction).
- **Sumas sobre mappings.** No se pueden expresar, así que quedan estados imposibles
  (Crowdfunding).
- **Ciclos, `keccak256` y aritmética no lineal.** CHC suele responder "might happen" (`[¿?]`), a
  veces en segundos y sin agotar el timeout.
- **Guardas que combinan parámetros y estado.** Se conservan en la precondición, y al negarlas la
  deshabilitación queda expresada con un valor existencial del parámetro en lugar de un ∀.

