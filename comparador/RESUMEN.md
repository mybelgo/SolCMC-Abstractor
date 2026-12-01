# Resumen de comparaciones

Variantes de este repo vs PASCo `.epa` / `.states`.

## Tiempos (s)

| Benchmark | Modo | Contrato | BMC | Echidna + CHC 180 | Echidna 50k + CHC 180 | CHC 180 | CHC 300 | CHC 180 (secuencial) | CHC 180 (sin aislar) | CHC 180 (explorativo) |
|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | 11,96 | 209,17 | 288,29 | 140,81 | 140,34 | 424,91 | 864,16 | 3.355,03 |
| Azure | epa | BasicProvenance | 0,44 | 7,78 | 13,24 | 5,36 | 5,35 | 7,71 | 7,74 | 1,78 |
| Azure | epa | DefectiveComponentCounter | 0,21 | 7,29 | 15,02 | 5,27 | 5,22 | 5,14 | 5,15 | 2,52 |
| Azure | epa | DigitalLocker | 2,65 | 46,86 | 76,88 | 45,84 | 45,42 | 108,14 | 6.694,33 | 326,13 |
| Azure | epa | FrequentFlyerRewardsCalculator | 0,38 | 7,61 | 15,35 | 2,52 | 2,71 | 2,69 | 2,67 | 1,13 |
| Azure | epa | HelloBlockchain | 0,31 | 5,66 | 11,09 | 3,27 | 3,28 | 3,51 | 3,57 | 1,21 |
| Azure | epa | RefrigeratedTransportation | 1,53 | 22,81 | 35,48 | 18,60 | 18,52 | 41,86 | 51,89 | 6,56 |
| Azure | epa | RoomThermostat | 0,41 | 8,47 | 16,59 | 4,84 | 4,81 | 7,93 | 9,95 | 1,56 |
| Azure | epa | SimpleMarketplace | 0,44 | 7,19 | 13,79 | 4,91 | 4,87 | 6,93 | 8,42 | 1,93 |
| Azure | states | AssetTransfer | 3,51 | 124,95 | 192,78 | 71,94 | 71,97 | 249,56 | 4.893,81 | — |
| Azure | states | BasicProvenance | 0,28 | 4,79 | 9,56 | 2,82 | 2,81 | 4,85 | 5,64 | — |
| Azure | states | DefectiveComponentCounter | 0,16 | 3,86 | 11,88 | 2,78 | 2,78 | 2,91 | 3,09 | — |
| Azure | states | DigitalLocker | 1,03 | 23,51 | 55,07 | 23,02 | 22,82 | 69,92 | 1.179,00 | — |
| Azure | states | FrequentFlyerRewardsCalculator | 0,44 | 8,66 | 18,38 | 3,08 | 3,13 | 3,48 | 3,60 | — |
| Azure | states | HelloBlockchain | 0,20 | 4,05 | 7,46 | 2,08 | 2,08 | 2,45 | 2,60 | — |
| Azure | states | RefrigeratedTransportation | 0,73 | 10,46 | 21,23 | 5,88 | 5,86 | 17,30 | 27,18 | — |
| Azure | states | RoomThermostat | 0,22 | 4,55 | 9,60 | 2,75 | 2,75 | 4,70 | 6,78 | — |
| Azure | states | SimpleMarketplace | 0,28 | 5,20 | 10,33 | 2,62 | 2,59 | 5,10 | 26,49 | — |
| SmartPulse | epa | Auction | 2,54 | 126,90 | 146,02 | 109,87 | 103,62 | 256,06 | 1.171,69 | 48,03 |
| SmartPulse | epa | Crowdfunding | 3,47 | 1.419,64 | 1.448,70 | 1.367,06 | 1.828,31 | 1.839,01 | 2.275,60 | 744,97 |
| SmartPulse | epa | EPXCrowdsale | 182,17 | 2.433,00 | 2.477,61 | 2.639,39 | 3.603,79 | 4.178,69 | — | 1.316,83 |
| SmartPulse | epa | EscrowVault | 3,73 | 62,05 | 100,88 | 68,84 | 69,32 | 181,60 | 31.712,07 | 310,95 |
| SmartPulse | epa | RefundEscrow | 6,30 | 79,16 | 106,05 | 135,95 | 138,01 | 256,13 | 293,25 | 68,56 |
| SmartPulse | epa | RockPaperScissors | 4,06 | 32,64 | 36,50 | 20,50 | 20,35 | 23,31 | 25,78 | 10,31 |
| SmartPulse | epa | SimpleAuction | 3,76 | 158,77 | 211,71 | 104,41 | 103,30 | 218,86 | 309,90 | 44,48 |
| SmartPulse | epa | ValidatorAuction | 196,26 | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | 0,95 | 26,66 | 47,88 | 26,00 | 26,15 | 78,12 | 9.542,15 | — |
| SmartPulse | states | RefundEscrow | 1,21 | 17,19 | 22,38 | 25,04 | 24,98 | 45,48 | 49,80 | — |
| SmartPulse | states | RockPaperScissors | 3,71 | 227,86 | 246,93 | 214,66 | 334,49 | 239,42 | 520,09 | — |
| SmartPulse | states | ValidatorAuction | 44,36 | 9.783,96 | — | 9.653,98 | — | — | — | — |
| Otros | epa | Casino | 1,27 | 20,73 | 37,13 | 13,21 | 13,08 | 23,69 | 28,68 | 8,63 |
| Otros | epa | Lottery | 8,76 | 236,22 | 298,96 | 170,14 | 169,70 | 296,76 | 468,32 | 313,04 |
| Otros | epa | Purchase | 0,82 | 19,87 | 22,74 | 9,07 | 8,94 | 12,06 | 27,55 | 4,39 |
| Otros | epa | Stack | 0,92 | 731,30 | 739,18 | 731,65 | 1.211,92 | 740,07 | 746,93 | 361,36 |
| Otros | states | Casino | 0,43 | 8,15 | 20,14 | 5,62 | 5,60 | 14,93 | 23,62 | — |
| Otros | states | Lottery | 1,55 | 67,64 | 123,73 | 47,39 | 47,43 | 106,96 | 1.094,08 | — |
| Otros | states | Purchase | 0,53 | 12,83 | 17,44 | 5,64 | 5,59 | 10,08 | 213,00 | — |
| Otros | states | Stack | 0,47 | 6,48 | 11,53 | 4,28 | 4,26 | 7,91 | 11,75 | — |

## Transiciones sin decidir (`[¿?]`)

Cantidad de transiciones (una por método) marcadas con `[¿?]` en el grafo de cada variante. El comparador ignora la marca, así que estas transiciones cuentan como presentes en las diferencias con PASCo. `—` indica que la variante no se corrió.

| Benchmark | Modo | Contrato | BMC | Echidna + CHC 180 | Echidna 50k + CHC 180 | CHC 180 | CHC 300 | CHC 180 (secuencial) | CHC 180 (sin aislar) | CHC 180 (explorativo) |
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
| SmartPulse | epa | Auction | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 |
| SmartPulse | epa | Crowdfunding | 0 | 7 | 7 | 7 | 6 | 7 | 7 | 10 |
| SmartPulse | epa | EPXCrowdsale | 0 | 3 | 3 | 4 | 3 | 3 | — | 15 |
| SmartPulse | epa | EscrowVault | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | RefundEscrow | 0 | 0 | 0 | 2 | 2 | 2 | 2 | 2 |
| SmartPulse | epa | RockPaperScissors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | SimpleAuction | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SmartPulse | epa | ValidatorAuction | 0 | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | states | RefundEscrow | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | states | RockPaperScissors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | — |
| SmartPulse | states | ValidatorAuction | 0 | 230 | — | 230 | — | — | — | — |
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
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 11,96 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 209,17 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 0,44 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 7,78 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | -1 / -1 (≠) | 0,21 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 7,29 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 2,65 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 46,86 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 0,38 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 7,61 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 0,31 | 0 / 0 (=) | 3,27 | 0 / 0 (=) | 5,66 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 1,53 | 0 / 0 (=) | 18,60 | 0 / 0 (=) | 22,81 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 0,41 | 0 / 0 (=) | 4,84 | 0 / 0 (=) | 8,47 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 0,44 | 0 / 0 (=) | 4,91 | 0 / 0 (=) | 7,19 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 3,51 | 0 / 0 (=) | 71,94 | 0 / 0 (=) | 124,95 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 0,28 | 0 / 0 (=) | 2,82 | 0 / 0 (=) | 4,79 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | -1 / -1 (≠) | 0,16 | 0 / 0 (=) | 2,78 | 0 / 0 (=) | 3,86 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 1,03 | 0 / 0 (=) | 23,02 | 0 / 0 (=) | 23,51 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 0,44 | 0 / 0 (=) | 3,08 | 0 / 0 (=) | 8,66 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 0,20 | 0 / 0 (=) | 2,08 | 0 / 0 (=) | 4,05 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 0,73 | 0 / 0 (=) | 5,88 | 0 / 0 (=) | 10,46 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 0,22 | 0 / 0 (=) | 2,75 | 0 / 0 (=) | 4,55 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 0,28 | 0 / 0 (=) | 2,62 | 0 / 0 (=) | 5,20 |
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
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 209,17 | 0 / 0 (=) | 288,29 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 7,78 | 0 / 0 (=) | 13,24 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 7,29 | 0 / 0 (=) | 15,02 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 46,86 | 0 / 0 (=) | 76,88 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 7,61 | 0 / 0 (=) | 15,35 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 5,66 | 0 / 0 (=) | 11,09 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 22,81 | 0 / 0 (=) | 35,48 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 8,47 | 0 / 0 (=) | 16,59 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 7,19 | 0 / 0 (=) | 13,79 |
| Azure | states | AssetTransfer | AssetTransferFixed | 11 / 32 | 0 / 0 (=) | 124,95 | 0 / 0 (=) | 192,78 |
| Azure | states | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 4,79 | 0 / 0 (=) | 9,56 |
| Azure | states | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 3,86 | 0 / 0 (=) | 11,88 |
| Azure | states | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 23,51 | 0 / 0 (=) | 55,07 |
| Azure | states | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 3 / 3 | 0 / 0 (=) | 8,66 | 0 / 0 (=) | 18,38 |
| Azure | states | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 4,05 | 0 / 0 (=) | 7,46 |
| Azure | states | RefrigeratedTransportation | RefrigeratedTransportationFixed | 5 / 8 | 0 / 0 (=) | 10,46 | 0 / 0 (=) | 21,23 |
| Azure | states | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 4,55 | 0 / 0 (=) | 9,60 |
| Azure | states | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 5,20 | 0 / 0 (=) | 10,33 |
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
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 424,91 | 0 / 0 (=) | 864,16 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 7,71 | 0 / 0 (=) | 7,74 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 5,14 | 0 / 0 (=) | 5,15 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 108,14 | 0 / 0 (=) | 6.694,33 |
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
| Azure | epa | AssetTransfer | AssetTransferFixed | 10 / 32 | 0 / 0 (=) | 140,81 | 0 / 0 (=) | 3.355,03 |
| Azure | epa | BasicProvenance | BasicProvenanceFixed | 4 / 4 | 0 / 0 (=) | 5,36 | 0 / 0 (=) | 1,78 |
| Azure | epa | DefectiveComponentCounter | DefectiveComponentCounterFixed | 3 / 2 | 0 / 0 (=) | 5,27 | 0 / 0 (=) | 2,52 |
| Azure | epa | DigitalLocker | DigitalLockerFixed | 7 / 12 | 0 / 0 (=) | 45,84 | 0 / 0 (=) | 326,13 |
| Azure | epa | FrequentFlyerRewardsCalculator | FrequentFlyerRewardsCalculator | 2 / 2 | 0 / 0 (=) | 2,52 | 0 / 0 (=) | 1,13 |
| Azure | epa | HelloBlockchain | HelloBlockchainFixed | 3 / 3 | 0 / 0 (=) | 3,27 | 0 / 0 (=) | 1,21 |
| Azure | epa | RefrigeratedTransportation | RefrigeratedTransportationFixed | 4 / 8 | 0 / 0 (=) | 18,60 | 0 / 0 (=) | 6,56 |
| Azure | epa | RoomThermostat | RoomThermostat | 3 / 4 | 0 / 0 (=) | 4,84 | 0 / 0 (=) | 1,56 |
| Azure | epa | SimpleMarketplace | SimpleMarketplaceFixed | 4 / 4 | 0 / 0 (=) | 4,91 | 0 / 0 (=) | 1,93 |
| SmartPulse | epa | Auction | AuctionTime_Fix | 5 / 20 | 0 / 0 (=) | 109,87 | 0 / 0 (=) | 48,03 |
| SmartPulse | epa | Crowdfunding | CrowdfundingTime_BaseBalanceFix | 7 / 21 | +2 / +10 (≠) | 1.367,06 | +2 / +13 (≠) | 744,97 |
| SmartPulse | epa | EPXCrowdsale | EPXCrowdsale | 5 / 17 | 0 / +2 (≠) | 2.639,39 | +6 / +14 (≠) | 1.316,83 |
| SmartPulse | epa | EscrowVault | EscrowVault | 5 / 13 | 0 / 0 (=) | 68,84 | 0 / 0 (=) | 310,95 |
| SmartPulse | epa | RefundEscrow | RefundEscrow | 5 / 13 | 0 / +1 (≠) | 135,95 | 0 / +1 (≠) | 68,56 |
| SmartPulse | epa | RockPaperScissors | RockPaperScissors | 5 / 6 | 0 / 0 (=) | 20,50 | 0 / 0 (=) | 10,31 |
| SmartPulse | epa | SimpleAuction | SimpleAuctionTime | 9 / 33 | 0 / 0 (=) | 104,41 | 0 / 0 (=) | 44,48 |

## Hermanas a revisar

Se comparó por nombre exacto, pero hay otra contraparte de igual alfabeto.

- **AssetTransfer**: elegí 'AssetTransferFixed'; mismo alfabeto que: AssetTransfer
- **Auction**: elegí 'AuctionTime_Fix'; mismo alfabeto que: Auction_imdea_bepa, SimpleAuction, SimpleAuctionTime
- **BasicProvenance**: elegí 'BasicProvenanceFixed'; mismo alfabeto que: BasicProvenance
- **Crowdfunding**: elegí 'CrowdfundingTime_BaseBalanceFix'; mismo alfabeto que: CrowdfundingTime_BaseBalance, CrowdfundingTime_BaseBalanceFixStates
- **DefectiveComponentCounter**: elegí 'DefectiveComponentCounterFixed'; mismo alfabeto que: DefectiveComponentCounter
- **HelloBlockchain**: elegí 'HelloBlockchainFixed'; mismo alfabeto que: HelloBlockchain
- **RefrigeratedTransportation**: elegí 'RefrigeratedTransportationFixed'; mismo alfabeto que: RefrigeratedTransportation
- **SimpleAuction**: elegí 'SimpleAuctionTime'; mismo alfabeto que: AuctionTime_Fix, Auction_imdea_bepa, SimpleAuction
- **SimpleMarketplace**: elegí 'SimpleMarketplaceFixed'; mismo alfabeto que: SimpleMarketplace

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
| Azure | states | AssetTransfer | 21 | 17 | 4 | 6 | 412 | 56 / 350 / 6 | 100 / 310 / 2 |
| Azure | states | BasicProvenance | 8 | 8 | 0 | 0 | 20 | 7 / 13 / 0 | 6 / 12 / 2 |
| Azure | states | DefectiveComponentCounter | 6 | 6 | 0 | 0 | 8 | 3 / 5 / 0 | 2 / 4 / 2 |
| Azure | states | DigitalLocker | 14 | 13 | 1 | 3 | 128 | 22 / 105 / 1 | 54 / 72 / 2 |
| Azure | states | FrequentFlyerRewardsCalculator | 7 | 7 | 0 | 0 | 10 | 5 / 5 / 0 | 2 / 6 / 2 |
| Azure | states | HelloBlockchain | 7 | 7 | 0 | 0 | 12 | 5 / 7 / 0 | 4 / 6 / 2 |
| Azure | states | RefrigeratedTransportation | 9 | 9 | 0 | 0 | 38 | 13 / 25 / 0 | 12 / 24 / 2 |
| Azure | states | RoomThermostat | 7 | 7 | 0 | 0 | 16 | 7 / 9 / 0 | 6 / 8 / 2 |
| Azure | states | SimpleMarketplace | 8 | 8 | 0 | 0 | 23 | 7 / 16 / 0 | 9 / 12 / 2 |
| Azure | states | **Total** | 87 | 82 | 5 | 9 | 667 | 125 / 535 / 7 | 195 / 454 / 18 |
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
| Azure | epa | AssetTransfer | 9 | 9 | 0 | 7 | 31.744 | 32 / 31.712 / 0 | 0 / 31.744 / 0 |
| Azure | epa | BasicProvenance | 3 | 3 | 0 | 0 | 16 | 4 / 12 / 0 | 0 / 16 / 0 |
| Azure | epa | DefectiveComponentCounter | 2 | 2 | 0 | 0 | 4 | 2 / 2 / 0 | 0 / 4 / 0 |
| Azure | epa | DigitalLocker | 6 | 6 | 0 | 0 | 6.144 | 12 / 6.132 / 0 | 0 / 6.144 / 0 |
| Azure | epa | FrequentFlyerRewardsCalculator | 2 | 2 | 0 | 0 | 4 | 2 / 2 / 0 | 0 / 4 / 0 |
| Azure | epa | HelloBlockchain | 3 | 3 | 0 | 0 | 12 | 3 / 9 / 0 | 0 / 12 / 0 |
| Azure | epa | RefrigeratedTransportation | 3 | 3 | 0 | 0 | 48 | 8 / 40 / 0 | 0 / 48 / 0 |
| Azure | epa | RoomThermostat | 3 | 3 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 32 / 0 |
| Azure | epa | SimpleMarketplace | 3 | 3 | 0 | 0 | 32 | 4 / 28 / 0 | 0 / 32 / 0 |
| Azure | epa | **Total** | 34 | 34 | 0 | 7 | 38.036 | 71 / 37.965 / 0 | 0 / 38.036 / 0 |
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
