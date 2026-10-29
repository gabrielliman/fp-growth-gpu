Comparação `results/raw.csv` (seq) → `results/tmp/e3_common/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,90 | 5,13 | 0,76× | 1,23 | ruído |
| T10I4D100K | 0.002 | 3,79 | 6,87 | 0,55× | 3,08 | pior |
| T10I4D100K | 0.005 | 3,84 | 4,37 | 0,88× | 0,53 | ruído |
| T10I4D100K | 0.01 | 3,73 | 7,11 | 0,52× | 3,38 | pior |
| accidents | 0.3 | 17,55 | 18,39 | 0,95× | 0,85 | ruído |
| accidents | 0.4 | 17,35 | 18,52 | 0,94× | 1,17 | ruído |
| accidents | 0.6 | 16,89 | 18,05 | 0,94× | 1,16 | ruído |
| accidents | 0.8 | 16,88 | 18,06 | 0,93× | 1,19 | ruído |
| chess | 0.5 | 0,84 | 0,83 | 1,02× | -0,01 | ruído |
| chess | 0.6 | 0,82 | 0,84 | 0,98× | 0,02 | ruído |
| chess | 0.7 | 0,83 | 0,83 | 1,00× | -0,00 | ruído |
| chess | 0.8 | 0,84 | 0,82 | 1,03× | -0,02 | ruído |
| kosarak | 0.001 | 20,21 | 21,37 | 0,95× | 1,15 | ruído |
| kosarak | 0.002 | 20,55 | 20,45 | 1,00× | -0,10 | ruído |
| kosarak | 0.005 | 20,81 | 20,04 | 1,04× | -0,77 | ruído |
| kosarak | 0.01 | 21,40 | 20,41 | 1,05× | -0,99 | ruído |
| mushroom | 0.05 | 1,03 | 0,99 | 1,04× | -0,04 | ruído |
| mushroom | 0.1 | 1,02 | 0,99 | 1,04× | -0,04 | melhor |
| mushroom | 0.2 | 0,99 | 1,08 | 0,92× | 0,08 | ruído |
| mushroom | 0.3 | 1,03 | 0,99 | 1,04× | -0,04 | ruído |
| retail | 0.001 | 4,05 | 7,75 | 0,52× | 3,70 | pior |
| retail | 0.002 | 4,03 | 7,77 | 0,52× | 3,74 | pior |
| retail | 0.005 | 3,85 | 7,77 | 0,50× | 3,92 | pior |
| retail | 0.01 | 3,75 | 7,78 | 0,48× | 4,03 | pior |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,83× (mín. 0,48×, máx. 1,05×); soma 190,0 → 217,2 ms; 1 melhores, 6 piores, 17 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,40 | 0,51 | 0,79× | 0,11 | pior |
| T10I4D100K | 0.002 | 0,40 | 0,50 | 0,80× | 0,10 | pior |
| T10I4D100K | 0.005 | 0,42 | 0,42 | 0,99× | 0,01 | ruído |
| T10I4D100K | 0.01 | 0,40 | 0,47 | 0,86× | 0,07 | ruído |
| accidents | 0.3 | 4,53 | 4,64 | 0,98× | 0,10 | ruído |
| accidents | 0.4 | 4,51 | 4,72 | 0,96× | 0,21 | ruído |
| accidents | 0.6 | 4,56 | 4,81 | 0,95× | 0,25 | ruído |
| accidents | 0.8 | 4,67 | 4,66 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 0,05 | 0,05 | 0,98× | 0,00 | ruído |
| chess | 0.6 | 0,05 | 0,05 | 0,99× | 0,00 | ruído |
| chess | 0.7 | 0,05 | 0,05 | 0,98× | 0,00 | ruído |
| chess | 0.8 | 0,05 | 0,05 | 1,01× | -0,00 | ruído |
| kosarak | 0.001 | 4,17 | 4,22 | 0,99× | 0,04 | ruído |
| kosarak | 0.002 | 4,03 | 4,08 | 0,99× | 0,04 | ruído |
| kosarak | 0.005 | 4,03 | 4,26 | 0,95× | 0,23 | ruído |
| kosarak | 0.01 | 4,23 | 4,19 | 1,01× | -0,04 | ruído |
| mushroom | 0.05 | 0,07 | 0,08 | 0,98× | 0,00 | ruído |
| mushroom | 0.1 | 0,07 | 0,07 | 1,03× | -0,00 | ruído |
| mushroom | 0.2 | 0,07 | 0,07 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 0,08 | 0,07 | 1,01× | -0,00 | ruído |
| retail | 0.001 | 0,38 | 0,40 | 0,94× | 0,02 | ruído |
| retail | 0.002 | 0,39 | 0,49 | 0,79× | 0,10 | pior |
| retail | 0.005 | 0,39 | 0,41 | 0,96× | 0,02 | ruído |
| retail | 0.01 | 0,38 | 0,47 | 0,81× | 0,09 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,94× (mín. 0,79×, máx. 1,03×); soma 38,4 → 39,7 ms; 0 melhores, 3 piores, 21 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,04 | 2,93 | 1,04× | -0,11 | melhor |
| T10I4D100K | 0.002 | 1,58 | 1,44 | 1,10× | -0,14 | melhor |
| T10I4D100K | 0.005 | 0,34 | 0,18 | 1,85× | -0,15 | melhor |
| T10I4D100K | 0.01 | 1,34 | 0,14 | 9,62× | -1,20 | melhor |
| accidents | 0.3 | 17,49 | 17,81 | 0,98× | 0,32 | ruído |
| accidents | 0.4 | 6,82 | 5,84 | 1,17× | -0,99 | melhor |
| accidents | 0.6 | 1,93 | 0,38 | 5,04× | -1,54 | melhor |
| accidents | 0.8 | 1,59 | 0,13 | 12,23× | -1,46 | melhor |
| chess | 0.5 | 131,92 | 137,57 | 0,96× | 5,64 | ruído |
| chess | 0.6 | 24,49 | 24,84 | 0,99× | 0,35 | ruído |
| chess | 0.7 | 8,90 | 9,96 | 0,89× | 1,06 | ruído |
| chess | 0.8 | 2,85 | 1,38 | 2,07× | -1,47 | melhor |
| kosarak | 0.001 | 102,52 | 113,66 | 0,90× | 11,14 | pior |
| kosarak | 0.002 | 6,96 | 8,73 | 0,80× | 1,78 | ruído |
| kosarak | 0.005 | 1,59 | 0,30 | 5,23× | -1,28 | melhor |
| kosarak | 0.01 | 1,30 | 0,14 | 9,30× | -1,16 | melhor |
| mushroom | 0.05 | 386,89 | 389,66 | 0,99× | 2,77 | ruído |
| mushroom | 0.1 | 47,04 | 46,38 | 1,01× | -0,66 | ruído |
| mushroom | 0.2 | 10,47 | 11,88 | 0,88× | 1,42 | pior |
| mushroom | 0.3 | 2,01 | 0,42 | 4,80× | -1,59 | melhor |
| retail | 0.001 | 1,86 | 0,69 | 2,69× | -1,17 | melhor |
| retail | 0.002 | 1,42 | 0,42 | 3,38× | -1,00 | melhor |
| retail | 0.005 | 1,63 | 0,15 | 11,20× | -1,48 | melhor |
| retail | 0.01 | 1,62 | 0,09 | 17,99× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,33× (mín. 0,80×, máx. 17,99×); soma 767,6 → 775,1 ms; 15 melhores, 2 piores, 7 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 138,82 | 146,26 | 0,95× | 7,45 | pior |
| T10I4D100K | 0.002 | 120,46 | 118,15 | 1,02× | -2,31 | ruído |
| T10I4D100K | 0.005 | 99,65 | 101,23 | 0,98× | 1,57 | ruído |
| T10I4D100K | 0.01 | 63,86 | 74,45 | 0,86× | 10,59 | ruído |
| accidents | 0.3 | 354,84 | 363,59 | 0,98× | 8,75 | pior |
| accidents | 0.4 | 228,85 | 237,87 | 0,96× | 9,02 | ruído |
| accidents | 0.6 | 106,46 | 112,72 | 0,94× | 6,26 | pior |
| accidents | 0.8 | 63,31 | 64,36 | 0,98× | 1,05 | ruído |
| chess | 0.5 | 371,21 | 378,60 | 0,98× | 7,39 | ruído |
| chess | 0.6 | 76,73 | 75,88 | 1,01× | -0,85 | ruído |
| chess | 0.7 | 20,96 | 21,73 | 0,96× | 0,77 | ruído |
| chess | 0.8 | 6,14 | 4,78 | 1,28× | -1,36 | melhor |
| kosarak | 0.001 | 1.665,29 | 1.796,14 | 0,93× | 130,85 | pior |
| kosarak | 0.002 | 654,69 | 708,09 | 0,92× | 53,39 | pior |
| kosarak | 0.005 | 240,43 | 300,36 | 0,80× | 59,93 | pior |
| kosarak | 0.01 | 115,76 | 114,17 | 1,01× | -1,59 | ruído |
| mushroom | 0.05 | 644,39 | 654,47 | 0,98× | 10,08 | ruído |
| mushroom | 0.1 | 98,41 | 97,19 | 1,01× | -1,21 | ruído |
| mushroom | 0.2 | 18,64 | 20,10 | 0,93× | 1,46 | ruído |
| mushroom | 0.3 | 4,93 | 3,70 | 1,33× | -1,23 | melhor |
| retail | 0.001 | 71,13 | 76,98 | 0,92× | 5,85 | ruído |
| retail | 0.002 | 51,13 | 66,31 | 0,77× | 15,18 | pior |
| retail | 0.005 | 21,08 | 23,40 | 0,90× | 2,32 | pior |
| retail | 0.01 | 12,62 | 15,27 | 0,83× | 2,65 | pior |

**Resumo (total):** 24 configurações; média geométrica da razão 0,96× (mín. 0,77×, máx. 1,33×); soma 5.249,8 → 5.575,8 ms; 2 melhores, 9 piores, 13 dentro do ruído.

