Comparação `results/raw.csv` (gpu_apriori) → `results/tmp/write_common/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,87 | 3,10 | 0,93× | 0,23 | pior |
| T10I4D100K | 0.002 | 1,43 | 1,57 | 0,91× | 0,14 | pior |
| T10I4D100K | 0.005 | 0,61 | 0,64 | 0,96× | 0,03 | ruído |
| T10I4D100K | 0.01 | 0,97 | 1,00 | 0,97× | 0,03 | pior |
| accidents | 0.3 | 30,86 | 17,81 | 1,73× | -13,05 | melhor |
| accidents | 0.4 | 6,58 | 7,05 | 0,93× | 0,47 | pior |
| accidents | 0.6 | 1,74 | 1,86 | 0,94× | 0,12 | ruído |
| accidents | 0.8 | 1,57 | 1,65 | 0,95× | 0,07 | ruído |
| chess | 0.5 | 378,38 | 175,43 | 2,16× | -202,95 | melhor |
| chess | 0.6 | 55,49 | 25,31 | 2,19× | -30,18 | melhor |
| chess | 0.7 | 9,98 | 9,42 | 1,06× | -0,56 | ruído |
| chess | 0.8 | 2,85 | 2,95 | 0,96× | 0,11 | ruído |
| kosarak | 0.001 | 199,22 | 90,18 | 2,21× | -109,04 | melhor |
| kosarak | 0.002 | 7,03 | 9,07 | 0,78× | 2,04 | ruído |
| kosarak | 0.005 | 0,55 | 0,58 | 0,96× | 0,02 | pior |
| kosarak | 0.01 | 0,44 | 0,46 | 0,95× | 0,02 | pior |
| mushroom | 0.05 | 1.292,94 | 659,66 | 1,96× | -633,28 | melhor |
| mushroom | 0.1 | 149,56 | 55,71 | 2,68× | -93,85 | melhor |
| mushroom | 0.2 | 11,78 | 11,24 | 1,05× | -0,54 | ruído |
| mushroom | 0.3 | 2,01 | 1,90 | 1,06× | -0,11 | ruído |
| retail | 0.001 | 0,64 | 0,71 | 0,90× | 0,07 | ruído |
| retail | 0.002 | 0,27 | 0,29 | 0,93× | 0,02 | pior |
| retail | 0.005 | 1,38 | 1,42 | 0,97× | 0,04 | ruído |
| retail | 0.01 | 1,59 | 1,64 | 0,97× | 0,05 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,17× (mín. 0,78×, máx. 2,68×); soma 2.160,7 → 1.080,7 ms; 6 melhores, 7 piores, 11 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 33,68 | 35,42 | 0,95× | 1,75 | ruído |
| T10I4D100K | 0.002 | 26,17 | 28,18 | 0,93× | 2,01 | ruído |
| T10I4D100K | 0.005 | 21,78 | 22,51 | 0,97× | 0,73 | ruído |
| T10I4D100K | 0.01 | 18,54 | 20,46 | 0,91× | 1,92 | ruído |
| accidents | 0.3 | 161,86 | 147,84 | 1,09× | -14,02 | melhor |
| accidents | 0.4 | 106,14 | 107,45 | 0,99× | 1,31 | ruído |
| accidents | 0.6 | 77,54 | 79,88 | 0,97× | 2,34 | ruído |
| accidents | 0.8 | 53,07 | 54,44 | 0,97× | 1,37 | ruído |
| chess | 0.5 | 744,42 | 552,51 | 1,35× | -191,91 | melhor |
| chess | 0.6 | 110,98 | 83,75 | 1,33× | -27,23 | melhor |
| chess | 0.7 | 21,56 | 20,90 | 1,03× | -0,66 | ruído |
| chess | 0.8 | 7,13 | 7,21 | 0,99× | 0,08 | ruído |
| kosarak | 0.001 | 765,87 | 662,90 | 1,16× | -102,97 | melhor |
| kosarak | 0.002 | 151,60 | 156,70 | 0,97× | 5,10 | pior |
| kosarak | 0.005 | 80,76 | 81,58 | 0,99× | 0,82 | ruído |
| kosarak | 0.01 | 66,53 | 67,40 | 0,99× | 0,87 | pior |
| mushroom | 0.05 | 2.572,54 | 1.946,15 | 1,32× | -626,39 | melhor |
| mushroom | 0.1 | 278,66 | 187,47 | 1,49× | -91,19 | melhor |
| mushroom | 0.2 | 24,73 | 23,84 | 1,04× | -0,90 | ruído |
| mushroom | 0.3 | 5,95 | 5,95 | 1,00× | 0,00 | ruído |
| retail | 0.001 | 88,82 | 90,90 | 0,98× | 2,09 | pior |
| retail | 0.002 | 28,29 | 27,77 | 1,02× | -0,52 | ruído |
| retail | 0.005 | 12,99 | 14,12 | 0,92× | 1,14 | ruído |
| retail | 0.01 | 10,22 | 12,40 | 0,82× | 2,18 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,04× (mín. 0,82×, máx. 1,49×); soma 5.469,8 → 4.437,7 ms; 6 melhores, 3 piores, 15 dentro do ruído.

