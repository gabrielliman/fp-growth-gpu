Comparação `results/raw.csv` (cpu_omp) → `results/tmp/e3_common/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 5,64 | 3,91 | 1,44× | -1,73 | ruído |
| T10I4D100K | 0.002 | 5,48 | 4,55 | 1,20× | -0,93 | ruído |
| T10I4D100K | 0.005 | 5,56 | 3,97 | 1,40× | -1,59 | ruído |
| T10I4D100K | 0.01 | 5,68 | 5,73 | 0,99× | 0,05 | ruído |
| accidents | 0.3 | 16,62 | 17,97 | 0,92× | 1,36 | pior |
| accidents | 0.4 | 16,67 | 17,41 | 0,96× | 0,74 | ruído |
| accidents | 0.6 | 16,64 | 17,72 | 0,94× | 1,08 | pior |
| accidents | 0.8 | 16,64 | 18,37 | 0,91× | 1,73 | pior |
| chess | 0.5 | 0,81 | 0,95 | 0,85× | 0,15 | ruído |
| chess | 0.6 | 0,87 | 0,81 | 1,08× | -0,06 | ruído |
| chess | 0.7 | 0,97 | 0,81 | 1,19× | -0,15 | ruído |
| chess | 0.8 | 0,95 | 0,78 | 1,23× | -0,18 | melhor |
| kosarak | 0.001 | 20,19 | 20,72 | 0,97× | 0,53 | ruído |
| kosarak | 0.002 | 20,27 | 21,08 | 0,96× | 0,82 | ruído |
| kosarak | 0.005 | 19,95 | 20,82 | 0,96× | 0,87 | pior |
| kosarak | 0.01 | 20,15 | 19,55 | 1,03× | -0,60 | melhor |
| mushroom | 0.05 | 0,97 | 0,96 | 1,01× | -0,01 | ruído |
| mushroom | 0.1 | 0,98 | 1,00 | 0,98× | 0,02 | ruído |
| mushroom | 0.2 | 1,17 | 1,01 | 1,17× | -0,17 | ruído |
| mushroom | 0.3 | 1,16 | 0,99 | 1,17× | -0,17 | melhor |
| retail | 0.001 | 5,76 | 5,49 | 1,05× | -0,27 | ruído |
| retail | 0.002 | 5,76 | 5,87 | 0,98× | 0,11 | ruído |
| retail | 0.005 | 6,01 | 3,85 | 1,56× | -2,15 | melhor |
| retail | 0.01 | 6,53 | 5,48 | 1,19× | -1,05 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,08× (mín. 0,85×, máx. 1,56×); soma 201,4 → 199,8 ms; 4 melhores, 4 piores, 16 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,03 | 11,35 | 0,09× | 10,32 | pior |
| T10I4D100K | 0.002 | 1,06 | 14,76 | 0,07× | 13,70 | ruído |
| T10I4D100K | 0.005 | 0,99 | 14,52 | 0,07× | 13,53 | pior |
| T10I4D100K | 0.01 | 1,04 | 2,48 | 0,42× | 1,44 | ruído |
| accidents | 0.3 | 1,19 | 1,32 | 0,90× | 0,13 | ruído |
| accidents | 0.4 | 1,21 | 9,95 | 0,12× | 8,74 | pior |
| accidents | 0.6 | 1,17 | 8,58 | 0,14× | 7,41 | pior |
| accidents | 0.8 | 1,14 | 8,63 | 0,13× | 7,49 | ruído |
| chess | 0.5 | 1,00 | 14,84 | 0,07× | 13,84 | pior |
| chess | 0.6 | 0,96 | 14,50 | 0,07× | 13,54 | pior |
| chess | 0.7 | 1,08 | 1,05 | 1,04× | -0,04 | ruído |
| chess | 0.8 | 1,02 | 4,43 | 0,23× | 3,41 | ruído |
| kosarak | 0.001 | 1,29 | 13,65 | 0,09× | 12,36 | pior |
| kosarak | 0.002 | 1,27 | 11,95 | 0,11× | 10,68 | pior |
| kosarak | 0.005 | 1,29 | 1,50 | 0,86× | 0,21 | ruído |
| kosarak | 0.01 | 1,28 | 1,24 | 1,03× | -0,04 | ruído |
| mushroom | 0.05 | 1,03 | 5,60 | 0,18× | 4,57 | ruído |
| mushroom | 0.1 | 0,98 | 3,43 | 0,29× | 2,45 | ruído |
| mushroom | 0.2 | 1,12 | 14,70 | 0,08× | 13,57 | pior |
| mushroom | 0.3 | 1,10 | 11,36 | 0,10× | 10,26 | ruído |
| retail | 0.001 | 1,13 | 1,79 | 0,63× | 0,66 | ruído |
| retail | 0.002 | 1,06 | 1,25 | 0,85× | 0,18 | ruído |
| retail | 0.005 | 1,10 | 16,44 | 0,07× | 15,34 | pior |
| retail | 0.01 | 1,13 | 2,07 | 0,55× | 0,94 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,20× (mín. 0,07×, máx. 1,04×); soma 26,7 → 191,4 ms; 0 melhores, 10 piores, 14 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,95 | 3,63 | 1,36× | -1,32 | ruído |
| T10I4D100K | 0.002 | 3,26 | 2,03 | 1,60× | -1,23 | melhor |
| T10I4D100K | 0.005 | 1,68 | 0,25 | 6,67× | -1,43 | melhor |
| T10I4D100K | 0.01 | 1,63 | 0,20 | 8,06× | -1,43 | melhor |
| accidents | 0.3 | 17,07 | 16,04 | 1,06× | -1,03 | ruído |
| accidents | 0.4 | 7,30 | 6,77 | 1,08× | -0,53 | ruído |
| accidents | 0.6 | 2,05 | 0,53 | 3,88× | -1,52 | melhor |
| accidents | 0.8 | 1,78 | 0,16 | 10,85× | -1,62 | melhor |
| chess | 0.5 | 136,31 | 142,55 | 0,96× | 6,24 | ruído |
| chess | 0.6 | 23,30 | 25,10 | 0,93× | 1,80 | ruído |
| chess | 0.7 | 10,96 | 8,25 | 1,33× | -2,71 | melhor |
| chess | 0.8 | 3,84 | 1,59 | 2,42× | -2,25 | melhor |
| kosarak | 0.001 | 105,37 | 127,61 | 0,83× | 22,25 | ruído |
| kosarak | 0.002 | 7,34 | 6,79 | 1,08× | -0,55 | ruído |
| kosarak | 0.005 | 1,98 | 0,36 | 5,43× | -1,61 | melhor |
| kosarak | 0.01 | 1,44 | 0,17 | 8,50× | -1,27 | melhor |
| mushroom | 0.05 | 381,14 | 384,58 | 0,99× | 3,44 | ruído |
| mushroom | 0.1 | 49,74 | 49,01 | 1,01× | -0,73 | ruído |
| mushroom | 0.2 | 11,31 | 8,72 | 1,30× | -2,59 | melhor |
| mushroom | 0.3 | 2,51 | 0,48 | 5,19× | -2,03 | melhor |
| retail | 0.001 | 2,35 | 0,92 | 2,56× | -1,43 | melhor |
| retail | 0.002 | 1,77 | 0,36 | 4,85× | -1,41 | melhor |
| retail | 0.005 | 1,93 | 0,23 | 8,52× | -1,70 | melhor |
| retail | 0.01 | 2,01 | 0,11 | 19,03× | -1,90 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,60× (mín. 0,83×, máx. 19,03×); soma 783,0 → 786,4 ms; 15 melhores, 0 piores, 9 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 77,41 | 105,32 | 0,74× | 27,90 | pior |
| T10I4D100K | 0.002 | 69,95 | 105,47 | 0,66× | 35,52 | pior |
| T10I4D100K | 0.005 | 65,42 | 97,84 | 0,67× | 32,42 | pior |
| T10I4D100K | 0.01 | 48,44 | 57,50 | 0,84× | 9,06 | ruído |
| accidents | 0.3 | 160,86 | 166,87 | 0,96× | 6,00 | ruído |
| accidents | 0.4 | 122,94 | 149,21 | 0,82× | 26,27 | pior |
| accidents | 0.6 | 60,27 | 87,13 | 0,69× | 26,85 | pior |
| accidents | 0.8 | 39,19 | 66,42 | 0,59× | 27,23 | ruído |
| chess | 0.5 | 212,58 | 239,20 | 0,89× | 26,62 | pior |
| chess | 0.6 | 45,13 | 74,28 | 0,61× | 29,15 | pior |
| chess | 0.7 | 17,84 | 14,49 | 1,23× | -3,35 | ruído |
| chess | 0.8 | 7,17 | 33,77 | 0,21× | 26,60 | ruído |
| kosarak | 0.001 | 551,11 | 623,09 | 0,88× | 71,98 | pior |
| kosarak | 0.002 | 254,70 | 296,68 | 0,86× | 41,98 | pior |
| kosarak | 0.005 | 125,16 | 163,67 | 0,76× | 38,51 | ruído |
| kosarak | 0.01 | 73,31 | 67,26 | 1,09× | -6,06 | ruído |
| mushroom | 0.05 | 522,57 | 529,50 | 0,99× | 6,93 | ruído |
| mushroom | 0.1 | 82,81 | 94,03 | 0,88× | 11,22 | ruído |
| mushroom | 0.2 | 18,32 | 47,29 | 0,39× | 28,96 | pior |
| mushroom | 0.3 | 6,22 | 39,85 | 0,16× | 33,63 | pior |
| retail | 0.001 | 50,25 | 58,35 | 0,86× | 8,10 | ruído |
| retail | 0.002 | 44,00 | 44,74 | 0,98× | 0,75 | ruído |
| retail | 0.005 | 28,29 | 53,73 | 0,53× | 25,45 | pior |
| retail | 0.01 | 13,99 | 27,52 | 0,51× | 13,54 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,68× (mín. 0,16×, máx. 1,23×); soma 2.697,9 → 3.243,2 ms; 0 melhores, 12 piores, 12 dentro do ruído.

