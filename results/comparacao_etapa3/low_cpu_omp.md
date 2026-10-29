Comparação `results/low_support/raw.csv` (cpu_omp) → `results/tmp/e3_low/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 5,53 | 5,49 | 1,01× | -0,04 | ruído |
| T10I4D100K | 5e-05 | 5,63 | 5,38 | 1,05× | -0,26 | ruído |
| T10I4D100K | 0.0001 | 5,71 | 5,33 | 1,07× | -0,38 | ruído |
| T10I4D100K | 0.0002 | 5,22 | 5,39 | 0,97× | 0,17 | ruído |
| accidents | 0.1 | 16,13 | 17,72 | 0,91× | 1,59 | pior |
| accidents | 0.15 | 16,67 | 17,83 | 0,94× | 1,16 | pior |
| accidents | 0.2 | 16,57 | 17,47 | 0,95× | 0,90 | ruído |
| accidents | 0.3 | 16,71 | 17,83 | 0,94× | 1,12 | ruído |
| chess | 0.35 | 0,80 | 1,08 | 0,74× | 0,28 | ruído |
| chess | 0.4 | 0,81 | 0,81 | 0,99× | 0,01 | ruído |
| chess | 0.45 | 0,80 | 0,84 | 0,95× | 0,04 | ruído |
| chess | 0.5 | 0,80 | 0,80 | 1,00× | -0,00 | ruído |
| kosarak | 0.00085 | 19,72 | 19,76 | 1,00× | 0,04 | ruído |
| kosarak | 0.0009 | 19,79 | 19,59 | 1,01× | -0,20 | ruído |
| kosarak | 0.001 | 20,57 | 20,33 | 1,01× | -0,24 | ruído |
| kosarak | 0.002 | 20,29 | 20,31 | 1,00× | 0,02 | ruído |
| mushroom | 0.01 | 1,02 | 1,01 | 1,01× | -0,01 | ruído |
| mushroom | 0.02 | 0,96 | 0,96 | 1,00× | -0,00 | ruído |
| mushroom | 0.03 | 0,98 | 1,08 | 0,91× | 0,09 | ruído |
| mushroom | 0.05 | 0,99 | 0,99 | 1,00× | 0,00 | ruído |
| retail | 3e-05 | 5,64 | 5,48 | 1,03× | -0,16 | ruído |
| retail | 5e-05 | 5,78 | 5,49 | 1,05× | -0,29 | ruído |
| retail | 0.0001 | 5,78 | 5,46 | 1,06× | -0,32 | ruído |
| retail | 0.0002 | 5,78 | 5,48 | 1,05× | -0,30 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,98× (mín. 0,74×, máx. 1,07×); soma 198,7 → 201,9 ms; 0 melhores, 2 piores, 22 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1,11 | 1,06 | 1,05× | -0,05 | ruído |
| T10I4D100K | 5e-05 | 1,04 | 0,97 | 1,07× | -0,06 | ruído |
| T10I4D100K | 0.0001 | 1,03 | 1,08 | 0,95× | 0,05 | ruído |
| T10I4D100K | 0.0002 | 0,97 | 2,21 | 0,44× | 1,23 | ruído |
| accidents | 0.1 | 1,25 | 1,39 | 0,90× | 0,14 | ruído |
| accidents | 0.15 | 1,68 | 1,22 | 1,38× | -0,46 | ruído |
| accidents | 0.2 | 1,10 | 1,40 | 0,79× | 0,29 | ruído |
| accidents | 0.3 | 1,24 | 1,20 | 1,03× | -0,04 | ruído |
| chess | 0.35 | 0,94 | 37,86 | 0,02× | 36,92 | pior |
| chess | 0.4 | 1,19 | 13,19 | 0,09× | 12,00 | pior |
| chess | 0.45 | 1,06 | 4,53 | 0,23× | 3,47 | ruído |
| chess | 0.5 | 0,97 | 13,14 | 0,07× | 12,16 | pior |
| kosarak | 0.00085 | 1,29 | 1,22 | 1,06× | -0,07 | ruído |
| kosarak | 0.0009 | 1,30 | 1,19 | 1,09× | -0,11 | melhor |
| kosarak | 0.001 | 1,25 | 1,25 | 1,00× | 0,00 | ruído |
| kosarak | 0.002 | 1,29 | 1,18 | 1,09× | -0,11 | ruído |
| mushroom | 0.01 | 4,70 | 0,94 | 4,99× | -3,76 | ruído |
| mushroom | 0.02 | 1,00 | 1,03 | 0,96× | 0,04 | ruído |
| mushroom | 0.03 | 1,01 | 4,57 | 0,22× | 3,56 | ruído |
| mushroom | 0.05 | 1,03 | 1,06 | 0,97× | 0,03 | ruído |
| retail | 3e-05 | 4,14 | 3,60 | 1,15× | -0,54 | ruído |
| retail | 5e-05 | 1,07 | 1,04 | 1,03× | -0,03 | ruído |
| retail | 0.0001 | 1,08 | 1,11 | 0,98× | 0,02 | ruído |
| retail | 0.0002 | 1,06 | 1,29 | 0,82× | 0,23 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,64× (mín. 0,02×, máx. 4,99×); soma 33,8 → 98,7 ms; 1 melhores, 3 piores, 20 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 624,44 | 623,83 | 1,00× | -0,61 | ruído |
| T10I4D100K | 5e-05 | 167,24 | 169,28 | 0,99× | 2,04 | ruído |
| T10I4D100K | 0.0001 | 27,18 | 27,25 | 1,00× | 0,07 | ruído |
| T10I4D100K | 0.0002 | 12,24 | 11,62 | 1,05× | -0,62 | ruído |
| accidents | 0.1 | 2.401,60 | 2.411,88 | 1,00× | 10,29 | ruído |
| accidents | 0.15 | 458,86 | 464,62 | 0,99× | 5,76 | ruído |
| accidents | 0.2 | 109,18 | 108,11 | 1,01× | -1,07 | ruído |
| accidents | 0.3 | 16,34 | 17,30 | 0,94× | 0,96 | ruído |
| chess | 0.35 | 2.002,91 | 3.008,35 | 0,67× | 1.005,44 | pior |
| chess | 0.4 | 786,64 | 810,57 | 0,97× | 23,93 | pior |
| chess | 0.45 | 333,69 | 344,05 | 0,97× | 10,37 | ruído |
| chess | 0.5 | 134,27 | 140,21 | 0,96× | 5,93 | ruído |
| kosarak | 0.00085 | 1.409,18 | 1.409,52 | 1,00× | 0,34 | ruído |
| kosarak | 0.0009 | 312,02 | 310,17 | 1,01× | -1,85 | ruído |
| kosarak | 0.001 | 106,41 | 109,41 | 0,97× | 3,00 | ruído |
| kosarak | 0.002 | 7,14 | 7,24 | 0,99× | 0,10 | ruído |
| mushroom | 0.01 | 11.154,94 | 11.228,79 | 0,99× | 73,85 | ruído |
| mushroom | 0.02 | 2.489,60 | 2.463,14 | 1,01× | -26,46 | ruído |
| mushroom | 0.03 | 1.023,80 | 1.013,52 | 1,01× | -10,28 | ruído |
| mushroom | 0.05 | 388,39 | 380,37 | 1,02× | -8,02 | ruído |
| retail | 3e-05 | 5.699,66 | 5.742,07 | 0,99× | 42,41 | ruído |
| retail | 5e-05 | 229,24 | 238,68 | 0,96× | 9,44 | ruído |
| retail | 0.0001 | 18,29 | 17,92 | 1,02× | -0,37 | ruído |
| retail | 0.0002 | 8,19 | 6,78 | 1,21× | -1,41 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,98× (mín. 0,67×, máx. 1,21×); soma 29.921,5 → 31.064,7 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 881,73 | 881,17 | 1,00× | -0,56 | ruído |
| T10I4D100K | 5e-05 | 319,50 | 314,83 | 1,01× | -4,68 | ruído |
| T10I4D100K | 0.0001 | 117,20 | 123,55 | 0,95× | 6,35 | pior |
| T10I4D100K | 0.0002 | 87,90 | 90,90 | 0,97× | 2,99 | ruído |
| accidents | 0.1 | 3.623,97 | 3.642,90 | 0,99× | 18,93 | ruído |
| accidents | 0.15 | 1.054,78 | 1.053,68 | 1,00× | -1,10 | ruído |
| accidents | 0.2 | 458,70 | 451,91 | 1,02× | -6,79 | ruído |
| accidents | 0.3 | 155,84 | 159,52 | 0,98× | 3,68 | ruído |
| chess | 0.35 | 2.571,74 | 4.065,13 | 0,63× | 1.493,39 | pior |
| chess | 0.4 | 1.061,00 | 1.105,45 | 0,96× | 44,45 | ruído |
| chess | 0.45 | 487,97 | 500,53 | 0,97× | 12,56 | ruído |
| chess | 0.5 | 202,11 | 238,15 | 0,85× | 36,04 | ruído |
| kosarak | 0.00085 | 2.908,52 | 2.928,90 | 0,99× | 20,38 | ruído |
| kosarak | 0.0009 | 883,36 | 881,61 | 1,00× | -1,75 | ruído |
| kosarak | 0.001 | 550,36 | 566,74 | 0,97× | 16,38 | ruído |
| kosarak | 0.002 | 250,09 | 251,51 | 0,99× | 1,42 | ruído |
| mushroom | 0.01 | 13.521,51 | 13.602,66 | 0,99× | 81,15 | ruído |
| mushroom | 0.02 | 3.144,56 | 3.099,67 | 1,01× | -44,89 | ruído |
| mushroom | 0.03 | 1.331,64 | 1.320,94 | 1,01× | -10,70 | ruído |
| mushroom | 0.05 | 519,61 | 524,07 | 0,99× | 4,46 | ruído |
| retail | 3e-05 | 6.595,87 | 6.645,15 | 0,99× | 49,28 | ruído |
| retail | 5e-05 | 384,39 | 392,21 | 0,98× | 7,81 | ruído |
| retail | 0.0001 | 98,61 | 105,10 | 0,94× | 6,49 | ruído |
| retail | 0.0002 | 76,41 | 85,05 | 0,90× | 8,64 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,96× (mín. 0,63×, máx. 1,02×); soma 41.287,4 → 43.031,3 ms; 0 melhores, 2 piores, 22 dentro do ruído.

