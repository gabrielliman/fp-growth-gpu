Comparação `results/pre_e43/low_support/raw.csv` (gpu_dynamic) → `results/low_support/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 135,51 | 136,31 | 0,99× | 0,80 | ruído |
| T10I4D100K | 5e-05 | 31,25 | 31,33 | 1,00× | 0,08 | ruído |
| T10I4D100K | 0.0001 | 11,67 | 12,10 | 0,96× | 0,44 | ruído |
| T10I4D100K | 0.0002 | 6,05 | 5,16 | 1,17× | -0,89 | melhor |
| accidents | 0.1 | 402,87 | 421,73 | 0,96× | 18,86 | ruído |
| accidents | 0.15 | 91,23 | 90,23 | 1,01× | -1,00 | ruído |
| accidents | 0.2 | 53,89 | 54,32 | 0,99× | 0,43 | ruído |
| accidents | 0.3 | 15,89 | 16,52 | 0,96× | 0,63 | ruído |
| chess | 0.35 | 272,77 | 275,73 | 0,99× | 2,96 | pior |
| chess | 0.4 | 125,28 | 126,35 | 0,99× | 1,07 | pior |
| chess | 0.45 | 33,52 | 33,53 | 1,00× | 0,01 | ruído |
| chess | 0.5 | 16,49 | 16,91 | 0,98× | 0,42 | ruído |
| kosarak | 0.00085 | 290,53 | 312,68 | 0,93× | 22,15 | pior |
| kosarak | 0.0009 | 47,43 | 49,73 | 0,95× | 2,30 | pior |
| kosarak | 0.001 | 26,83 | 28,47 | 0,94× | 1,64 | pior |
| kosarak | 0.002 | 14,74 | 14,52 | 1,02× | -0,22 | ruído |
| mushroom | 0.01 | 221,79 | 194,80 | 1,14× | -26,99 | melhor |
| mushroom | 0.02 | 39,31 | 39,22 | 1,00× | -0,09 | ruído |
| mushroom | 0.03 | 26,50 | 20,16 | 1,31× | -6,35 | melhor |
| mushroom | 0.05 | 21,78 | 10,44 | 2,09× | -11,34 | melhor |
| retail | 3e-05 | 419,57 | 191,77 | 2,19× | -227,80 | melhor |
| retail | 5e-05 | 28,08 | 21,86 | 1,28× | -6,21 | melhor |
| retail | 0.0001 | 9,87 | 8,92 | 1,11× | -0,94 | melhor |
| retail | 0.0002 | 5,01 | 4,74 | 1,06× | -0,27 | melhor |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,09× (mín. 0,93×, máx. 2,19×); soma 2.347,9 → 2.117,5 ms; 8 melhores, 5 piores, 11 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 136,94 | 137,75 | 0,99× | 0,81 | ruído |
| T10I4D100K | 5e-05 | 32,77 | 32,84 | 1,00× | 0,06 | ruído |
| T10I4D100K | 0.0001 | 13,21 | 13,62 | 0,97× | 0,41 | ruído |
| T10I4D100K | 0.0002 | 7,58 | 6,68 | 1,13× | -0,90 | melhor |
| accidents | 0.1 | 407,52 | 426,35 | 0,96× | 18,83 | ruído |
| accidents | 0.15 | 95,43 | 94,41 | 1,01× | -1,01 | ruído |
| accidents | 0.2 | 57,87 | 58,28 | 0,99× | 0,41 | ruído |
| accidents | 0.3 | 19,31 | 19,93 | 0,97× | 0,62 | ruído |
| chess | 0.35 | 274,32 | 277,26 | 0,99× | 2,94 | pior |
| chess | 0.4 | 126,82 | 127,88 | 0,99× | 1,06 | pior |
| chess | 0.45 | 35,09 | 35,12 | 1,00× | 0,03 | ruído |
| chess | 0.5 | 18,04 | 18,49 | 0,98× | 0,45 | ruído |
| kosarak | 0.00085 | 296,20 | 318,34 | 0,93× | 22,14 | pior |
| kosarak | 0.0009 | 52,97 | 55,29 | 0,96× | 2,33 | pior |
| kosarak | 0.001 | 32,37 | 34,04 | 0,95× | 1,67 | pior |
| kosarak | 0.002 | 19,38 | 19,15 | 1,01× | -0,22 | ruído |
| mushroom | 0.01 | 223,18 | 196,19 | 1,14× | -26,99 | melhor |
| mushroom | 0.02 | 40,70 | 40,61 | 1,00× | -0,08 | ruído |
| mushroom | 0.03 | 27,90 | 21,59 | 1,29× | -6,30 | melhor |
| mushroom | 0.05 | 23,20 | 11,87 | 1,95× | -11,33 | melhor |
| retail | 3e-05 | 421,25 | 193,43 | 2,18× | -227,83 | melhor |
| retail | 5e-05 | 29,71 | 23,50 | 1,26× | -6,21 | melhor |
| retail | 0.0001 | 11,61 | 10,65 | 1,09× | -0,96 | melhor |
| retail | 0.0002 | 6,72 | 6,45 | 1,04× | -0,27 | melhor |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,09× (mín. 0,93×, máx. 2,18×); soma 2.410,1 → 2.179,7 ms; 8 melhores, 5 piores, 11 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 183,88 | 186,96 | 0,98× | 3,07 | ruído |
| T10I4D100K | 5e-05 | 51,97 | 53,69 | 0,97× | 1,72 | ruído |
| T10I4D100K | 0.0001 | 27,90 | 28,57 | 0,98× | 0,68 | ruído |
| T10I4D100K | 0.0002 | 16,92 | 17,07 | 0,99× | 0,15 | ruído |
| accidents | 0.1 | 538,14 | 560,14 | 0,96× | 22,00 | pior |
| accidents | 0.15 | 139,90 | 138,14 | 1,01× | -1,75 | ruído |
| accidents | 0.2 | 84,64 | 85,68 | 0,99× | 1,04 | ruído |
| accidents | 0.3 | 39,63 | 39,67 | 1,00× | 0,04 | ruído |
| chess | 0.35 | 430,91 | 435,02 | 0,99× | 4,11 | ruído |
| chess | 0.4 | 191,58 | 195,22 | 0,98× | 3,64 | pior |
| chess | 0.45 | 64,34 | 65,98 | 0,98× | 1,64 | ruído |
| chess | 0.5 | 33,44 | 34,27 | 0,98× | 0,83 | ruído |
| kosarak | 0.00085 | 407,70 | 433,88 | 0,94× | 26,18 | pior |
| kosarak | 0.0009 | 96,75 | 99,10 | 0,98× | 2,34 | pior |
| kosarak | 0.001 | 63,09 | 64,59 | 0,98× | 1,50 | ruído |
| kosarak | 0.002 | 40,34 | 40,10 | 1,01× | -0,24 | ruído |
| mushroom | 0.01 | 1.171,05 | 1.140,16 | 1,03× | -30,88 | melhor |
| mushroom | 0.02 | 259,90 | 263,23 | 0,99× | 3,33 | pior |
| mushroom | 0.03 | 124,44 | 121,25 | 1,03× | -3,19 | ruído |
| mushroom | 0.05 | 61,29 | 52,19 | 1,17× | -9,10 | melhor |
| retail | 3e-05 | 684,81 | 458,53 | 1,49× | -226,28 | melhor |
| retail | 5e-05 | 54,22 | 47,73 | 1,14× | -6,49 | melhor |
| retail | 0.0001 | 23,98 | 23,88 | 1,00× | -0,10 | ruído |
| retail | 0.0002 | 15,52 | 15,36 | 1,01× | -0,16 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,94×, máx. 1,49×); soma 4.806,3 → 4.600,4 ms; 4 melhores, 5 piores, 15 dentro do ruído.

