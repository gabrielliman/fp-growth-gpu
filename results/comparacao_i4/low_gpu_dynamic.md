Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/gi4_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 111,97 | 111,65 | 1,00× | -0,33 | ruído |
| T10I4D100K | 5e-05 | 31,71 | 31,51 | 1,01× | -0,20 | ruído |
| T10I4D100K | 0.0001 | 12,22 | 12,13 | 1,01× | -0,09 | ruído |
| T10I4D100K | 0.0002 | 5,86 | 5,15 | 1,14× | -0,72 | ruído |
| accidents | 0.1 | 331,05 | 306,10 | 1,08× | -24,95 | melhor |
| accidents | 0.15 | 78,20 | 73,38 | 1,07× | -4,83 | ruído |
| accidents | 0.2 | 47,70 | 40,28 | 1,18× | -7,42 | ruído |
| accidents | 0.3 | 11,88 | 11,21 | 1,06× | -0,68 | ruído |
| chess | 0.35 | 170,82 | 171,09 | 1,00× | 0,27 | ruído |
| chess | 0.4 | 92,40 | 92,81 | 1,00× | 0,41 | ruído |
| chess | 0.45 | 33,81 | 33,85 | 1,00× | 0,04 | ruído |
| chess | 0.5 | 17,02 | 16,82 | 1,01× | -0,20 | melhor |
| kosarak | 0.00085 | 227,14 | 225,92 | 1,01× | -1,22 | ruído |
| kosarak | 0.0009 | 48,67 | 49,18 | 0,99× | 0,51 | ruído |
| kosarak | 0.001 | 27,76 | 28,09 | 0,99× | 0,32 | ruído |
| kosarak | 0.002 | 14,25 | 14,38 | 0,99× | 0,13 | ruído |
| mushroom | 0.01 | 163,46 | 163,37 | 1,00× | -0,10 | ruído |
| mushroom | 0.02 | 23,39 | 23,27 | 1,01× | -0,12 | ruído |
| mushroom | 0.03 | 13,64 | 13,50 | 1,01× | -0,14 | ruído |
| mushroom | 0.05 | 9,44 | 9,30 | 1,01× | -0,14 | ruído |
| retail | 3e-05 | 111,01 | 112,52 | 0,99× | 1,51 | ruído |
| retail | 5e-05 | 22,31 | 23,43 | 0,95× | 1,12 | ruído |
| retail | 0.0001 | 9,03 | 8,99 | 1,00× | -0,04 | ruído |
| retail | 0.0002 | 4,80 | 4,76 | 1,01× | -0,04 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,02× (mín. 0,95×, máx. 1,18×); soma 1.619,6 → 1.582,7 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 113,41 | 113,11 | 1,00× | -0,29 | ruído |
| T10I4D100K | 5e-05 | 33,24 | 33,03 | 1,01× | -0,21 | ruído |
| T10I4D100K | 0.0001 | 13,73 | 13,65 | 1,01× | -0,09 | ruído |
| T10I4D100K | 0.0002 | 7,38 | 6,67 | 1,11× | -0,71 | ruído |
| accidents | 0.1 | 335,69 | 310,73 | 1,08× | -24,95 | melhor |
| accidents | 0.15 | 82,40 | 77,56 | 1,06× | -4,84 | ruído |
| accidents | 0.2 | 51,65 | 44,24 | 1,17× | -7,41 | ruído |
| accidents | 0.3 | 15,38 | 14,74 | 1,04× | -0,64 | ruído |
| chess | 0.35 | 172,35 | 172,63 | 1,00× | 0,28 | ruído |
| chess | 0.4 | 93,94 | 94,34 | 1,00× | 0,41 | ruído |
| chess | 0.45 | 35,40 | 35,43 | 1,00× | 0,03 | ruído |
| chess | 0.5 | 18,61 | 18,42 | 1,01× | -0,19 | melhor |
| kosarak | 0.00085 | 232,79 | 231,55 | 1,01× | -1,23 | ruído |
| kosarak | 0.0009 | 54,24 | 54,74 | 0,99× | 0,51 | ruído |
| kosarak | 0.001 | 33,31 | 33,63 | 0,99× | 0,32 | ruído |
| kosarak | 0.002 | 18,92 | 19,04 | 0,99× | 0,12 | ruído |
| mushroom | 0.01 | 164,85 | 164,75 | 1,00× | -0,10 | ruído |
| mushroom | 0.02 | 24,79 | 24,66 | 1,01× | -0,13 | ruído |
| mushroom | 0.03 | 15,07 | 14,94 | 1,01× | -0,13 | ruído |
| mushroom | 0.05 | 10,87 | 10,74 | 1,01× | -0,13 | ruído |
| retail | 3e-05 | 112,68 | 114,17 | 0,99× | 1,49 | ruído |
| retail | 5e-05 | 23,96 | 25,15 | 0,95× | 1,19 | ruído |
| retail | 0.0001 | 10,76 | 10,73 | 1,00× | -0,03 | ruído |
| retail | 0.0002 | 6,51 | 6,50 | 1,00× | -0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,02× (mín. 0,95×, máx. 1,17×); soma 1.681,9 → 1.645,2 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 164,20 | 165,03 | 0,99× | 0,83 | ruído |
| T10I4D100K | 5e-05 | 52,19 | 54,31 | 0,96× | 2,12 | pior |
| T10I4D100K | 0.0001 | 27,47 | 26,94 | 1,02× | -0,53 | ruído |
| T10I4D100K | 0.0002 | 18,39 | 17,21 | 1,07× | -1,18 | ruído |
| accidents | 0.1 | 473,08 | 448,43 | 1,05× | -24,65 | melhor |
| accidents | 0.15 | 124,85 | 120,98 | 1,03× | -3,87 | ruído |
| accidents | 0.2 | 77,27 | 70,07 | 1,10× | -7,20 | ruído |
| accidents | 0.3 | 34,80 | 34,45 | 1,01× | -0,36 | ruído |
| chess | 0.35 | 341,05 | 341,00 | 1,00× | -0,05 | ruído |
| chess | 0.4 | 166,55 | 166,11 | 1,00× | -0,44 | ruído |
| chess | 0.45 | 66,57 | 65,91 | 1,01× | -0,66 | ruído |
| chess | 0.5 | 34,31 | 34,19 | 1,00× | -0,13 | ruído |
| kosarak | 0.00085 | 352,50 | 352,88 | 1,00× | 0,38 | ruído |
| kosarak | 0.0009 | 97,53 | 98,05 | 0,99× | 0,52 | ruído |
| kosarak | 0.001 | 63,37 | 65,05 | 0,97× | 1,68 | ruído |
| kosarak | 0.002 | 39,48 | 40,37 | 0,98× | 0,89 | ruído |
| mushroom | 0.01 | 1.137,73 | 1.139,67 | 1,00× | 1,94 | ruído |
| mushroom | 0.02 | 259,87 | 259,42 | 1,00× | -0,45 | ruído |
| mushroom | 0.03 | 120,13 | 120,48 | 1,00× | 0,36 | ruído |
| mushroom | 0.05 | 54,16 | 53,78 | 1,01× | -0,38 | ruído |
| retail | 3e-05 | 390,39 | 388,89 | 1,00× | -1,50 | ruído |
| retail | 5e-05 | 46,71 | 49,68 | 0,94× | 2,97 | ruído |
| retail | 0.0001 | 23,96 | 23,18 | 1,03× | -0,78 | ruído |
| retail | 0.0002 | 14,44 | 14,72 | 0,98× | 0,28 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,94×, máx. 1,10×); soma 4.181,0 → 4.150,8 ms; 1 melhores, 1 piores, 22 dentro do ruído.

