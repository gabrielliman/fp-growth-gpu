Comparação `results/raw.csv` (cpu_omp) → `results/tmp/any_common/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,76 | 1,03 | 4,62× | -3,73 | melhor |
| T10I4D100K | 0.002 | 3,27 | 0,59 | 5,54× | -2,68 | melhor |
| T10I4D100K | 0.005 | 1,62 | 0,15 | 11,12× | -1,47 | melhor |
| T10I4D100K | 0.01 | 1,50 | 0,13 | 11,82× | -1,37 | melhor |
| accidents | 0.3 | 32,77 | 6,90 | 4,75× | -25,87 | melhor |
| accidents | 0.4 | 7,13 | 1,83 | 3,90× | -5,30 | melhor |
| accidents | 0.6 | 2,20 | 0,21 | 10,45× | -1,99 | melhor |
| accidents | 0.8 | 1,80 | 0,13 | 13,49× | -1,67 | melhor |
| chess | 0.5 | 336,15 | 43,97 | 7,64× | -292,18 | melhor |
| chess | 0.6 | 55,07 | 10,65 | 5,17× | -44,42 | melhor |
| chess | 0.7 | 13,20 | 2,66 | 4,97× | -10,54 | melhor |
| chess | 0.8 | 3,82 | 0,47 | 8,07× | -3,35 | melhor |
| kosarak | 0.001 | 276,06 | 30,93 | 8,93× | -245,14 | melhor |
| kosarak | 0.002 | 7,62 | 1,57 | 4,84× | -6,05 | melhor |
| kosarak | 0.005 | 1,88 | 0,20 | 9,58× | -1,68 | melhor |
| kosarak | 0.01 | 1,69 | 0,13 | 12,60× | -1,55 | melhor |
| mushroom | 0.05 | 1.044,44 | 126,07 | 8,28× | -918,37 | melhor |
| mushroom | 0.1 | 137,56 | 20,76 | 6,63× | -116,81 | melhor |
| mushroom | 0.2 | 15,00 | 3,22 | 4,65× | -11,77 | melhor |
| mushroom | 0.3 | 2,45 | 0,21 | 11,65× | -2,24 | melhor |
| retail | 0.001 | 2,14 | 0,34 | 6,20× | -1,79 | melhor |
| retail | 0.002 | 1,51 | 0,21 | 7,30× | -1,31 | melhor |
| retail | 0.005 | 1,87 | 0,10 | 18,53× | -1,77 | melhor |
| retail | 0.01 | 1,97 | 0,09 | 22,47× | -1,88 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 7,95× (mín. 3,90×, máx. 22,47×); soma 1.957,5 → 252,6 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 70,21 | 74,67 | 0,94× | 4,46 | pior |
| T10I4D100K | 0.002 | 82,28 | 69,84 | 1,18× | -12,44 | ruído |
| T10I4D100K | 0.005 | 69,74 | 66,91 | 1,04× | -2,83 | ruído |
| T10I4D100K | 0.01 | 41,25 | 50,17 | 0,82× | 8,92 | pior |
| accidents | 0.3 | 176,44 | 153,49 | 1,15× | -22,95 | melhor |
| accidents | 0.4 | 119,42 | 121,21 | 0,99× | 1,79 | ruído |
| accidents | 0.6 | 70,50 | 58,79 | 1,20× | -11,72 | ruído |
| accidents | 0.8 | 38,46 | 48,00 | 0,80× | 9,55 | ruído |
| chess | 0.5 | 409,49 | 115,39 | 3,55× | -294,10 | melhor |
| chess | 0.6 | 79,32 | 33,36 | 2,38× | -45,96 | ruído |
| chess | 0.7 | 19,88 | 33,13 | 0,60× | 13,25 | ruído |
| chess | 0.8 | 7,31 | 3,76 | 1,94× | -3,55 | ruído |
| kosarak | 0.001 | 722,80 | 484,25 | 1,49× | -238,55 | melhor |
| kosarak | 0.002 | 244,15 | 243,06 | 1,00× | -1,10 | ruído |
| kosarak | 0.005 | 125,88 | 120,66 | 1,04× | -5,23 | ruído |
| kosarak | 0.01 | 79,86 | 81,06 | 0,99× | 1,21 | ruído |
| mushroom | 0.05 | 1.172,45 | 258,09 | 4,54× | -914,37 | melhor |
| mushroom | 0.1 | 168,78 | 47,15 | 3,58× | -121,64 | melhor |
| mushroom | 0.2 | 22,02 | 10,15 | 2,17× | -11,88 | melhor |
| mushroom | 0.3 | 6,08 | 3,81 | 1,60× | -2,27 | melhor |
| retail | 0.001 | 41,74 | 46,43 | 0,90× | 4,69 | ruído |
| retail | 0.002 | 33,83 | 42,31 | 0,80× | 8,47 | ruído |
| retail | 0.005 | 19,98 | 14,09 | 1,42× | -5,90 | melhor |
| retail | 0.01 | 13,96 | 9,76 | 1,43× | -4,20 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,35× (mín. 0,60×, máx. 4,54×); soma 3.835,9 → 2.189,5 ms; 9 melhores, 2 piores, 13 dentro do ruído.

