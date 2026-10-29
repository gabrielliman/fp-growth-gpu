Comparação `results/raw.csv` (gpu_static) → `results/tmp/any_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,63 | 0,20 | 18,12× | -3,43 | melhor |
| T10I4D100K | 0.002 | 2,71 | 0,15 | 18,19× | -2,56 | melhor |
| T10I4D100K | 0.005 | 1,63 | 0,10 | 16,72× | -1,53 | melhor |
| T10I4D100K | 0.01 | 1,58 | 0,09 | 17,01× | -1,49 | melhor |
| accidents | 0.3 | 23,29 | 0,73 | 31,71× | -22,56 | melhor |
| accidents | 0.4 | 5,17 | 0,26 | 20,21× | -4,92 | melhor |
| accidents | 0.6 | 1,79 | 0,13 | 13,71× | -1,66 | melhor |
| accidents | 0.8 | 1,71 | 0,11 | 15,17× | -1,60 | melhor |
| chess | 0.5 | 238,60 | 5,80 | 41,16× | -232,80 | melhor |
| chess | 0.6 | 40,09 | 1,14 | 35,05× | -38,94 | melhor |
| chess | 0.7 | 7,96 | 0,30 | 26,99× | -7,67 | melhor |
| chess | 0.8 | 2,45 | 0,22 | 11,32× | -2,23 | melhor |
| kosarak | 0.001 | 172,09 | 4,30 | 40,03× | -167,79 | melhor |
| kosarak | 0.002 | 6,59 | 0,26 | 25,08× | -6,32 | melhor |
| kosarak | 0.005 | 1,69 | 0,13 | 13,42× | -1,57 | melhor |
| kosarak | 0.01 | 1,60 | 0,12 | 13,62× | -1,49 | melhor |
| mushroom | 0.05 | 777,37 | 18,49 | 42,03× | -758,87 | melhor |
| mushroom | 0.1 | 102,87 | 2,60 | 39,52× | -100,26 | melhor |
| mushroom | 0.2 | 9,34 | 0,34 | 27,55× | -9,00 | melhor |
| mushroom | 0.3 | 1,73 | 0,21 | 8,35× | -1,52 | melhor |
| retail | 0.001 | 1,98 | 0,12 | 17,12× | -1,86 | melhor |
| retail | 0.002 | 1,67 | 0,10 | 16,34× | -1,56 | melhor |
| retail | 0.005 | 1,65 | 0,10 | 17,35× | -1,55 | melhor |
| retail | 0.01 | 1,57 | 0,09 | 17,59× | -1,48 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 20,57× (mín. 8,35×, máx. 42,03×); soma 1.410,7 → 36,1 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,36 | 0,11 | 3,26× | -0,25 | melhor |
| T10I4D100K | 0.002 | 0,34 | 0,11 | 3,19× | -0,23 | melhor |
| T10I4D100K | 0.005 | 0,17 | 0,06 | 2,92× | -0,11 | melhor |
| T10I4D100K | 0.01 | 0,16 | 0,06 | 2,88× | -0,10 | melhor |
| accidents | 0.3 | 2,16 | 1,91 | 1,13× | -0,25 | ruído |
| accidents | 0.4 | 0,40 | 0,15 | 2,76× | -0,26 | melhor |
| accidents | 0.6 | 0,20 | 0,07 | 2,80× | -0,13 | melhor |
| accidents | 0.8 | 0,17 | 0,06 | 2,91× | -0,11 | melhor |
| chess | 0.5 | 21,31 | 3,90 | 5,47× | -17,41 | melhor |
| chess | 0.6 | 4,26 | 2,93 | 1,46× | -1,33 | melhor |
| chess | 0.7 | 0,89 | 0,59 | 1,50× | -0,29 | melhor |
| chess | 0.8 | 0,30 | 0,08 | 3,62× | -0,21 | melhor |
| kosarak | 0.001 | 12,87 | 12,05 | 1,07× | -0,82 | melhor |
| kosarak | 0.002 | 0,57 | 0,28 | 2,00× | -0,28 | melhor |
| kosarak | 0.005 | 0,19 | 0,07 | 2,65× | -0,12 | melhor |
| kosarak | 0.01 | 0,18 | 0,06 | 2,90× | -0,11 | melhor |
| mushroom | 0.05 | 64,74 | 11,41 | 5,67× | -53,33 | melhor |
| mushroom | 0.1 | 9,64 | 7,72 | 1,25× | -1,92 | melhor |
| mushroom | 0.2 | 1,13 | 0,72 | 1,57× | -0,41 | melhor |
| mushroom | 0.3 | 0,30 | 0,09 | 3,32× | -0,21 | melhor |
| retail | 0.001 | 0,29 | 0,07 | 4,19× | -0,22 | melhor |
| retail | 0.002 | 0,26 | 0,07 | 3,59× | -0,19 | melhor |
| retail | 0.005 | 0,17 | 0,06 | 3,03× | -0,11 | melhor |
| retail | 0.01 | 0,16 | 0,05 | 2,99× | -0,11 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 2,58× (mín. 1,07×, máx. 5,67×); soma 121,2 → 42,7 ms; 23 melhores, 0 piores, 1 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,08 | 11,77 | 1,28× | -3,31 | ruído |
| T10I4D100K | 0.002 | 15,85 | 11,54 | 1,37× | -4,32 | melhor |
| T10I4D100K | 0.005 | 12,54 | 11,10 | 1,13× | -1,45 | ruído |
| T10I4D100K | 0.01 | 10,68 | 9,44 | 1,13× | -1,25 | ruído |
| accidents | 0.3 | 150,94 | 128,30 | 1,18× | -22,63 | melhor |
| accidents | 0.4 | 56,34 | 49,56 | 1,14× | -6,78 | melhor |
| accidents | 0.6 | 32,89 | 31,31 | 1,05× | -1,59 | ruído |
| accidents | 0.8 | 28,70 | 26,31 | 1,09× | -2,40 | ruído |
| chess | 0.5 | 719,96 | 469,89 | 1,53× | -250,08 | melhor |
| chess | 0.6 | 169,35 | 129,20 | 1,31× | -40,15 | melhor |
| chess | 0.7 | 38,78 | 30,79 | 1,26× | -7,99 | melhor |
| chess | 0.8 | 12,11 | 9,63 | 1,26× | -2,48 | melhor |
| kosarak | 0.001 | 736,48 | 568,46 | 1,30× | -168,02 | melhor |
| kosarak | 0.002 | 77,40 | 71,77 | 1,08× | -5,63 | melhor |
| kosarak | 0.005 | 35,95 | 34,43 | 1,04× | -1,52 | ruído |
| kosarak | 0.01 | 33,67 | 32,44 | 1,04× | -1,23 | melhor |
| mushroom | 0.05 | 1.086,08 | 274,83 | 3,95× | -811,25 | melhor |
| mushroom | 0.1 | 138,49 | 36,37 | 3,81× | -102,13 | melhor |
| mushroom | 0.2 | 20,69 | 11,28 | 1,83× | -9,40 | melhor |
| mushroom | 0.3 | 7,07 | 5,26 | 1,34× | -1,80 | melhor |
| retail | 0.001 | 13,39 | 9,80 | 1,37× | -3,59 | melhor |
| retail | 0.002 | 10,64 | 9,37 | 1,14× | -1,28 | ruído |
| retail | 0.005 | 13,24 | 9,24 | 1,43× | -4,00 | melhor |
| retail | 0.01 | 11,64 | 7,82 | 1,49× | -3,82 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,37× (mín. 1,04×, máx. 3,95×); soma 3.448,0 → 1.989,9 ms; 16 melhores, 0 piores, 8 dentro do ruído.

