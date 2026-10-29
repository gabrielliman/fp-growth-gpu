Comparação `results/raw.csv` (gpu_apriori) → `results/tmp/e3_common/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 5,79 | 5,30 | 1,09× | -0,50 | ruído |
| T10I4D100K | 0.002 | 5,67 | 5,36 | 1,06× | -0,31 | ruído |
| T10I4D100K | 0.005 | 5,86 | 5,37 | 1,09× | -0,49 | ruído |
| T10I4D100K | 0.01 | 6,50 | 6,37 | 1,02× | -0,13 | ruído |
| accidents | 0.3 | 16,32 | 17,78 | 0,92× | 1,46 | pior |
| accidents | 0.4 | 16,55 | 17,69 | 0,94× | 1,14 | ruído |
| accidents | 0.6 | 16,71 | 17,53 | 0,95× | 0,82 | ruído |
| accidents | 0.8 | 16,55 | 17,00 | 0,97× | 0,45 | ruído |
| chess | 0.5 | 0,79 | 1,58 | 0,50× | 0,79 | pior |
| chess | 0.6 | 0,80 | 0,81 | 0,98× | 0,01 | ruído |
| chess | 0.7 | 0,82 | 0,80 | 1,03× | -0,02 | ruído |
| chess | 0.8 | 0,83 | 1,61 | 0,52× | 0,78 | pior |
| kosarak | 0.001 | 19,76 | 20,68 | 0,96× | 0,91 | pior |
| kosarak | 0.002 | 19,92 | 19,86 | 1,00× | -0,06 | ruído |
| kosarak | 0.005 | 19,65 | 19,83 | 0,99× | 0,18 | ruído |
| kosarak | 0.01 | 19,82 | 20,39 | 0,97× | 0,57 | ruído |
| mushroom | 0.05 | 0,97 | 0,99 | 0,98× | 0,02 | ruído |
| mushroom | 0.1 | 0,96 | 0,97 | 0,99× | 0,01 | ruído |
| mushroom | 0.2 | 0,98 | 1,01 | 0,97× | 0,03 | ruído |
| mushroom | 0.3 | 0,97 | 0,98 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 6,30 | 4,38 | 1,44× | -1,92 | ruído |
| retail | 0.002 | 4,50 | 7,74 | 0,58× | 3,24 | ruído |
| retail | 0.005 | 5,68 | 5,86 | 0,97× | 0,18 | ruído |
| retail | 0.01 | 5,96 | 6,01 | 0,99× | 0,05 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,93× (mín. 0,50×, máx. 1,44×); soma 198,7 → 205,9 ms; 0 melhores, 4 piores, 20 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,55 | 0,57 | 0,97× | 0,02 | ruído |
| T10I4D100K | 0.002 | 0,52 | 0,52 | 0,99× | 0,01 | ruído |
| T10I4D100K | 0.005 | 0,44 | 0,45 | 0,98× | 0,01 | ruído |
| T10I4D100K | 0.01 | 0,32 | 0,41 | 0,80× | 0,08 | pior |
| accidents | 0.3 | 0,28 | 0,28 | 1,00× | -0,00 | ruído |
| accidents | 0.4 | 0,27 | 0,27 | 0,97× | 0,01 | ruído |
| accidents | 0.6 | 0,25 | 0,25 | 0,99× | 0,00 | ruído |
| accidents | 0.8 | 0,21 | 0,21 | 0,99× | 0,00 | ruído |
| chess | 0.5 | 0,07 | 0,09 | 0,71× | 0,03 | pior |
| chess | 0.6 | 0,07 | 0,07 | 1,00× | 0,00 | ruído |
| chess | 0.7 | 0,07 | 0,06 | 1,06× | -0,00 | ruído |
| chess | 0.8 | 0,07 | 0,10 | 0,69× | 0,03 | pior |
| kosarak | 0.001 | 8,03 | 8,03 | 1,00× | -0,00 | ruído |
| kosarak | 0.002 | 3,81 | 3,72 | 1,02× | -0,08 | melhor |
| kosarak | 0.005 | 0,96 | 1,02 | 0,93× | 0,07 | ruído |
| kosarak | 0.01 | 0,45 | 0,46 | 0,99× | 0,00 | ruído |
| mushroom | 0.05 | 0,08 | 0,08 | 0,99× | 0,00 | ruído |
| mushroom | 0.1 | 0,07 | 0,08 | 0,97× | 0,00 | ruído |
| mushroom | 0.2 | 0,07 | 0,08 | 0,95× | 0,00 | ruído |
| mushroom | 0.3 | 0,07 | 0,07 | 0,95× | 0,00 | ruído |
| retail | 0.001 | 1,24 | 1,29 | 0,96× | 0,05 | ruído |
| retail | 0.002 | 0,56 | 0,59 | 0,94× | 0,04 | ruído |
| retail | 0.005 | 0,22 | 0,24 | 0,88× | 0,03 | ruído |
| retail | 0.01 | 0,13 | 0,17 | 0,79× | 0,04 | ruído |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 0,93× (mín. 0,69×, máx. 1,06×); soma 18,8 → 19,1 ms; 1 melhores, 3 piores, 20 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,40 | 0,40 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.002 | 0,40 | 0,40 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.005 | 0,41 | 0,40 | 1,01× | -0,00 | ruído |
| T10I4D100K | 0.01 | 0,41 | 0,55 | 0,74× | 0,15 | ruído |
| accidents | 0.3 | 4,49 | 4,64 | 0,97× | 0,15 | ruído |
| accidents | 0.4 | 4,75 | 4,67 | 1,02× | -0,08 | ruído |
| accidents | 0.6 | 4,49 | 4,61 | 0,97× | 0,13 | ruído |
| accidents | 0.8 | 4,52 | 4,50 | 1,00× | -0,02 | ruído |
| chess | 0.5 | 0,05 | 0,07 | 0,64× | 0,03 | ruído |
| chess | 0.6 | 0,05 | 0,04 | 1,03× | -0,00 | ruído |
| chess | 0.7 | 0,05 | 0,05 | 0,99× | 0,00 | ruído |
| chess | 0.8 | 0,05 | 0,09 | 0,50× | 0,05 | pior |
| kosarak | 0.001 | 4,00 | 4,43 | 0,90× | 0,42 | pior |
| kosarak | 0.002 | 3,97 | 4,23 | 0,94× | 0,27 | pior |
| kosarak | 0.005 | 3,96 | 4,06 | 0,98× | 0,09 | ruído |
| kosarak | 0.01 | 4,13 | 4,30 | 0,96× | 0,17 | ruído |
| mushroom | 0.05 | 0,07 | 0,07 | 0,99× | 0,00 | ruído |
| mushroom | 0.1 | 0,07 | 0,07 | 0,98× | 0,00 | ruído |
| mushroom | 0.2 | 0,07 | 0,07 | 1,02× | -0,00 | ruído |
| mushroom | 0.3 | 0,07 | 0,07 | 1,02× | -0,00 | ruído |
| retail | 0.001 | 0,38 | 0,38 | 1,01× | -0,01 | ruído |
| retail | 0.002 | 0,45 | 0,38 | 1,18× | -0,07 | ruído |
| retail | 0.005 | 0,39 | 0,38 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 0,38 | 0,38 | 0,99× | 0,00 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,94× (mín. 0,50×, máx. 1,18×); soma 38,0 → 39,3 ms; 0 melhores, 3 piores, 21 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,10 | 3,02 | 1,03× | -0,08 | melhor |
| T10I4D100K | 0.002 | 1,57 | 1,53 | 1,03× | -0,04 | melhor |
| T10I4D100K | 0.005 | 0,64 | 0,17 | 3,85× | -0,47 | melhor |
| T10I4D100K | 0.01 | 1,00 | 0,17 | 6,03× | -0,83 | melhor |
| accidents | 0.3 | 17,81 | 17,62 | 1,01× | -0,19 | ruído |
| accidents | 0.4 | 7,05 | 5,77 | 1,22× | -1,28 | melhor |
| accidents | 0.6 | 1,86 | 0,38 | 4,92× | -1,48 | melhor |
| accidents | 0.8 | 1,65 | 0,14 | 11,87× | -1,51 | melhor |
| chess | 0.5 | 175,43 | 302,63 | 0,58× | 127,20 | ruído |
| chess | 0.6 | 25,31 | 26,91 | 0,94× | 1,60 | ruído |
| chess | 0.7 | 9,42 | 8,84 | 1,07× | -0,58 | ruído |
| chess | 0.8 | 2,95 | 2,25 | 1,31× | -0,70 | melhor |
| kosarak | 0.001 | 90,18 | 95,17 | 0,95× | 4,99 | ruído |
| kosarak | 0.002 | 9,07 | 6,68 | 1,36× | -2,38 | ruído |
| kosarak | 0.005 | 0,58 | 0,23 | 2,48× | -0,34 | melhor |
| kosarak | 0.01 | 0,46 | 0,13 | 3,48× | -0,33 | melhor |
| mushroom | 0.05 | 659,66 | 658,19 | 1,00× | -1,47 | ruído |
| mushroom | 0.1 | 55,71 | 56,95 | 0,98× | 1,25 | ruído |
| mushroom | 0.2 | 11,24 | 11,84 | 0,95× | 0,60 | ruído |
| mushroom | 0.3 | 1,90 | 0,44 | 4,32× | -1,46 | melhor |
| retail | 0.001 | 0,71 | 0,64 | 1,12× | -0,08 | ruído |
| retail | 0.002 | 0,29 | 0,27 | 1,10× | -0,03 | ruído |
| retail | 0.005 | 1,42 | 0,13 | 10,69× | -1,29 | melhor |
| retail | 0.01 | 1,64 | 0,10 | 16,17× | -1,54 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,98× (mín. 0,58×, máx. 16,17×); soma 1.080,7 → 1.200,2 ms; 13 melhores, 0 piores, 11 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 35,42 | 35,58 | 1,00× | 0,16 | ruído |
| T10I4D100K | 0.002 | 28,18 | 27,93 | 1,01× | -0,26 | ruído |
| T10I4D100K | 0.005 | 22,51 | 21,24 | 1,06× | -1,27 | ruído |
| T10I4D100K | 0.01 | 20,46 | 23,24 | 0,88× | 2,78 | ruído |
| accidents | 0.3 | 147,84 | 148,93 | 0,99× | 1,10 | ruído |
| accidents | 0.4 | 107,45 | 106,48 | 1,01× | -0,97 | ruído |
| accidents | 0.6 | 79,88 | 75,67 | 1,06× | -4,21 | melhor |
| accidents | 0.8 | 54,44 | 52,85 | 1,03× | -1,58 | ruído |
| chess | 0.5 | 552,51 | 874,65 | 0,63× | 322,14 | pior |
| chess | 0.6 | 83,75 | 83,48 | 1,00× | -0,27 | ruído |
| chess | 0.7 | 20,90 | 20,40 | 1,02× | -0,50 | ruído |
| chess | 0.8 | 7,21 | 8,56 | 0,84× | 1,36 | pior |
| kosarak | 0.001 | 662,90 | 674,27 | 0,98× | 11,37 | ruído |
| kosarak | 0.002 | 156,70 | 155,87 | 1,01× | -0,82 | ruído |
| kosarak | 0.005 | 81,58 | 80,93 | 1,01× | -0,65 | ruído |
| kosarak | 0.01 | 67,40 | 69,13 | 0,97× | 1,74 | ruído |
| mushroom | 0.05 | 1.946,15 | 1.978,48 | 0,98× | 32,33 | ruído |
| mushroom | 0.1 | 187,47 | 188,44 | 0,99× | 0,98 | ruído |
| mushroom | 0.2 | 23,84 | 24,68 | 0,97× | 0,84 | ruído |
| mushroom | 0.3 | 5,95 | 4,43 | 1,34× | -1,52 | melhor |
| retail | 0.001 | 90,90 | 91,87 | 0,99× | 0,96 | ruído |
| retail | 0.002 | 27,77 | 30,60 | 0,91× | 2,83 | ruído |
| retail | 0.005 | 14,12 | 13,22 | 1,07× | -0,90 | ruído |
| retail | 0.01 | 12,40 | 10,89 | 1,14× | -1,51 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,63×, máx. 1,34×); soma 4.437,7 → 4.801,8 ms; 2 melhores, 2 piores, 20 dentro do ruído.

