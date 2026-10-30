Comparação `results/pre_e43/large/raw.csv` (gpu_dynamic) → `results/large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 442,60 | 448,03 | 0,99× | 5,43 | pior |
| T10I4D10M | 0.0002 | 323,13 | 321,99 | 1,00× | -1,14 | ruído |
| T10I4D10M | 0.001 | 157,08 | 157,08 | 1,00× | 0,00 | ruído |
| T40I10D1M | 0.0025 | 2.069,77 | 1.996,43 | 1,04× | -73,34 | melhor |
| T40I10D1M | 0.005 | 667,21 | 668,61 | 1,00× | 1,40 | ruído |
| T40I10D1M | 0.01 | 302,59 | 302,77 | 1,00× | 0,18 | ruído |
| kosarak | 0.00085 | 290,26 | 307,98 | 0,94× | 17,72 | pior |
| kosarak | 0.001 | 26,80 | 27,72 | 0,97× | 0,92 | pior |
| kosarak | 0.002 | 14,37 | 14,58 | 0,99× | 0,21 | ruído |
| kosarak_x2 | 0.00085 | 291,74 | 312,12 | 0,93× | 20,39 | pior |
| kosarak_x2 | 0.001 | 26,80 | 28,24 | 0,95× | 1,44 | pior |
| kosarak_x2 | 0.002 | 14,47 | 14,83 | 0,98× | 0,36 | ruído |
| kosarak_x4 | 0.00085 | 290,97 | 311,73 | 0,93× | 20,76 | pior |
| kosarak_x4 | 0.001 | 26,41 | 27,75 | 0,95× | 1,34 | pior |
| kosarak_x4 | 0.002 | 15,47 | 14,48 | 1,07× | -0,99 | melhor |
| kosarak_x8 | 0.00085 | 290,55 | 308,41 | 0,94× | 17,85 | pior |
| kosarak_x8 | 0.001 | 25,92 | 27,17 | 0,95× | 1,26 | pior |
| kosarak_x8 | 0.002 | 14,36 | 14,29 | 1,01× | -0,08 | ruído |
| webdocs | 0.08 | 11.133,74 | 10.992,37 | 1,01× | -141,37 | ruído |
| webdocs | 0.1 | 3.321,25 | 3.334,93 | 1,00× | 13,68 | ruído |
| webdocs | 0.2 | 89,83 | 89,91 | 1,00× | 0,08 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 0,98× (mín. 0,93×, máx. 1,07×); soma 19.835,3 → 19.721,4 ms; 2 melhores, 9 piores, 10 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 502,49 | 507,89 | 0,99× | 5,40 | pior |
| T10I4D10M | 0.0002 | 383,06 | 381,90 | 1,00× | -1,16 | ruído |
| T10I4D10M | 0.001 | 216,85 | 216,82 | 1,00× | -0,03 | ruído |
| T40I10D1M | 0.0025 | 2.095,72 | 2.022,23 | 1,04× | -73,49 | melhor |
| T40I10D1M | 0.005 | 692,93 | 694,33 | 1,00× | 1,40 | ruído |
| T40I10D1M | 0.01 | 327,77 | 327,86 | 1,00× | 0,09 | ruído |
| kosarak | 0.00085 | 295,89 | 313,63 | 0,94× | 17,74 | pior |
| kosarak | 0.001 | 32,34 | 33,26 | 0,97× | 0,91 | pior |
| kosarak | 0.002 | 19,03 | 19,24 | 0,99× | 0,21 | ruído |
| kosarak_x2 | 0.00085 | 305,12 | 325,52 | 0,94× | 20,39 | pior |
| kosarak_x2 | 0.001 | 39,66 | 41,12 | 0,96× | 1,46 | pior |
| kosarak_x2 | 0.002 | 25,17 | 25,53 | 0,99× | 0,36 | ruído |
| kosarak_x4 | 0.00085 | 314,84 | 335,53 | 0,94× | 20,69 | pior |
| kosarak_x4 | 0.001 | 49,29 | 50,62 | 0,97× | 1,32 | pior |
| kosarak_x4 | 0.002 | 34,43 | 33,38 | 1,03× | -1,05 | melhor |
| kosarak_x8 | 0.00085 | 336,35 | 354,13 | 0,95× | 17,78 | pior |
| kosarak_x8 | 0.001 | 70,10 | 71,35 | 0,98× | 1,25 | pior |
| kosarak_x8 | 0.002 | 49,50 | 49,37 | 1,00× | -0,13 | ruído |
| webdocs | 0.08 | 11.229,86 | 11.088,50 | 1,01× | -141,36 | ruído |
| webdocs | 0.1 | 3.401,62 | 3.415,32 | 1,00× | 13,70 | ruído |
| webdocs | 0.2 | 130,15 | 130,21 | 1,00× | 0,06 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,04×); soma 20.552,2 → 20.437,7 ms; 2 melhores, 9 piores, 10 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 663,88 | 673,42 | 0,99× | 9,54 | pior |
| T10I4D10M | 0.0002 | 535,67 | 532,37 | 1,01× | -3,31 | ruído |
| T10I4D10M | 0.001 | 360,67 | 364,16 | 0,99× | 3,49 | ruído |
| T40I10D1M | 0.0025 | 2.243,82 | 2.172,08 | 1,03× | -71,74 | melhor |
| T40I10D1M | 0.005 | 769,63 | 770,45 | 1,00× | 0,82 | ruído |
| T40I10D1M | 0.01 | 384,59 | 380,90 | 1,01× | -3,68 | ruído |
| kosarak | 0.00085 | 408,29 | 430,03 | 0,95× | 21,74 | pior |
| kosarak | 0.001 | 63,10 | 64,10 | 0,98× | 1,00 | ruído |
| kosarak | 0.002 | 40,16 | 39,73 | 1,01× | -0,43 | ruído |
| kosarak_x2 | 0.00085 | 437,05 | 460,05 | 0,95× | 23,00 | pior |
| kosarak_x2 | 0.001 | 87,67 | 88,52 | 0,99× | 0,85 | ruído |
| kosarak_x2 | 0.002 | 62,79 | 62,99 | 1,00× | 0,20 | ruído |
| kosarak_x4 | 0.00085 | 477,16 | 501,16 | 0,95× | 24,01 | pior |
| kosarak_x4 | 0.001 | 132,55 | 130,82 | 1,01× | -1,73 | ruído |
| kosarak_x4 | 0.002 | 104,80 | 102,18 | 1,03× | -2,62 | ruído |
| kosarak_x8 | 0.00085 | 561,63 | 579,65 | 0,97× | 18,02 | pior |
| kosarak_x8 | 0.001 | 212,53 | 213,91 | 0,99× | 1,38 | ruído |
| kosarak_x8 | 0.002 | 182,05 | 181,34 | 1,00× | -0,71 | ruído |
| webdocs | 0.08 | 11.758,34 | 11.635,57 | 1,01× | -122,77 | ruído |
| webdocs | 0.1 | 3.796,25 | 3.812,33 | 1,00× | 16,08 | ruído |
| webdocs | 0.2 | 471,50 | 460,81 | 1,02× | -10,69 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,03×); soma 23.754,1 → 23.656,6 ms; 1 melhores, 5 piores, 15 dentro do ruído.

