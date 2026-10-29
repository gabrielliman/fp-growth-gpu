Comparação `results/raw.csv` (gpu_static) → `results/tmp/write_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,63 | 1,82 | 1,99× | -1,80 | melhor |
| T10I4D100K | 0.002 | 2,71 | 1,65 | 1,64× | -1,06 | melhor |
| T10I4D100K | 0.005 | 1,63 | 1,65 | 0,99× | 0,02 | ruído |
| T10I4D100K | 0.01 | 1,58 | 1,76 | 0,90× | 0,18 | ruído |
| accidents | 0.3 | 23,29 | 2,24 | 10,38× | -21,05 | melhor |
| accidents | 0.4 | 5,17 | 1,81 | 2,86× | -3,36 | melhor |
| accidents | 0.6 | 1,79 | 1,64 | 1,09× | -0,15 | ruído |
| accidents | 0.8 | 1,71 | 1,66 | 1,03× | -0,04 | ruído |
| chess | 0.5 | 238,60 | 7,31 | 32,63× | -231,29 | melhor |
| chess | 0.6 | 40,09 | 2,88 | 13,92× | -37,21 | melhor |
| chess | 0.7 | 7,96 | 1,86 | 4,28× | -6,10 | melhor |
| chess | 0.8 | 2,45 | 1,69 | 1,45× | -0,76 | melhor |
| kosarak | 0.001 | 172,09 | 5,92 | 29,08× | -166,17 | melhor |
| kosarak | 0.002 | 6,59 | 1,80 | 3,66× | -4,79 | melhor |
| kosarak | 0.005 | 1,69 | 1,70 | 1,00× | 0,01 | ruído |
| kosarak | 0.01 | 1,60 | 1,64 | 0,98× | 0,03 | ruído |
| mushroom | 0.05 | 777,37 | 19,76 | 39,34× | -757,61 | melhor |
| mushroom | 0.1 | 102,87 | 4,17 | 24,66× | -98,70 | melhor |
| mushroom | 0.2 | 9,34 | 1,96 | 4,76× | -7,38 | melhor |
| mushroom | 0.3 | 1,73 | 1,61 | 1,07× | -0,12 | ruído |
| retail | 0.001 | 1,98 | 1,67 | 1,19× | -0,31 | melhor |
| retail | 0.002 | 1,67 | 1,73 | 0,96× | 0,06 | ruído |
| retail | 0.005 | 1,65 | 1,66 | 0,99× | 0,01 | ruído |
| retail | 0.01 | 1,57 | 1,63 | 0,96× | 0,07 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,92× (mín. 0,90×, máx. 39,34×); soma 1.410,7 → 73,2 ms; 14 melhores, 0 piores, 10 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,36 | 1,11 | 0,32× | 0,75 | pior |
| T10I4D100K | 0.002 | 0,34 | 0,81 | 0,42× | 0,47 | pior |
| T10I4D100K | 0.005 | 0,17 | 0,58 | 0,29× | 0,41 | pior |
| T10I4D100K | 0.01 | 0,16 | 0,35 | 0,46× | 0,19 | pior |
| accidents | 0.3 | 2,16 | 3,04 | 0,71× | 0,88 | pior |
| accidents | 0.4 | 0,40 | 0,92 | 0,44× | 0,52 | pior |
| accidents | 0.6 | 0,20 | 0,62 | 0,32× | 0,42 | pior |
| accidents | 0.8 | 0,17 | 0,36 | 0,48× | 0,18 | pior |
| chess | 0.5 | 21,31 | 6,84 | 3,12× | -14,47 | melhor |
| chess | 0.6 | 4,26 | 4,34 | 0,98× | 0,08 | ruído |
| chess | 0.7 | 0,89 | 1,65 | 0,54× | 0,76 | pior |
| chess | 0.8 | 0,30 | 0,80 | 0,37× | 0,50 | pior |
| kosarak | 0.001 | 12,87 | 15,21 | 0,85× | 2,34 | pior |
| kosarak | 0.002 | 0,57 | 1,27 | 0,45× | 0,70 | pior |
| kosarak | 0.005 | 0,19 | 0,37 | 0,51× | 0,18 | pior |
| kosarak | 0.01 | 0,18 | 0,35 | 0,50× | 0,18 | pior |
| mushroom | 0.05 | 64,74 | 20,13 | 3,22× | -44,61 | melhor |
| mushroom | 0.1 | 9,64 | 9,54 | 1,01× | -0,10 | ruído |
| mushroom | 0.2 | 1,13 | 1,80 | 0,63× | 0,66 | pior |
| mushroom | 0.3 | 0,30 | 0,71 | 0,43× | 0,41 | pior |
| retail | 0.001 | 0,29 | 0,46 | 0,63× | 0,17 | pior |
| retail | 0.002 | 0,26 | 0,45 | 0,58× | 0,19 | pior |
| retail | 0.005 | 0,17 | 0,35 | 0,48× | 0,18 | pior |
| retail | 0.01 | 0,16 | 0,35 | 0,47× | 0,18 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 0,59× (mín. 0,29×, máx. 3,22×); soma 121,2 → 72,4 ms; 2 melhores, 20 piores, 2 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,08 | 14,71 | 1,03× | -0,37 | ruído |
| T10I4D100K | 0.002 | 15,85 | 15,78 | 1,00× | -0,08 | ruído |
| T10I4D100K | 0.005 | 12,54 | 13,02 | 0,96× | 0,47 | ruído |
| T10I4D100K | 0.01 | 10,68 | 12,68 | 0,84× | 1,99 | ruído |
| accidents | 0.3 | 150,94 | 129,95 | 1,16× | -20,98 | melhor |
| accidents | 0.4 | 56,34 | 52,84 | 1,07× | -3,50 | melhor |
| accidents | 0.6 | 32,89 | 33,50 | 0,98× | 0,60 | ruído |
| accidents | 0.8 | 28,70 | 28,14 | 1,02× | -0,56 | ruído |
| chess | 0.5 | 719,96 | 476,68 | 1,51× | -243,28 | melhor |
| chess | 0.6 | 169,35 | 132,87 | 1,27× | -36,48 | melhor |
| chess | 0.7 | 38,78 | 33,42 | 1,16× | -5,37 | melhor |
| chess | 0.8 | 12,11 | 11,89 | 1,02× | -0,22 | ruído |
| kosarak | 0.001 | 736,48 | 574,24 | 1,28× | -162,24 | melhor |
| kosarak | 0.002 | 77,40 | 71,55 | 1,08× | -5,84 | ruído |
| kosarak | 0.005 | 35,95 | 36,49 | 0,99× | 0,54 | ruído |
| kosarak | 0.01 | 33,67 | 34,76 | 0,97× | 1,10 | pior |
| mushroom | 0.05 | 1.086,08 | 284,75 | 3,81× | -801,32 | melhor |
| mushroom | 0.1 | 138,49 | 39,83 | 3,48× | -98,66 | melhor |
| mushroom | 0.2 | 20,69 | 13,93 | 1,48× | -6,75 | melhor |
| mushroom | 0.3 | 7,07 | 7,37 | 0,96× | 0,30 | pior |
| retail | 0.001 | 13,39 | 10,63 | 1,26× | -2,76 | ruído |
| retail | 0.002 | 10,64 | 12,46 | 0,85× | 1,81 | ruído |
| retail | 0.005 | 13,24 | 12,41 | 1,07× | -0,84 | ruído |
| retail | 0.01 | 11,64 | 11,20 | 1,04× | -0,44 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,19× (mín. 0,84×, máx. 3,81×); soma 3.448,0 → 2.065,1 ms; 9 melhores, 2 piores, 13 dentro do ruído.

