Comparação `results/raw.csv` (seq) → `results/tmp/write_common/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,86 | 3,04 | 0,94× | 0,17 | pior |
| T10I4D100K | 0.002 | 1,47 | 1,58 | 0,93× | 0,12 | pior |
| T10I4D100K | 0.005 | 0,30 | 0,34 | 0,90× | 0,03 | pior |
| T10I4D100K | 0.01 | 1,29 | 1,34 | 0,96× | 0,05 | pior |
| accidents | 0.3 | 30,32 | 17,49 | 1,73× | -12,83 | melhor |
| accidents | 0.4 | 6,33 | 6,82 | 0,93× | 0,49 | pior |
| accidents | 0.6 | 1,85 | 1,93 | 0,96× | 0,08 | ruído |
| accidents | 0.8 | 1,67 | 1,59 | 1,05× | -0,08 | ruído |
| chess | 0.5 | 319,83 | 131,92 | 2,42× | -187,90 | melhor |
| chess | 0.6 | 51,72 | 24,49 | 2,11× | -27,24 | melhor |
| chess | 0.7 | 9,60 | 8,90 | 1,08× | -0,71 | melhor |
| chess | 0.8 | 2,60 | 2,85 | 0,91× | 0,24 | pior |
| kosarak | 0.001 | 260,49 | 102,52 | 2,54× | -157,97 | melhor |
| kosarak | 0.002 | 6,55 | 6,96 | 0,94× | 0,41 | ruído |
| kosarak | 0.005 | 1,52 | 1,59 | 0,96× | 0,06 | pior |
| kosarak | 0.01 | 1,30 | 1,30 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 993,70 | 386,89 | 2,57× | -606,80 | melhor |
| mushroom | 0.1 | 128,45 | 47,04 | 2,73× | -81,42 | melhor |
| mushroom | 0.2 | 10,90 | 10,47 | 1,04× | -0,44 | ruído |
| mushroom | 0.3 | 1,86 | 2,01 | 0,93× | 0,15 | ruído |
| retail | 0.001 | 1,84 | 1,86 | 0,99× | 0,02 | ruído |
| retail | 0.002 | 1,39 | 1,42 | 0,98× | 0,03 | ruído |
| retail | 0.005 | 1,63 | 1,63 | 1,00× | 0,00 | ruído |
| retail | 0.01 | 1,54 | 1,62 | 0,95× | 0,08 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,21× (mín. 0,90×, máx. 2,73×); soma 1.841,0 → 767,6 ms; 7 melhores, 7 piores, 10 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 137,83 | 138,82 | 0,99× | 0,98 | ruído |
| T10I4D100K | 0.002 | 117,66 | 120,46 | 0,98× | 2,80 | pior |
| T10I4D100K | 0.005 | 94,22 | 99,65 | 0,95× | 5,44 | ruído |
| T10I4D100K | 0.01 | 62,98 | 63,86 | 0,99× | 0,88 | ruído |
| accidents | 0.3 | 363,95 | 354,84 | 1,03× | -9,11 | melhor |
| accidents | 0.4 | 228,37 | 228,85 | 1,00× | 0,47 | ruído |
| accidents | 0.6 | 108,46 | 106,46 | 1,02× | -2,00 | melhor |
| accidents | 0.8 | 65,44 | 63,31 | 1,03× | -2,14 | ruído |
| chess | 0.5 | 553,58 | 371,21 | 1,49× | -182,36 | melhor |
| chess | 0.6 | 104,13 | 76,73 | 1,36× | -27,39 | melhor |
| chess | 0.7 | 21,51 | 20,96 | 1,03× | -0,54 | melhor |
| chess | 0.8 | 5,79 | 6,14 | 0,94× | 0,36 | pior |
| kosarak | 0.001 | 1.806,06 | 1.665,29 | 1,08× | -140,77 | melhor |
| kosarak | 0.002 | 633,19 | 654,69 | 0,97× | 21,50 | ruído |
| kosarak | 0.005 | 241,11 | 240,43 | 1,00× | -0,68 | ruído |
| kosarak | 0.01 | 116,46 | 115,76 | 1,01× | -0,71 | ruído |
| mushroom | 0.05 | 1.255,32 | 644,39 | 1,95× | -610,93 | melhor |
| mushroom | 0.1 | 181,78 | 98,41 | 1,85× | -83,37 | melhor |
| mushroom | 0.2 | 19,00 | 18,64 | 1,02× | -0,37 | ruído |
| mushroom | 0.3 | 4,82 | 4,93 | 0,98× | 0,12 | ruído |
| retail | 0.001 | 71,27 | 71,13 | 1,00× | -0,15 | ruído |
| retail | 0.002 | 50,54 | 51,13 | 0,99× | 0,59 | ruído |
| retail | 0.005 | 21,09 | 21,08 | 1,00× | -0,01 | ruído |
| retail | 0.01 | 12,37 | 12,62 | 0,98× | 0,25 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,08× (mín. 0,94×, máx. 1,95×); soma 6.276,9 → 5.249,8 ms; 8 melhores, 2 piores, 14 dentro do ruído.

