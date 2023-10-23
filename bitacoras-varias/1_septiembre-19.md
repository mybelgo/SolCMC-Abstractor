##### (Documento histórico con "progreso, cuestionamientos y accionables" al 19 de septiembre)
------------------------------------------------------------------------------------


Autorreferencia: https://pad.nixnet.services/V-3OeP5sTD6dHjI0W711tg

# Iniciación a la investigación (Pablo Dallegri)
Tema: "Escalando herramienta de generación automática de abstracciones de comportamiento para smart contracts"


## Cronograma propuesto
Timestre 1:
- Aprender fundamentos de blockchain, ethereum, solidity y fuzzing
- Comprender abstracciones (EPAs) y sus implementaciones actuales

Trimestre 2: (¿Me estoy adelantando? ¿Vale aflojar?)
- Entender problemas de escalabilidad en herramientas vigentes
- Analizar optimizaciones y mejoras propuestas en publicaciones
- Iniciar implementación de las alternativas consideradas

Trimestre 3:
- Finalizar implementaciones, incluyendo nuevas ideas si surgen

Trimestre 4:
- Estudio comparativo sobre mejoras, cuantitativo y cualitativo


## Publicaciones relevantes
- [x] [Enabledness-based Program Abstractions for Behaviour Validation](https://ri.conicet.gov.ar/bitstream/handle/11336/15931/CONICET_Digital_Nro.19114.pdf) (2013)
- [x] [Abstractions for Validation in Action](https://www.um.edu.mt/projects/behapi/wp-content/uploads/2019/07/Abstractions_for_validation_in_action.pdf) (2016)
- [ ] [Slither: A Static Analysis Framework For Smart Contracts](https://arxiv.org/pdf/1908.09878.pdf) (2019)
- [ ] [Manticore: A User-Friendly Symbolic Execution Framework for Binaries and Smart Contracts](https://arxiv.org/pdf/1907.03890.pdf) (2019)
- [x] [Enabledness-based Testing of Object Protocols](https://spiral.imperial.ac.uk/bitstream/10044/1/82174/2/epatesting.pdf) (2020)
- [x] [Echidna: Effective, Usable, and Fast Fuzzing for Smart Contracts](https://agroce.github.io/issta20.pdf)
- [x] [echidna-parade: A Tool for Diverse Multicore Smart Contract Fuzzing](https://agroce.github.io/issta21.pdf) (2021)
- [x] [Predicate Abstractions for Smart Contract Validation](https://spiral.imperial.ac.uk/bitstream/10044/1/100046/2/Predicate%20Abstractions%20for%20Smart%20Contract%20Validation.pdf) (2022)
- [ ] Tésis de Edén (2023)


## Repositorios previos
- [Edén](https://github.com/j-godoy/SolidityAbstractor) (Verisol como demostrador, deprecado)
    - Funciona, pero con implementación monolítica (desenredada en otro repositorio ↓)
- [Ian](https://github.com/igrinspan/verisol-echidna) (Echidna como demostrador)
  - [x] Ejecutar pruebas para entender modo de uso
  - [x] Explorar implementación para entender diseño
    - [ ] Me falta comprender el "modo estados" y encontrar cómo se agregan condiciones para refinamiento

## Fundamentos tecnológicos
- Blockchain, Ethereum y Solidity
  Materia optativa "Fundamentos y Aplicaciones de Blockchains"
  - [x] Fundamentos matemáticos (hashing, cifrado)
  - [x] Estructuras de almacenamiento (Merkle Patricia Tries)
  - [x] Estructuras en Ethereum a bajo nivel (cuentas, contratos, transacciones)
  - [x] Máquina Virtual Ethereum (memoria, gas)
  - [x] Solidity (contratos, tipado, visibilidad, eventos, modificadores, interacciones)
  - [x] Herramientas (Metamask, Remix, Goerli)
  - [x] Esquemas de consenso descentralizado (acuerdo bizantino, "PoW", "PoS")
  - [x] Vulnerabilidades (denegación, desborde, reentrada, "front running")
- Fuzzing
  - Tema visto en materia "Ingeniería de Software 2"
  - [Echidna](https://github.com/crytic/echidna)
    - [x] Leer publicaciones
    - [ ] Ver videos con ejemplos reales de uso
- Demostradores (ejecución simbólica)
  - Tema visto en materia "Ingeniería de Software 2"
  - [Manticore](https://github.com/trailofbits/manticore)
    - [ ] Leer publicación
    - [ ] Averiguar con qué problemas se encontró Daniel
- Análisis sintáctico
  - [Slither](https://github.com/crytic/slither) (analizador bajo Echidna)
  - [ ] Leer publicación


## Actividades accionables
(en orden de preferencia propia)

### "Ver material de Echidna y leer publicaciones de Slither y Manticore"
  Permitiría conocer posibles (des)ventajas de distintas formas de uso, antes de implementar

### "Construir abstracciónes de forma explorativa"
  Permitiría atacar y reducir la complejidad exponencial
  Evitaría consultar transiciones salientes de estados inalcanzables
  Podría no justificar el costo agregado (por multiples ejecuciones)
  - Generar funciones objetivo según frontera de interés
  - Invocar al demostrador y expandir según resultados
  - Repetir secuencialmente hasta completar exploración

### "Leer tésis de Edén"
  Sería beneficioso para entender teóricamente las optimizaciones implementadas
  Podría ser inútil ver detalles implementativos dada la deprecación de Verisol

### "Reconocer acciones forzosamente (des)habilitadas para reducir búsqueda"
  Aprovecharía optimización propuesta en la publicación: A+, A-, B+, B-
  Podría no justificar el costo agregado (por cómputo de forzamientos)
  ¿Son todas realizables mediante un fuzzer, siendo que solo da certezas de alcanzabilidad, pero no en caso contario? ¿Y con Manticore/Verisol? ¿Mythril sirve?

### "Automatizar extracción de condiciones habilitantes de cada método"
  Eliminaría la necesidad de crear archivos de configuración manualmente
  Seguiría necesitando especificar los require() al inicio de cada método
  - Reconocer sintácticamente los require() iniciales de cada función (¿usar Slither?)
  - Generar funciones objetivo para el demostrador


## Posibles continuaciones
  - Extender herramienta para poder aceptar programas reentrantes
    - Pensar sobre si es siempre posible generar una versión no reentrante
      - Considerar que sucede en caso de llamadas dentro de ciclos
      - Analizar viabililidad de generar digrafo de llamadas y "aplanar" funciones


