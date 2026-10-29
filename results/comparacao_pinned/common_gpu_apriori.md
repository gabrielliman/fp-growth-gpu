Comparação `results/raw.csv` (gpu_apriori) → `results/tmp/pin_common/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 5,79 | 4,04 | 1,43× | -1,75 | ruído |
| T10I4D100K | 0.002 | 5,67 | 6,23 | 0,91× | 0,57 | ruído |
| T10I4D100K | 0.005 | 5,86 | 5,22 | 1,12× | -0,65 | ruído |
| T10I4D100K | 0.01 | 6,50 | 5,70 | 1,14× | -0,80 | ruído |
| accidents | 0.3 | 16,32 | 17,42 | 0,94× | 1,10 | ruído |
| accidents | 0.4 | 16,55 | 17,16 | 0,96× | 0,61 | pior |
| accidents | 0.6 | 16,71 | 17,51 | 0,95× | 0,81 | ruído |
| accidents | 0.8 | 16,55 | 17,62 | 0,94× | 1,07 | pior |
| chess | 0.5 | 0,79 | 0,86 | 0,92× | 0,07 | ruído |
| chess | 0.6 | 0,80 | 0,84 | 0,95× | 0,05 | ruído |
| chess | 0.7 | 0,82 | 0,85 | 0,96× | 0,03 | ruído |
| chess | 0.8 | 0,83 | 0,85 | 0,97× | 0,02 | ruído |
| kosarak | 0.001 | 19,76 | 20,06 | 0,99× | 0,30 | ruído |
| kosarak | 0.002 | 19,92 | 20,46 | 0,97× | 0,54 | ruído |
| kosarak | 0.005 | 19,65 | 20,36 | 0,97× | 0,70 | ruído |
| kosarak | 0.01 | 19,82 | 21,27 | 0,93× | 1,45 | ruído |
| mushroom | 0.05 | 0,97 | 1,05 | 0,92× | 0,08 | ruído |
| mushroom | 0.1 | 0,96 | 1,04 | 0,93× | 0,08 | ruído |
| mushroom | 0.2 | 0,98 | 1,04 | 0,94× | 0,06 | ruído |
| mushroom | 0.3 | 0,97 | 1,03 | 0,94× | 0,06 | pior |
| retail | 0.001 | 6,30 | 5,73 | 1,10× | -0,57 | ruído |
| retail | 0.002 | 4,50 | 5,51 | 0,82× | 1,02 | ruído |
| retail | 0.005 | 5,68 | 5,61 | 1,01× | -0,07 | ruído |
| retail | 0.01 | 5,96 | 6,10 | 0,98× | 0,14 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,98× (mín. 0,82×, máx. 1,43×); soma 198,7 → 203,6 ms; 0 melhores, 3 piores, 21 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,10 | 2,94 | 1,05× | -0,15 | melhor |
| T10I4D100K | 0.002 | 1,57 | 1,51 | 1,04× | -0,06 | melhor |
| T10I4D100K | 0.005 | 0,64 | 0,16 | 3,98× | -0,48 | melhor |
| T10I4D100K | 0.01 | 1,00 | 0,10 | 9,59× | -0,90 | melhor |
| accidents | 0.3 | 17,81 | 17,28 | 1,03× | -0,53 | ruído |
| accidents | 0.4 | 7,05 | 5,76 | 1,22× | -1,29 | melhor |
| accidents | 0.6 | 1,86 | 0,36 | 5,16× | -1,50 | melhor |
| accidents | 0.8 | 1,65 | 0,13 | 12,88× | -1,52 | melhor |
| chess | 0.5 | 175,43 | 176,86 | 0,99× | 1,42 | ruído |
| chess | 0.6 | 25,31 | 27,69 | 0,91× | 2,38 | ruído |
| chess | 0.7 | 9,42 | 8,84 | 1,07× | -0,58 | ruído |
| chess | 0.8 | 2,95 | 1,35 | 2,19× | -1,61 | melhor |
| kosarak | 0.001 | 90,18 | 93,36 | 0,97× | 3,17 | ruído |
| kosarak | 0.002 | 9,07 | 6,73 | 1,35× | -2,33 | ruído |
| kosarak | 0.005 | 0,58 | 0,23 | 2,48× | -0,34 | melhor |
| kosarak | 0.01 | 0,46 | 0,13 | 3,62× | -0,33 | melhor |
| mushroom | 0.05 | 659,66 | 662,47 | 1,00× | 2,81 | ruído |
| mushroom | 0.1 | 55,71 | 57,21 | 0,97× | 1,51 | ruído |
| mushroom | 0.2 | 11,24 | 11,99 | 0,94× | 0,75 | ruído |
| mushroom | 0.3 | 1,90 | 0,50 | 3,79× | -1,40 | melhor |
| retail | 0.001 | 0,71 | 0,62 | 1,15× | -0,09 | ruído |
| retail | 0.002 | 0,29 | 0,26 | 1,13× | -0,03 | melhor |
| retail | 0.005 | 1,42 | 0,14 | 10,50× | -1,29 | melhor |
| retail | 0.01 | 1,64 | 0,11 | 15,03× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,11× (mín. 0,91×, máx. 15,03×); soma 1.080,7 → 1.076,7 ms; 14 melhores, 0 piores, 10 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 35,42 | 34,08 | 1,04× | -1,34 | ruído |
| T10I4D100K | 0.002 | 28,18 | 28,34 | 0,99× | 0,16 | ruído |
| T10I4D100K | 0.005 | 22,51 | 21,83 | 1,03× | -0,68 | ruído |
| T10I4D100K | 0.01 | 20,46 | 18,48 | 1,11× | -1,98 | ruído |
| accidents | 0.3 | 147,84 | 147,64 | 1,00× | -0,19 | ruído |
| accidents | 0.4 | 107,45 | 106,20 | 1,01× | -1,25 | ruído |
| accidents | 0.6 | 79,88 | 75,26 | 1,06× | -4,62 | melhor |
| accidents | 0.8 | 54,44 | 53,84 | 1,01× | -0,60 | ruído |
| chess | 0.5 | 552,51 | 547,66 | 1,01× | -4,84 | ruído |
| chess | 0.6 | 83,75 | 85,57 | 0,98× | 1,82 | ruído |
| chess | 0.7 | 20,90 | 21,04 | 0,99× | 0,14 | ruído |
| chess | 0.8 | 7,21 | 5,63 | 1,28× | -1,58 | melhor |
| kosarak | 0.001 | 662,90 | 668,21 | 0,99× | 5,31 | ruído |
| kosarak | 0.002 | 156,70 | 166,25 | 0,94× | 9,55 | ruído |
| kosarak | 0.005 | 81,58 | 82,09 | 0,99× | 0,51 | ruído |
| kosarak | 0.01 | 67,40 | 70,56 | 0,96× | 3,16 | ruído |
| mushroom | 0.05 | 1.946,15 | 1.997,20 | 0,97× | 51,04 | ruído |
| mushroom | 0.1 | 187,47 | 188,34 | 1,00× | 0,87 | ruído |
| mushroom | 0.2 | 23,84 | 24,60 | 0,97× | 0,77 | ruído |
| mushroom | 0.3 | 5,95 | 4,45 | 1,34× | -1,50 | melhor |
| retail | 0.001 | 90,90 | 95,00 | 0,96× | 4,09 | ruído |
| retail | 0.002 | 27,77 | 29,11 | 0,95× | 1,34 | ruído |
| retail | 0.005 | 14,12 | 13,32 | 1,06× | -0,80 | ruído |
| retail | 0.01 | 12,40 | 11,00 | 1,13× | -1,40 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,03× (mín. 0,94×, máx. 1,34×); soma 4.437,7 → 4.495,7 ms; 3 melhores, 0 piores, 21 dentro do ruído.

