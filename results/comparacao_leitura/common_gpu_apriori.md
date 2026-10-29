Comparação `results/raw.csv` (gpu_apriori) → `results/tmp/read_common/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 8,27 | 4,24 | 1,95× | -4,03 | melhor |
| T10I4D100K | 0.002 | 8,46 | 3,81 | 2,22× | -4,65 | ruído |
| T10I4D100K | 0.005 | 8,55 | 4,73 | 1,81× | -3,81 | melhor |
| T10I4D100K | 0.01 | 8,51 | 5,02 | 1,70× | -3,49 | melhor |
| accidents | 0.3 | 81,05 | 16,68 | 4,86× | -64,37 | melhor |
| accidents | 0.4 | 80,37 | 16,41 | 4,90× | -63,96 | melhor |
| accidents | 0.6 | 80,14 | 16,79 | 4,77× | -63,35 | melhor |
| accidents | 0.8 | 80,64 | 16,54 | 4,88× | -64,10 | melhor |
| chess | 0.5 | 0,88 | 0,80 | 1,10× | -0,08 | melhor |
| chess | 0.6 | 0,88 | 0,79 | 1,12× | -0,10 | melhor |
| chess | 0.7 | 0,91 | 0,79 | 1,15× | -0,12 | ruído |
| chess | 0.8 | 0,88 | 0,80 | 1,10× | -0,08 | melhor |
| kosarak | 0.001 | 149,51 | 19,44 | 7,69× | -130,07 | melhor |
| kosarak | 0.002 | 149,32 | 19,65 | 7,60× | -129,67 | melhor |
| kosarak | 0.005 | 149,40 | 19,38 | 7,71× | -130,02 | melhor |
| kosarak | 0.01 | 149,43 | 19,43 | 7,69× | -129,99 | melhor |
| mushroom | 0.05 | 1,17 | 0,98 | 1,19× | -0,19 | melhor |
| mushroom | 0.1 | 1,14 | 0,96 | 1,19× | -0,18 | melhor |
| mushroom | 0.2 | 1,18 | 0,97 | 1,21× | -0,21 | melhor |
| mushroom | 0.3 | 1,19 | 0,98 | 1,22× | -0,21 | ruído |
| retail | 0.001 | 9,00 | 5,61 | 1,60× | -3,39 | melhor |
| retail | 0.002 | 9,11 | 5,77 | 1,58× | -3,34 | melhor |
| retail | 0.005 | 9,00 | 4,54 | 1,98× | -4,46 | melhor |
| retail | 0.01 | 9,01 | 3,77 | 2,39× | -5,24 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,37× (mín. 1,10×, máx. 7,71×); soma 998,0 → 188,9 ms; 21 melhores, 0 piores, 3 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 25,52 | 25,27 | 1,01× | -0,25 | ruído |
| T10I4D100K | 0.002 | 19,76 | 19,95 | 0,99× | 0,19 | ruído |
| T10I4D100K | 0.005 | 15,05 | 15,18 | 0,99× | 0,13 | ruído |
| T10I4D100K | 0.01 | 12,08 | 11,92 | 1,01× | -0,15 | ruído |
| accidents | 0.3 | 121,54 | 113,06 | 1,08× | -8,48 | melhor |
| accidents | 0.4 | 89,99 | 82,79 | 1,09× | -7,19 | melhor |
| accidents | 0.6 | 63,99 | 58,69 | 1,09× | -5,30 | melhor |
| accidents | 0.8 | 37,50 | 34,31 | 1,09× | -3,19 | melhor |
| chess | 0.5 | 368,11 | 368,88 | 1,00× | 0,78 | ruído |
| chess | 0.6 | 54,32 | 54,31 | 1,00× | -0,01 | ruído |
| chess | 0.7 | 10,53 | 10,62 | 0,99× | 0,09 | ruído |
| chess | 0.8 | 3,29 | 3,33 | 0,99× | 0,04 | ruído |
| kosarak | 0.001 | 528,24 | 532,44 | 0,99× | 4,20 | ruído |
| kosarak | 0.002 | 120,01 | 118,24 | 1,01× | -1,77 | ruído |
| kosarak | 0.005 | 59,88 | 58,72 | 1,02× | -1,15 | ruído |
| kosarak | 0.01 | 46,56 | 45,70 | 1,02× | -0,86 | melhor |
| mushroom | 0.05 | 1.253,26 | 1.273,25 | 0,98× | 19,99 | ruído |
| mushroom | 0.1 | 127,32 | 127,27 | 1,00× | -0,05 | ruído |
| mushroom | 0.2 | 11,51 | 11,78 | 0,98× | 0,28 | pior |
| mushroom | 0.3 | 2,80 | 2,84 | 0,98× | 0,04 | ruído |
| retail | 0.001 | 80,57 | 79,07 | 1,02× | -1,50 | melhor |
| retail | 0.002 | 20,70 | 21,34 | 0,97× | 0,64 | ruído |
| retail | 0.005 | 6,44 | 6,66 | 0,97× | 0,22 | pior |
| retail | 0.01 | 4,69 | 4,58 | 1,02× | -0,11 | melhor |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,09×); soma 3.083,6 → 3.080,2 ms; 7 melhores, 2 piores, 15 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 37,79 | 33,68 | 1,12× | -4,12 | melhor |
| T10I4D100K | 0.002 | 30,60 | 26,17 | 1,17× | -4,43 | ruído |
| T10I4D100K | 0.005 | 24,82 | 21,78 | 1,14× | -3,04 | melhor |
| T10I4D100K | 0.01 | 22,00 | 18,54 | 1,19× | -3,46 | melhor |
| accidents | 0.3 | 235,62 | 161,86 | 1,46× | -73,76 | melhor |
| accidents | 0.4 | 177,54 | 106,14 | 1,67× | -71,40 | melhor |
| accidents | 0.6 | 146,47 | 77,54 | 1,89× | -68,93 | melhor |
| accidents | 0.8 | 119,93 | 53,07 | 2,26× | -66,86 | melhor |
| chess | 0.5 | 759,77 | 744,42 | 1,02× | -15,35 | ruído |
| chess | 0.6 | 112,60 | 110,98 | 1,01× | -1,62 | ruído |
| chess | 0.7 | 21,85 | 21,56 | 1,01× | -0,28 | ruído |
| chess | 0.8 | 7,18 | 7,13 | 1,01× | -0,06 | ruído |
| kosarak | 0.001 | 915,50 | 765,87 | 1,20× | -149,63 | melhor |
| kosarak | 0.002 | 283,00 | 151,60 | 1,87× | -131,40 | melhor |
| kosarak | 0.005 | 210,80 | 80,76 | 2,61× | -130,04 | melhor |
| kosarak | 0.01 | 196,57 | 66,53 | 2,95× | -130,05 | melhor |
| mushroom | 0.05 | 2.598,50 | 2.572,54 | 1,01× | -25,96 | ruído |
| mushroom | 0.1 | 288,45 | 278,66 | 1,04× | -9,79 | melhor |
| mushroom | 0.2 | 25,13 | 24,73 | 1,02× | -0,40 | ruído |
| mushroom | 0.3 | 6,03 | 5,95 | 1,01× | -0,07 | ruído |
| retail | 0.001 | 93,45 | 88,82 | 1,05× | -4,63 | melhor |
| retail | 0.002 | 31,23 | 28,29 | 1,10× | -2,93 | melhor |
| retail | 0.005 | 17,30 | 12,99 | 1,33× | -4,32 | melhor |
| retail | 0.01 | 15,34 | 10,22 | 1,50× | -5,12 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,32× (mín. 1,01×, máx. 2,95×); soma 6.377,5 → 5.469,8 ms; 16 melhores, 0 piores, 8 dentro do ruído.

