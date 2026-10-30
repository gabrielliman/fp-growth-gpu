Comparação `results/pre_lote/large/raw.csv` (gpu_dynamic) → `results/large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 447,54 | 436,25 | 1,03× | -11,29 | melhor |
| T10I4D10M | 0.0002 | 320,85 | 311,03 | 1,03× | -9,81 | melhor |
| T10I4D10M | 0.001 | 155,62 | 144,18 | 1,08× | -11,45 | melhor |
| T40I10D1M | 0.0025 | 1.667,67 | 1.634,98 | 1,02× | -32,70 | melhor |
| T40I10D1M | 0.005 | 665,88 | 641,12 | 1,04× | -24,76 | melhor |
| T40I10D1M | 0.01 | 302,96 | 278,42 | 1,09× | -24,54 | melhor |
| kosarak | 0.00085 | 225,96 | 228,90 | 0,99× | 2,94 | ruído |
| kosarak | 0.001 | 28,76 | 28,39 | 1,01× | -0,37 | ruído |
| kosarak | 0.002 | 14,26 | 14,31 | 1,00× | 0,05 | ruído |
| kosarak_x2 | 0.00085 | 226,65 | 231,15 | 0,98× | 4,50 | ruído |
| kosarak_x2 | 0.001 | 28,09 | 28,11 | 1,00× | 0,02 | ruído |
| kosarak_x2 | 0.002 | 14,33 | 14,68 | 0,98× | 0,35 | ruído |
| kosarak_x4 | 0.00085 | 225,39 | 226,55 | 0,99× | 1,16 | ruído |
| kosarak_x4 | 0.001 | 28,18 | 27,66 | 1,02× | -0,53 | ruído |
| kosarak_x4 | 0.002 | 14,44 | 14,29 | 1,01× | -0,15 | ruído |
| kosarak_x8 | 0.00085 | 225,81 | 228,79 | 0,99× | 2,98 | ruído |
| kosarak_x8 | 0.001 | 27,14 | 27,25 | 1,00× | 0,11 | ruído |
| kosarak_x8 | 0.002 | 14,03 | 14,08 | 1,00× | 0,05 | ruído |
| webdocs | 0.08 | 3.510,02 | 1.666,73 | 2,11× | -1.843,29 | melhor |
| webdocs | 0.1 | 1.544,35 | 704,31 | 2,19× | -840,03 | melhor |
| webdocs | 0.2 | 90,46 | 44,40 | 2,04× | -46,06 | melhor |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,12× (mín. 0,98×, máx. 2,19×); soma 9.778,4 → 6.945,6 ms; 9 melhores, 0 piores, 12 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 507,48 | 496,14 | 1,02× | -11,34 | melhor |
| T10I4D10M | 0.0002 | 380,71 | 370,97 | 1,03× | -9,75 | melhor |
| T10I4D10M | 0.001 | 215,35 | 203,92 | 1,06× | -11,43 | melhor |
| T40I10D1M | 0.0025 | 1.693,55 | 1.660,84 | 1,02× | -32,71 | melhor |
| T40I10D1M | 0.005 | 691,61 | 666,86 | 1,04× | -24,75 | melhor |
| T40I10D1M | 0.01 | 328,08 | 303,52 | 1,08× | -24,56 | melhor |
| kosarak | 0.00085 | 231,59 | 234,52 | 0,99× | 2,92 | ruído |
| kosarak | 0.001 | 34,30 | 33,95 | 1,01× | -0,35 | ruído |
| kosarak | 0.002 | 18,88 | 18,95 | 1,00× | 0,07 | ruído |
| kosarak_x2 | 0.00085 | 240,04 | 244,55 | 0,98× | 4,51 | ruído |
| kosarak_x2 | 0.001 | 40,94 | 40,96 | 1,00× | 0,01 | ruído |
| kosarak_x2 | 0.002 | 25,03 | 25,40 | 0,99× | 0,38 | ruído |
| kosarak_x4 | 0.00085 | 249,20 | 250,40 | 1,00× | 1,20 | ruído |
| kosarak_x4 | 0.001 | 51,05 | 50,51 | 1,01× | -0,54 | ruído |
| kosarak_x4 | 0.002 | 33,35 | 33,24 | 1,00× | -0,12 | ruído |
| kosarak_x8 | 0.00085 | 271,57 | 274,62 | 0,99× | 3,05 | ruído |
| kosarak_x8 | 0.001 | 71,29 | 71,41 | 1,00× | 0,12 | ruído |
| kosarak_x8 | 0.002 | 49,17 | 49,21 | 1,00× | 0,05 | ruído |
| webdocs | 0.08 | 3.606,12 | 1.762,28 | 2,05× | -1.843,84 | melhor |
| webdocs | 0.1 | 1.624,60 | 784,61 | 2,07× | -839,99 | melhor |
| webdocs | 0.2 | 130,79 | 84,67 | 1,54× | -46,12 | melhor |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,10× (mín. 0,98×, máx. 2,07×); soma 10.494,7 → 7.661,5 ms; 9 melhores, 0 piores, 12 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 677,08 | 665,46 | 1,02× | -11,62 | melhor |
| T10I4D10M | 0.0002 | 532,84 | 526,56 | 1,01× | -6,29 | ruído |
| T10I4D10M | 0.001 | 368,52 | 353,99 | 1,04× | -14,53 | melhor |
| T40I10D1M | 0.0025 | 1.845,47 | 1.810,64 | 1,02× | -34,82 | melhor |
| T40I10D1M | 0.005 | 765,74 | 744,46 | 1,03× | -21,28 | melhor |
| T40I10D1M | 0.01 | 384,53 | 358,02 | 1,07× | -26,51 | melhor |
| kosarak | 0.00085 | 350,31 | 352,61 | 0,99× | 2,30 | ruído |
| kosarak | 0.001 | 64,51 | 64,43 | 1,00× | -0,08 | ruído |
| kosarak | 0.002 | 39,08 | 39,79 | 0,98× | 0,71 | ruído |
| kosarak_x2 | 0.00085 | 376,75 | 382,51 | 0,98× | 5,76 | pior |
| kosarak_x2 | 0.001 | 87,68 | 87,75 | 1,00× | 0,06 | ruído |
| kosarak_x2 | 0.002 | 62,49 | 62,84 | 0,99× | 0,36 | ruído |
| kosarak_x4 | 0.00085 | 418,71 | 417,79 | 1,00× | -0,93 | ruído |
| kosarak_x4 | 0.001 | 129,15 | 129,28 | 1,00× | 0,13 | ruído |
| kosarak_x4 | 0.002 | 102,94 | 102,40 | 1,01× | -0,54 | ruído |
| kosarak_x8 | 0.00085 | 500,67 | 505,29 | 0,99× | 4,62 | ruído |
| kosarak_x8 | 0.001 | 214,65 | 214,74 | 1,00× | 0,09 | ruído |
| kosarak_x8 | 0.002 | 181,37 | 182,44 | 0,99× | 1,07 | ruído |
| webdocs | 0.08 | 4.033,51 | 2.122,15 | 1,90× | -1.911,37 | melhor |
| webdocs | 0.1 | 2.009,83 | 1.129,19 | 1,78× | -880,64 | melhor |
| webdocs | 0.2 | 466,16 | 419,74 | 1,11× | -46,42 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,07× (mín. 0,98×, máx. 1,90×); soma 13.612,0 → 10.672,1 ms; 8 melhores, 1 piores, 12 dentro do ruído.

