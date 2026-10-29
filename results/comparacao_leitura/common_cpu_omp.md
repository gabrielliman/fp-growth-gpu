Comparação `results/raw.csv` (cpu_omp) → `results/tmp/read_common/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 9,06 | 5,73 | 1,58× | -3,33 | melhor |
| T10I4D100K | 0.002 | 9,16 | 5,62 | 1,63× | -3,54 | melhor |
| T10I4D100K | 0.005 | 9,18 | 5,63 | 1,63× | -3,55 | melhor |
| T10I4D100K | 0.01 | 9,23 | 4,85 | 1,90× | -4,38 | melhor |
| accidents | 0.3 | 88,74 | 16,50 | 5,38× | -72,24 | melhor |
| accidents | 0.4 | 87,56 | 16,87 | 5,19× | -70,69 | melhor |
| accidents | 0.6 | 89,21 | 16,84 | 5,30× | -72,37 | melhor |
| accidents | 0.8 | 89,06 | 16,70 | 5,33× | -72,36 | melhor |
| chess | 0.5 | 1,02 | 0,93 | 1,10× | -0,09 | ruído |
| chess | 0.6 | 1,09 | 0,83 | 1,31× | -0,26 | ruído |
| chess | 0.7 | 1,22 | 0,99 | 1,23× | -0,23 | melhor |
| chess | 0.8 | 1,23 | 0,97 | 1,26× | -0,26 | melhor |
| kosarak | 0.001 | 154,66 | 20,26 | 7,63× | -134,41 | melhor |
| kosarak | 0.002 | 155,27 | 19,93 | 7,79× | -135,35 | melhor |
| kosarak | 0.005 | 155,65 | 19,99 | 7,79× | -135,67 | melhor |
| kosarak | 0.01 | 157,02 | 20,13 | 7,80× | -136,89 | melhor |
| mushroom | 0.05 | 1,31 | 0,95 | 1,38× | -0,36 | melhor |
| mushroom | 0.1 | 1,32 | 0,98 | 1,34× | -0,34 | melhor |
| mushroom | 0.2 | 1,57 | 1,16 | 1,36× | -0,42 | melhor |
| mushroom | 0.3 | 1,58 | 1,17 | 1,35× | -0,41 | melhor |
| retail | 0.001 | 9,83 | 5,81 | 1,69× | -4,02 | melhor |
| retail | 0.002 | 9,79 | 5,75 | 1,70× | -4,03 | melhor |
| retail | 0.005 | 9,99 | 6,09 | 1,64× | -3,90 | melhor |
| retail | 0.01 | 11,42 | 6,51 | 1,75× | -4,91 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,41× (mín. 1,10×, máx. 7,80×); soma 1.065,2 → 201,2 ms; 22 melhores, 0 piores, 2 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 70,45 | 59,65 | 1,18× | -10,80 | ruído |
| T10I4D100K | 0.002 | 67,24 | 67,51 | 1,00× | 0,27 | ruído |
| T10I4D100K | 0.005 | 62,61 | 61,85 | 1,01× | -0,75 | ruído |
| T10I4D100K | 0.01 | 42,89 | 35,25 | 1,22× | -7,64 | ruído |
| accidents | 0.3 | 148,01 | 127,85 | 1,16× | -20,16 | melhor |
| accidents | 0.4 | 130,98 | 95,78 | 1,37× | -35,21 | ruído |
| accidents | 0.6 | 61,28 | 51,01 | 1,20× | -10,27 | ruído |
| accidents | 0.8 | 35,22 | 20,10 | 1,75× | -15,12 | ruído |
| chess | 0.5 | 70,66 | 72,31 | 0,98× | 1,65 | ruído |
| chess | 0.6 | 22,50 | 20,74 | 1,09× | -1,76 | ruído |
| chess | 0.7 | 12,72 | 5,62 | 2,26× | -7,11 | ruído |
| chess | 0.8 | 2,44 | 2,43 | 1,00× | -0,01 | ruído |
| kosarak | 0.001 | 423,83 | 422,03 | 1,00× | -1,80 | ruído |
| kosarak | 0.002 | 220,50 | 216,62 | 1,02× | -3,88 | ruído |
| kosarak | 0.005 | 114,29 | 101,07 | 1,13× | -13,23 | ruído |
| kosarak | 0.01 | 69,14 | 57,63 | 1,20× | -11,51 | ruído |
| mushroom | 0.05 | 128,05 | 123,24 | 1,04× | -4,81 | ruído |
| mushroom | 0.1 | 43,37 | 25,87 | 1,68× | -17,50 | ruído |
| mushroom | 0.2 | 5,60 | 5,72 | 0,98× | 0,11 | ruído |
| mushroom | 0.3 | 2,57 | 2,45 | 1,05× | -0,12 | ruído |
| retail | 0.001 | 40,62 | 34,06 | 1,19× | -6,56 | ruído |
| retail | 0.002 | 27,11 | 26,31 | 1,03× | -0,80 | ruído |
| retail | 0.005 | 17,74 | 9,97 | 1,78× | -7,78 | ruído |
| retail | 0.01 | 5,67 | 5,35 | 1,06× | -0,32 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,19× (mín. 0,98×, máx. 2,26×); soma 1.825,5 → 1.650,4 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 88,35 | 70,21 | 1,26× | -18,15 | melhor |
| T10I4D100K | 0.002 | 80,13 | 82,28 | 0,97× | 2,15 | ruído |
| T10I4D100K | 0.005 | 76,10 | 69,74 | 1,09× | -6,36 | ruído |
| T10I4D100K | 0.01 | 56,61 | 41,25 | 1,37× | -15,36 | melhor |
| accidents | 0.3 | 271,41 | 176,44 | 1,54× | -94,97 | melhor |
| accidents | 0.4 | 230,30 | 119,42 | 1,93× | -110,89 | melhor |
| accidents | 0.6 | 152,03 | 70,50 | 2,16× | -81,53 | melhor |
| accidents | 0.8 | 133,73 | 38,46 | 3,48× | -95,27 | melhor |
| chess | 0.5 | 398,80 | 409,49 | 0,97× | 10,68 | ruído |
| chess | 0.6 | 79,79 | 79,32 | 1,01× | -0,47 | ruído |
| chess | 0.7 | 26,32 | 19,88 | 1,32× | -6,44 | ruído |
| chess | 0.8 | 7,36 | 7,31 | 1,01× | -0,05 | ruído |
| kosarak | 0.001 | 841,74 | 722,80 | 1,16× | -118,94 | melhor |
| kosarak | 0.002 | 390,90 | 244,15 | 1,60× | -146,75 | melhor |
| kosarak | 0.005 | 268,38 | 125,88 | 2,13× | -142,50 | melhor |
| kosarak | 0.01 | 225,63 | 79,86 | 2,83× | -145,78 | melhor |
| mushroom | 0.05 | 1.131,15 | 1.172,45 | 0,96× | 41,31 | pior |
| mushroom | 0.1 | 177,30 | 168,78 | 1,05× | -8,52 | ruído |
| mushroom | 0.2 | 21,60 | 22,02 | 0,98× | 0,43 | ruído |
| mushroom | 0.3 | 6,72 | 6,08 | 1,10× | -0,63 | melhor |
| retail | 0.001 | 51,72 | 41,74 | 1,24× | -9,98 | ruído |
| retail | 0.002 | 37,60 | 33,83 | 1,11× | -3,76 | ruído |
| retail | 0.005 | 30,25 | 19,98 | 1,51× | -10,27 | ruído |
| retail | 0.01 | 19,20 | 13,96 | 1,38× | -5,24 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,37× (mín. 0,96×, máx. 3,48×); soma 4.803,1 → 3.835,9 ms; 12 melhores, 1 piores, 11 dentro do ruído.

