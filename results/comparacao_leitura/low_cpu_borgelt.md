Comparação `results/pre_read/low_support/raw.csv` (cpu_borgelt) → `results/low_support/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 18,76 | 18,72 | 1,00× | -0,04 | ruído |
| T10I4D100K | 5e-05 | 19,07 | 18,70 | 1,02× | -0,37 | ruído |
| T10I4D100K | 0.0001 | 19,01 | 18,18 | 1,05× | -0,84 | melhor |
| T10I4D100K | 0.0002 | 18,75 | 18,70 | 1,00× | -0,05 | ruído |
| accidents | 0.1 | 161,78 | 162,84 | 0,99× | 1,06 | ruído |
| accidents | 0.15 | 162,71 | 160,86 | 1,01× | -1,85 | ruído |
| accidents | 0.2 | 160,96 | 162,42 | 0,99× | 1,46 | ruído |
| accidents | 0.3 | 159,88 | 164,93 | 0,97× | 5,05 | ruído |
| chess | 0.35 | 1,61 | 1,58 | 1,02× | -0,03 | ruído |
| chess | 0.4 | 1,71 | 1,58 | 1,08× | -0,12 | ruído |
| chess | 0.45 | 1,59 | 1,60 | 0,99× | 0,02 | ruído |
| chess | 0.5 | 1,65 | 1,72 | 0,96× | 0,07 | ruído |
| kosarak | 0.00085 | 232,59 | 235,56 | 0,99× | 2,97 | ruído |
| kosarak | 0.0009 | 236,92 | 236,30 | 1,00× | -0,62 | ruído |
| kosarak | 0.001 | 235,46 | 232,97 | 1,01× | -2,49 | ruído |
| kosarak | 0.002 | 235,32 | 233,45 | 1,01× | -1,87 | ruído |
| mushroom | 0.01 | 2,71 | 2,69 | 1,01× | -0,02 | ruído |
| mushroom | 0.02 | 2,65 | 2,69 | 0,99× | 0,04 | ruído |
| mushroom | 0.03 | 2,59 | 2,65 | 0,98× | 0,06 | ruído |
| mushroom | 0.05 | 2,65 | 3,08 | 0,86× | 0,42 | ruído |
| retail | 3e-05 | 29,41 | 28,38 | 1,04× | -1,04 | ruído |
| retail | 5e-05 | 29,17 | 28,70 | 1,02× | -0,46 | ruído |
| retail | 0.0001 | 29,46 | 28,96 | 1,02× | -0,50 | ruído |
| retail | 0.0002 | 27,72 | 29,02 | 0,95× | 1,31 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,00× (mín. 0,86×, máx. 1,08×); soma 1.794,1 → 1.796,3 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 15,65 | 14,92 | 1,05× | -0,73 | ruído |
| T10I4D100K | 5e-05 | 16,26 | 15,12 | 1,08× | -1,13 | ruído |
| T10I4D100K | 0.0001 | 15,68 | 14,92 | 1,05× | -0,76 | ruído |
| T10I4D100K | 0.0002 | 15,85 | 14,96 | 1,06× | -0,89 | ruído |
| accidents | 0.1 | 208,22 | 208,82 | 1,00× | 0,60 | ruído |
| accidents | 0.15 | 199,40 | 201,28 | 0,99× | 1,88 | pior |
| accidents | 0.2 | 185,47 | 185,49 | 1,00× | 0,01 | ruído |
| accidents | 0.3 | 173,57 | 173,44 | 1,00× | -0,12 | ruído |
| chess | 0.35 | 1,27 | 1,28 | 0,99× | 0,01 | ruído |
| chess | 0.4 | 1,30 | 1,32 | 0,99× | 0,02 | ruído |
| chess | 0.45 | 1,32 | 1,29 | 1,02× | -0,03 | ruído |
| chess | 0.5 | 1,39 | 1,40 | 1,00× | 0,00 | ruído |
| kosarak | 0.00085 | 186,61 | 188,02 | 0,99× | 1,41 | ruído |
| kosarak | 0.0009 | 186,78 | 186,31 | 1,00× | -0,47 | ruído |
| kosarak | 0.001 | 184,07 | 184,30 | 1,00× | 0,23 | ruído |
| kosarak | 0.002 | 174,24 | 173,90 | 1,00× | -0,34 | ruído |
| mushroom | 0.01 | 1,62 | 1,64 | 0,99× | 0,01 | ruído |
| mushroom | 0.02 | 1,69 | 1,63 | 1,04× | -0,06 | ruído |
| mushroom | 0.03 | 1,66 | 1,62 | 1,02× | -0,04 | ruído |
| mushroom | 0.05 | 1,66 | 1,68 | 0,99× | 0,02 | ruído |
| retail | 3e-05 | 16,38 | 16,08 | 1,02× | -0,30 | ruído |
| retail | 5e-05 | 16,94 | 15,76 | 1,07× | -1,18 | ruído |
| retail | 0.0001 | 15,38 | 15,25 | 1,01× | -0,12 | ruído |
| retail | 0.0002 | 14,54 | 15,09 | 0,96× | 0,55 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,08×); soma 1.637,0 → 1.635,5 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 654,72 | 661,79 | 0,99× | 7,06 | ruído |
| T10I4D100K | 5e-05 | 414,30 | 414,84 | 1,00× | 0,54 | ruído |
| T10I4D100K | 0.0001 | 284,76 | 280,18 | 1,02× | -4,59 | ruído |
| T10I4D100K | 0.0002 | 221,79 | 208,77 | 1,06× | -13,02 | melhor |
| accidents | 0.1 | 2.497,87 | 2.505,40 | 1,00× | 7,53 | ruído |
| accidents | 0.15 | 1.346,15 | 1.326,84 | 1,01× | -19,31 | ruído |
| accidents | 0.2 | 870,61 | 874,89 | 1,00× | 4,27 | ruído |
| accidents | 0.3 | 444,00 | 454,04 | 0,98× | 10,03 | ruído |
| chess | 0.35 | 412,25 | 406,64 | 1,01× | -5,62 | ruído |
| chess | 0.4 | 184,97 | 185,94 | 0,99× | 0,97 | ruído |
| chess | 0.45 | 87,62 | 88,47 | 0,99× | 0,85 | ruído |
| chess | 0.5 | 44,17 | 44,97 | 0,98× | 0,80 | ruído |
| kosarak | 0.00085 | 2.119,29 | 2.119,40 | 1,00× | 0,11 | ruído |
| kosarak | 0.0009 | 1.799,17 | 1.791,93 | 1,00× | -7,23 | ruído |
| kosarak | 0.001 | 1.600,96 | 1.610,86 | 0,99× | 9,89 | ruído |
| kosarak | 0.002 | 967,62 | 965,23 | 1,00× | -2,39 | ruído |
| mushroom | 0.01 | 1.812,48 | 1.783,95 | 1,02× | -28,54 | melhor |
| mushroom | 0.02 | 456,78 | 453,61 | 1,01× | -3,17 | ruído |
| mushroom | 0.03 | 206,94 | 207,81 | 1,00× | 0,87 | ruído |
| mushroom | 0.05 | 81,91 | 85,44 | 0,96× | 3,53 | pior |
| retail | 3e-05 | 871,47 | 859,33 | 1,01× | -12,14 | ruído |
| retail | 5e-05 | 268,60 | 267,79 | 1,00× | -0,81 | ruído |
| retail | 0.0001 | 168,35 | 166,80 | 1,01× | -1,54 | ruído |
| retail | 0.0002 | 125,09 | 125,02 | 1,00× | -0,07 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,06×); soma 17.941,9 → 17.889,9 ms; 2 melhores, 1 piores, 21 dentro do ruído.

