Comparação `results/low_support/raw.csv` (gpu_apriori) → `results/tmp/e3_low/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 5,95 | 5,65 | 1,05× | -0,30 | ruído |
| T10I4D100K | 5e-05 | 4,96 | 5,92 | 0,84× | 0,97 | ruído |
| T10I4D100K | 0.0001 | 5,43 | 5,95 | 0,91× | 0,52 | ruído |
| T10I4D100K | 0.0002 | 5,84 | 7,19 | 0,81× | 1,35 | ruído |
| accidents | 0.1 | 16,94 | 17,82 | 0,95× | 0,87 | ruído |
| accidents | 0.15 | 16,88 | 16,38 | 1,03× | -0,50 | ruído |
| accidents | 0.2 | 16,79 | 17,42 | 0,96× | 0,63 | ruído |
| accidents | 0.3 | 16,41 | 17,27 | 0,95× | 0,86 | ruído |
| chess | 0.35 | 0,81 | 0,83 | 0,97× | 0,02 | ruído |
| chess | 0.4 | 0,80 | 0,79 | 1,01× | -0,01 | ruído |
| chess | 0.45 | 0,79 | 0,80 | 0,98× | 0,02 | ruído |
| chess | 0.5 | 0,79 | 1,57 | 0,50× | 0,78 | pior |
| kosarak | 0.00085 | 19,40 | 19,91 | 0,97× | 0,51 | ruído |
| kosarak | 0.0009 | 19,68 | 19,85 | 0,99× | 0,18 | ruído |
| kosarak | 0.001 | 19,92 | 19,79 | 1,01× | -0,13 | ruído |
| kosarak | 0.002 | 19,85 | 19,51 | 1,02× | -0,34 | ruído |
| mushroom | 0.01 | 0,95 | 0,99 | 0,96× | 0,04 | ruído |
| mushroom | 0.02 | 0,97 | 0,99 | 0,98× | 0,02 | ruído |
| mushroom | 0.03 | 0,96 | 0,95 | 1,02× | -0,02 | ruído |
| mushroom | 0.05 | 0,98 | 0,98 | 1,00× | 0,00 | ruído |
| retail | 3e-05 | 5,97 | 7,72 | 0,77× | 1,76 | ruído |
| retail | 5e-05 | 5,09 | 8,17 | 0,62× | 3,08 | ruído |
| retail | 0.0001 | 5,93 | 6,08 | 0,98× | 0,15 | ruído |
| retail | 0.0002 | 4,28 | 5,96 | 0,72× | 1,68 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,90× (mín. 0,50×, máx. 1,05×); soma 196,4 → 208,5 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,59 | 0,59 | 0,99× | 0,00 | ruído |
| T10I4D100K | 5e-05 | 0,59 | 0,59 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.0001 | 0,59 | 0,60 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.0002 | 0,59 | 0,59 | 1,00× | 0,00 | ruído |
| accidents | 0.1 | 0,34 | 0,34 | 1,00× | -0,00 | ruído |
| accidents | 0.15 | 0,32 | 0,32 | 1,01× | -0,00 | ruído |
| accidents | 0.2 | 0,30 | 0,31 | 0,98× | 0,01 | ruído |
| accidents | 0.3 | 0,28 | 0,27 | 1,03× | -0,01 | ruído |
| chess | 0.35 | 0,07 | 0,07 | 0,98× | 0,00 | ruído |
| chess | 0.4 | 0,07 | 0,06 | 1,03× | -0,00 | ruído |
| chess | 0.45 | 0,07 | 0,07 | 0,98× | 0,00 | ruído |
| chess | 0.5 | 0,06 | 0,10 | 0,65× | 0,03 | pior |
| kosarak | 0.00085 | 9,28 | 9,30 | 1,00× | 0,02 | ruído |
| kosarak | 0.0009 | 8,67 | 8,88 | 0,98× | 0,20 | ruído |
| kosarak | 0.001 | 8,15 | 8,06 | 1,01× | -0,10 | ruído |
| kosarak | 0.002 | 3,79 | 3,80 | 1,00× | 0,01 | ruído |
| mushroom | 0.01 | 0,08 | 0,08 | 1,04× | -0,00 | ruído |
| mushroom | 0.02 | 0,08 | 0,08 | 0,99× | 0,00 | ruído |
| mushroom | 0.03 | 0,08 | 0,08 | 0,96× | 0,00 | ruído |
| mushroom | 0.05 | 0,08 | 0,07 | 1,01× | -0,00 | ruído |
| retail | 3e-05 | 7,67 | 7,67 | 1,00× | 0,00 | ruído |
| retail | 5e-05 | 6,59 | 6,60 | 1,00× | 0,01 | ruído |
| retail | 0.0001 | 5,43 | 5,39 | 1,01× | -0,04 | ruído |
| retail | 0.0002 | 4,09 | 4,09 | 1,00× | -0,00 | ruído |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 0,98× (mín. 0,65×, máx. 1,04×); soma 57,8 → 58,0 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,40 | 0,41 | 0,98× | 0,01 | ruído |
| T10I4D100K | 5e-05 | 0,50 | 0,41 | 1,24× | -0,10 | ruído |
| T10I4D100K | 0.0001 | 0,40 | 0,41 | 0,98× | 0,01 | ruído |
| T10I4D100K | 0.0002 | 0,41 | 0,44 | 0,94× | 0,03 | ruído |
| accidents | 0.1 | 4,49 | 4,50 | 1,00× | 0,01 | ruído |
| accidents | 0.15 | 4,48 | 4,51 | 0,99× | 0,03 | ruído |
| accidents | 0.2 | 4,61 | 4,52 | 1,02× | -0,09 | ruído |
| accidents | 0.3 | 4,47 | 4,53 | 0,99× | 0,06 | ruído |
| chess | 0.35 | 0,05 | 0,04 | 1,03× | -0,00 | ruído |
| chess | 0.4 | 0,05 | 0,04 | 1,04× | -0,00 | melhor |
| chess | 0.45 | 0,05 | 0,05 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 0,05 | 0,09 | 0,53× | 0,04 | pior |
| kosarak | 0.00085 | 4,00 | 3,98 | 1,00× | -0,01 | ruído |
| kosarak | 0.0009 | 3,99 | 4,01 | 1,00× | 0,02 | ruído |
| kosarak | 0.001 | 3,96 | 4,01 | 0,99× | 0,04 | ruído |
| kosarak | 0.002 | 4,05 | 3,97 | 1,02× | -0,08 | ruído |
| mushroom | 0.01 | 0,07 | 0,07 | 0,99× | 0,00 | ruído |
| mushroom | 0.02 | 0,07 | 0,07 | 1,02× | -0,00 | ruído |
| mushroom | 0.03 | 0,07 | 0,07 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 0,07 | 0,07 | 1,02× | -0,00 | ruído |
| retail | 3e-05 | 0,38 | 0,38 | 1,00× | -0,00 | ruído |
| retail | 5e-05 | 0,38 | 0,38 | 1,01× | -0,00 | ruído |
| retail | 0.0001 | 0,39 | 0,38 | 1,02× | -0,01 | ruído |
| retail | 0.0002 | 0,38 | 0,43 | 0,87× | 0,05 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,98× (mín. 0,53×, máx. 1,24×); soma 37,8 → 37,8 ms; 1 melhores, 1 piores, 22 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 818,66 | 829,52 | 0,99× | 10,86 | ruído |
| T10I4D100K | 5e-05 | 190,55 | 193,03 | 0,99× | 2,48 | ruído |
| T10I4D100K | 0.0001 | 26,82 | 26,29 | 1,02× | -0,52 | ruído |
| T10I4D100K | 0.0002 | 12,09 | 11,25 | 1,07× | -0,83 | ruído |
| accidents | 0.1 | 1.822,35 | 1.815,28 | 1,00× | -7,07 | ruído |
| accidents | 0.15 | 423,80 | 418,17 | 1,01× | -5,63 | ruído |
| accidents | 0.2 | 98,97 | 103,16 | 0,96× | 4,19 | ruído |
| accidents | 0.3 | 18,56 | 18,00 | 1,03× | -0,56 | ruído |
| chess | 0.35 | 3.129,05 | 3.140,02 | 1,00× | 10,98 | ruído |
| chess | 0.4 | 1.137,18 | 1.203,90 | 0,94× | 66,72 | pior |
| chess | 0.45 | 458,16 | 471,84 | 0,97× | 13,68 | ruído |
| chess | 0.5 | 173,98 | 289,09 | 0,60× | 115,11 | pior |
| kosarak | 0.00085 | 1.336,16 | 1.325,90 | 1,01× | -10,26 | ruído |
| kosarak | 0.0009 | 276,28 | 280,96 | 0,98× | 4,68 | ruído |
| kosarak | 0.001 | 89,04 | 92,91 | 0,96× | 3,88 | ruído |
| kosarak | 0.002 | 7,72 | 6,22 | 1,24× | -1,50 | ruído |
| mushroom | 0.01 | 20.423,85 | 20.279,41 | 1,01× | -144,44 | ruído |
| mushroom | 0.02 | 4.519,32 | 4.491,98 | 1,01× | -27,34 | ruído |
| mushroom | 0.03 | 1.884,28 | 1.882,37 | 1,00× | -1,90 | ruído |
| mushroom | 0.05 | 649,27 | 666,83 | 0,97× | 17,56 | ruído |
| retail | 3e-05 | 3.573,53 | 3.590,85 | 1,00× | 17,31 | ruído |
| retail | 5e-05 | 179,06 | 175,70 | 1,02× | -3,36 | ruído |
| retail | 0.0001 | 18,28 | 17,67 | 1,03× | -0,61 | ruído |
| retail | 0.0002 | 8,17 | 6,71 | 1,22× | -1,47 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,99× (mín. 0,60×, máx. 1,24×); soma 41.275,1 → 41.337,1 ms; 0 melhores, 2 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 10.926,61 | 11.697,82 | 0,93× | 771,21 | pior |
| T10I4D100K | 5e-05 | 2.732,23 | 2.808,12 | 0,97× | 75,89 | pior |
| T10I4D100K | 0.0001 | 772,52 | 786,64 | 0,98× | 14,12 | pior |
| T10I4D100K | 0.0002 | 288,44 | 294,41 | 0,98× | 5,97 | ruído |
| accidents | 0.1 | 10.351,30 | 10.287,50 | 1,01× | -63,79 | ruído |
| accidents | 0.15 | 1.601,22 | 1.597,03 | 1,00× | -4,19 | ruído |
| accidents | 0.2 | 489,31 | 495,49 | 0,99× | 6,18 | ruído |
| accidents | 0.3 | 149,25 | 149,04 | 1,00× | -0,20 | ruído |
| chess | 0.35 | 15.874,59 | 16.636,87 | 0,95× | 762,28 | ruído |
| chess | 0.4 | 4.780,77 | 5.385,73 | 0,89× | 604,96 | pior |
| chess | 0.45 | 1.449,64 | 1.610,59 | 0,90× | 160,94 | pior |
| chess | 0.5 | 545,71 | 928,26 | 0,59× | 382,55 | pior |
| kosarak | 0.00085 | 5.091,45 | 5.117,71 | 0,99× | 26,26 | ruído |
| kosarak | 0.0009 | 1.265,62 | 1.269,76 | 1,00× | 4,14 | ruído |
| kosarak | 0.001 | 659,52 | 661,90 | 1,00× | 2,39 | ruído |
| kosarak | 0.002 | 156,00 | 153,84 | 1,01× | -2,16 | ruído |
| mushroom | 0.01 | 113.854,85 | 112.662,26 | 1,01× | -1.192,59 | ruído |
| mushroom | 0.02 | 23.010,46 | 22.827,17 | 1,01× | -183,29 | ruído |
| mushroom | 0.03 | 8.141,18 | 8.087,43 | 1,01× | -53,75 | ruído |
| mushroom | 0.05 | 1.919,42 | 1.966,57 | 0,98× | 47,14 | pior |
| retail | 3e-05 | 44.321,28 | 48.023,30 | 0,92× | 3.702,02 | pior |
| retail | 5e-05 | 7.353,02 | 7.588,65 | 0,97× | 235,63 | pior |
| retail | 0.0001 | 3.089,62 | 3.194,96 | 0,97× | 105,34 | pior |
| retail | 0.0002 | 1.127,47 | 1.178,76 | 0,96× | 51,29 | pior |

**Resumo (total):** 24 configurações; média geométrica da razão 0,95× (mín. 0,59×, máx. 1,01×); soma 259.951,5 → 265.409,8 ms; 0 melhores, 11 piores, 13 dentro do ruído.

