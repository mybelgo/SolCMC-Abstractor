# Resumen de comparaciones

Variantes de este repo (BMC / CHC aislando / CHC sin aislar / CHC explorativo) vs PASCo `.epa` / `.states`.

| Benchmark | Modo | Contrato | Tipo | Contraparte | BMC | Tiempo (s) | Echidna + CHC 180 | Tiempo (s) | Echidna 500k + CHC 180 | Tiempo (s) | CHC 180 | Tiempo (s) | CHC 300 | Tiempo (s) | CHC 180 (secuencial) | Tiempo (s) | CHC 180 (sin aislar) | Tiempo (s) | CHC 300 (explorativo) | Tiempo (s) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | Fixed | AssetTransferFixed | MISMO ✔ | 17,25 | MISMO ✔ | 717,07 | MISMO ✔ | 1.226,64 | MISMO ✔ | 896,86 | MISMO ✔ | 904,18 | MISMO ✔ | 1.881,08 | MISMO ✔ | 8.251,24 | MISMO ✔ | 4.844,67 |
| Azure | epa | BasicProvenance | Fixed | BasicProvenanceFixed | MISMO ✔ | 0,76 | MISMO ✔ | 16,18 | MISMO ✔ | 66,66 | MISMO ✔ | 5,25 | MISMO ✔ | 5,29 | MISMO ✔ | 7,75 | MISMO ✔ | 7,65 | MISMO ✔ | 1,82 |
| Azure | epa | DefectiveComponentCounter | Fixed | DefectiveComponentCounterFixed | DISTINTOS ✘ | 0,37 | DISTINTOS ✘ | 21,10 | DISTINTOS ✘ | 68,15 | DISTINTOS ✘ | 3,32 | DISTINTOS ✘ | 3,30 | DISTINTOS ✘ | 3,32 | DISTINTOS ✘ | 3,32 | DISTINTOS ✘ | 0,69 |
| Azure | epa | DigitalLocker | Fixed | DigitalLockerFixed | MISMO ✔ | 4,06 | MISMO ✔ | 59,61 | MISMO ✔ | 315,43 | MISMO ✔ | 53,32 | MISMO ✔ | 53,75 | MISMO ✔ | 121,23 | MISMO ✔ | 373,73 | MISMO ✔ | 301,14 |
| Azure | epa | FrequentFlyerRewardsCalculator | base | FrequentFlyerRewardsCalculator | MISMO ✔ | 0,50 | MISMO ✔ | 22,62 | MISMO ✔ | 133,10 | MISMO ✔ | 1,56 | MISMO ✔ | 1,52 | MISMO ✔ | 1,52 | MISMO ✔ | 1,52 | MISMO ✔ | 0,51 |
| Azure | epa | HelloBlockchain | Fixed | HelloBlockchainFixed | MISMO ✔ | 0,56 | MISMO ✔ | 14,50 | MISMO ✔ | 69,49 | MISMO ✔ | 3,35 | MISMO ✔ | 3,14 | MISMO ✔ | 3,41 | MISMO ✔ | 3,44 | MISMO ✔ | 1,39 |
| Azure | epa | RefrigeratedTransportation | Fixed | RefrigeratedTransportationFixed | MISMO ✔ | 2,30 | MISMO ✔ | 39,27 | MISMO ✔ | 164,43 | MISMO ✔ | 19,44 | MISMO ✔ | 19,43 | MISMO ✔ | 45,96 | MISMO ✔ | 53,71 | MISMO ✔ | 5,60 |
| Azure | epa | RoomThermostat | base | RoomThermostat | MISMO ✔ | 0,73 | MISMO ✔ | 18,02 | MISMO ✔ | 91,65 | MISMO ✔ | 5,28 | MISMO ✔ | 5,23 | MISMO ✔ | 8,39 | MISMO ✔ | 8,39 | MISMO ✔ | 1,81 |
| Azure | epa | SimpleMarketplace | Fixed | SimpleMarketplaceFixed | MISMO ✔ | 0,75 | MISMO ✔ | 16,28 | MISMO ✔ | 76,20 | MISMO ✔ | 4,68 | MISMO ✔ | 4,65 | MISMO ✔ | 6,49 | MISMO ✔ | 6,10 | MISMO ✔ | 1,78 |
| Azure | states | AssetTransfer | Fixed | AssetTransferFixed | MISMO ✔ | 4,76 | MISMO ✔ | 398,92 | MISMO ✔ | 385,58 | MISMO ✔ | 445,46 | MISMO ✔ | 450,86 | MISMO ✔ | 1.052,95 | DISTINTOS ✘ | 9.516,11 | — | — |
| Azure | states | BasicProvenance | Fixed | BasicProvenanceFixed | MISMO ✔ | 0,49 | MISMO ✔ | 10,09 | MISMO ✔ | 53,76 | MISMO ✔ | 2,91 | MISMO ✔ | 2,91 | MISMO ✔ | 5,20 | MISMO ✔ | 6,08 | — | — |
| Azure | states | DefectiveComponentCounter | Fixed | DefectiveComponentCounterFixed | DISTINTOS ✘ | 0,32 | DISTINTOS ✘ | 14,76 | DISTINTOS ✘ | 105,07 | DISTINTOS ✘ | 1,12 | DISTINTOS ✘ | 1,13 | DISTINTOS ✘ | 1,35 | DISTINTOS ✘ | 1,29 | — | — |
| Azure | states | DigitalLocker | Fixed | DigitalLockerFixed | MISMO ✔ | 1,52 | MISMO ✔ | 27,34 | MISMO ✔ | 146,49 | MISMO ✔ | 26,46 | MISMO ✔ | 26,39 | MISMO ✔ | 75,73 | MISMO ✔ | 1.179,00 | — | — |
| Azure | states | FrequentFlyerRewardsCalculator | base | FrequentFlyerRewardsCalculator | MISMO ✔ | 0,55 | MISMO ✔ | 25,88 | MISMO ✔ | 200,65 | MISMO ✔ | 2,67 | MISMO ✔ | 2,67 | MISMO ✔ | 3,13 | MISMO ✔ | 3,11 | — | — |
| Azure | states | HelloBlockchain | Fixed | HelloBlockchainFixed | MISMO ✔ | 0,37 | MISMO ✔ | 8,87 | MISMO ✔ | 50,74 | MISMO ✔ | 2,02 | MISMO ✔ | 2,03 | MISMO ✔ | 2,43 | MISMO ✔ | 2,07 | — | — |
| Azure | states | RefrigeratedTransportation | Fixed | RefrigeratedTransportationFixed | MISMO ✔ | 1,06 | MISMO ✔ | 17,37 | MISMO ✔ | 96,87 | MISMO ✔ | 6,48 | MISMO ✔ | 6,49 | MISMO ✔ | 18,86 | MISMO ✔ | 30,59 | — | — |
| Azure | states | RoomThermostat | base | RoomThermostat | MISMO ✔ | 0,37 | MISMO ✔ | 10,11 | MISMO ✔ | 59,47 | MISMO ✔ | 2,78 | MISMO ✔ | 2,80 | MISMO ✔ | 4,67 | MISMO ✔ | 4,13 | — | — |
| Azure | states | SimpleMarketplace | Fixed | SimpleMarketplaceFixed | MISMO ✔ | 0,47 | MISMO ✔ | 10,38 | MISMO ✔ | 54,69 | MISMO ✔ | 2,73 | MISMO ✔ | 2,71 | MISMO ✔ | 5,21 | MISMO ✔ | 5,59 | — | — |
| SmartPulse | epa | AuctionT | alias | AuctionTime_Fix | MISMO ✔ | 3,80 | MISMO ✔ | 789,44 | MISMO ✔ | 593,56 | MISMO ✔ | 970,82 | MISMO ✔ | 1.334,48 | MISMO ✔ | 1.662,06 | MISMO ✔ | 2.287,83 | — | — |
| SmartPulse | epa | CrowdfundingT | alias | CrowdfundingTime_BaseBalanceFix | DISTINTOS ✘ | 5,36 | DISTINTOS ✘ | 2.085,55 | DISTINTOS ✘ | 2.414,97 | DISTINTOS ✘ | 2.053,71 | DISTINTOS ✘ | 3.375,05 | DISTINTOS ✘ | 3.234,16 | DISTINTOS ✘ | 3.699,76 | — | — |
| SmartPulse | epa | EPXCrowdsale | base | EPXCrowdsale | DISTINTOS ✘ | 227,28 | DISTINTOS ✘ | 2.590,63 | DISTINTOS ✘ | 3.208,00 | DISTINTOS ✘ | 2.860,75 | DISTINTOS ✘ | 4.306,32 | DISTINTOS ✘ | 3.233,50 | DISTINTOS ✘ | 10.022,19 | — | — |
| SmartPulse | epa | EscrowVault | base | EscrowVault | DISTINTOS ✘ | 7,95 | DISTINTOS ✘ | 112,39 | DISTINTOS ✘ | 524,27 | DISTINTOS ✘ | 96,51 | DISTINTOS ✘ | 96,77 | DISTINTOS ✘ | 226,00 | DISTINTOS ✘ | 4.980,33 | — | — |
| SmartPulse | epa | RefundEscrow | base | RefundEscrow | MISMO ✔ | 8,41 | DISTINTOS ✘ | 670,29 | DISTINTOS ✘ | 906,99 | DISTINTOS ✘ | 646,44 | DISTINTOS ✘ | 1.007,12 | DISTINTOS ✘ | 1.108,00 | DISTINTOS ✘ | 1.715,44 | — | — |
| SmartPulse | epa | RockPaperScissors | base | RockPaperScissors | MISMO ✔ | 1,86 | MISMO ✔ | 50,29 | MISMO ✔ | 150,40 | MISMO ✔ | 41,72 | MISMO ✔ | 41,89 | MISMO ✔ | 45,39 | MISMO ✔ | 46,67 | — | — |
| SmartPulse | epa | SimpleAuctionT | alias | SimpleAuctionTime | MISMO ✔ | 5,64 | MISMO ✔ | 192,42 | MISMO ✔ | 632,12 | MISMO ✔ | 130,66 | MISMO ✔ | 130,92 | MISMO ✔ | 281,92 | MISMO ✔ | 400,10 | — | — |
| SmartPulse | epa | ValidatorAuction | base | ValidatorAuction | DISTINTOS ✘ | 2.432,16 | — | — | — | — | — | — | — | — | — | — | — | — | — | — |
| SmartPulse | states | EscrowVault | base | EscrowVault | MISMO ✔ | 1,27 | MISMO ✔ | 24,23 | MISMO ✔ | 130,68 | MISMO ✔ | 28,30 | MISMO ✔ | 28,51 | MISMO ✔ | 67,26 | MISMO ✔ | 1.905,74 | — | — |
| SmartPulse | states | RefundEscrow | base | RefundEscrow | MISMO ✔ | 1,59 | MISMO ✔ | 16,20 | MISMO ✔ | 85,02 | MISMO ✔ | 19,78 | MISMO ✔ | 19,88 | MISMO ✔ | 38,31 | MISMO ✔ | 656,30 | — | — |
| SmartPulse | states | RockPaperScissors | base | RockPaperScissors | DISTINTOS ✘ | 2,59 | MISMO ✔ | 412,99 | MISMO ✔ | 516,08 | MISMO ✔ | 395,52 | MISMO ✔ | 516,07 | MISMO ✔ | 682,94 | DISTINTOS ✘ | 4.397,63 | — | — |
| SmartPulse | states | ValidatorAuction | base | ValidatorAuction | DISTINTOS ✘ | 196,90 | DISTINTOS ✘ | 9.585,63 | — | — | — | — | — | — | — | — | — | — | — | — |
| Otros | epa | Casino | — | sin contraparte | — | 2,02 | — | 53,16 | — | 204,54 | — | 15,93 | — | 15,86 | — | 28,87 | — | 32,42 | — | — |
| Otros | epa | Lottery | — | sin contraparte | — | 9,16 | — | 766,16 | — | 1.323,82 | — | 1.671,25 | — | 2.393,10 | — | 1.848,59 | — | 5.524,92 | — | — |
| Otros | epa | Purchase | — | sin contraparte | — | 1,31 | — | 22,58 | — | 95,51 | — | 9,04 | — | 9,02 | — | 11,81 | — | 11,41 | — | — |
| Otros | epa | Stack | — | sin contraparte | — | 1,44 | — | 743,03 | — | 805,69 | — | 732,29 | — | 1.212,76 | — | 741,43 | — | 746,28 | — | — |
| Otros | states | Casino | — | sin contraparte | — | 0,69 | — | 14,48 | — | 85,62 | — | 7,06 | — | 7,04 | — | 17,70 | — | 28,15 | — | — |
| Otros | states | Lottery | — | sin contraparte | — | 1,89 | — | 286,59 | — | 454,46 | — | 268,73 | — | 388,71 | — | 347,63 | — | 2.896,48 | — | — |
| Otros | states | Purchase | — | sin contraparte | — | 0,84 | — | 14,58 | — | 77,06 | — | 5,72 | — | 5,76 | — | 9,81 | — | 9,81 | — | — |
| Otros | states | Stack | — | sin contraparte | — | 0,72 | — | 11,20 | — | 54,17 | — | 5,83 | — | 5,80 | — | 10,65 | — | 13,42 | — | — |

## CHC aislando vs sin aislar

| Benchmark | Modo | Contrato | Base aislando | Inciertas (aislando) | Inciertas (sin aislar) | Literal | Normalizado |
|---|---|---|---|---|---|---|---|
| Azure | epa | AssetTransfer | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | epa | BasicProvenance | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | epa | DefectiveComponentCounter | CHC 180 | 1 | 1 | MISMO ✔ | MISMO ✔ |
| Azure | epa | DigitalLocker | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | epa | FrequentFlyerRewardsCalculator | CHC 180 | 1 | 1 | MISMO ✔ | MISMO ✔ |
| Azure | epa | HelloBlockchain | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | epa | RefrigeratedTransportation | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | epa | RoomThermostat | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | epa | SimpleMarketplace | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | states | AssetTransfer | CHC 180 | 0 | 29 | DISTINTOS ✘ | DISTINTOS ✘ |
| Azure | states | BasicProvenance | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | states | DefectiveComponentCounter | CHC 180 | 1 | 1 | MISMO ✔ | MISMO ✔ |
| Azure | states | DigitalLocker | CHC 180 | 0 | 1 | DISTINTOS ✘ | MISMO ✔ |
| Azure | states | FrequentFlyerRewardsCalculator | CHC 180 | 1 | 1 | MISMO ✔ | MISMO ✔ |
| Azure | states | HelloBlockchain | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | states | RefrigeratedTransportation | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | states | RoomThermostat | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Azure | states | SimpleMarketplace | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Otros | epa | Casino | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Otros | epa | Lottery | CHC 180 | 4 | 4 | MISMO ✔ | MISMO ✔ |
| Otros | epa | Purchase | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Otros | epa | Stack | CHC 180 | 2 | 2 | MISMO ✔ | MISMO ✔ |
| Otros | states | Casino | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Otros | states | Lottery | CHC 180 | 3 | 11 | DISTINTOS ✘ | MISMO ✔ |
| Otros | states | Purchase | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| Otros | states | Stack | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| SmartPulse | epa | AuctionT | CHC 180 | 0 | 2 | DISTINTOS ✘ | MISMO ✔ |
| SmartPulse | epa | CrowdfundingT | CHC 180 | 5 | 5 | MISMO ✔ | MISMO ✔ |
| SmartPulse | epa | EPXCrowdsale | CHC 180 | 19 | 28 | DISTINTOS ✘ | DISTINTOS ✘ |
| SmartPulse | epa | EscrowVault | CHC 180 | 0 | 2 | DISTINTOS ✘ | MISMO ✔ |
| SmartPulse | epa | RefundEscrow | CHC 180 | 1 | 2 | DISTINTOS ✘ | MISMO ✔ |
| SmartPulse | epa | RockPaperScissors | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| SmartPulse | epa | SimpleAuctionT | CHC 180 | 0 | 0 | MISMO ✔ | MISMO ✔ |
| SmartPulse | states | EscrowVault | CHC 180 | 0 | 9 | DISTINTOS ✘ | MISMO ✔ |
| SmartPulse | states | RefundEscrow | CHC 180 | 0 | 2 | DISTINTOS ✘ | MISMO ✔ |
| SmartPulse | states | RockPaperScissors | CHC 180 | 1 | 17 | DISTINTOS ✘ | DISTINTOS ✘ |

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
