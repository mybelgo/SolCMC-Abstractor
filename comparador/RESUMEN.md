# Resumen de comparaciones

Variantes de este repo vs PASCo `.epa` / `.states`.

## Tiempos (s)

| Benchmark | Modo | Contrato | BMC | Echidna + CHC 180 | Echidna 500k + CHC 180 | CHC 180 | CHC 300 | CHC 180 (secuencial) | CHC 180 (sin aislar) | CHC 180 (explorativo) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 12,12 | 207,15 | 635,83 | 140,81 | 140,34 | 424,91 | 864,16 | 3.355,03 |
| Azure | epa | BasicProvenance | 0,49 | 12,66 | 58,13 | 5,36 | 5,35 | 7,71 | 7,74 | 1,78 |
| Azure | epa | DefectiveComponentCounter | 1,66 | 15,09 | 56,58 | 5,27 | 5,22 | 5,14 | 5,15 | 2,52 |
| Azure | epa | DigitalLocker | 2,73 | 48,27 | 209,28 | 45,84 | 45,42 | 108,14 | 6.842,41 | 326,13 |
| Azure | epa | FrequentFlyerRewardsCalculator | 21,27 | 18,57 | 69,14 | 2,52 | 2,71 | 2,69 | 2,67 | 1,13 |
| Azure | epa | HelloBlockchain | 0,35 | 11,08 | 55,97 | 3,27 | 3,28 | 3,51 | 3,57 | 1,21 |
| Azure | epa | RefrigeratedTransportation | 1,57 | 27,33 | 110,68 | 18,60 | 18,52 | 41,86 | 51,89 | 6,56 |
| Azure | epa | RoomThermostat | 0,45 | 14,81 | 77,04 | 4,84 | 4,81 | 7,93 | 9,95 | 1,56 |
| Azure | epa | SimpleMarketplace | 0,47 | 12,90 | 62,93 | 4,91 | 4,87 | 6,93 | 8,42 | 1,93 |
| Azure | states | AssetTransfer | 3,54 | 93,02 | 260,23 | 71,94 | 71,97 | 249,56 | 4.893,81 | — |
| Azure | states | BasicProvenance | 0,30 | 8,08 | 49,42 | 2,82 | 2,81 | 4,85 | 5,64 | — |
| Azure | states | DefectiveComponentCounter | 1,59 | 11,70 | 87,15 | 2,78 | 2,78 | 2,91 | 3,09 | — |
| Azure | states | DigitalLocker | 1,06 | 25,26 | 121,48 | 23,02 | 22,82 | 69,92 | 1.179,00 | — |
| Azure | states | FrequentFlyerRewardsCalculator | 29,32 | 19,54 | 144,90 | 3,08 | 3,13 | 3,48 | 3,60 | — |
| Azure | states | HelloBlockchain | 0,22 | 7,07 | 42,40 | 2,08 | 2,08 | 2,45 | 2,60 | — |
| Azure | states | RefrigeratedTransportation | 0,75 | 13,59 | 78,89 | 5,88 | 5,86 | 17,30 | 27,18 | — |
| Azure | states | RoomThermostat | 0,24 | 8,25 | 50,50 | 2,75 | 2,75 | 4,70 | 6,78 | — |
| Azure | states | SimpleMarketplace | 0,30 | 8,25 | 46,36 | 2,62 | 2,59 | 5,10 | 26,49 | — |
| SmartPulse | epa | AuctionT | 2,63 | 104,69 | 239,34 | 109,87 | 103,62 | 256,06 | 1.171,69 | — |
| SmartPulse | epa | CrowdfundingT | 3,62 | 1.404,66 | 1.698,80 | 1.367,06 | 1.828,31 | 1.839,01 | 2.275,60 | — |
| SmartPulse | epa | EPXCrowdsale | 179,79 | 2.430,98 | 2.673,54 | 2.639,39 | 3.603,79 | 4.178,69 | 10.022,19 | — |
| SmartPulse | epa | EscrowVault | 5,82 | 92,24 | 426,62 | 75,80 | 77,07 | 216,77 | 4.980,33 | — |
| SmartPulse | epa | RefundEscrow | 6,39 | 79,67 | 226,34 | 95,89 | 88,59 | 166,16 | 421,82 | — |
| SmartPulse | epa | RockPaperScissors | 4,10 | 31,10 | 128,84 | 20,50 | 20,35 | 23,31 | 25,78 | — |
| SmartPulse | epa | SimpleAuctionT | 3,93 | 145,74 | 513,11 | 104,41 | 103,30 | 218,86 | 309,90 | — |
| SmartPulse | epa | ValidatorAuction | 254,40 | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | 0,90 | 23,12 | 111,88 | 22,61 | 21,88 | 66,22 | 1.905,74 | — |
| SmartPulse | states | RefundEscrow | 1,18 | 13,14 | 71,38 | 17,64 | 17,41 | 33,02 | 49,80 | — |
| SmartPulse | states | RockPaperScissors | 3,72 | 218,35 | 309,94 | 214,66 | 334,49 | 239,42 | 520,09 | — |
| SmartPulse | states | ValidatorAuction | 56,45 | — | — | — | — | — | — | — |
| Otros | epa | Casino | 1,32 | 30,69 | 165,87 | 13,21 | 13,08 | 23,69 | 28,68 | 8,63 |
| Otros | epa | Lottery | 8,89 | 216,45 | 628,04 | 170,14 | 169,70 | 296,76 | 468,32 | 313,04 |
| Otros | epa | Purchase | 0,86 | 20,24 | 80,58 | 9,07 | 8,94 | 12,06 | 27,55 | 4,39 |
| Otros | epa | Stack | 0,97 | 737,09 | 798,93 | 731,65 | 1.211,92 | 740,07 | 746,93 | 361,36 |
| Otros | states | Casino | 0,46 | 11,68 | 71,07 | 5,62 | 5,60 | 14,93 | 23,62 | — |
| Otros | states | Lottery | 1,58 | 60,13 | 195,92 | 47,39 | 47,43 | 106,96 | 1.094,08 | — |
| Otros | states | Purchase | 0,55 | 12,71 | 66,38 | 5,64 | 5,59 | 10,08 | 213,00 | — |
| Otros | states | Stack | 0,49 | 9,29 | 46,90 | 4,28 | 4,26 | 7,91 | 11,75 | — |

## Transiciones sin decidir (`[¿?]`)

Cantidad de transiciones (una por método) marcadas con `[¿?]` en el grafo de cada variante. El comparador ignora la marca, así que estas transiciones cuentan como presentes en las diferencias con PASCo. `—` indica que la variante no se corrió.

| Benchmark | Modo | Contrato | BMC | Echidna + CHC 180 | Echidna 500k + CHC 180 | CHC 180 | CHC 300 | CHC 180 (secuencial) | CHC 180 (sin aislar) | CHC 180 (explorativo) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | BasicProvenance | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | DefectiveComponentCounter | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | DigitalLocker | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | HelloBlockchain | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | RefrigeratedTransportation | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | RoomThermostat | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | SimpleMarketplace | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | states | AssetTransfer | 0 | 0 | 0 | 0 | 0 | 0 | 6 | — |
| Azure | states | BasicProvenance | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Azure | states | DefectiveComponentCounter | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Azure | states | DigitalLocker | 0 | 0 | 0 | 0 | 0 | 0 | 1 | — |
| Azure | states | FrequentFlyerRewardsCalculator | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Azure | states | HelloBlockchain | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Azure | states | RefrigeratedTransportation | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Azure | states | RoomThermostat | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Azure | states | SimpleMarketplace | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | epa | AuctionT | 0 | 0 | 0 | 0 | 0 | 0 | 2 | — |
| SmartPulse | epa | CrowdfundingT | 0 | 7 | 7 | 7 | 6 | 7 | 7 | — |
| SmartPulse | epa | EPXCrowdsale | 0 | 3 | 3 | 4 | 3 | 3 | 28 | — |
| SmartPulse | epa | EscrowVault | 0 | 0 | 0 | 0 | 0 | 0 | 2 | — |
| SmartPulse | epa | RefundEscrow | 0 | 1 | 0 | 1 | 2 | 2 | 2 | — |
| SmartPulse | epa | RockPaperScissors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | epa | SimpleAuctionT | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | epa | ValidatorAuction | 0 | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | 0 | 0 | 0 | 0 | 0 | 0 | 9 | — |
| SmartPulse | states | RefundEscrow | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | states | RockPaperScissors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | states | ValidatorAuction | 0 | — | — | — | — | — | — | — |
| Otros | epa | Casino | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Otros | epa | Lottery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Otros | epa | Purchase | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Otros | epa | Stack | 0 | 2 | 2 | 2 | 2 | 2 | 2 | 2 |
| Otros | states | Casino | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Otros | states | Lottery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Otros | states | Purchase | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| Otros | states | Stack | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |

## Diferencias con PASCo

Para cada variante, Δ = valor de este repo − valor de PASCo: `+n` si el repo tiene `n` más, `0` si coinciden y `-n` si tiene `n` menos. Al lado, `(=)` si el grafo es el mismo que el de PASCo y `(≠)` si no lo es, según `comparar_digrafos.py` (igual cantidad de estados y de transiciones no implica el mismo grafo). Estados = nodos del grafo; transiciones = aristas (una por método), con el criterio de `comparar_digrafos.py`. Cada variante muestra también su tiempo. `—` indica que la variante no se corrió o que PASCo no tiene grafo para ese contrato. Solo se listan los contratos con contraparte en PASCo (sin `Otros`).

### BMC, CHC y Echidna + CHC

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | BMC: Δ (estados / transiciones) | BMC: Tiempo (s) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | Echidna + CHC 180: Δ (estados / transiciones) | Echidna + CHC 180: Tiempo (s) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 12,12 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 207,15 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 0,49 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 12,66 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 1,66 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 15,09 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 2,73 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 48,27 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 21,27 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 18,57 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 0,35 | 0 / 0 (=) | 3,27 | 0 / 0 (=) | 11,08 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 1,57 | 0 / 0 (=) | 18,60 | 0 / 0 (=) | 27,33 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 0,45 | 0 / 0 (=) | 4,84 | 0 / 0 (=) | 14,81 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 0,47 | 0 / 0 (=) | 4,91 | 0 / 0 (=) | 12,90 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 3,54 | 0 / 0 (=) | 71,94 | 0 / 0 (=) | 93,02 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 0,30 | 0 / 0 (=) | 2,82 | 0 / 0 (=) | 8,08 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 1,59 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 11,70 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 1,06 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 25,26 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 29,32 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 19,54 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 0,22 | 0 / 0 (=) | 2,08 | 0 / 0 (=) | 7,07 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 0,75 | 0 / 0 (=) | 5,88 | 0 / 0 (=) | 13,59 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 0,24 | 0 / 0 (=) | 2,75 | 0 / 0 (=) | 8,25 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 0,30 | 0 / 0 (=) | 2,62 | 0 / 0 (=) | 8,25 |
| SmartPulse | epa | AuctionT | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 2,63 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 104,69 |
| SmartPulse | epa | CrowdfundingT | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 3,62 | +2 / +10 (≠) | 1.367,06 | +2 / +10 (≠) | 1.404,66 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | +1 / +4 (≠) | 179,79 | 0 / +2 (≠) | 2.639,39 | 0 / +2 (≠) | 2.430,98 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | +1 / +7 (≠) | 5,82 | +1 / +7 (≠) | 75,80 | +1 / +7 (≠) | 92,24 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / 0 (=) | 6,39 | 0 / +1 (≠) | 95,89 | 0 / +1 (≠) | 79,67 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 4,10 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 31,10 |
| SmartPulse | epa | SimpleAuctionT | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 3,93 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 145,74 |
| SmartPulse | epa | ValidatorAuction | ValidatorAuction | 7 / 14 | +1 / +35 (≠) | 254,40 | — | — | — | — |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 0,90 | 0 / 0 (=) | 22,61 | 0 / 0 (=) | 23,12 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 1,18 | 0 / 0 (=) | 17,64 | 0 / 0 (=) | 13,14 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 3,72 | 0 / 0 (=) | 214,66 | 0 / 0 (=) | 218,35 |
| SmartPulse | states | ValidatorAuction | ValidatorAuction | 6 / 10 | 0 / +21 (≠) | 56,45 | — | — | — | — |

### CHC 180 y CHC 300

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | CHC 300: Δ (estados / transiciones) | CHC 300: Tiempo (s) |
|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 140,34 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 5,35 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 5,22 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 45,42 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 2,71 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 3,27 | 0 / 0 (=) | 3,28 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 18,60 | 0 / 0 (=) | 18,52 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 4,84 | 0 / 0 (=) | 4,81 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 4,91 | 0 / 0 (=) | 4,87 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 71,94 | 0 / 0 (=) | 71,97 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 2,82 | 0 / 0 (=) | 2,81 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 2,78 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 22,82 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 3,13 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 2,08 | 0 / 0 (=) | 2,08 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 5,88 | 0 / 0 (=) | 5,86 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 2,75 | 0 / 0 (=) | 2,75 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 2,62 | 0 / 0 (=) | 2,59 |
| SmartPulse | epa | AuctionT | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 103,62 |
| SmartPulse | epa | CrowdfundingT | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | +2 / +9 (≠) | 1.828,31 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | 0 / +2 (≠) | 3.603,79 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | +1 / +7 (≠) | 75,80 | +1 / +7 (≠) | 77,07 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 95,89 | 0 / +1 (≠) | 88,59 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 20,35 |
| SmartPulse | epa | SimpleAuctionT | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 103,30 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 22,61 | 0 / 0 (=) | 21,88 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 17,64 | 0 / 0 (=) | 17,41 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 214,66 | 0 / 0 (=) | 334,49 |

### Echidna + CHC y Echidna 500k + CHC

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | Echidna + CHC 180: Δ (estados / transiciones) | Echidna + CHC 180: Tiempo (s) | Echidna 500k + CHC 180: Δ (estados / transiciones) | Echidna 500k + CHC 180: Tiempo (s) |
|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 207,15 | 0 / 0 (=) | 635,83 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 12,66 | 0 / 0 (=) | 58,13 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 15,09 | 0 / 0 (=) | 56,58 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 48,27 | 0 / 0 (=) | 209,28 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 18,57 | 0 / 0 (=) | 69,14 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 11,08 | 0 / 0 (=) | 55,97 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 27,33 | 0 / 0 (=) | 110,68 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 14,81 | 0 / 0 (=) | 77,04 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 12,90 | 0 / 0 (=) | 62,93 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 93,02 | 0 / 0 (=) | 260,23 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 8,08 | 0 / 0 (=) | 49,42 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 11,70 | 0 / 0 (=) | 87,15 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 25,26 | 0 / 0 (=) | 121,48 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 19,54 | 0 / 0 (=) | 144,90 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 7,07 | 0 / 0 (=) | 42,40 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 13,59 | 0 / 0 (=) | 78,89 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 8,25 | 0 / 0 (=) | 50,50 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 8,25 | 0 / 0 (=) | 46,36 |
| SmartPulse | epa | AuctionT | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 104,69 | 0 / 0 (=) | 239,34 |
| SmartPulse | epa | CrowdfundingT | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.404,66 | +2 / +10 (≠) | 1.698,80 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.430,98 | 0 / +2 (≠) | 2.673,54 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | +1 / +7 (≠) | 92,24 | +1 / +7 (≠) | 426,62 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 79,67 | 0 / +1 (≠) | 226,34 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 31,10 | 0 / 0 (=) | 128,84 |
| SmartPulse | epa | SimpleAuctionT | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 145,74 | 0 / 0 (=) | 513,11 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 23,12 | 0 / 0 (=) | 111,88 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 13,14 | 0 / 0 (=) | 71,38 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 218,35 | 0 / 0 (=) | 309,94 |

### CHC, CHC secuencial y CHC sin aislar

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | CHC 180 (secuencial): Δ (estados / transiciones) | CHC 180 (secuencial): Tiempo (s) | CHC 180 (sin aislar): Δ (estados / transiciones) | CHC 180 (sin aislar): Tiempo (s) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 424,91 | 0 / 0 (=) | 864,16 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 7,71 | 0 / 0 (=) | 7,74 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 5,14 | 0 / 0 (=) | 5,15 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 108,14 | 0 / 0 (=) | 6.842,41 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 2,69 | 0 / 0 (=) | 2,67 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 3,27 | 0 / 0 (=) | 3,51 | 0 / 0 (=) | 3,57 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 18,60 | 0 / 0 (=) | 41,86 | 0 / 0 (=) | 51,89 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 4,84 | 0 / 0 (=) | 7,93 | 0 / 0 (=) | 9,95 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 4,91 | 0 / 0 (=) | 6,93 | 0 / 0 (=) | 8,42 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 71,94 | 0 / 0 (=) | 249,56 | 0 / 0 (=) | 4.893,81 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 2,82 | 0 / 0 (=) | 4,85 | 0 / 0 (=) | 5,64 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 2,91 | 0 / 0 (=) | 3,09 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 69,92 | 0 / 0 (=) | 1.179,00 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 3,48 | 0 / 0 (=) | 3,60 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 2,08 | 0 / 0 (=) | 2,45 | 0 / 0 (=) | 2,60 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 5,88 | 0 / 0 (=) | 17,30 | 0 / 0 (=) | 27,18 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 2,75 | 0 / 0 (=) | 4,70 | 0 / 0 (=) | 6,78 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 2,62 | 0 / 0 (=) | 5,10 | 0 / 0 (=) | 26,49 |
| SmartPulse | epa | AuctionT | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 256,06 | 0 / 0 (=) | 1.171,69 |
| SmartPulse | epa | CrowdfundingT | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | +2 / +10 (≠) | 1.839,01 | +2 / +10 (≠) | 2.275,60 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | 0 / +2 (≠) | 4.178,69 | +3 / +12 (≠) | 10.022,19 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | +1 / +7 (≠) | 75,80 | +1 / +7 (≠) | 216,77 | +1 / +7 (≠) | 4.980,33 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 95,89 | 0 / +1 (≠) | 166,16 | 0 / +1 (≠) | 421,82 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 23,31 | 0 / 0 (=) | 25,78 |
| SmartPulse | epa | SimpleAuctionT | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 218,86 | 0 / 0 (=) | 309,90 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 22,61 | 0 / 0 (=) | 66,22 | 0 / 0 (=) | 1.905,74 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 17,64 | 0 / 0 (=) | 33,02 | 0 / 0 (=) | 49,80 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 214,66 | 0 / 0 (=) | 239,42 | 0 / 0 (=) | 520,09 |

### CHC y CHC explorativo

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | CHC 180 (explorativo): Δ (estados / transiciones) | CHC 180 (explorativo): Tiempo (s) |
|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 3.355,03 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 1,78 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 2,52 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 326,13 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 1,13 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 3,27 | 0 / 0 (=) | 1,21 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 18,60 | 0 / 0 (=) | 6,56 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 4,84 | 0 / 0 (=) | 1,56 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 4,91 | 0 / 0 (=) | 1,93 |
| SmartPulse | epa | AuctionT | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | — | — |
| SmartPulse | epa | CrowdfundingT | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | — | — |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | — | — |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | +1 / +7 (≠) | 75,80 | — | — |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 95,89 | — | — |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | — | — |
| SmartPulse | epa | SimpleAuctionT | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | — | — |

## Hermanas a revisar

Se comparó por nombre exacto, pero hay otra contraparte de igual alfabeto.

- **AssetTransfer**: elegí 'AssetTransferFixed'; mismo alfabeto que: AssetTransfer
- **AuctionT**: elegí 'AuctionTime_Fix'; mismo alfabeto que: Auction_imdea_bepa, SimpleAuction, SimpleAuctionTime
- **BasicProvenance**: elegí 'BasicProvenanceFixed'; mismo alfabeto que: BasicProvenance
- **CrowdfundingT**: elegí 'CrowdfundingTime_BaseBalanceFix'; mismo alfabeto que: CrowdfundingTime_BaseBalance, CrowdfundingTime_BaseBalanceFixStates
- **DefectiveComponentCounter**: elegí 'DefectiveComponentCounterFixed'; mismo alfabeto que: DefectiveComponentCounter
- **HelloBlockchain**: elegí 'HelloBlockchainFixed'; mismo alfabeto que: HelloBlockchain
- **RefrigeratedTransportation**: elegí 'RefrigeratedTransportationFixed'; mismo alfabeto que: RefrigeratedTransportation
- **SimpleAuctionT**: elegí 'SimpleAuctionTime'; mismo alfabeto que: AuctionTime_Fix, Auction_imdea_bepa, SimpleAuction
- **SimpleMarketplace**: elegí 'SimpleMarketplaceFixed'; mismo alfabeto que: SimpleMarketplace
