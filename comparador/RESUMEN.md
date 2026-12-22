# Resumen de comparaciones

Variantes de este repo vs PASCo `.epa` / `.states`.

## Tiempos (s)

| Benchmark | Modo | Contrato | BMC | Echidna + CHC 180 | Echidna 50k + CHC 180 | CHC 180 | CHC 300 | CHC 180 (secuencial) | CHC 180 (sin aislar) | CHC 180 (explorativo) | CHC 180 (confirmadas) | Echidna (confirmadas) | Echidna 50k (confirmadas) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 16,24 | 262,41 | 353,66 | 228,38 | 228,06 | 661,84 | 1.172,04 | 3.460,02 | 3.458,34 | 7.466,37 | 16.735,04 |
| Azure | epa | BasicProvenance | 0,49 | 8,38 | 14,46 | 8,05 | 8,11 | 11,05 | 11,27 | 2,38 | 2,39 | 2,37 | 5,81 |
| Azure | epa | DefectiveComponentCounter | 0,21 | 7,29 | 15,02 | 5,27 | 5,22 | 5,14 | 5,15 | 2,52 | 3,83 | 1,24 | 4,67 |
| Azure | epa | DigitalLocker | 2,65 | 46,86 | 76,88 | 45,84 | 45,42 | 108,14 | 6.694,33 | 326,13 | 333,83 | 1.069,02 | 2.704,64 |
| Azure | epa | FrequentFlyerRewardsCalculator | 0,38 | 7,61 | 15,35 | 2,52 | 2,71 | 2,69 | 2,67 | 1,13 | 1,72 | 1,49 | 6,33 |
| Azure | epa | HelloBlockchain | 0,36 | 5,71 | 10,88 | 4,23 | 4,18 | 4,42 | 5,25 | 1,68 | 1,64 | 1,74 | 4,46 |
| Azure | epa | RefrigeratedTransportation | 3,29 | 25,49 | 37,51 | 34,00 | 33,70 | 75,75 | 85,19 | 8,28 | 8,31 | 6,64 | 23,01 |
| Azure | epa | RoomThermostat | 0,46 | 8,59 | 16,62 | 6,23 | 6,15 | 9,55 | 12,29 | 2,10 | 2,10 | 4,48 | 13,44 |
| Azure | epa | SimpleMarketplace | 0,51 | 8,41 | 13,64 | 8,36 | 8,31 | 10,89 | 11,72 | 2,86 | 2,85 | 4,23 | 10,81 |
| Azure | states | AssetTransfer | 4,89 | 146,67 | 240,14 | 111,74 | 112,48 | 390,58 | 6.264,67 | — | 101,82 | 56,41 | 285,17 |
| Azure | states | BasicProvenance | 0,32 | 4,82 | 9,58 | 3,77 | 3,73 | 6,26 | 7,65 | — | 2,77 | 4,97 | 11,81 |
| Azure | states | DefectiveComponentCounter | 0,16 | 3,86 | 11,88 | 2,78 | 2,78 | 2,91 | 3,09 | — | 4,42 | 3,10 | 11,41 |
| Azure | states | DigitalLocker | 1,03 | 23,51 | 55,07 | 23,02 | 22,82 | 69,92 | 48.090,86 | — | 24,26 | 47,93 | 146,38 |
| Azure | states | FrequentFlyerRewardsCalculator | 0,44 | 8,66 | 18,38 | 3,08 | 3,13 | 3,48 | 3,60 | — | 3,15 | 3,66 | 16,79 |
| Azure | states | HelloBlockchain | 0,21 | 4,07 | 7,42 | 3,05 | 3,04 | 3,42 | 3,61 | — | 2,33 | 2,79 | 6,99 |
| Azure | states | RefrigeratedTransportation | 1,45 | 13,05 | 20,49 | 10,72 | 10,69 | 30,86 | 44,81 | — | 9,10 | 10,12 | 32,20 |
| Azure | states | RoomThermostat | 0,23 | 4,52 | 9,67 | 3,23 | 3,20 | 5,25 | 8,68 | — | 2,09 | 4,06 | 10,86 |
| Azure | states | SimpleMarketplace | 0,31 | 5,25 | 10,27 | 4,10 | 4,20 | 7,44 | 28,92 | — | 3,01 | 5,39 | 14,05 |
| SmartPulse | epa | Auction | 2,54 | 126,90 | 146,02 | 109,87 | 103,62 | 256,06 | 1.171,69 | 48,03 | 46,20 | 15,57 | 49,21 |
| SmartPulse | epa | Crowdfunding | 3,47 | 1.419,64 | 1.448,70 | 1.367,06 | 1.828,31 | 1.839,01 | 2.275,60 | 744,97 | 552,96 | 27,26 | 138,76 |
| SmartPulse | epa | EPXCrowdsale | 182,17 | 2.433,00 | 2.477,61 | 2.639,39 | 3.603,79 | 4.178,69 | — | 1.316,83 | 904,57 | 38,83 | 138,74 |
| SmartPulse | epa | EscrowVault | 3,73 | 62,05 | 100,88 | 68,84 | 69,32 | 181,60 | 31.712,07 | 310,95 | 309,73 | 562,80 | 1.693,37 |
| SmartPulse | epa | RefundEscrow | 6,30 | 79,16 | 106,05 | 135,95 | 138,01 | 256,13 | 293,25 | 68,56 | 46,76 | 82,42 | 265,65 |
| SmartPulse | epa | RockPaperScissors | 4,06 | 32,64 | 36,50 | 20,50 | 20,35 | 23,31 | 25,78 | 10,31 | 10,67 | 5,77 | 20,10 |
| SmartPulse | epa | SimpleAuction | 3,76 | 158,77 | 211,71 | 104,41 | 103,30 | 218,86 | 309,90 | 44,48 | 45,70 | 18,36 | 83,97 |
| SmartPulse | epa | ValidatorAuction | 196,26 | — | — | — | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | 0,95 | 26,66 | 47,88 | 26,00 | 26,15 | 78,12 | 9.542,15 | — | 20,77 | 22,60 | 76,81 |
| SmartPulse | states | RefundEscrow | 1,21 | 17,19 | 22,38 | 25,04 | 24,98 | 45,48 | 49,80 | — | 15,52 | 10,42 | 31,32 |
| SmartPulse | states | RockPaperScissors | 3,71 | 227,86 | 246,93 | 214,66 | 334,49 | 239,42 | 520,09 | — | 206,43 | 10,27 | 54,28 |
| SmartPulse | states | ValidatorAuction | 44,36 | 9.783,96 | — | 9.653,98 | — | — | — | — | — | — | — |
| Otros | epa | Casino | 1,27 | 20,73 | 37,13 | 13,21 | 13,08 | 23,69 | 28,68 | 8,63 | — | — | — |
| Otros | epa | Lottery | 8,76 | 236,22 | 298,96 | 170,14 | 169,70 | 296,76 | 468,32 | 313,04 | — | — | — |
| Otros | epa | Purchase | 0,82 | 19,87 | 22,74 | 9,07 | 8,94 | 12,06 | 27,55 | 4,39 | — | — | — |
| Otros | epa | Stack | 0,92 | 731,30 | 739,18 | 731,65 | 1.211,92 | 740,07 | 746,93 | 361,36 | — | — | — |
| Otros | states | Casino | 0,43 | 8,15 | 20,14 | 5,62 | 5,60 | 14,93 | 23,62 | — | — | — | — |
| Otros | states | Lottery | 1,55 | 67,64 | 123,73 | 47,39 | 47,43 | 106,96 | 1.094,08 | — | — | — | — |
| Otros | states | Purchase | 0,53 | 12,83 | 17,44 | 5,64 | 5,59 | 10,08 | 213,00 | — | — | — | — |
| Otros | states | Stack | 0,47 | 6,48 | 11,53 | 4,28 | 4,26 | 7,91 | 11,75 | — | — | — | — |

## Transiciones sin decidir (`[¿?]`)

Cantidad de transiciones (una por método) marcadas con `[¿?]` en el grafo de cada variante. El comparador ignora la marca, así que estas transiciones cuentan como presentes en las diferencias con PASCo. `—` indica que la variante no se corrió.

| Benchmark | Modo | Contrato | BMC | Echidna + CHC 180 | Echidna 50k + CHC 180 | CHC 180 | CHC 300 | CHC 180 (secuencial) | CHC 180 (sin aislar) | CHC 180 (explorativo) | CHC 180 (confirmadas) | Echidna (confirmadas) | Echidna 50k (confirmadas) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | BasicProvenance | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | DefectiveComponentCounter | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | DigitalLocker | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | HelloBlockchain | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | RefrigeratedTransportation | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | RoomThermostat | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | epa | SimpleMarketplace | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Azure | states | AssetTransfer | 0 | 0 | 0 | 0 | 0 | 0 | 8 | — | 0 | 0 | 0 |
| Azure | states | BasicProvenance | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| Azure | states | DefectiveComponentCounter | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| Azure | states | DigitalLocker | 0 | 0 | 0 | 0 | 0 | 0 | 54 | — | 0 | 0 | 0 |
| Azure | states | FrequentFlyerRewardsCalculator | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| Azure | states | HelloBlockchain | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| Azure | states | RefrigeratedTransportation | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| Azure | states | RoomThermostat | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| Azure | states | SimpleMarketplace | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| SmartPulse | epa | Auction | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | Crowdfunding | 0 | 7 | 7 | 7 | 6 | 7 | 7 | 10 | 0 | 0 | 0 |
| SmartPulse | epa | EPXCrowdsale | 0 | 3 | 3 | 4 | 3 | 3 | — | 15 | 0 | 0 | 0 |
| SmartPulse | epa | EscrowVault | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | RefundEscrow | 0 | 0 | 0 | 2 | 2 | 2 | 2 | 2 | 0 | 0 | 0 |
| SmartPulse | epa | RockPaperScissors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | SimpleAuction | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | ValidatorAuction | 0 | — | — | — | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| SmartPulse | states | RefundEscrow | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| SmartPulse | states | RockPaperScissors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | 0 | 0 | 0 |
| SmartPulse | states | ValidatorAuction | 0 | 230 | — | 230 | — | — | — | — | — | — | — |
| Otros | epa | Casino | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — |
| Otros | epa | Lottery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — |
| Otros | epa | Purchase | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — |
| Otros | epa | Stack | 0 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | — | — | — |
| Otros | states | Casino | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — | — |
| Otros | states | Lottery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — | — |
| Otros | states | Purchase | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — | — |
| Otros | states | Stack | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — | — | — | — |

## Diferencias con PASCo

Para cada variante, Δ = valor de este repo − valor de PASCo: `+n` si el repo tiene `n` más, `0` si coinciden y `-n` si tiene `n` menos. Al lado, `(=)` si el grafo es el mismo que el de PASCo y `(≠)` si no lo es, según `comparar_digrafos.py` (igual cantidad de estados y de transiciones no implica el mismo grafo). Estados = nodos del grafo; transiciones = aristas (una por método), con el criterio de `comparar_digrafos.py`. Cada variante muestra también su tiempo. `—` indica que la variante no se corrió o que PASCo no tiene grafo para ese contrato. Solo se listan los contratos con contraparte en PASCo (sin `Otros`).

### BMC, CHC y Echidna + CHC

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | BMC: Δ (estados / transiciones) | BMC: Tiempo (s) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | Echidna + CHC 180: Δ (estados / transiciones) | Echidna + CHC 180: Tiempo (s) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 16,24 | 0 / 0 (=) | 228,38 | 0 / 0 (=) | 262,41 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 0,49 | 0 / 0 (=) | 8,05 | 0 / 0 (=) | 8,38 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | -1 / -1 (≠) | 0,21 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 7,29 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 2,65 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 46,86 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 0,38 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 7,61 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 0,36 | 0 / 0 (=) | 4,23 | 0 / 0 (=) | 5,71 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 3,29 | 0 / 0 (=) | 34,00 | 0 / 0 (=) | 25,49 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 0,46 | 0 / 0 (=) | 6,23 | 0 / 0 (=) | 8,59 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 0,51 | 0 / 0 (=) | 8,36 | 0 / 0 (=) | 8,41 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 4,89 | 0 / 0 (=) | 111,74 | 0 / 0 (=) | 146,67 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 0,32 | 0 / 0 (=) | 3,77 | 0 / 0 (=) | 4,82 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | -1 / -1 (≠) | 0,16 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 3,86 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 1,03 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 23,51 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 0,44 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 8,66 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 0,21 | 0 / 0 (=) | 3,05 | 0 / 0 (=) | 4,07 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 1,45 | 0 / 0 (=) | 10,72 | 0 / 0 (=) | 13,05 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 0,23 | 0 / 0 (=) | 3,23 | 0 / 0 (=) | 4,52 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 0,31 | 0 / 0 (=) | 4,10 | 0 / 0 (=) | 5,25 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 2,54 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 126,90 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 3,47 | +2 / +10 (≠) | 1.367,06 | +2 / +10 (≠) | 1.419,64 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | +1 / +4 (≠) | 182,17 | 0 / +2 (≠) | 2.639,39 | 0 / +2 (≠) | 2.433,00 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 3,73 | 0 / 0 (=) | 68,84 | 0 / 0 (=) | 62,05 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / 0 (=) | 6,30 | 0 / +1 (≠) | 135,95 | 0 / +1 (≠) | 79,16 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 4,06 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 32,64 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 3,76 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 158,77 |
| SmartPulse | epa | ValidatorAuction | ValidatorAuction | 7 / 14 | +1 / +35 (≠) | 196,26 | — | — | — | — |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 0,95 | 0 / 0 (=) | 26,00 | 0 / 0 (=) | 26,66 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 1,21 | 0 / 0 (=) | 25,04 | 0 / 0 (=) | 17,19 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 3,71 | 0 / 0 (=) | 214,66 | 0 / 0 (=) | 227,86 |
| SmartPulse | states | ValidatorAuction | ValidatorAuction | 6 / 10 | 0 / +21 (≠) | 44,36 | +1 / +230 (≠) | 9.653,98 | +1 / +230 (≠) | 9.783,96 |

### CHC 180 y CHC 300

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | CHC 300: Δ (estados / transiciones) | CHC 300: Tiempo (s) |
|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 228,38 | 0 / 0 (=) | 228,06 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 8,05 | 0 / 0 (=) | 8,11 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 5,22 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 45,42 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 2,71 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 4,23 | 0 / 0 (=) | 4,18 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 34,00 | 0 / 0 (=) | 33,70 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 6,23 | 0 / 0 (=) | 6,15 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 8,36 | 0 / 0 (=) | 8,31 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 111,74 | 0 / 0 (=) | 112,48 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 3,77 | 0 / 0 (=) | 3,73 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 2,78 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 22,82 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 3,13 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 3,05 | 0 / 0 (=) | 3,04 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 10,72 | 0 / 0 (=) | 10,69 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 3,23 | 0 / 0 (=) | 3,20 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 4,10 | 0 / 0 (=) | 4,20 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 103,62 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | +2 / +9 (≠) | 1.828,31 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | 0 / +2 (≠) | 3.603,79 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 68,84 | 0 / 0 (=) | 69,32 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 135,95 | 0 / +1 (≠) | 138,01 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 20,35 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 103,30 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 26,00 | 0 / 0 (=) | 26,15 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 25,04 | 0 / 0 (=) | 24,98 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 214,66 | 0 / 0 (=) | 334,49 |
| SmartPulse | states | ValidatorAuction | ValidatorAuction | 6 / 10 | +1 / +230 (≠) | 9.653,98 | — | — |

### Echidna + CHC y Echidna 50k + CHC

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | Echidna + CHC 180: Δ (estados / transiciones) | Echidna + CHC 180: Tiempo (s) | Echidna 50k + CHC 180: Δ (estados / transiciones) | Echidna 50k + CHC 180: Tiempo (s) |
|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 262,41 | 0 / 0 (=) | 353,66 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 8,38 | 0 / 0 (=) | 14,46 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 7,29 | 0 / 0 (=) | 15,02 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 46,86 | 0 / 0 (=) | 76,88 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 7,61 | 0 / 0 (=) | 15,35 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 5,71 | 0 / 0 (=) | 10,88 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 25,49 | 0 / 0 (=) | 37,51 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 8,59 | 0 / 0 (=) | 16,62 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 8,41 | 0 / 0 (=) | 13,64 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 146,67 | 0 / 0 (=) | 240,14 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 4,82 | 0 / 0 (=) | 9,58 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 3,86 | 0 / 0 (=) | 11,88 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 23,51 | 0 / 0 (=) | 55,07 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 8,66 | 0 / 0 (=) | 18,38 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 4,07 | 0 / 0 (=) | 7,42 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 13,05 | 0 / 0 (=) | 20,49 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 4,52 | 0 / 0 (=) | 9,67 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 5,25 | 0 / 0 (=) | 10,27 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 126,90 | 0 / 0 (=) | 146,02 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.419,64 | +2 / +10 (≠) | 1.448,70 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.433,00 | 0 / +2 (≠) | 2.477,61 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 62,05 | 0 / 0 (=) | 100,88 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 79,16 | 0 / +1 (≠) | 106,05 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 32,64 | 0 / 0 (=) | 36,50 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 158,77 | 0 / 0 (=) | 211,71 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 26,66 | 0 / 0 (=) | 47,88 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 17,19 | 0 / 0 (=) | 22,38 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 227,86 | 0 / 0 (=) | 246,93 |
| SmartPulse | states | ValidatorAuction | ValidatorAuction | 6 / 10 | +1 / +230 (≠) | 9.783,96 | — | — |

### CHC, CHC secuencial y CHC sin aislar

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | CHC 180 (secuencial): Δ (estados / transiciones) | CHC 180 (secuencial): Tiempo (s) | CHC 180 (sin aislar): Δ (estados / transiciones) | CHC 180 (sin aislar): Tiempo (s) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 228,38 | 0 / 0 (=) | 661,84 | 0 / 0 (=) | 1.172,04 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 8,05 | 0 / 0 (=) | 11,05 | 0 / 0 (=) | 11,27 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 5,14 | 0 / 0 (=) | 5,15 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 108,14 | 0 / 0 (=) | 6.694,33 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 2,69 | 0 / 0 (=) | 2,67 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 4,23 | 0 / 0 (=) | 4,42 | 0 / 0 (=) | 5,25 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 34,00 | 0 / 0 (=) | 75,75 | 0 / 0 (=) | 85,19 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 6,23 | 0 / 0 (=) | 9,55 | 0 / 0 (=) | 12,29 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 8,36 | 0 / 0 (=) | 10,89 | 0 / 0 (=) | 11,72 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 111,74 | 0 / 0 (=) | 390,58 | 0 / +1 (≠) | 6.264,67 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 3,77 | 0 / 0 (=) | 6,26 | 0 / 0 (=) | 7,65 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 2,91 | 0 / 0 (=) | 3,09 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 69,92 | 0 / +45 (≠) | 48.090,86 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 3,48 | 0 / 0 (=) | 3,60 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 3,05 | 0 / 0 (=) | 3,42 | 0 / 0 (=) | 3,61 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 10,72 | 0 / 0 (=) | 30,86 | 0 / 0 (=) | 44,81 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 3,23 | 0 / 0 (=) | 5,25 | 0 / 0 (=) | 8,68 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 4,10 | 0 / 0 (=) | 7,44 | 0 / 0 (=) | 28,92 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 256,06 | 0 / 0 (=) | 1.171,69 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | +2 / +10 (≠) | 1.839,01 | +2 / +10 (≠) | 2.275,60 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | 0 / +2 (≠) | 4.178,69 | — | — |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 68,84 | 0 / 0 (=) | 181,60 | 0 / 0 (=) | 31.712,07 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 135,95 | 0 / +1 (≠) | 256,13 | 0 / +1 (≠) | 293,25 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 23,31 | 0 / 0 (=) | 25,78 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 218,86 | 0 / 0 (=) | 309,90 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 26,00 | 0 / 0 (=) | 78,12 | 0 / 0 (=) | 9.542,15 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 25,04 | 0 / 0 (=) | 45,48 | 0 / 0 (=) | 49,80 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 214,66 | 0 / 0 (=) | 239,42 | 0 / 0 (=) | 520,09 |
| SmartPulse | states | ValidatorAuction | ValidatorAuction | 6 / 10 | +1 / +230 (≠) | 9.653,98 | — | — | — | — |

### CHC y CHC explorativo

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180: Δ (estados / transiciones) | CHC 180: Tiempo (s) | CHC 180 (explorativo): Δ (estados / transiciones) | CHC 180 (explorativo): Tiempo (s) |
|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 228,38 | 0 / 0 (=) | 3.460,02 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 8,05 | 0 / 0 (=) | 2,38 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 2,52 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 326,13 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 1,13 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 4,23 | 0 / 0 (=) | 1,68 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 34,00 | 0 / 0 (=) | 8,28 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 6,23 | 0 / 0 (=) | 2,10 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 8,36 | 0 / 0 (=) | 2,86 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 48,03 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | +2 / +13 (≠) | 744,97 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | +6 / +14 (≠) | 1.316,83 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 68,84 | 0 / 0 (=) | 310,95 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 135,95 | 0 / +1 (≠) | 68,56 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 10,31 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 44,48 |

### CHC confirmadas, Echidna confirmadas y Echidna 50k confirmadas

| Benchmark | Modo | Contrato | Contraparte | PASCo (estados / transiciones) | CHC 180 (confirmadas): Δ (estados / transiciones) | CHC 180 (confirmadas): Tiempo (s) | Echidna (confirmadas): Δ (estados / transiciones) | Echidna (confirmadas): Tiempo (s) | Echidna 50k (confirmadas): Δ (estados / transiciones) | Echidna 50k (confirmadas): Tiempo (s) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 3.458,34 | -5 / -21 (≠) | 7.466,37 | -3 / -14 (≠) | 16.735,04 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 2,39 | 0 / 0 (=) | 2,37 | 0 / 0 (=) | 5,81 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 3,83 | 0 / 0 (=) | 1,24 | 0 / 0 (=) | 4,67 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 333,83 | 0 / -1 (≠) | 1.069,02 | 0 / 0 (=) | 2.704,64 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 1,72 | 0 / -1 (≠) | 1,49 | 0 / 0 (=) | 6,33 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 1,64 | 0 / 0 (=) | 1,74 | 0 / 0 (=) | 4,46 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 8,31 | 0 / -3 (≠) | 6,64 | 0 / -1 (≠) | 23,01 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 2,10 | 0 / 0 (=) | 4,48 | 0 / 0 (=) | 13,44 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 2,85 | 0 / 0 (=) | 4,23 | 0 / 0 (=) | 10,81 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 101,82 | -6 / -21 (≠) | 56,41 | -4 / -12 (≠) | 285,17 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 2,77 | 0 / 0 (=) | 4,97 | 0 / 0 (=) | 11,81 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 4,42 | 0 / 0 (=) | 3,10 | 0 / 0 (=) | 11,41 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 24,26 | 0 / -1 (≠) | 47,93 | 0 / 0 (=) | 146,38 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 3,15 | 0 / -1 (≠) | 3,66 | 0 / -1 (≠) | 16,79 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 2,33 | 0 / 0 (=) | 2,79 | 0 / 0 (=) | 6,99 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 9,10 | 0 / -2 (≠) | 10,12 | 0 / -2 (≠) | 32,20 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 2,09 | 0 / 0 (=) | 4,06 | 0 / 0 (=) | 10,86 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 3,01 | 0 / 0 (=) | 5,39 | 0 / 0 (=) | 14,05 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 46,20 | -1 / -10 (≠) | 15,57 | -1 / -9 (≠) | 49,21 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | 0 / +3 (≠) | 552,96 | -3 / -13 (≠) | 27,26 | -1 / -5 (≠) | 138,76 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / -1 (≠) | 904,57 | -1 / -9 (≠) | 38,83 | -1 / -9 (≠) | 138,74 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 309,73 | 0 / -1 (≠) | 562,80 | 0 / 0 (=) | 1.693,37 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | -1 / -3 (≠) | 46,76 | 0 / -1 (≠) | 82,42 | 0 / -1 (≠) | 265,65 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 10,67 | -1 / -3 (≠) | 5,77 | 0 / -1 (≠) | 20,10 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 45,70 | -4 / -21 (≠) | 18,36 | -3 / -20 (≠) | 83,97 |
| SmartPulse | states | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 20,77 | 0 / -1 (≠) | 22,60 | 0 / -1 (≠) | 76,81 |
| SmartPulse | states | RefundEscrow | RefundEscrow | 4 / 9 | 0 / 0 (=) | 15,52 | 0 / -1 (≠) | 10,42 | 0 / 0 (=) | 31,32 |
| SmartPulse | states | RockPaperScissors | RockPaperScissors | 7 / 12 | 0 / 0 (=) | 206,43 | -3 / -9 (≠) | 10,27 | 0 / -5 (≠) | 54,28 |

## Rondas y consultas

### BMC

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 4 / 3 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 0 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 0 | 727 | 244 / 483 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 21 | 0 | 0 | 412 | 62 / 350 / 0 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 5 | 5 | 0 | 0 | 7 | 2 / 5 / 0 | 1 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 14 | 0 | 0 | 128 | 23 / 105 / 0 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 86 | 86 | 0 | 0 | 666 | 131 / 535 / 0 | 194 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 28 | 0 | 0 | 111 | 71 / 40 / 0 | 83 / 28 / 0 |
| SmartPulse | epa | Crowdfunding | 51 | 51 | 0 | 0 | 192 | 100 / 92 / 0 | 161 / 31 / 0 |
| SmartPulse | epa | EPXCrowdsale | 33 | 33 | 0 | 0 | 147 | 70 / 77 / 0 | 126 / 21 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 0 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 28 | 0 | 0 | 116 | 48 / 68 / 0 | 102 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | ValidatorAuction | 52 | 52 | 0 | 0 | 288 | 126 / 162 / 0 | 239 / 49 / 0 |
| SmartPulse | epa | **Total** | 304 | 304 | 0 | 0 | 1.240 | 604 / 636 / 0 | 1.042 / 198 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 0 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 15 | 0 | 0 | 68 | 19 / 49 / 0 | 18 / 48 / 2 |
| SmartPulse | states | ValidatorAuction | 13 | 13 | 0 | 0 | 132 | 48 / 84 / 0 | 40 / 90 / 2 |
| SmartPulse | states | **Total** | 48 | 48 | 0 | 0 | 333 | 109 / 224 / 0 | 108 / 217 / 8 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 17 | 17 | 0 | 0 | 29 | 21 / 8 / 0 | 22 / 7 / 0 |
| Otros | epa | **Total** | 112 | 112 | 0 | 0 | 354 | 127 / 227 / 0 | 307 / 47 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 0 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 0 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 0 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### Echidna + CHC 180

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 0 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 0 | 727 | 245 / 482 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 21 | 0 | 0 | 412 | 62 / 350 / 0 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 14 | 0 | 0 | 128 | 23 / 105 / 0 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 87 | 0 | 0 | 667 | 132 / 535 / 0 | 195 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 27 | 1 | 0 | 103 | 68 / 34 / 1 | 83 / 20 / 0 |
| SmartPulse | epa | Crowdfunding | 55 | 39 | 16 | 7 | 198 | 84 / 92 / 22 | 166 / 32 / 0 |
| SmartPulse | epa | EPXCrowdsale | 31 | 25 | 6 | 10 | 114 | 58 / 48 / 8 | 95 / 19 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 0 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 28 | 0 | 0 | 103 | 47 / 56 / 0 | 89 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | **Total** | 254 | 231 | 23 | 17 | 904 | 446 / 427 / 31 | 764 / 140 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 0 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 14 | 1 | 1 | 76 | 19 / 56 / 1 | 18 / 56 / 2 |
| SmartPulse | states | ValidatorAuction | 15 | 0 | 15 | 15 | 332 | 25 / 44 / 263 | 48 / 282 / 2 |
| SmartPulse | states | **Total** | 50 | 34 | 16 | 16 | 541 | 86 / 191 / 264 | 116 / 417 / 8 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 18 | 14 | 4 | 4 | 33 | 22 / 7 / 4 | 23 / 10 / 0 |
| Otros | epa | **Total** | 113 | 109 | 4 | 4 | 358 | 128 / 226 / 4 | 308 / 50 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 0 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 0 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 0 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### Echidna 50k + CHC 180

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 0 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 0 | 727 | 245 / 482 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 21 | 0 | 0 | 412 | 62 / 350 / 0 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 14 | 0 | 0 | 128 | 23 / 105 / 0 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 87 | 0 | 0 | 667 | 132 / 535 / 0 | 195 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 27 | 1 | 0 | 103 | 68 / 34 / 1 | 83 / 20 / 0 |
| SmartPulse | epa | Crowdfunding | 55 | 39 | 16 | 7 | 198 | 84 / 92 / 22 | 166 / 32 / 0 |
| SmartPulse | epa | EPXCrowdsale | 31 | 25 | 6 | 10 | 114 | 58 / 48 / 8 | 95 / 19 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 0 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 28 | 0 | 0 | 103 | 47 / 56 / 0 | 89 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | **Total** | 254 | 231 | 23 | 17 | 904 | 446 / 427 / 31 | 764 / 140 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 0 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 14 | 1 | 1 | 76 | 19 / 56 / 1 | 18 / 56 / 2 |
| SmartPulse | states | **Total** | 35 | 34 | 1 | 1 | 209 | 61 / 147 / 1 | 68 / 135 / 6 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 18 | 14 | 4 | 4 | 33 | 22 / 7 / 4 | 23 / 10 / 0 |
| Otros | epa | **Total** | 113 | 109 | 4 | 4 | 358 | 128 / 226 / 4 | 308 / 50 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 0 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 0 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 0 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### CHC 180

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 0 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 0 | 727 | 245 / 482 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 21 | 0 | 0 | 412 | 62 / 350 / 0 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 14 | 0 | 0 | 128 | 23 / 105 / 0 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 87 | 0 | 0 | 667 | 132 / 535 / 0 | 195 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 27 | 1 | 0 | 103 | 68 / 34 / 1 | 83 / 20 / 0 |
| SmartPulse | epa | Crowdfunding | 55 | 39 | 16 | 7 | 198 | 84 / 92 / 22 | 166 / 32 / 0 |
| SmartPulse | epa | EPXCrowdsale | 34 | 24 | 10 | 13 | 118 | 55 / 49 / 14 | 99 / 19 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 0 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 23 | 5 | 0 | 103 | 41 / 56 / 6 | 89 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | **Total** | 257 | 225 | 32 | 20 | 908 | 437 / 428 / 43 | 768 / 140 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 0 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 14 | 1 | 1 | 76 | 19 / 56 / 1 | 18 / 56 / 2 |
| SmartPulse | states | ValidatorAuction | 15 | 0 | 15 | 15 | 332 | 25 / 44 / 263 | 48 / 282 / 2 |
| SmartPulse | states | **Total** | 50 | 34 | 16 | 16 | 541 | 86 / 191 / 264 | 116 / 417 / 8 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 18 | 14 | 4 | 4 | 33 | 22 / 7 / 4 | 23 / 10 / 0 |
| Otros | epa | **Total** | 113 | 109 | 4 | 4 | 358 | 128 / 226 / 4 | 308 / 50 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 0 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 0 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 0 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### CHC 300

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 0 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 0 | 727 | 245 / 482 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 21 | 0 | 0 | 412 | 62 / 350 / 0 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 14 | 0 | 0 | 128 | 23 / 105 / 0 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 87 | 0 | 0 | 667 | 132 / 535 / 0 | 195 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 27 | 1 | 0 | 103 | 68 / 34 / 1 | 83 / 20 / 0 |
| SmartPulse | epa | Crowdfunding | 55 | 41 | 14 | 5 | 197 | 84 / 93 / 20 | 166 / 31 / 0 |
| SmartPulse | epa | EPXCrowdsale | 31 | 25 | 6 | 10 | 114 | 58 / 48 / 8 | 95 / 19 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 0 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 23 | 5 | 0 | 103 | 41 / 56 / 6 | 89 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | **Total** | 254 | 228 | 26 | 15 | 903 | 440 / 428 / 35 | 764 / 139 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 0 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 14 | 1 | 1 | 76 | 19 / 56 / 1 | 18 / 56 / 2 |
| SmartPulse | states | **Total** | 35 | 34 | 1 | 1 | 209 | 61 / 147 / 1 | 68 / 135 / 6 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 18 | 14 | 4 | 4 | 33 | 22 / 7 / 4 | 23 / 10 / 0 |
| Otros | epa | **Total** | 113 | 109 | 4 | 4 | 358 | 128 / 226 / 4 | 308 / 50 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 0 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 0 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 0 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### CHC 180 (secuencial)

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 0 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 0 | 727 | 245 / 482 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 21 | 0 | 0 | 412 | 62 / 350 / 0 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 14 | 0 | 0 | 128 | 23 / 105 / 0 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 87 | 0 | 0 | 667 | 132 / 535 / 0 | 195 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 27 | 1 | 0 | 103 | 68 / 34 / 1 | 83 / 20 / 0 |
| SmartPulse | epa | Crowdfunding | 55 | 39 | 16 | 7 | 198 | 84 / 92 / 22 | 166 / 32 / 0 |
| SmartPulse | epa | EPXCrowdsale | 31 | 25 | 6 | 10 | 114 | 58 / 48 / 8 | 95 / 19 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 0 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 23 | 5 | 0 | 103 | 41 / 56 / 6 | 89 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | **Total** | 254 | 226 | 28 | 17 | 904 | 440 / 427 / 37 | 764 / 140 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 0 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 14 | 1 | 1 | 76 | 19 / 56 / 1 | 18 / 56 / 2 |
| SmartPulse | states | **Total** | 35 | 34 | 1 | 1 | 209 | 61 / 147 / 1 | 68 / 135 / 6 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 18 | 14 | 4 | 4 | 33 | 22 / 7 / 4 | 23 / 10 / 0 |
| Otros | epa | **Total** | 113 | 109 | 4 | 4 | 358 | 128 / 226 / 4 | 308 / 50 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 0 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 0 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 0 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### CHC 180 (sin aislar)

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 70 | 70 | 0 | 0 | 434 | 121 / 313 / 0 | 401 / 33 / 0 |
| Azure | epa | BasicProvenance | 13 | 13 | 0 | 0 | 20 | 12 / 8 / 0 | 16 / 4 / 0 |
| Azure | epa | DefectiveComponentCounter | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | DigitalLocker | 33 | 33 | 0 | 12 | 149 | 41 / 108 / 0 | 137 / 12 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 7 | 5 / 2 / 0 | 5 / 2 / 0 |
| Azure | epa | HelloBlockchain | 11 | 11 | 0 | 0 | 14 | 8 / 6 / 0 | 11 / 3 / 0 |
| Azure | epa | RefrigeratedTransportation | 18 | 18 | 0 | 0 | 48 | 29 / 19 / 0 | 39 / 9 / 0 |
| Azure | epa | RoomThermostat | 13 | 13 | 0 | 0 | 25 | 13 / 12 / 0 | 21 / 4 / 0 |
| Azure | epa | SimpleMarketplace | 13 | 13 | 0 | 0 | 23 | 11 / 12 / 0 | 19 / 4 / 0 |
| Azure | epa | **Total** | 185 | 185 | 0 | 12 | 727 | 245 / 482 / 0 | 654 / 73 / 0 |
| Azure | states | AssetTransfer | 21 | 18 | 3 | 6 | 412 | 55 / 349 / 8 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 11 | 3 | 9 | 128 | 14 / 60 / 54 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 81 | 6 | 15 | 667 | 116 / 489 / 62 | 195 / 454 / 18 |
| SmartPulse | epa | Auction | 28 | 25 | 3 | 3 | 103 | 66 / 34 / 3 | 83 / 20 / 0 |
| SmartPulse | epa | Crowdfunding | 55 | 39 | 16 | 9 | 198 | 84 / 92 / 22 | 166 / 32 / 0 |
| SmartPulse | epa | EscrowVault | 35 | 35 | 0 | 12 | 166 | 62 / 104 / 0 | 153 / 13 / 0 |
| SmartPulse | epa | RefundEscrow | 28 | 24 | 4 | 0 | 103 | 42 / 56 / 5 | 89 / 14 / 0 |
| SmartPulse | epa | RockPaperScissors | 21 | 21 | 0 | 0 | 35 | 17 / 18 / 0 | 29 / 6 / 0 |
| SmartPulse | epa | SimpleAuction | 56 | 56 | 0 | 0 | 185 | 110 / 75 / 0 | 149 / 36 / 0 |
| SmartPulse | epa | **Total** | 223 | 200 | 23 | 24 | 790 | 381 / 379 / 30 | 669 / 121 / 0 |
| SmartPulse | states | EscrowVault | 11 | 11 | 0 | 6 | 86 | 25 / 61 / 0 | 32 / 52 / 2 |
| SmartPulse | states | RefundEscrow | 9 | 9 | 0 | 0 | 47 | 17 / 30 / 0 | 18 / 27 / 2 |
| SmartPulse | states | RockPaperScissors | 15 | 14 | 1 | 2 | 76 | 19 / 56 / 1 | 18 / 56 / 2 |
| SmartPulse | states | **Total** | 35 | 34 | 1 | 8 | 209 | 61 / 147 / 1 | 68 / 135 / 6 |
| Otros | epa | Casino | 25 | 25 | 0 | 0 | 64 | 28 / 36 / 0 | 55 / 9 / 0 |
| Otros | epa | Lottery | 54 | 54 | 0 | 0 | 228 | 65 / 163 / 0 | 202 / 26 / 0 |
| Otros | epa | Purchase | 16 | 16 | 0 | 0 | 33 | 13 / 20 / 0 | 28 / 5 / 0 |
| Otros | epa | Stack | 18 | 14 | 4 | 4 | 33 | 22 / 7 / 4 | 23 / 10 / 0 |
| Otros | epa | **Total** | 113 | 109 | 4 | 4 | 358 | 128 / 226 / 4 | 308 / 50 / 0 |
| Otros | states | Casino | 9 | 9 | 0 | 0 | 44 | 17 / 27 / 0 | 15 / 27 / 2 |
| Otros | states | Lottery | 15 | 15 | 0 | 3 | 170 | 23 / 147 / 0 | 48 / 120 / 2 |
| Otros | states | Purchase | 10 | 10 | 0 | 1 | 38 | 9 / 29 / 0 | 16 / 20 / 2 |
| Otros | states | Stack | 9 | 9 | 0 | 0 | 23 | 11 / 12 / 0 | 6 / 15 / 2 |
| Otros | states | **Total** | 43 | 43 | 0 | 4 | 275 | 60 / 215 / 0 | 85 / 182 / 8 |

### CHC 180 (explorativo)

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 9 | 9 | 0 | 8 | 31.744 | 32 / 31.712 / 0 | 0 / 31.744 / 0 |
| Azure | epa | BasicProvenance | 3 | 3 | 0 | 0 | 16 | 4 / 12 / 0 | 0 / 16 / 0 |
| Azure | epa | DefectiveComponentCounter | 2 | 2 | 0 | 0 | 4 | 2 / 2 / 0 | 0 / 4 / 0 |
| Azure | epa | DigitalLocker | 6 | 6 | 0 | 0 | 6.144 | 12 / 6.132 / 0 | 0 / 6.144 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 2 | 2 | 0 | 0 | 4 | 2 / 2 / 0 | 0 / 4 / 0 |
| Azure | epa | HelloBlockchain | 3 | 3 | 0 | 0 | 12 | 3 / 9 / 0 | 0 / 12 / 0 |
| Azure | epa | RefrigeratedTransportation | 3 | 3 | 0 | 0 | 48 | 8 / 40 / 0 | 0 / 48 / 0 |
| Azure | epa | RoomThermostat | 3 | 3 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 32 / 0 |
| Azure | epa | SimpleMarketplace | 3 | 3 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 32 / 0 |
| Azure | epa | **Total** | 34 | 34 | 0 | 8 | 38.036 | 71 / 37.965 / 0 | 0 / 38.036 / 0 |
| SmartPulse | epa | Auction | 5 | 5 | 0 | 0 | 176 | 20 / 156 / 0 | 0 / 176 / 0 |
| SmartPulse | epa | Crowdfunding | 9 | 4 | 5 | 4 | 608 | 24 / 574 / 10 | 0 / 608 / 0 |
| SmartPulse | epa | EPXCrowdsale | 11 | 7 | 4 | 4 | 832 | 16 / 801 / 15 | 0 / 832 / 0 |
| SmartPulse | epa | EscrowVault | 5 | 5 | 0 | 0 | 3.328 | 13 / 3.315 / 0 | 0 / 3.328 / 0 |
| SmartPulse | epa | RefundEscrow | 5 | 3 | 2 | 0 | 640 | 12 / 626 / 2 | 0 / 640 / 0 |
| SmartPulse | epa | RockPaperScissors | 5 | 5 | 0 | 0 | 48 | 6 / 42 / 0 | 0 / 48 / 0 |
| SmartPulse | epa | SimpleAuction | 9 | 9 | 0 | 0 | 336 | 33 / 303 / 0 | 0 / 336 / 0 |
| SmartPulse | epa | **Total** | 49 | 38 | 11 | 8 | 5.968 | 124 / 5.817 / 27 | 0 / 5.968 / 0 |
| Otros | epa | Casino | 4 | 4 | 0 | 0 | 288 | 9 / 279 / 0 | 0 / 288 / 0 |
| Otros | epa | Lottery | 10 | 10 | 0 | 0 | 5.376 | 26 / 5.350 / 0 | 0 / 5.376 / 0 |
| Otros | epa | Purchase | 4 | 4 | 0 | 0 | 80 | 5 / 75 / 0 | 0 / 80 / 0 |
| Otros | epa | Stack | 4 | 2 | 2 | 2 | 20 | 7 / 11 / 2 | 0 / 20 / 0 |
| Otros | epa | **Total** | 22 | 20 | 2 | 2 | 5.764 | 47 / 5.715 / 2 | 0 / 5.764 / 0 |

### CHC 180 (confirmadas)

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 9 | 9 | 0 | 8 | 31.744 | 32 / 31.712 / 0 | 0 / 31.744 / 0 |
| Azure | epa | BasicProvenance | 3 | 3 | 0 | 0 | 16 | 4 / 12 / 0 | 0 / 16 / 0 |
| Azure | epa | DefectiveComponentCounter | 2 | 2 | 0 | 0 | 4 | 2 / 2 / 0 | 0 / 4 / 0 |
| Azure | epa | DigitalLocker | 6 | 6 | 0 | 0 | 6.144 | 12 / 6.132 / 0 | 0 / 6.144 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 2 | 2 | 0 | 0 | 4 | 2 / 2 / 0 | 0 / 4 / 0 |
| Azure | epa | HelloBlockchain | 3 | 3 | 0 | 0 | 12 | 3 / 9 / 0 | 0 / 12 / 0 |
| Azure | epa | RefrigeratedTransportation | 3 | 3 | 0 | 0 | 48 | 8 / 40 / 0 | 0 / 48 / 0 |
| Azure | epa | RoomThermostat | 3 | 3 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 32 / 0 |
| Azure | epa | SimpleMarketplace | 3 | 3 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 32 / 0 |
| Azure | epa | **Total** | 34 | 34 | 0 | 8 | 38.036 | 71 / 37.965 / 0 | 0 / 38.036 / 0 |
| Azure | states | AssetTransfer | 13 | 13 | 0 | 0 | 1.012 | 32 / 980 / 0 | 0 / 1.010 / 2 |
| Azure | states | BasicProvenance | 6 | 6 | 0 | 0 | 23 | 4 / 19 / 0 | 0 / 21 / 2 |
| Azure | states | DefectiveComponentCounter | 5 | 5 | 0 | 0 | 8 | 2 / 6 / 0 | 0 / 6 / 2 |
| Azure | states | DigitalLocker | 9 | 9 | 0 | 0 | 332 | 12 / 320 / 0 | 0 / 330 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 5 | 5 | 0 | 0 | 8 | 3 / 5 / 0 | 0 / 6 / 2 |
| Azure | states | HelloBlockchain | 5 | 5 | 0 | 0 | 12 | 3 / 9 / 0 | 0 / 10 / 2 |
| Azure | states | RefrigeratedTransportation | 7 | 7 | 0 | 0 | 54 | 8 / 46 / 0 | 0 / 52 / 2 |
| Azure | states | RoomThermostat | 5 | 5 | 0 | 0 | 16 | 4 / 12 / 0 | 0 / 14 / 2 |
| Azure | states | SimpleMarketplace | 6 | 6 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 30 / 2 |
| Azure | states | **Total** | 61 | 61 | 0 | 0 | 1.497 | 72 / 1.425 / 0 | 0 / 1.479 / 18 |
| SmartPulse | epa | Auction | 5 | 5 | 0 | 0 | 176 | 20 / 156 / 0 | 0 / 176 / 0 |
| SmartPulse | epa | Crowdfunding | 7 | 4 | 3 | 3 | 480 | 24 / 449 / 7 | 0 / 480 / 0 |
| SmartPulse | epa | EPXCrowdsale | 5 | 2 | 3 | 3 | 352 | 16 / 324 / 12 | 0 / 352 / 0 |
| SmartPulse | epa | EscrowVault | 5 | 5 | 0 | 0 | 3.328 | 13 / 3.315 / 0 | 0 / 3.328 / 0 |
| SmartPulse | epa | RefundEscrow | 4 | 3 | 1 | 0 | 512 | 10 / 501 / 1 | 0 / 512 / 0 |
| SmartPulse | epa | RockPaperScissors | 5 | 5 | 0 | 0 | 48 | 6 / 42 / 0 | 0 / 48 / 0 |
| SmartPulse | epa | SimpleAuction | 9 | 9 | 0 | 0 | 336 | 33 / 303 / 0 | 0 / 336 / 0 |
| SmartPulse | epa | **Total** | 40 | 33 | 7 | 6 | 5.232 | 122 / 5.090 / 20 | 0 / 5.232 / 0 |
| SmartPulse | states | EscrowVault | 7 | 7 | 0 | 0 | 134 | 13 / 121 / 0 | 0 / 132 / 2 |
| SmartPulse | states | RefundEscrow | 6 | 6 | 0 | 0 | 59 | 9 / 50 / 0 | 0 / 57 / 2 |
| SmartPulse | states | RockPaperScissors | 9 | 8 | 1 | 1 | 135 | 12 / 122 / 1 | 0 / 133 / 2 |
| SmartPulse | states | **Total** | 22 | 21 | 1 | 1 | 328 | 34 / 293 / 1 | 0 / 322 / 6 |

### Echidna (confirmadas)

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 4 | 0 | 4 | 0 | 14.336 | 11 / 0 / 14.325 | 0 / 14.336 / 0 |
| Azure | epa | BasicProvenance | 3 | 0 | 3 | 0 | 16 | 4 / 0 / 12 | 0 / 16 / 0 |
| Azure | epa | DefectiveComponentCounter | 2 | 0 | 2 | 0 | 4 | 2 / 0 / 2 | 0 / 4 / 0 |
| Azure | epa | DigitalLocker | 6 | 0 | 6 | 0 | 6.144 | 11 / 0 / 6.133 | 0 / 6.144 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 2 | 0 | 2 | 0 | 4 | 1 / 0 / 3 | 0 / 4 / 0 |
| Azure | epa | HelloBlockchain | 3 | 0 | 3 | 0 | 12 | 3 / 0 / 9 | 0 / 12 / 0 |
| Azure | epa | RefrigeratedTransportation | 3 | 0 | 3 | 0 | 48 | 5 / 0 / 43 | 0 / 48 / 0 |
| Azure | epa | RoomThermostat | 3 | 0 | 3 | 0 | 32 | 4 / 0 / 28 | 0 / 32 / 0 |
| Azure | epa | SimpleMarketplace | 3 | 0 | 3 | 0 | 32 | 4 / 0 / 28 | 0 / 32 / 0 |
| Azure | epa | **Total** | 29 | 0 | 29 | 0 | 20.628 | 45 / 0 / 20.583 | 0 / 20.628 / 0 |
| Azure | states | AssetTransfer | 7 | 0 | 7 | 0 | 453 | 11 / 0 / 442 | 0 / 451 / 2 |
| Azure | states | BasicProvenance | 6 | 0 | 6 | 0 | 30 | 4 / 0 / 26 | 0 / 28 / 2 |
| Azure | states | DefectiveComponentCounter | 5 | 0 | 5 | 0 | 11 | 2 / 0 / 9 | 0 / 9 / 2 |
| Azure | states | DigitalLocker | 9 | 0 | 9 | 0 | 387 | 11 / 0 / 376 | 0 / 385 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 5 | 0 | 5 | 0 | 11 | 2 / 0 / 9 | 0 / 9 / 2 |
| Azure | states | HelloBlockchain | 5 | 0 | 5 | 0 | 17 | 3 / 0 / 14 | 0 / 15 / 2 |
| Azure | states | RefrigeratedTransportation | 7 | 0 | 7 | 0 | 67 | 6 / 0 / 61 | 0 / 65 / 2 |
| Azure | states | RoomThermostat | 5 | 0 | 5 | 0 | 23 | 4 / 0 / 19 | 0 / 21 / 2 |
| Azure | states | SimpleMarketplace | 6 | 0 | 6 | 0 | 42 | 4 / 0 / 38 | 0 / 40 / 2 |
| Azure | states | **Total** | 55 | 0 | 55 | 0 | 1.041 | 47 / 0 / 994 | 0 / 1.023 / 18 |
| SmartPulse | epa | Auction | 4 | 0 | 4 | 0 | 128 | 10 / 0 / 118 | 0 / 128 / 0 |
| SmartPulse | epa | Crowdfunding | 4 | 0 | 4 | 0 | 224 | 8 / 0 / 216 | 0 / 224 / 0 |
| SmartPulse | epa | EPXCrowdsale | 4 | 0 | 4 | 0 | 256 | 8 / 0 / 248 | 0 / 256 / 0 |
| SmartPulse | epa | EscrowVault | 5 | 0 | 5 | 0 | 3.328 | 12 / 0 / 3.316 | 0 / 3.328 / 0 |
| SmartPulse | epa | RefundEscrow | 5 | 0 | 5 | 0 | 640 | 12 / 0 / 628 | 0 / 640 / 0 |
| SmartPulse | epa | RockPaperScissors | 4 | 0 | 4 | 0 | 40 | 3 / 0 / 37 | 0 / 40 / 0 |
| SmartPulse | epa | SimpleAuction | 5 | 0 | 5 | 0 | 144 | 12 / 0 / 132 | 0 / 144 / 0 |
| SmartPulse | epa | **Total** | 31 | 0 | 31 | 0 | 4.760 | 65 / 0 / 4.695 | 0 / 4.760 / 0 |
| SmartPulse | states | EscrowVault | 7 | 0 | 7 | 0 | 167 | 12 / 0 / 155 | 0 / 165 / 2 |
| SmartPulse | states | RefundEscrow | 6 | 0 | 6 | 0 | 78 | 8 / 0 / 70 | 0 / 76 / 2 |
| SmartPulse | states | RockPaperScissors | 6 | 0 | 6 | 0 | 72 | 3 / 0 / 69 | 0 / 70 / 2 |
| SmartPulse | states | **Total** | 19 | 0 | 19 | 0 | 317 | 23 / 0 / 294 | 0 / 311 / 6 |

### Echidna 50k (confirmadas)

| Benchmark | Modo | Contrato | Rondas | Todo decidido | Alguna sin decidir | Al límite | Consultas | Confirmadas / descartadas / sin decidir | Poda / transición / verificación |
|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 6 | 0 | 6 | 0 | 22.528 | 18 / 0 / 22.510 | 0 / 22.528 / 0 |
| Azure | epa | BasicProvenance | 3 | 0 | 3 | 0 | 16 | 4 / 0 / 12 | 0 / 16 / 0 |
| Azure | epa | DefectiveComponentCounter | 2 | 0 | 2 | 0 | 4 | 2 / 0 / 2 | 0 / 4 / 0 |
| Azure | epa | DigitalLocker | 6 | 0 | 6 | 0 | 6.144 | 12 / 0 / 6.132 | 0 / 6.144 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 2 | 0 | 2 | 0 | 4 | 2 / 0 / 2 | 0 / 4 / 0 |
| Azure | epa | HelloBlockchain | 3 | 0 | 3 | 0 | 12 | 3 / 0 / 9 | 0 / 12 / 0 |
| Azure | epa | RefrigeratedTransportation | 3 | 0 | 3 | 0 | 48 | 7 / 0 / 41 | 0 / 48 / 0 |
| Azure | epa | RoomThermostat | 3 | 0 | 3 | 0 | 32 | 4 / 0 / 28 | 0 / 32 / 0 |
| Azure | epa | SimpleMarketplace | 3 | 0 | 3 | 0 | 32 | 4 / 0 / 28 | 0 / 32 / 0 |
| Azure | epa | **Total** | 31 | 0 | 31 | 0 | 28.820 | 56 / 0 / 28.764 | 0 / 28.820 / 0 |
| Azure | states | AssetTransfer | 9 | 0 | 9 | 0 | 673 | 20 / 0 / 653 | 0 / 671 / 2 |
| Azure | states | BasicProvenance | 6 | 0 | 6 | 0 | 30 | 4 / 0 / 26 | 0 / 28 / 2 |
| Azure | states | DefectiveComponentCounter | 5 | 0 | 5 | 0 | 11 | 2 / 0 / 9 | 0 / 9 / 2 |
| Azure | states | DigitalLocker | 9 | 0 | 9 | 0 | 387 | 12 / 0 / 375 | 0 / 385 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 5 | 0 | 5 | 0 | 11 | 2 / 0 / 9 | 0 / 9 / 2 |
| Azure | states | HelloBlockchain | 5 | 0 | 5 | 0 | 17 | 3 / 0 / 14 | 0 / 15 / 2 |
| Azure | states | RefrigeratedTransportation | 7 | 0 | 7 | 0 | 67 | 6 / 0 / 61 | 0 / 65 / 2 |
| Azure | states | RoomThermostat | 5 | 0 | 5 | 0 | 23 | 4 / 0 / 19 | 0 / 21 / 2 |
| Azure | states | SimpleMarketplace | 6 | 0 | 6 | 0 | 42 | 4 / 0 / 38 | 0 / 40 / 2 |
| Azure | states | **Total** | 57 | 0 | 57 | 0 | 1.261 | 57 / 0 / 1.204 | 0 / 1.243 / 18 |
| SmartPulse | epa | Auction | 4 | 0 | 4 | 0 | 128 | 11 / 0 / 117 | 0 / 128 / 0 |
| SmartPulse | epa | Crowdfunding | 6 | 0 | 6 | 0 | 384 | 16 / 0 / 368 | 0 / 384 / 0 |
| SmartPulse | epa | EPXCrowdsale | 4 | 0 | 4 | 0 | 256 | 8 / 0 / 248 | 0 / 256 / 0 |
| SmartPulse | epa | EscrowVault | 5 | 0 | 5 | 0 | 3.328 | 13 / 0 / 3.315 | 0 / 3.328 / 0 |
| SmartPulse | epa | RefundEscrow | 5 | 0 | 5 | 0 | 640 | 12 / 0 / 628 | 0 / 640 / 0 |
| SmartPulse | epa | RockPaperScissors | 5 | 0 | 5 | 0 | 48 | 5 / 0 / 43 | 0 / 48 / 0 |
| SmartPulse | epa | SimpleAuction | 6 | 0 | 6 | 0 | 192 | 13 / 0 / 179 | 0 / 192 / 0 |
| SmartPulse | epa | **Total** | 35 | 0 | 35 | 0 | 4.976 | 78 / 0 / 4.898 | 0 / 4.976 / 0 |
| SmartPulse | states | EscrowVault | 7 | 0 | 7 | 0 | 167 | 12 / 0 / 155 | 0 / 165 / 2 |
| SmartPulse | states | RefundEscrow | 6 | 0 | 6 | 0 | 78 | 9 / 0 / 69 | 0 / 76 / 2 |
| SmartPulse | states | RockPaperScissors | 9 | 0 | 9 | 0 | 135 | 7 / 0 / 128 | 0 / 133 / 2 |
| SmartPulse | states | **Total** | 22 | 0 | 22 | 0 | 380 | 28 / 0 / 352 | 0 / 374 / 6 |
