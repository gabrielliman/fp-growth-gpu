Comparação `results/pre_213/low_support/raw.csv` (gpu_dynamic) → `results/low_support/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 133,83 | 111,28 | 1,20× | -22,55 | melhor |
| T10I4D100K | 5e-05 | 31,82 | 33,35 | 0,95× | 1,53 | ruído |
| T10I4D100K | 0.0001 | 12,16 | 12,29 | 0,99× | 0,13 | ruído |
| T10I4D100K | 0.0002 | 5,11 | 5,18 | 0,99× | 0,07 | ruído |
| accidents | 0.1 | 424,04 | 335,93 | 1,26× | -88,12 | melhor |
| accidents | 0.15 | 89,06 | 87,09 | 1,02× | -1,97 | ruído |
| accidents | 0.2 | 56,24 | 53,02 | 1,06× | -3,22 | ruído |
| accidents | 0.3 | 16,52 | 15,97 | 1,03× | -0,56 | ruído |
| chess | 0.35 | 278,15 | 171,19 | 1,62× | -106,97 | melhor |
| chess | 0.4 | 127,39 | 93,15 | 1,37× | -34,25 | melhor |
| chess | 0.45 | 33,87 | 34,35 | 0,99× | 0,48 | ruído |
| chess | 0.5 | 17,07 | 16,51 | 1,03× | -0,56 | ruído |
| kosarak | 0.00085 | 311,06 | 226,54 | 1,37× | -84,52 | melhor |
| kosarak | 0.0009 | 49,61 | 49,59 | 1,00× | -0,02 | ruído |
| kosarak | 0.001 | 28,52 | 27,89 | 1,02× | -0,63 | melhor |
| kosarak | 0.002 | 14,25 | 14,17 | 1,01× | -0,08 | ruído |
| mushroom | 0.01 | 195,65 | 158,80 | 1,23× | -36,86 | melhor |
| mushroom | 0.02 | 39,57 | 41,57 | 0,95× | 1,99 | pior |
| mushroom | 0.03 | 20,37 | 13,08 | 1,56× | -7,29 | melhor |
| mushroom | 0.05 | 10,69 | 8,79 | 1,22× | -1,90 | melhor |
| retail | 3e-05 | 195,84 | 110,29 | 1,78× | -85,55 | melhor |
| retail | 5e-05 | 21,98 | 22,17 | 0,99× | 0,19 | ruído |
| retail | 0.0001 | 8,89 | 8,99 | 0,99× | 0,10 | ruído |
| retail | 0.0002 | 4,70 | 4,82 | 0,98× | 0,12 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,13× (mín. 0,95×, máx. 1,78×); soma 2.126,4 → 1.656,0 ms; 10 melhores, 1 piores, 13 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 135,29 | 112,71 | 1,20× | -22,58 | melhor |
| T10I4D100K | 5e-05 | 33,34 | 34,87 | 0,96× | 1,52 | ruído |
| T10I4D100K | 0.0001 | 13,69 | 13,84 | 0,99× | 0,15 | ruído |
| T10I4D100K | 0.0002 | 6,64 | 6,70 | 0,99× | 0,06 | ruído |
| accidents | 0.1 | 428,67 | 340,56 | 1,26× | -88,11 | melhor |
| accidents | 0.15 | 93,25 | 91,26 | 1,02× | -1,99 | ruído |
| accidents | 0.2 | 60,21 | 56,98 | 1,06× | -3,23 | ruído |
| accidents | 0.3 | 19,93 | 19,37 | 1,03× | -0,56 | ruído |
| chess | 0.35 | 279,68 | 172,72 | 1,62× | -106,96 | melhor |
| chess | 0.4 | 128,93 | 94,68 | 1,36× | -34,24 | melhor |
| chess | 0.45 | 35,46 | 35,92 | 0,99× | 0,46 | ruído |
| chess | 0.5 | 18,65 | 18,06 | 1,03× | -0,59 | ruído |
| kosarak | 0.00085 | 316,71 | 232,16 | 1,36× | -84,55 | melhor |
| kosarak | 0.0009 | 55,15 | 55,12 | 1,00× | -0,03 | ruído |
| kosarak | 0.001 | 34,05 | 33,44 | 1,02× | -0,61 | melhor |
| kosarak | 0.002 | 18,89 | 18,79 | 1,01× | -0,10 | ruído |
| mushroom | 0.01 | 197,04 | 160,19 | 1,23× | -36,85 | melhor |
| mushroom | 0.02 | 40,96 | 42,95 | 0,95× | 1,99 | pior |
| mushroom | 0.03 | 21,80 | 14,51 | 1,50× | -7,30 | melhor |
| mushroom | 0.05 | 12,12 | 10,21 | 1,19× | -1,90 | melhor |
| retail | 3e-05 | 197,48 | 111,94 | 1,76× | -85,54 | melhor |
| retail | 5e-05 | 23,65 | 23,82 | 0,99× | 0,17 | ruído |
| retail | 0.0001 | 10,65 | 10,73 | 0,99× | 0,08 | ruído |
| retail | 0.0002 | 6,44 | 6,55 | 0,98× | 0,11 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,13× (mín. 0,95×, máx. 1,76×); soma 2.188,7 → 1.718,1 ms; 10 melhores, 1 piores, 13 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 184,90 | 164,20 | 1,13× | -20,70 | melhor |
| T10I4D100K | 5e-05 | 53,59 | 54,56 | 0,98× | 0,96 | ruído |
| T10I4D100K | 0.0001 | 28,38 | 28,36 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.0002 | 16,92 | 16,31 | 1,04× | -0,60 | ruído |
| accidents | 0.1 | 560,81 | 475,57 | 1,18× | -85,24 | melhor |
| accidents | 0.15 | 136,11 | 133,37 | 1,02× | -2,74 | ruído |
| accidents | 0.2 | 86,06 | 82,43 | 1,04× | -3,64 | ruído |
| accidents | 0.3 | 39,51 | 38,66 | 1,02× | -0,85 | ruído |
| chess | 0.35 | 438,04 | 339,25 | 1,29× | -98,78 | melhor |
| chess | 0.4 | 197,51 | 164,34 | 1,20× | -33,17 | melhor |
| chess | 0.45 | 66,25 | 65,81 | 1,01× | -0,44 | ruído |
| chess | 0.5 | 34,42 | 33,34 | 1,03× | -1,08 | ruído |
| kosarak | 0.00085 | 432,37 | 350,12 | 1,23× | -82,25 | melhor |
| kosarak | 0.0009 | 99,19 | 98,34 | 1,01× | -0,84 | ruído |
| kosarak | 0.001 | 64,67 | 63,87 | 1,01× | -0,80 | ruído |
| kosarak | 0.002 | 39,51 | 39,78 | 0,99× | 0,28 | ruído |
| mushroom | 0.01 | 1.140,21 | 1.136,08 | 1,00× | -4,13 | ruído |
| mushroom | 0.02 | 263,92 | 281,49 | 0,94× | 17,57 | pior |
| mushroom | 0.03 | 121,70 | 118,52 | 1,03× | -3,18 | melhor |
| mushroom | 0.05 | 52,23 | 51,75 | 1,01× | -0,48 | ruído |
| retail | 3e-05 | 458,98 | 388,54 | 1,18× | -70,45 | melhor |
| retail | 5e-05 | 47,39 | 45,49 | 1,04× | -1,90 | ruído |
| retail | 0.0001 | 22,37 | 23,38 | 0,96× | 1,01 | ruído |
| retail | 0.0002 | 15,24 | 15,22 | 1,00× | -0,01 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,05× (mín. 0,94×, máx. 1,29×); soma 4.600,3 → 4.208,8 ms; 7 melhores, 1 piores, 16 dentro do ruído.

