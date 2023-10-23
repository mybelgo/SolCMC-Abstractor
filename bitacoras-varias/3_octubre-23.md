## Iniciación a la investigación (Pablo D.)
Tema: "Escalando herramienta de generación automática de abstracciones de comportamiento para smart contracts"


## Cronograma del plan de trabajo
Timestre 1: (agosto, septiembre, octubre)
- Aprender fundamentos de blockchain, ethereum, solidity y fuzzing
- Comprender abstracciones (EPAs) y sus implementaciones actuales

Trimestre 2: (noviembre, diciembre, enero)
- Entender problemas de escalabilidad en herramientas vigentes
- Analizar optimizaciones y mejoras propuestas en publicaciones
- Iniciar implementación de las alternativas consideradas

Trimestre 3: (febrero, marzo, abril)
- Finalizar implementaciones, incluyendo nuevas ideas si surgen

Trimestre 4: (mayo, junio, julio)
- Estudio comparativo sobre mejoras, cuantitativo y cualitativo


## Publicaciones relevantes varias
(* novedades desde la última bitácora)
- (UBA) \*Tésis de Edén (2023)
- \*[SMT-based Verification of Solidity Smart Contracts](https://raw.githubusercontent.com/chriseth/solidity_isola/master/main.pdf) (2022)
- \*[SolCMC: Solidity Compiler’s Model Checker](https://verify.inf.usi.ch/sites/default/files/solcmc.pdf) (2022)

(las que ya estaban)
- (UBA) [Enabledness-based Program Abstractions for Behaviour Validation](https://ri.conicet.gov.ar/bitstream/handle/11336/15931/CONICET_Digital_Nro.19114.pdf) (2013)
- (UBA) [Abstractions for Validation in Action](https://www.um.edu.mt/projects/behapi/wp-content/uploads/2019/07/Abstractions_for_validation_in_action.pdf) (2016)
- [Slither: A Static Analysis Framework For Smart Contracts](https://arxiv.org/pdf/1908.09878.pdf) (2019)
- [Manticore: A User-Friendly Symbolic Execution Framework for Binaries and Smart Contracts](https://arxiv.org/pdf/1907.03890.pdf) (2019)
- [Enabledness-based Testing of Object Protocols](https://spiral.imperial.ac.uk/bitstream/10044/1/82174/2/epatesting.pdf) (2020)
- [Echidna: Effective, Usable, and Fast Fuzzing for Smart Contracts](https://agroce.github.io/issta20.pdf)
- [echidna-parade: A Tool for Diverse Multicore Smart Contract Fuzzing](https://agroce.github.io/issta21.pdf) (2021)
- (UBA) [Predicate Abstractions for Smart Contract Validation](https://spiral.imperial.ac.uk/bitstream/10044/1/100046/2/Predicate%20Abstractions%20for%20Smart%20Contract%20Validation.pdf) (2022)


## Repositorios relacionados

### "[manticore-predicate-abstraction](https://github.com/DaniWppner/manticore-predicate-abstraction)" (Daniel)
(Usa [Manticore](https://github.com/trailofbits/manticore), herramienta de ejecución simbólica)

--

### "[SolidityAbstractor](https://github.com/j-godoy/SolidityAbstractor)" (Edén)
(Verisol como oráculo)

- Funciona, con implementación monolítica
- (desenredada en otro repositorio ↓)

--

### "[verisol-echidna](https://github.com/igrinspan/verisol-echidna)" (Ian)
([Verisol](https://github.com/microsoft/verisol) como oráculo o subaproximación con [Echidna](https://github.com/crytic/echidna))

- Verisol fue deprecado en 2021
- Consulta en simultaneo sobre todas las transiciones que podrían llegar a existir, incluso desde estados nunca alcanzados
- El usar un fuzzer únicamente puede garantizar *sub*aproximaciones de EPAs, que ya de por sí son *sobre*aproximaciones
- (intento de mitigarlo ↓)

--

### "[abstractor-epa-solcmc-echidna](https://git.exactas.uba.ar/pdallegri/abstractor-epa-solcmc-echidna)" (este repo)
(Verificador simbólico SolCMC como oráculo, aprovechando subaproximaciónes de Echidna)

- Usa SolCMC (antes "[SMTChecker](https://docs.soliditylang.org/en/latest/smtchecker.html)") incorporado en el compilador de Solidity, desarrollado y mantenido junto a este
    - Consulta al verificador para tener certezas sobre transiciones posibles e imposibles
- Intercala consultas a Echidna para (quizás) acelerar, *solo* respondiendo a transiciones posibles
    - *Pendiente posible:* pausar y reanudar las consultas al verificador, en lugar de relanzarlas
    - *Pendiente posible:* aprovechar multiplicidad de hilos de ejecución que permite Echidna
- Construcción de la abstracción de forma explorativa, evitando consultar transiciones salientes desde inalcanzables
- **Pendiente inmediato**: opción para reducir fronteras de estados alcanzables, según funciones forzosamente (des)habilitadas
    - (optimización "A+, A-, B+, B-" propuesta en la publicación)
- Pide arbol sintáctico al compilador para extraer automáticamente nombres, argumentos y precondiciones de funciones, directamente del contrato es su estado desplegable en producción
    - Usa la información para generar estados según habilitación funcional ("estados EPA")
    - Extrae condiciones desde los require() iniciales de cada función
        - **Pendiente**: extraer condiciones de los if(){revert();}
        - **Pendiente**: diferenciar entre condiciones de estado, de parametros (incluyendo msg.{sender,value}), o de ambas
    - Distingue al constructor y agrega función de avance temporal (block.{number,timestamp}) para utilizar como transiciones
