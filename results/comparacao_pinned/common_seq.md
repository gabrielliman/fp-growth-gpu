Comparação `results/raw.csv` (seq) → `results/tmp/pin_common/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,90 | 3,69 | 1,06× | -0,21 | ruído |
| T10I4D100K | 0.002 | 3,79 | 3,65 | 1,04× | -0,13 | ruído |
| T10I4D100K | 0.005 | 3,84 | 3,89 | 0,99× | 0,05 | ruído |
| T10I4D100K | 0.01 | 3,73 | 3,80 | 0,98× | 0,06 | ruído |
| accidents | 0.3 | 17,55 | 17,01 | 1,03× | -0,54 | ruído |
| accidents | 0.4 | 17,35 | 16,32 | 1,06× | -1,03 | ruído |
| accidents | 0.6 | 16,89 | 16,74 | 1,01× | -0,15 | ruído |
| accidents | 0.8 | 16,88 | 16,40 | 1,03× | -0,47 | ruído |
| chess | 0.5 | 0,84 | 0,77 | 1,09× | -0,07 | melhor |
| chess | 0.6 | 0,82 | 0,83 | 0,99× | 0,01 | ruído |
| chess | 0.7 | 0,83 | 0,81 | 1,03× | -0,02 | melhor |
| chess | 0.8 | 0,84 | 0,81 | 1,03× | -0,02 | ruído |
| kosarak | 0.001 | 20,21 | 20,94 | 0,97× | 0,73 | ruído |
| kosarak | 0.002 | 20,55 | 20,53 | 1,00× | -0,02 | ruído |
| kosarak | 0.005 | 20,81 | 21,01 | 0,99× | 0,20 | ruído |
| kosarak | 0.01 | 21,40 | 20,17 | 1,06× | -1,23 | ruído |
| mushroom | 0.05 | 1,03 | 0,99 | 1,04× | -0,04 | ruído |
| mushroom | 0.1 | 1,02 | 0,97 | 1,06× | -0,06 | ruído |
| mushroom | 0.2 | 0,99 | 0,98 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 1,03 | 0,96 | 1,07× | -0,07 | ruído |
| retail | 0.001 | 4,05 | 3,92 | 1,03× | -0,13 | ruído |
| retail | 0.002 | 4,03 | 3,70 | 1,09× | -0,33 | melhor |
| retail | 0.005 | 3,85 | 3,82 | 1,01× | -0,03 | ruído |
| retail | 0.01 | 3,75 | 3,67 | 1,02× | -0,09 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,03× (mín. 0,97×, máx. 1,09×); soma 190,0 → 186,4 ms; 3 melhores, 0 piores, 21 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,04 | 2,87 | 1,06× | -0,17 | melhor |
| T10I4D100K | 0.002 | 1,58 | 1,43 | 1,11× | -0,15 | melhor |
| T10I4D100K | 0.005 | 0,34 | 0,17 | 2,03× | -0,17 | melhor |
| T10I4D100K | 0.01 | 1,34 | 0,13 | 10,43× | -1,21 | melhor |
| accidents | 0.3 | 17,49 | 17,11 | 1,02× | -0,38 | ruído |
| accidents | 0.4 | 6,82 | 5,72 | 1,19× | -1,10 | melhor |
| accidents | 0.6 | 1,93 | 0,44 | 4,38× | -1,49 | melhor |
| accidents | 0.8 | 1,59 | 0,13 | 11,99× | -1,46 | melhor |
| chess | 0.5 | 131,92 | 132,96 | 0,99× | 1,04 | ruído |
| chess | 0.6 | 24,49 | 26,60 | 0,92× | 2,12 | ruído |
| chess | 0.7 | 8,90 | 7,57 | 1,17× | -1,32 | melhor |
| chess | 0.8 | 2,85 | 1,36 | 2,09× | -1,48 | melhor |
| kosarak | 0.001 | 102,52 | 108,16 | 0,95× | 5,64 | ruído |
| kosarak | 0.002 | 6,96 | 8,59 | 0,81× | 1,63 | ruído |
| kosarak | 0.005 | 1,59 | 0,26 | 6,10× | -1,33 | melhor |
| kosarak | 0.01 | 1,30 | 0,16 | 8,29× | -1,14 | melhor |
| mushroom | 0.05 | 386,89 | 387,77 | 1,00× | 0,88 | ruído |
| mushroom | 0.1 | 47,04 | 49,70 | 0,95× | 2,67 | pior |
| mushroom | 0.2 | 10,47 | 9,29 | 1,13× | -1,18 | melhor |
| mushroom | 0.3 | 2,01 | 0,42 | 4,73× | -1,58 | melhor |
| retail | 0.001 | 1,86 | 0,71 | 2,63× | -1,15 | melhor |
| retail | 0.002 | 1,42 | 0,32 | 4,48× | -1,10 | melhor |
| retail | 0.005 | 1,63 | 0,14 | 12,03× | -1,49 | melhor |
| retail | 0.01 | 1,62 | 0,09 | 17,81× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,43× (mín. 0,81×, máx. 17,81×); soma 767,6 → 762,1 ms; 17 melhores, 1 piores, 6 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 138,82 | 137,83 | 1,01× | -0,98 | ruído |
| T10I4D100K | 0.002 | 120,46 | 116,86 | 1,03× | -3,60 | melhor |
| T10I4D100K | 0.005 | 99,65 | 96,89 | 1,03× | -2,76 | ruído |
| T10I4D100K | 0.01 | 63,86 | 63,98 | 1,00× | 0,11 | ruído |
| accidents | 0.3 | 354,84 | 351,37 | 1,01× | -3,47 | ruído |
| accidents | 0.4 | 228,85 | 229,56 | 1,00× | 0,71 | ruído |
| accidents | 0.6 | 106,46 | 107,77 | 0,99× | 1,31 | ruído |
| accidents | 0.8 | 63,31 | 63,28 | 1,00× | -0,02 | ruído |
| chess | 0.5 | 371,21 | 372,51 | 1,00× | 1,30 | ruído |
| chess | 0.6 | 76,73 | 78,22 | 0,98× | 1,49 | ruído |
| chess | 0.7 | 20,96 | 19,79 | 1,06× | -1,18 | melhor |
| chess | 0.8 | 6,14 | 4,64 | 1,32× | -1,50 | melhor |
| kosarak | 0.001 | 1.665,29 | 1.829,45 | 0,91× | 164,16 | ruído |
| kosarak | 0.002 | 654,69 | 682,60 | 0,96× | 27,91 | ruído |
| kosarak | 0.005 | 240,43 | 254,11 | 0,95× | 13,68 | pior |
| kosarak | 0.01 | 115,76 | 115,59 | 1,00× | -0,17 | ruído |
| mushroom | 0.05 | 644,39 | 644,58 | 1,00× | 0,20 | ruído |
| mushroom | 0.1 | 98,41 | 100,50 | 0,98× | 2,09 | ruído |
| mushroom | 0.2 | 18,64 | 17,29 | 1,08× | -1,35 | melhor |
| mushroom | 0.3 | 4,93 | 3,35 | 1,47× | -1,58 | melhor |
| retail | 0.001 | 71,13 | 72,75 | 0,98× | 1,62 | ruído |
| retail | 0.002 | 51,13 | 53,58 | 0,95× | 2,45 | ruído |
| retail | 0.005 | 21,08 | 19,59 | 1,08× | -1,49 | melhor |
| retail | 0.01 | 12,62 | 10,82 | 1,17× | -1,80 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,03× (mín. 0,91×, máx. 1,47×); soma 5.249,8 → 5.446,9 ms; 7 melhores, 1 piores, 16 dentro do ruído.

