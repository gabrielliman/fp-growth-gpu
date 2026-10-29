Comparação `results/raw.csv` (gpu_eclat) → `results/tmp/read_common/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 8,16 | 5,83 | 1,40× | -2,33 | melhor |
| T10I4D100K | 0.002 | 8,47 | 4,17 | 2,03× | -4,30 | melhor |
| T10I4D100K | 0.005 | 8,39 | 5,85 | 1,43× | -2,54 | melhor |
| T10I4D100K | 0.01 | 8,28 | 4,18 | 1,98× | -4,10 | melhor |
| accidents | 0.3 | 82,67 | 16,89 | 4,89× | -65,77 | melhor |
| accidents | 0.4 | 82,69 | 17,02 | 4,86× | -65,66 | melhor |
| accidents | 0.6 | 82,84 | 16,37 | 5,06× | -66,47 | melhor |
| accidents | 0.8 | 83,52 | 16,98 | 4,92× | -66,54 | melhor |
| chess | 0.5 | 0,90 | 0,79 | 1,13× | -0,10 | melhor |
| chess | 0.6 | 0,89 | 0,79 | 1,13× | -0,10 | melhor |
| chess | 0.7 | 0,92 | 0,81 | 1,14× | -0,11 | melhor |
| chess | 0.8 | 0,92 | 0,80 | 1,15× | -0,12 | melhor |
| kosarak | 0.001 | 150,04 | 19,88 | 7,55× | -130,16 | melhor |
| kosarak | 0.002 | 150,04 | 19,87 | 7,55× | -130,17 | melhor |
| kosarak | 0.005 | 151,25 | 20,00 | 7,56× | -131,25 | melhor |
| kosarak | 0.01 | 151,03 | 19,73 | 7,66× | -131,31 | melhor |
| mushroom | 0.05 | 1,19 | 1,00 | 1,19× | -0,19 | melhor |
| mushroom | 0.1 | 1,15 | 1,01 | 1,14× | -0,14 | melhor |
| mushroom | 0.2 | 1,16 | 0,98 | 1,19× | -0,19 | melhor |
| mushroom | 0.3 | 1,16 | 1,00 | 1,15× | -0,15 | melhor |
| retail | 0.001 | 9,15 | 5,46 | 1,68× | -3,69 | ruído |
| retail | 0.002 | 9,09 | 6,09 | 1,49× | -3,00 | ruído |
| retail | 0.005 | 9,11 | 6,08 | 1,50× | -3,02 | melhor |
| retail | 0.01 | 9,11 | 6,04 | 1,51× | -3,07 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,25× (mín. 1,13×, máx. 7,66×); soma 1.012,1 → 197,6 ms; 21 melhores, 0 piores, 3 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 30,53 | 30,56 | 1,00× | 0,04 | ruído |
| T10I4D100K | 0.002 | 26,42 | 26,40 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.005 | 21,26 | 21,23 | 1,00× | -0,04 | ruído |
| T10I4D100K | 0.01 | 17,59 | 17,53 | 1,00× | -0,06 | ruído |
| accidents | 0.3 | 123,77 | 115,98 | 1,07× | -7,78 | melhor |
| accidents | 0.4 | 92,67 | 86,65 | 1,07× | -6,02 | melhor |
| accidents | 0.6 | 68,38 | 62,84 | 1,09× | -5,54 | ruído |
| accidents | 0.8 | 40,65 | 38,26 | 1,06× | -2,40 | melhor |
| chess | 0.5 | 300,54 | 299,74 | 1,00× | -0,80 | ruído |
| chess | 0.6 | 123,72 | 124,13 | 1,00× | 0,41 | ruído |
| chess | 0.7 | 92,18 | 92,55 | 1,00× | 0,37 | ruído |
| chess | 0.8 | 86,93 | 86,87 | 1,00× | -0,05 | ruído |
| kosarak | 0.001 | 839,17 | 839,71 | 1,00× | 0,54 | ruído |
| kosarak | 0.002 | 159,33 | 158,09 | 1,01× | -1,24 | ruído |
| kosarak | 0.005 | 65,06 | 63,54 | 1,02× | -1,52 | ruído |
| kosarak | 0.01 | 49,87 | 48,98 | 1,02× | -0,88 | ruído |
| mushroom | 0.05 | 731,04 | 724,95 | 1,01× | -6,09 | melhor |
| mushroom | 0.1 | 129,20 | 128,70 | 1,00× | -0,50 | ruído |
| mushroom | 0.2 | 35,46 | 35,63 | 1,00× | 0,17 | ruído |
| mushroom | 0.3 | 29,40 | 28,82 | 1,02× | -0,57 | ruído |
| retail | 0.001 | 81,77 | 81,28 | 1,01× | -0,49 | ruído |
| retail | 0.002 | 28,08 | 27,66 | 1,02× | -0,42 | ruído |
| retail | 0.005 | 11,34 | 11,85 | 0,96× | 0,51 | ruído |
| retail | 0.01 | 9,78 | 10,00 | 0,98× | 0,22 | pior |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,09×); soma 3.194,1 → 3.162,0 ms; 4 melhores, 1 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 43,09 | 40,72 | 1,06× | -2,37 | melhor |
| T10I4D100K | 0.002 | 37,46 | 33,12 | 1,13× | -4,35 | melhor |
| T10I4D100K | 0.005 | 30,82 | 28,28 | 1,09× | -2,53 | melhor |
| T10I4D100K | 0.01 | 26,93 | 23,23 | 1,16× | -3,70 | melhor |
| accidents | 0.3 | 237,71 | 165,00 | 1,44× | -72,71 | melhor |
| accidents | 0.4 | 183,01 | 110,77 | 1,65× | -72,24 | melhor |
| accidents | 0.6 | 153,76 | 81,38 | 1,89× | -72,37 | melhor |
| accidents | 0.8 | 126,07 | 57,15 | 2,21× | -68,92 | melhor |
| chess | 0.5 | 728,90 | 729,43 | 1,00× | 0,53 | ruído |
| chess | 0.6 | 185,45 | 185,82 | 1,00× | 0,37 | ruído |
| chess | 0.7 | 105,95 | 106,84 | 0,99× | 0,88 | ruído |
| chess | 0.8 | 93,01 | 93,12 | 1,00× | 0,11 | ruído |
| kosarak | 0.001 | 1.237,11 | 1.117,06 | 1,11× | -120,06 | melhor |
| kosarak | 0.002 | 324,36 | 193,66 | 1,67× | -130,71 | melhor |
| kosarak | 0.005 | 217,84 | 86,33 | 2,52× | -131,50 | melhor |
| kosarak | 0.01 | 202,29 | 70,08 | 2,89× | -132,21 | melhor |
| mushroom | 0.05 | 2.093,74 | 2.097,90 | 1,00× | 4,16 | ruído |
| mushroom | 0.1 | 280,59 | 281,82 | 1,00× | 1,23 | ruído |
| mushroom | 0.2 | 49,74 | 49,76 | 1,00× | 0,02 | ruído |
| mushroom | 0.3 | 32,90 | 32,95 | 1,00× | 0,05 | ruído |
| retail | 0.001 | 94,41 | 90,57 | 1,04× | -3,83 | melhor |
| retail | 0.002 | 38,77 | 35,41 | 1,09× | -3,36 | ruído |
| retail | 0.005 | 21,29 | 19,50 | 1,09× | -1,79 | melhor |
| retail | 0.01 | 19,68 | 17,06 | 1,15× | -2,63 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,27× (mín. 0,99×, máx. 2,89×); soma 6.564,9 → 5.747,0 ms; 14 melhores, 0 piores, 10 dentro do ruído.

