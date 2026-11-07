Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/g23c_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 432,90 | 433,98 | 1,00× | 1,08 | ruído |
| T10I4D10M | 0.0002 | 313,46 | 311,48 | 1,01× | -1,98 | ruído |
| T10I4D10M | 0.001 | 128,96 | 127,40 | 1,01× | -1,56 | ruído |
| T40I10D1M | 0.0025 | 1.639,80 | 1.646,55 | 1,00× | 6,75 | ruído |
| T40I10D1M | 0.005 | 638,10 | 638,68 | 1,00× | 0,59 | ruído |
| T40I10D1M | 0.01 | 262,98 | 262,51 | 1,00× | -0,48 | ruído |
| kosarak | 0.00085 | 230,14 | 227,00 | 1,01× | -3,14 | ruído |
| kosarak | 0.001 | 28,32 | 27,81 | 1,02× | -0,52 | ruído |
| kosarak | 0.002 | 14,62 | 14,22 | 1,03× | -0,40 | ruído |
| kosarak_x2 | 0.00085 | 229,61 | 227,10 | 1,01× | -2,51 | ruído |
| kosarak_x2 | 0.001 | 27,91 | 27,79 | 1,00× | -0,13 | ruído |
| kosarak_x2 | 0.002 | 15,15 | 14,37 | 1,05× | -0,79 | melhor |
| kosarak_x4 | 0.00085 | 228,79 | 227,58 | 1,01× | -1,21 | ruído |
| kosarak_x4 | 0.001 | 27,52 | 27,56 | 1,00× | 0,04 | ruído |
| kosarak_x4 | 0.002 | 14,29 | 14,12 | 1,01× | -0,17 | ruído |
| kosarak_x8 | 0.00085 | 226,04 | 226,47 | 1,00× | 0,42 | ruído |
| kosarak_x8 | 0.001 | 27,28 | 26,97 | 1,01× | -0,32 | ruído |
| kosarak_x8 | 0.002 | 14,06 | 14,13 | 0,99× | 0,07 | ruído |
| webdocs | 0.08 | 1.763,01 | 1.754,67 | 1,00× | -8,34 | ruído |
| webdocs | 0.1 | 693,58 | 685,11 | 1,01× | -8,46 | ruído |
| webdocs | 0.2 | 29,11 | 28,02 | 1,04× | -1,09 | melhor |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,05×); soma 6.985,6 → 6.963,5 ms; 2 melhores, 0 piores, 19 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 492,79 | 493,85 | 1,00× | 1,06 | ruído |
| T10I4D10M | 0.0002 | 373,51 | 371,39 | 1,01× | -2,12 | ruído |
| T10I4D10M | 0.001 | 188,69 | 187,14 | 1,01× | -1,54 | ruído |
| T40I10D1M | 0.0025 | 1.665,69 | 1.672,42 | 1,00× | 6,73 | ruído |
| T40I10D1M | 0.005 | 663,79 | 664,39 | 1,00× | 0,59 | ruído |
| T40I10D1M | 0.01 | 288,09 | 287,62 | 1,00× | -0,48 | ruído |
| kosarak | 0.00085 | 235,79 | 232,62 | 1,01× | -3,17 | ruído |
| kosarak | 0.001 | 33,86 | 33,35 | 1,02× | -0,51 | ruído |
| kosarak | 0.002 | 19,28 | 18,88 | 1,02× | -0,40 | ruído |
| kosarak_x2 | 0.00085 | 242,98 | 240,46 | 1,01× | -2,52 | ruído |
| kosarak_x2 | 0.001 | 40,77 | 40,66 | 1,00× | -0,11 | ruído |
| kosarak_x2 | 0.002 | 25,84 | 25,05 | 1,03× | -0,79 | ruído |
| kosarak_x4 | 0.00085 | 252,60 | 251,39 | 1,00× | -1,20 | ruído |
| kosarak_x4 | 0.001 | 50,42 | 50,43 | 1,00× | 0,01 | ruído |
| kosarak_x4 | 0.002 | 33,19 | 33,02 | 1,01× | -0,17 | ruído |
| kosarak_x8 | 0.00085 | 271,80 | 272,25 | 1,00× | 0,45 | ruído |
| kosarak_x8 | 0.001 | 71,42 | 71,13 | 1,00× | -0,30 | ruído |
| kosarak_x8 | 0.002 | 49,18 | 49,24 | 1,00× | 0,06 | ruído |
| webdocs | 0.08 | 1.859,22 | 1.850,79 | 1,00× | -8,43 | ruído |
| webdocs | 0.1 | 773,89 | 765,38 | 1,01× | -8,51 | ruído |
| webdocs | 0.2 | 69,45 | 68,29 | 1,02× | -1,16 | melhor |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,01× (mín. 1,00×, máx. 1,03×); soma 7.702,2 → 7.679,7 ms; 1 melhores, 0 piores, 20 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 658,51 | 657,43 | 1,00× | -1,08 | ruído |
| T10I4D10M | 0.0002 | 527,68 | 525,12 | 1,00× | -2,56 | ruído |
| T10I4D10M | 0.001 | 333,96 | 330,30 | 1,01× | -3,66 | ruído |
| T40I10D1M | 0.0025 | 1.812,19 | 1.820,59 | 1,00× | 8,39 | ruído |
| T40I10D1M | 0.005 | 742,61 | 738,89 | 1,01× | -3,72 | ruído |
| T40I10D1M | 0.01 | 343,94 | 341,96 | 1,01× | -1,98 | ruído |
| kosarak | 0.00085 | 350,16 | 347,50 | 1,01× | -2,66 | ruído |
| kosarak | 0.001 | 63,93 | 65,16 | 0,98× | 1,23 | ruído |
| kosarak | 0.002 | 39,86 | 39,83 | 1,00× | -0,03 | ruído |
| kosarak_x2 | 0.00085 | 376,91 | 374,45 | 1,01× | -2,45 | ruído |
| kosarak_x2 | 0.001 | 87,73 | 87,53 | 1,00× | -0,20 | ruído |
| kosarak_x2 | 0.002 | 62,83 | 63,11 | 1,00× | 0,28 | ruído |
| kosarak_x4 | 0.00085 | 416,62 | 414,23 | 1,01× | -2,40 | melhor |
| kosarak_x4 | 0.001 | 128,47 | 128,41 | 1,00× | -0,06 | ruído |
| kosarak_x4 | 0.002 | 102,68 | 103,39 | 0,99× | 0,71 | ruído |
| kosarak_x8 | 0.00085 | 498,50 | 499,59 | 1,00× | 1,09 | ruído |
| kosarak_x8 | 0.001 | 213,47 | 213,55 | 1,00× | 0,07 | ruído |
| kosarak_x8 | 0.002 | 182,13 | 182,59 | 1,00× | 0,45 | ruído |
| webdocs | 0.08 | 2.232,32 | 2.210,00 | 1,01× | -22,33 | ruído |
| webdocs | 0.1 | 1.122,75 | 1.103,62 | 1,02× | -19,13 | ruído |
| webdocs | 0.2 | 399,14 | 406,58 | 0,98× | 7,45 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 10.696,4 → 10.653,8 ms; 1 melhores, 0 piores, 20 dentro do ruído.

