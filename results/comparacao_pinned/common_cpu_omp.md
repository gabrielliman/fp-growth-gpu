Comparação `results/raw.csv` (cpu_omp) → `results/tmp/pin_common/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 5,64 | 5,67 | 0,99× | 0,04 | ruído |
| T10I4D100K | 0.002 | 5,48 | 5,73 | 0,96× | 0,26 | ruído |
| T10I4D100K | 0.005 | 5,56 | 5,72 | 0,97× | 0,15 | ruído |
| T10I4D100K | 0.01 | 5,68 | 5,63 | 1,01× | -0,05 | ruído |
| accidents | 0.3 | 16,62 | 16,82 | 0,99× | 0,21 | ruído |
| accidents | 0.4 | 16,67 | 16,47 | 1,01× | -0,20 | ruído |
| accidents | 0.6 | 16,64 | 16,68 | 1,00× | 0,04 | ruído |
| accidents | 0.8 | 16,64 | 16,55 | 1,01× | -0,09 | ruído |
| chess | 0.5 | 0,81 | 0,77 | 1,04× | -0,03 | ruído |
| chess | 0.6 | 0,87 | 0,78 | 1,12× | -0,09 | ruído |
| chess | 0.7 | 0,97 | 0,85 | 1,13× | -0,11 | ruído |
| chess | 0.8 | 0,95 | 0,96 | 0,99× | 0,01 | ruído |
| kosarak | 0.001 | 20,19 | 19,86 | 1,02× | -0,32 | ruído |
| kosarak | 0.002 | 20,27 | 20,52 | 0,99× | 0,25 | ruído |
| kosarak | 0.005 | 19,95 | 21,32 | 0,94× | 1,37 | ruído |
| kosarak | 0.01 | 20,15 | 20,21 | 1,00× | 0,06 | ruído |
| mushroom | 0.05 | 0,97 | 0,95 | 1,03× | -0,03 | ruído |
| mushroom | 0.1 | 0,98 | 1,05 | 0,94× | 0,07 | ruído |
| mushroom | 0.2 | 1,17 | 1,10 | 1,07× | -0,07 | ruído |
| mushroom | 0.3 | 1,16 | 1,14 | 1,01× | -0,02 | ruído |
| retail | 0.001 | 5,76 | 5,12 | 1,12× | -0,63 | ruído |
| retail | 0.002 | 5,76 | 4,86 | 1,18× | -0,90 | melhor |
| retail | 0.005 | 6,01 | 4,92 | 1,22× | -1,09 | ruído |
| retail | 0.01 | 6,53 | 5,71 | 1,14× | -0,83 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,03× (mín. 0,94×, máx. 1,22×); soma 201,4 → 199,4 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,95 | 3,60 | 1,37× | -1,34 | melhor |
| T10I4D100K | 0.002 | 3,26 | 1,98 | 1,65× | -1,28 | melhor |
| T10I4D100K | 0.005 | 1,68 | 0,23 | 7,32× | -1,45 | melhor |
| T10I4D100K | 0.01 | 1,63 | 0,16 | 10,43× | -1,47 | melhor |
| accidents | 0.3 | 17,07 | 15,94 | 1,07× | -1,13 | ruído |
| accidents | 0.4 | 7,30 | 6,13 | 1,19× | -1,16 | melhor |
| accidents | 0.6 | 2,05 | 0,43 | 4,76× | -1,62 | melhor |
| accidents | 0.8 | 1,78 | 0,16 | 11,05× | -1,62 | melhor |
| chess | 0.5 | 136,31 | 135,16 | 1,01× | -1,15 | ruído |
| chess | 0.6 | 23,30 | 25,21 | 0,92× | 1,91 | ruído |
| chess | 0.7 | 10,96 | 8,52 | 1,29× | -2,44 | melhor |
| chess | 0.8 | 3,84 | 1,85 | 2,07× | -1,99 | melhor |
| kosarak | 0.001 | 105,37 | 111,72 | 0,94× | 6,36 | ruído |
| kosarak | 0.002 | 7,34 | 6,69 | 1,10× | -0,65 | ruído |
| kosarak | 0.005 | 1,98 | 0,33 | 5,94× | -1,64 | melhor |
| kosarak | 0.01 | 1,44 | 0,16 | 9,05× | -1,28 | melhor |
| mushroom | 0.05 | 381,14 | 391,58 | 0,97× | 10,44 | ruído |
| mushroom | 0.1 | 49,74 | 49,16 | 1,01× | -0,58 | ruído |
| mushroom | 0.2 | 11,31 | 10,14 | 1,12× | -1,17 | ruído |
| mushroom | 0.3 | 2,51 | 0,56 | 4,49× | -1,95 | melhor |
| retail | 0.001 | 2,35 | 0,89 | 2,65× | -1,46 | melhor |
| retail | 0.002 | 1,77 | 0,38 | 4,69× | -1,39 | melhor |
| retail | 0.005 | 1,93 | 0,17 | 11,15× | -1,76 | melhor |
| retail | 0.01 | 2,01 | 0,11 | 18,34× | -1,90 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,69× (mín. 0,92×, máx. 18,34×); soma 783,0 → 771,3 ms; 16 melhores, 0 piores, 8 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 77,41 | 81,72 | 0,95× | 4,31 | ruído |
| T10I4D100K | 0.002 | 69,95 | 73,38 | 0,95× | 3,44 | ruído |
| T10I4D100K | 0.005 | 65,42 | 64,85 | 1,01× | -0,58 | ruído |
| T10I4D100K | 0.01 | 48,44 | 44,50 | 1,09× | -3,94 | ruído |
| accidents | 0.3 | 160,86 | 177,23 | 0,91× | 16,37 | ruído |
| accidents | 0.4 | 122,94 | 122,24 | 1,01× | -0,69 | ruído |
| accidents | 0.6 | 60,27 | 65,59 | 0,92× | 5,31 | ruído |
| accidents | 0.8 | 39,19 | 38,83 | 1,01× | -0,36 | ruído |
| chess | 0.5 | 212,58 | 205,66 | 1,03× | -6,92 | ruído |
| chess | 0.6 | 45,13 | 61,24 | 0,74× | 16,12 | ruído |
| chess | 0.7 | 17,84 | 23,79 | 0,75× | 5,95 | ruído |
| chess | 0.8 | 7,17 | 5,21 | 1,38× | -1,96 | ruído |
| kosarak | 0.001 | 551,11 | 556,83 | 0,99× | 5,72 | ruído |
| kosarak | 0.002 | 254,70 | 301,81 | 0,84× | 47,11 | pior |
| kosarak | 0.005 | 125,16 | 155,68 | 0,80× | 30,52 | pior |
| kosarak | 0.01 | 73,31 | 81,63 | 0,90× | 8,32 | ruído |
| mushroom | 0.05 | 522,57 | 514,59 | 1,02× | -7,98 | ruído |
| mushroom | 0.1 | 82,81 | 82,31 | 1,01× | -0,50 | ruído |
| mushroom | 0.2 | 18,32 | 17,07 | 1,07× | -1,25 | ruído |
| mushroom | 0.3 | 6,22 | 4,27 | 1,46× | -1,95 | ruído |
| retail | 0.001 | 50,25 | 75,48 | 0,67× | 25,24 | pior |
| retail | 0.002 | 44,00 | 59,97 | 0,73× | 15,97 | ruído |
| retail | 0.005 | 28,29 | 53,71 | 0,53× | 25,42 | pior |
| retail | 0.01 | 13,99 | 10,74 | 1,30× | -3,25 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 0,94× (mín. 0,53×, máx. 1,46×); soma 2.697,9 → 2.878,3 ms; 1 melhores, 4 piores, 19 dentro do ruído.

