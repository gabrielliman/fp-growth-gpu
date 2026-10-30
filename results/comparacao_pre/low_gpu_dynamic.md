Comparação `results/pre_pre/low_support/raw.csv` (gpu_dynamic) → `results/low_support/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 112,29 | 113,30 | 0,99× | 1,01 | ruído |
| T10I4D100K | 5e-05 | 31,96 | 32,22 | 0,99× | 0,26 | ruído |
| T10I4D100K | 0.0001 | 12,39 | 12,35 | 1,00× | -0,04 | ruído |
| T10I4D100K | 0.0002 | 5,38 | 5,23 | 1,03× | -0,14 | ruído |
| accidents | 0.1 | 323,24 | 322,82 | 1,00× | -0,41 | ruído |
| accidents | 0.15 | 81,77 | 78,82 | 1,04× | -2,95 | melhor |
| accidents | 0.2 | 47,09 | 46,65 | 1,01× | -0,45 | ruído |
| accidents | 0.3 | 14,09 | 14,65 | 0,96× | 0,56 | ruído |
| chess | 0.35 | 171,33 | 173,18 | 0,99× | 1,85 | ruído |
| chess | 0.4 | 93,23 | 91,58 | 1,02× | -1,66 | ruído |
| chess | 0.45 | 34,35 | 34,40 | 1,00× | 0,06 | ruído |
| chess | 0.5 | 16,52 | 17,43 | 0,95× | 0,91 | ruído |
| kosarak | 0.00085 | 226,87 | 230,52 | 0,98× | 3,65 | ruído |
| kosarak | 0.0009 | 49,49 | 49,52 | 1,00× | 0,04 | ruído |
| kosarak | 0.001 | 28,34 | 28,60 | 0,99× | 0,27 | ruído |
| kosarak | 0.002 | 14,54 | 14,62 | 0,99× | 0,09 | ruído |
| mushroom | 0.01 | 158,69 | 159,92 | 0,99× | 1,24 | pior |
| mushroom | 0.02 | 41,06 | 41,80 | 0,98× | 0,74 | ruído |
| mushroom | 0.03 | 13,06 | 13,15 | 0,99× | 0,09 | ruído |
| mushroom | 0.05 | 9,06 | 9,36 | 0,97× | 0,30 | ruído |
| retail | 3e-05 | 112,42 | 112,75 | 1,00× | 0,33 | ruído |
| retail | 5e-05 | 22,83 | 23,65 | 0,97× | 0,83 | ruído |
| retail | 0.0001 | 9,11 | 8,93 | 1,02× | -0,18 | ruído |
| retail | 0.0002 | 4,82 | 4,74 | 1,02× | -0,08 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,04×); soma 1.633,9 → 1.640,2 ms; 1 melhores, 1 piores, 22 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 113,73 | 114,74 | 0,99× | 1,01 | ruído |
| T10I4D100K | 5e-05 | 33,49 | 33,73 | 0,99× | 0,24 | ruído |
| T10I4D100K | 0.0001 | 13,90 | 13,88 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.0002 | 6,91 | 6,74 | 1,03× | -0,17 | ruído |
| accidents | 0.1 | 327,87 | 327,46 | 1,00× | -0,41 | ruído |
| accidents | 0.15 | 85,95 | 83,01 | 1,04× | -2,95 | melhor |
| accidents | 0.2 | 51,05 | 50,61 | 1,01× | -0,44 | ruído |
| accidents | 0.3 | 17,49 | 18,05 | 0,97× | 0,56 | ruído |
| chess | 0.35 | 172,87 | 174,71 | 0,99× | 1,84 | ruído |
| chess | 0.4 | 94,77 | 93,11 | 1,02× | -1,65 | ruído |
| chess | 0.45 | 35,93 | 35,98 | 1,00× | 0,05 | ruído |
| chess | 0.5 | 18,09 | 19,02 | 0,95× | 0,93 | ruído |
| kosarak | 0.00085 | 232,50 | 236,14 | 0,98× | 3,63 | ruído |
| kosarak | 0.0009 | 55,03 | 55,10 | 1,00× | 0,08 | ruído |
| kosarak | 0.001 | 33,88 | 34,17 | 0,99× | 0,29 | ruído |
| kosarak | 0.002 | 19,20 | 19,24 | 1,00× | 0,03 | ruído |
| mushroom | 0.01 | 160,08 | 161,32 | 0,99× | 1,24 | pior |
| mushroom | 0.02 | 42,45 | 43,18 | 0,98× | 0,74 | ruído |
| mushroom | 0.03 | 14,50 | 14,58 | 0,99× | 0,09 | ruído |
| mushroom | 0.05 | 10,50 | 10,78 | 0,97× | 0,29 | ruído |
| retail | 3e-05 | 114,06 | 114,39 | 1,00× | 0,33 | ruído |
| retail | 5e-05 | 24,47 | 25,38 | 0,96× | 0,91 | ruído |
| retail | 0.0001 | 10,84 | 10,66 | 1,02× | -0,18 | ruído |
| retail | 0.0002 | 6,53 | 6,47 | 1,01× | -0,07 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,04×); soma 1.696,1 → 1.702,4 ms; 1 melhores, 1 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 164,26 | 165,25 | 0,99× | 0,99 | ruído |
| T10I4D100K | 5e-05 | 53,07 | 53,85 | 0,99× | 0,78 | ruído |
| T10I4D100K | 0.0001 | 28,09 | 27,59 | 1,02× | -0,50 | ruído |
| T10I4D100K | 0.0002 | 16,57 | 17,22 | 0,96× | 0,64 | ruído |
| accidents | 0.1 | 462,91 | 462,51 | 1,00× | -0,40 | ruído |
| accidents | 0.15 | 128,84 | 126,70 | 1,02× | -2,14 | ruído |
| accidents | 0.2 | 75,85 | 76,28 | 0,99× | 0,43 | ruído |
| accidents | 0.3 | 37,35 | 37,98 | 0,98× | 0,63 | ruído |
| chess | 0.35 | 338,43 | 342,02 | 0,99× | 3,58 | pior |
| chess | 0.4 | 164,88 | 163,12 | 1,01× | -1,77 | ruído |
| chess | 0.45 | 65,57 | 66,02 | 0,99× | 0,45 | ruído |
| chess | 0.5 | 33,34 | 34,64 | 0,96× | 1,30 | ruído |
| kosarak | 0.00085 | 351,20 | 353,52 | 0,99× | 2,32 | ruído |
| kosarak | 0.0009 | 98,80 | 98,27 | 1,01× | -0,54 | ruído |
| kosarak | 0.001 | 64,11 | 65,64 | 0,98× | 1,54 | ruído |
| kosarak | 0.002 | 40,51 | 39,82 | 1,02× | -0,69 | ruído |
| mushroom | 0.01 | 1.124,35 | 1.127,03 | 1,00× | 2,69 | ruído |
| mushroom | 0.02 | 281,38 | 281,55 | 1,00× | 0,17 | ruído |
| mushroom | 0.03 | 118,23 | 118,55 | 1,00× | 0,32 | ruído |
| mushroom | 0.05 | 51,90 | 52,41 | 0,99× | 0,51 | ruído |
| retail | 3e-05 | 390,53 | 390,44 | 1,00× | -0,09 | ruído |
| retail | 5e-05 | 47,30 | 47,65 | 0,99× | 0,35 | ruído |
| retail | 0.0001 | 23,28 | 21,97 | 1,06× | -1,31 | ruído |
| retail | 0.0002 | 15,45 | 17,03 | 0,91× | 1,58 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,91×, máx. 1,06×); soma 4.176,2 → 4.187,1 ms; 0 melhores, 1 piores, 23 dentro do ruído.

