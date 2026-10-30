Comparação `results/pre_lote/raw.csv` (gpu_static) → `results/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,04 | 3,08 | 0,99× | 0,04 | ruído |
| T10I4D100K | 0.002 | 2,95 | 2,90 | 1,02× | -0,05 | ruído |
| T10I4D100K | 0.005 | 1,33 | 1,21 | 1,10× | -0,12 | ruído |
| T10I4D100K | 0.01 | 1,12 | 1,14 | 0,98× | 0,02 | ruído |
| accidents | 0.3 | 99,87 | 101,26 | 0,99× | 1,38 | pior |
| accidents | 0.4 | 21,52 | 22,63 | 0,95× | 1,12 | pior |
| accidents | 0.6 | 3,43 | 3,41 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 0,67 | 0,67 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 470,36 | 476,07 | 0,99× | 5,72 | pior |
| chess | 0.6 | 125,70 | 127,53 | 0,99× | 1,82 | pior |
| chess | 0.7 | 27,88 | 28,28 | 0,99× | 0,41 | pior |
| chess | 0.8 | 6,96 | 7,05 | 0,99× | 0,10 | ruído |
| kosarak | 0.001 | 532,62 | 537,92 | 0,99× | 5,30 | ruído |
| kosarak | 0.002 | 40,97 | 38,90 | 1,05× | -2,07 | melhor |
| kosarak | 0.005 | 4,29 | 4,28 | 1,00× | -0,01 | ruído |
| kosarak | 0.01 | 2,81 | 2,82 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 150,50 | 152,12 | 0,99× | 1,62 | pior |
| mushroom | 0.1 | 22,74 | 23,04 | 0,99× | 0,30 | pior |
| mushroom | 0.2 | 6,44 | 6,50 | 0,99× | 0,06 | ruído |
| mushroom | 0.3 | 1,28 | 1,28 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 1,27 | 1,31 | 0,97× | 0,04 | ruído |
| retail | 0.002 | 1,00 | 1,04 | 0,96× | 0,04 | ruído |
| retail | 0.005 | 0,68 | 0,68 | 1,00× | 0,00 | ruído |
| retail | 0.01 | 0,53 | 0,63 | 0,83× | 0,10 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,83×, máx. 1,10×); soma 1.529,9 → 1.545,8 ms; 1 melhores, 7 piores, 16 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,54 | 4,59 | 0,99× | 0,05 | ruído |
| T10I4D100K | 0.002 | 4,45 | 4,41 | 1,01× | -0,03 | ruído |
| T10I4D100K | 0.005 | 2,82 | 2,72 | 1,04× | -0,10 | ruído |
| T10I4D100K | 0.01 | 2,55 | 2,60 | 0,98× | 0,04 | ruído |
| accidents | 0.3 | 103,28 | 104,65 | 0,99× | 1,37 | pior |
| accidents | 0.4 | 24,86 | 26,09 | 0,95× | 1,23 | pior |
| accidents | 0.6 | 6,29 | 6,27 | 1,00× | -0,02 | ruído |
| accidents | 0.8 | 2,78 | 2,80 | 0,99× | 0,02 | ruído |
| chess | 0.5 | 471,90 | 477,61 | 0,99× | 5,71 | pior |
| chess | 0.6 | 127,24 | 129,05 | 0,99× | 1,81 | pior |
| chess | 0.7 | 29,15 | 29,56 | 0,99× | 0,40 | pior |
| chess | 0.8 | 8,00 | 8,11 | 0,99× | 0,11 | ruído |
| kosarak | 0.001 | 538,17 | 543,48 | 0,99× | 5,31 | ruído |
| kosarak | 0.002 | 45,82 | 43,55 | 1,05× | -2,27 | melhor |
| kosarak | 0.005 | 8,54 | 8,52 | 1,00× | -0,01 | ruído |
| kosarak | 0.01 | 6,75 | 6,78 | 1,00× | 0,03 | ruído |
| mushroom | 0.05 | 151,88 | 153,52 | 0,99× | 1,63 | pior |
| mushroom | 0.1 | 24,17 | 24,47 | 0,99× | 0,30 | pior |
| mushroom | 0.2 | 7,82 | 7,89 | 0,99× | 0,07 | ruído |
| mushroom | 0.3 | 2,36 | 2,39 | 0,99× | 0,03 | ruído |
| retail | 0.001 | 2,85 | 2,89 | 0,99× | 0,04 | ruído |
| retail | 0.002 | 2,52 | 2,56 | 0,99× | 0,03 | ruído |
| retail | 0.005 | 2,08 | 2,08 | 1,00× | 0,01 | ruído |
| retail | 0.01 | 1,89 | 1,99 | 0,95× | 0,10 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,05×); soma 1.582,7 → 1.598,6 ms; 1 melhores, 7 piores, 16 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 13,48 | 11,86 | 1,14× | -1,62 | melhor |
| T10I4D100K | 0.002 | 11,62 | 13,36 | 0,87× | 1,74 | ruído |
| T10I4D100K | 0.005 | 9,39 | 11,05 | 0,85× | 1,66 | ruído |
| T10I4D100K | 0.01 | 8,13 | 9,62 | 0,84× | 1,49 | ruído |
| accidents | 0.3 | 122,77 | 123,78 | 0,99× | 1,00 | pior |
| accidents | 0.4 | 41,88 | 43,67 | 0,96× | 1,79 | ruído |
| accidents | 0.6 | 22,77 | 22,20 | 1,03× | -0,57 | ruído |
| accidents | 0.8 | 18,60 | 19,16 | 0,97× | 0,56 | ruído |
| chess | 0.5 | 487,06 | 492,72 | 0,99× | 5,66 | pior |
| chess | 0.6 | 135,71 | 137,68 | 0,99× | 1,97 | pior |
| chess | 0.7 | 33,14 | 33,50 | 0,99× | 0,36 | pior |
| chess | 0.8 | 10,67 | 10,80 | 0,99× | 0,13 | ruído |
| kosarak | 0.001 | 571,18 | 573,61 | 1,00× | 2,43 | ruído |
| kosarak | 0.002 | 66,09 | 64,77 | 1,02× | -1,32 | ruído |
| kosarak | 0.005 | 27,04 | 26,94 | 1,00× | -0,10 | ruído |
| kosarak | 0.01 | 25,28 | 25,59 | 0,99× | 0,31 | ruído |
| mushroom | 0.05 | 192,84 | 194,50 | 0,99× | 1,66 | pior |
| mushroom | 0.1 | 33,65 | 33,83 | 0,99× | 0,17 | ruído |
| mushroom | 0.2 | 12,41 | 12,46 | 1,00× | 0,05 | ruído |
| mushroom | 0.3 | 5,01 | 5,06 | 0,99× | 0,05 | ruído |
| retail | 0.001 | 11,38 | 11,54 | 0,99× | 0,16 | ruído |
| retail | 0.002 | 11,02 | 10,99 | 1,00× | -0,03 | ruído |
| retail | 0.005 | 9,80 | 10,69 | 0,92× | 0,89 | ruído |
| retail | 0.01 | 10,36 | 9,64 | 1,07× | -0,72 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,98× (mín. 0,84×, máx. 1,14×); soma 1.891,3 → 1.909,0 ms; 1 melhores, 5 piores, 18 dentro do ruído.

