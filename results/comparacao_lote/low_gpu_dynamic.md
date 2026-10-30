Comparação `results/pre_lote/low_support/raw.csv` (gpu_dynamic) → `results/low_support/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 111,28 | 112,29 | 0,99× | 1,01 | ruído |
| T10I4D100K | 5e-05 | 33,35 | 31,96 | 1,04× | -1,39 | ruído |
| T10I4D100K | 0.0001 | 12,29 | 12,39 | 0,99× | 0,10 | ruído |
| T10I4D100K | 0.0002 | 5,18 | 5,38 | 0,96× | 0,20 | ruído |
| accidents | 0.1 | 335,93 | 323,24 | 1,04× | -12,69 | ruído |
| accidents | 0.15 | 87,09 | 81,77 | 1,07× | -5,32 | ruído |
| accidents | 0.2 | 53,02 | 47,09 | 1,13× | -5,93 | melhor |
| accidents | 0.3 | 15,97 | 14,09 | 1,13× | -1,88 | melhor |
| chess | 0.35 | 171,19 | 171,33 | 1,00× | 0,14 | ruído |
| chess | 0.4 | 93,15 | 93,23 | 1,00× | 0,08 | ruído |
| chess | 0.45 | 34,35 | 34,35 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 16,51 | 16,52 | 1,00× | 0,00 | ruído |
| kosarak | 0.00085 | 226,54 | 226,87 | 1,00× | 0,33 | ruído |
| kosarak | 0.0009 | 49,59 | 49,49 | 1,00× | -0,10 | ruído |
| kosarak | 0.001 | 27,89 | 28,34 | 0,98× | 0,44 | ruído |
| kosarak | 0.002 | 14,17 | 14,54 | 0,97× | 0,37 | ruído |
| mushroom | 0.01 | 158,80 | 158,69 | 1,00× | -0,11 | ruído |
| mushroom | 0.02 | 41,57 | 41,06 | 1,01× | -0,50 | ruído |
| mushroom | 0.03 | 13,08 | 13,06 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 8,79 | 9,06 | 0,97× | 0,27 | ruído |
| retail | 3e-05 | 110,29 | 112,42 | 0,98× | 2,13 | ruído |
| retail | 5e-05 | 22,17 | 22,83 | 0,97× | 0,65 | ruído |
| retail | 0.0001 | 8,99 | 9,11 | 0,99× | 0,12 | ruído |
| retail | 0.0002 | 4,82 | 4,82 | 1,00× | 0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,13×); soma 1.656,0 → 1.633,9 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 112,71 | 113,73 | 0,99× | 1,01 | ruído |
| T10I4D100K | 5e-05 | 34,87 | 33,49 | 1,04× | -1,38 | ruído |
| T10I4D100K | 0.0001 | 13,84 | 13,90 | 1,00× | 0,07 | ruído |
| T10I4D100K | 0.0002 | 6,70 | 6,91 | 0,97× | 0,21 | ruído |
| accidents | 0.1 | 340,56 | 327,87 | 1,04× | -12,69 | ruído |
| accidents | 0.15 | 91,26 | 85,95 | 1,06× | -5,30 | ruído |
| accidents | 0.2 | 56,98 | 51,05 | 1,12× | -5,94 | melhor |
| accidents | 0.3 | 19,37 | 17,49 | 1,11× | -1,88 | melhor |
| chess | 0.35 | 172,72 | 172,87 | 1,00× | 0,15 | ruído |
| chess | 0.4 | 94,68 | 94,77 | 1,00× | 0,08 | ruído |
| chess | 0.45 | 35,92 | 35,93 | 1,00× | 0,01 | ruído |
| chess | 0.5 | 18,06 | 18,09 | 1,00× | 0,03 | ruído |
| kosarak | 0.00085 | 232,16 | 232,50 | 1,00× | 0,35 | ruído |
| kosarak | 0.0009 | 55,12 | 55,03 | 1,00× | -0,10 | ruído |
| kosarak | 0.001 | 33,44 | 33,88 | 0,99× | 0,44 | ruído |
| kosarak | 0.002 | 18,79 | 19,20 | 0,98× | 0,41 | ruído |
| mushroom | 0.01 | 160,19 | 160,08 | 1,00× | -0,11 | ruído |
| mushroom | 0.02 | 42,95 | 42,45 | 1,01× | -0,50 | ruído |
| mushroom | 0.03 | 14,51 | 14,50 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 10,21 | 10,50 | 0,97× | 0,28 | ruído |
| retail | 3e-05 | 111,94 | 114,06 | 0,98× | 2,12 | ruído |
| retail | 5e-05 | 23,82 | 24,47 | 0,97× | 0,65 | ruído |
| retail | 0.0001 | 10,73 | 10,84 | 0,99× | 0,11 | ruído |
| retail | 0.0002 | 6,55 | 6,53 | 1,00× | -0,02 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,12×); soma 1.718,1 → 1.696,1 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 164,20 | 164,26 | 1,00× | 0,06 | ruído |
| T10I4D100K | 5e-05 | 54,56 | 53,07 | 1,03× | -1,49 | ruído |
| T10I4D100K | 0.0001 | 28,36 | 28,09 | 1,01× | -0,28 | ruído |
| T10I4D100K | 0.0002 | 16,31 | 16,57 | 0,98× | 0,26 | ruído |
| accidents | 0.1 | 475,57 | 462,91 | 1,03× | -12,66 | ruído |
| accidents | 0.15 | 133,37 | 128,84 | 1,04× | -4,53 | ruído |
| accidents | 0.2 | 82,43 | 75,85 | 1,09× | -6,58 | melhor |
| accidents | 0.3 | 38,66 | 37,35 | 1,04× | -1,31 | ruído |
| chess | 0.35 | 339,25 | 338,43 | 1,00× | -0,82 | ruído |
| chess | 0.4 | 164,34 | 164,88 | 1,00× | 0,54 | ruído |
| chess | 0.45 | 65,81 | 65,57 | 1,00× | -0,24 | ruído |
| chess | 0.5 | 33,34 | 33,34 | 1,00× | 0,00 | ruído |
| kosarak | 0.00085 | 350,12 | 351,20 | 1,00× | 1,08 | ruído |
| kosarak | 0.0009 | 98,34 | 98,80 | 1,00× | 0,46 | ruído |
| kosarak | 0.001 | 63,87 | 64,11 | 1,00× | 0,24 | ruído |
| kosarak | 0.002 | 39,78 | 40,51 | 0,98× | 0,72 | ruído |
| mushroom | 0.01 | 1.136,08 | 1.124,35 | 1,01× | -11,73 | melhor |
| mushroom | 0.02 | 281,49 | 281,38 | 1,00× | -0,10 | ruído |
| mushroom | 0.03 | 118,52 | 118,23 | 1,00× | -0,28 | ruído |
| mushroom | 0.05 | 51,75 | 51,90 | 1,00× | 0,16 | ruído |
| retail | 3e-05 | 388,54 | 390,53 | 0,99× | 2,00 | ruído |
| retail | 5e-05 | 45,49 | 47,30 | 0,96× | 1,81 | ruído |
| retail | 0.0001 | 23,38 | 23,28 | 1,00× | -0,11 | ruído |
| retail | 0.0002 | 15,22 | 15,45 | 0,99× | 0,23 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,09×); soma 4.208,8 → 4.176,2 ms; 2 melhores, 0 piores, 22 dentro do ruído.

