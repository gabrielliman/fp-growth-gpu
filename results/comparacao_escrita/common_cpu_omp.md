Comparação `results/raw.csv` (cpu_omp) → `results/tmp/write_common/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,76 | 4,95 | 0,96× | 0,18 | ruído |
| T10I4D100K | 0.002 | 3,27 | 3,26 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.005 | 1,62 | 1,68 | 0,97× | 0,06 | ruído |
| T10I4D100K | 0.01 | 1,50 | 1,63 | 0,92× | 0,13 | ruído |
| accidents | 0.3 | 32,77 | 17,07 | 1,92× | -15,70 | melhor |
| accidents | 0.4 | 7,13 | 7,30 | 0,98× | 0,17 | ruído |
| accidents | 0.6 | 2,20 | 2,05 | 1,08× | -0,15 | melhor |
| accidents | 0.8 | 1,80 | 1,78 | 1,01× | -0,02 | ruído |
| chess | 0.5 | 336,15 | 136,31 | 2,47× | -199,84 | melhor |
| chess | 0.6 | 55,07 | 23,30 | 2,36× | -31,77 | melhor |
| chess | 0.7 | 13,20 | 10,96 | 1,20× | -2,24 | melhor |
| chess | 0.8 | 3,82 | 3,84 | 1,00× | 0,02 | ruído |
| kosarak | 0.001 | 276,06 | 105,37 | 2,62× | -170,70 | melhor |
| kosarak | 0.002 | 7,62 | 7,34 | 1,04× | -0,28 | ruído |
| kosarak | 0.005 | 1,88 | 1,98 | 0,95× | 0,10 | ruído |
| kosarak | 0.01 | 1,69 | 1,44 | 1,17× | -0,24 | ruído |
| mushroom | 0.05 | 1.044,44 | 381,14 | 2,74× | -663,30 | melhor |
| mushroom | 0.1 | 137,56 | 49,74 | 2,77× | -87,83 | melhor |
| mushroom | 0.2 | 15,00 | 11,31 | 1,33× | -3,68 | ruído |
| mushroom | 0.3 | 2,45 | 2,51 | 0,98× | 0,06 | ruído |
| retail | 0.001 | 2,14 | 2,35 | 0,91× | 0,21 | ruído |
| retail | 0.002 | 1,51 | 1,77 | 0,86× | 0,26 | ruído |
| retail | 0.005 | 1,87 | 1,93 | 0,97× | 0,06 | ruído |
| retail | 0.01 | 1,97 | 2,01 | 0,98× | 0,04 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,26× (mín. 0,86×, máx. 2,77×); soma 1.957,5 → 783,0 ms; 8 melhores, 0 piores, 16 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 70,21 | 77,41 | 0,91× | 7,20 | ruído |
| T10I4D100K | 0.002 | 82,28 | 69,95 | 1,18× | -12,34 | melhor |
| T10I4D100K | 0.005 | 69,74 | 65,42 | 1,07× | -4,32 | ruído |
| T10I4D100K | 0.01 | 41,25 | 48,44 | 0,85× | 7,19 | ruído |
| accidents | 0.3 | 176,44 | 160,86 | 1,10× | -15,58 | ruído |
| accidents | 0.4 | 119,42 | 122,94 | 0,97× | 3,52 | ruído |
| accidents | 0.6 | 70,50 | 60,27 | 1,17× | -10,23 | ruído |
| accidents | 0.8 | 38,46 | 39,19 | 0,98× | 0,73 | ruído |
| chess | 0.5 | 409,49 | 212,58 | 1,93× | -196,91 | melhor |
| chess | 0.6 | 79,32 | 45,13 | 1,76× | -34,19 | melhor |
| chess | 0.7 | 19,88 | 17,84 | 1,11× | -2,04 | ruído |
| chess | 0.8 | 7,31 | 7,17 | 1,02× | -0,14 | ruído |
| kosarak | 0.001 | 722,80 | 551,11 | 1,31× | -171,69 | melhor |
| kosarak | 0.002 | 244,15 | 254,70 | 0,96× | 10,55 | ruído |
| kosarak | 0.005 | 125,88 | 125,16 | 1,01× | -0,72 | ruído |
| kosarak | 0.01 | 79,86 | 73,31 | 1,09× | -6,54 | ruído |
| mushroom | 0.05 | 1.172,45 | 522,57 | 2,24× | -649,88 | melhor |
| mushroom | 0.1 | 168,78 | 82,81 | 2,04× | -85,98 | melhor |
| mushroom | 0.2 | 22,02 | 18,32 | 1,20× | -3,70 | ruído |
| mushroom | 0.3 | 6,08 | 6,22 | 0,98× | 0,13 | ruído |
| retail | 0.001 | 41,74 | 50,25 | 0,83× | 8,51 | ruído |
| retail | 0.002 | 33,83 | 44,00 | 0,77× | 10,16 | ruído |
| retail | 0.005 | 19,98 | 28,29 | 0,71× | 8,30 | ruído |
| retail | 0.01 | 13,96 | 13,99 | 1,00× | 0,03 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,12× (mín. 0,71×, máx. 2,24×); soma 3.835,9 → 2.697,9 ms; 6 melhores, 0 piores, 18 dentro do ruído.

