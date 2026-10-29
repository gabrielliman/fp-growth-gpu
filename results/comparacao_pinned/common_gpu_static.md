Comparação `results/raw.csv` (gpu_static) → `results/tmp/pin_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 6,08 | 5,79 | 1,05× | -0,29 | ruído |
| T10I4D100K | 0.002 | 7,98 | 7,42 | 1,08× | -0,56 | ruído |
| T10I4D100K | 0.005 | 7,21 | 6,13 | 1,18× | -1,08 | ruído |
| T10I4D100K | 0.01 | 6,89 | 5,78 | 1,19× | -1,10 | ruído |
| accidents | 0.3 | 17,84 | 16,83 | 1,06× | -1,01 | ruído |
| accidents | 0.4 | 18,71 | 16,22 | 1,15× | -2,50 | ruído |
| accidents | 0.6 | 18,46 | 16,88 | 1,09× | -1,58 | melhor |
| accidents | 0.8 | 18,40 | 16,54 | 1,11× | -1,85 | ruído |
| chess | 0.5 | 0,79 | 0,76 | 1,05× | -0,04 | melhor |
| chess | 0.6 | 0,79 | 0,74 | 1,07× | -0,05 | melhor |
| chess | 0.7 | 0,79 | 0,77 | 1,03× | -0,02 | ruído |
| chess | 0.8 | 0,79 | 0,76 | 1,03× | -0,03 | ruído |
| kosarak | 0.001 | 21,60 | 19,66 | 1,10× | -1,94 | ruído |
| kosarak | 0.002 | 21,45 | 20,44 | 1,05× | -1,01 | melhor |
| kosarak | 0.005 | 22,05 | 20,26 | 1,09× | -1,79 | ruído |
| kosarak | 0.01 | 22,14 | 20,09 | 1,10× | -2,04 | melhor |
| mushroom | 0.05 | 0,98 | 0,95 | 1,03× | -0,03 | ruído |
| mushroom | 0.1 | 0,99 | 0,96 | 1,04× | -0,04 | ruído |
| mushroom | 0.2 | 0,99 | 0,97 | 1,02× | -0,02 | ruído |
| mushroom | 0.3 | 0,99 | 0,97 | 1,02× | -0,02 | melhor |
| retail | 0.001 | 4,65 | 5,86 | 0,79× | 1,20 | ruído |
| retail | 0.002 | 6,80 | 5,52 | 1,23× | -1,28 | ruído |
| retail | 0.005 | 7,25 | 5,65 | 1,28× | -1,59 | ruído |
| retail | 0.01 | 6,14 | 6,04 | 1,02× | -0,10 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,07× (mín. 0,79×, máx. 1,28×); soma 220,8 → 202,0 ms; 6 melhores, 0 piores, 18 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,11 | 1,06 | 1,04× | -0,04 | melhor |
| T10I4D100K | 0.002 | 0,81 | 0,78 | 1,04× | -0,03 | melhor |
| T10I4D100K | 0.005 | 0,58 | 0,57 | 1,03× | -0,02 | melhor |
| T10I4D100K | 0.01 | 0,35 | 0,33 | 1,04× | -0,01 | ruído |
| accidents | 0.3 | 3,04 | 1,30 | 2,34× | -1,74 | melhor |
| accidents | 0.4 | 0,92 | 0,88 | 1,05× | -0,04 | ruído |
| accidents | 0.6 | 0,62 | 0,59 | 1,04× | -0,02 | melhor |
| accidents | 0.8 | 0,36 | 0,34 | 1,04× | -0,01 | ruído |
| chess | 0.5 | 6,84 | 3,89 | 1,76× | -2,95 | melhor |
| chess | 0.6 | 4,34 | 1,45 | 2,99× | -2,89 | melhor |
| chess | 0.7 | 1,65 | 1,13 | 1,46× | -0,52 | melhor |
| chess | 0.8 | 0,80 | 0,78 | 1,02× | -0,02 | melhor |
| kosarak | 0.001 | 15,21 | 3,78 | 4,03× | -11,43 | melhor |
| kosarak | 0.002 | 1,27 | 1,09 | 1,16× | -0,18 | melhor |
| kosarak | 0.005 | 0,37 | 0,35 | 1,04× | -0,01 | ruído |
| kosarak | 0.01 | 0,35 | 0,36 | 0,98× | 0,01 | ruído |
| mushroom | 0.05 | 20,13 | 11,26 | 1,79× | -8,88 | melhor |
| mushroom | 0.1 | 9,54 | 2,25 | 4,23× | -7,29 | melhor |
| mushroom | 0.2 | 1,80 | 1,15 | 1,56× | -0,65 | melhor |
| mushroom | 0.3 | 0,71 | 0,66 | 1,07× | -0,05 | melhor |
| retail | 0.001 | 0,46 | 0,44 | 1,04× | -0,02 | ruído |
| retail | 0.002 | 0,45 | 0,42 | 1,07× | -0,03 | melhor |
| retail | 0.005 | 0,35 | 0,34 | 1,04× | -0,01 | ruído |
| retail | 0.01 | 0,35 | 0,33 | 1,04× | -0,01 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,37× (mín. 0,98×, máx. 4,23×); soma 72,4 → 35,5 ms; 17 melhores, 0 piores, 7 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,82 | 0,44 | 4,11× | -1,38 | melhor |
| T10I4D100K | 0.002 | 1,65 | 0,27 | 6,06× | -1,38 | melhor |
| T10I4D100K | 0.005 | 1,65 | 0,12 | 13,30× | -1,53 | melhor |
| T10I4D100K | 0.01 | 1,76 | 0,11 | 16,14× | -1,65 | melhor |
| accidents | 0.3 | 2,24 | 2,67 | 0,84× | 0,43 | pior |
| accidents | 0.4 | 1,81 | 0,66 | 2,76× | -1,15 | melhor |
| accidents | 0.6 | 1,64 | 0,17 | 9,40× | -1,47 | melhor |
| accidents | 0.8 | 1,66 | 0,14 | 12,27× | -1,53 | melhor |
| chess | 0.5 | 7,31 | 13,86 | 0,53× | 6,55 | pior |
| chess | 0.6 | 2,88 | 5,25 | 0,55× | 2,37 | pior |
| chess | 0.7 | 1,86 | 1,34 | 1,39× | -0,52 | melhor |
| chess | 0.8 | 1,69 | 0,24 | 7,18× | -1,45 | melhor |
| kosarak | 0.001 | 5,92 | 10,70 | 0,55× | 4,78 | pior |
| kosarak | 0.002 | 1,80 | 0,84 | 2,16× | -0,97 | melhor |
| kosarak | 0.005 | 1,70 | 0,15 | 11,56× | -1,55 | melhor |
| kosarak | 0.01 | 1,64 | 0,14 | 12,08× | -1,50 | melhor |
| mushroom | 0.05 | 19,76 | 30,97 | 0,64× | 11,22 | pior |
| mushroom | 0.1 | 4,17 | 8,57 | 0,49× | 4,40 | pior |
| mushroom | 0.2 | 1,96 | 1,61 | 1,22× | -0,36 | melhor |
| mushroom | 0.3 | 1,61 | 0,26 | 6,23× | -1,35 | melhor |
| retail | 0.001 | 1,67 | 0,18 | 9,03× | -1,49 | melhor |
| retail | 0.002 | 1,73 | 0,13 | 13,33× | -1,60 | melhor |
| retail | 0.005 | 1,66 | 0,10 | 17,13× | -1,56 | melhor |
| retail | 0.01 | 1,63 | 0,10 | 16,25× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 3,74× (mín. 0,49×, máx. 17,13×); soma 73,2 → 79,0 ms; 18 melhores, 6 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 14,71 | 12,96 | 1,13× | -1,75 | ruído |
| T10I4D100K | 0.002 | 15,78 | 13,89 | 1,14× | -1,89 | ruído |
| T10I4D100K | 0.005 | 13,02 | 10,47 | 1,24× | -2,55 | melhor |
| T10I4D100K | 0.01 | 12,68 | 9,76 | 1,30× | -2,91 | ruído |
| accidents | 0.3 | 129,95 | 128,83 | 1,01× | -1,13 | ruído |
| accidents | 0.4 | 52,84 | 51,04 | 1,04× | -1,80 | ruído |
| accidents | 0.6 | 33,50 | 30,66 | 1,09× | -2,84 | melhor |
| accidents | 0.8 | 28,14 | 24,99 | 1,13× | -3,15 | melhor |
| chess | 0.5 | 476,68 | 477,80 | 1,00× | 1,12 | pior |
| chess | 0.6 | 132,87 | 131,76 | 1,01× | -1,10 | melhor |
| chess | 0.7 | 33,42 | 32,46 | 1,03× | -0,96 | melhor |
| chess | 0.8 | 11,89 | 10,37 | 1,15× | -1,52 | melhor |
| kosarak | 0.001 | 574,24 | 563,17 | 1,02× | -11,07 | melhor |
| kosarak | 0.002 | 71,55 | 69,77 | 1,03× | -1,78 | ruído |
| kosarak | 0.005 | 36,49 | 33,71 | 1,08× | -2,78 | melhor |
| kosarak | 0.01 | 34,76 | 31,62 | 1,10× | -3,14 | melhor |
| mushroom | 0.05 | 284,75 | 287,24 | 0,99× | 2,49 | pior |
| mushroom | 0.1 | 39,83 | 36,88 | 1,08× | -2,95 | melhor |
| mushroom | 0.2 | 13,93 | 13,08 | 1,07× | -0,85 | melhor |
| mushroom | 0.3 | 7,37 | 5,92 | 1,24× | -1,44 | melhor |
| retail | 0.001 | 10,63 | 10,72 | 0,99× | 0,08 | ruído |
| retail | 0.002 | 12,46 | 9,54 | 1,31× | -2,91 | ruído |
| retail | 0.005 | 12,41 | 9,18 | 1,35× | -3,22 | ruído |
| retail | 0.01 | 11,20 | 9,47 | 1,18× | -1,73 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,11× (mín. 0,99×, máx. 1,35×); soma 2.065,1 → 2.015,3 ms; 12 melhores, 2 piores, 10 dentro do ruído.

