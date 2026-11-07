Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/g23_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 432,18 | 432,90 | 1,00× | 0,72 | ruído |
| T10I4D10M | 0.0002 | 307,40 | 313,46 | 0,98× | 6,06 | pior |
| T10I4D10M | 0.001 | 142,14 | 128,96 | 1,10× | -13,18 | melhor |
| T40I10D1M | 0.0025 | 1.641,92 | 1.639,80 | 1,00× | -2,12 | ruído |
| T40I10D1M | 0.005 | 633,82 | 638,10 | 0,99× | 4,28 | pior |
| T40I10D1M | 0.01 | 271,42 | 262,98 | 1,03× | -8,43 | melhor |
| kosarak | 0.00085 | 227,29 | 230,14 | 0,99× | 2,85 | ruído |
| kosarak | 0.001 | 28,03 | 28,32 | 0,99× | 0,29 | ruído |
| kosarak | 0.002 | 14,22 | 14,62 | 0,97× | 0,40 | ruído |
| kosarak_x2 | 0.00085 | 227,75 | 229,61 | 0,99× | 1,86 | ruído |
| kosarak_x2 | 0.001 | 28,09 | 27,91 | 1,01× | -0,18 | ruído |
| kosarak_x2 | 0.002 | 14,25 | 15,15 | 0,94× | 0,91 | pior |
| kosarak_x4 | 0.00085 | 230,50 | 228,79 | 1,01× | -1,72 | ruído |
| kosarak_x4 | 0.001 | 27,77 | 27,52 | 1,01× | -0,25 | ruído |
| kosarak_x4 | 0.002 | 14,72 | 14,29 | 1,03× | -0,43 | ruído |
| kosarak_x8 | 0.00085 | 227,48 | 226,04 | 1,01× | -1,43 | ruído |
| kosarak_x8 | 0.001 | 27,18 | 27,28 | 1,00× | 0,10 | ruído |
| kosarak_x8 | 0.002 | 14,07 | 14,06 | 1,00× | -0,01 | ruído |
| webdocs | 0.08 | 1.766,24 | 1.763,01 | 1,00× | -3,23 | ruído |
| webdocs | 0.1 | 685,17 | 693,58 | 0,99× | 8,41 | ruído |
| webdocs | 0.2 | 43,80 | 29,11 | 1,50× | -14,70 | melhor |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,02× (mín. 0,94×, máx. 1,50×); soma 7.005,4 → 6.985,6 ms; 3 melhores, 3 piores, 15 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 492,03 | 492,79 | 1,00× | 0,76 | ruído |
| T10I4D10M | 0.0002 | 367,30 | 373,51 | 0,98× | 6,21 | ruído |
| T10I4D10M | 0.001 | 201,89 | 188,69 | 1,07× | -13,20 | melhor |
| T40I10D1M | 0.0025 | 1.667,82 | 1.665,69 | 1,00× | -2,13 | ruído |
| T40I10D1M | 0.005 | 659,53 | 663,79 | 0,99× | 4,26 | pior |
| T40I10D1M | 0.01 | 296,51 | 288,09 | 1,03× | -8,42 | melhor |
| kosarak | 0.00085 | 232,92 | 235,79 | 0,99× | 2,86 | ruído |
| kosarak | 0.001 | 33,57 | 33,86 | 0,99× | 0,30 | ruído |
| kosarak | 0.002 | 18,86 | 19,28 | 0,98× | 0,42 | ruído |
| kosarak_x2 | 0.00085 | 241,14 | 242,98 | 0,99× | 1,84 | ruído |
| kosarak_x2 | 0.001 | 40,93 | 40,77 | 1,00× | -0,17 | ruído |
| kosarak_x2 | 0.002 | 24,95 | 25,84 | 0,97× | 0,90 | pior |
| kosarak_x4 | 0.00085 | 254,34 | 252,60 | 1,01× | -1,74 | ruído |
| kosarak_x4 | 0.001 | 50,65 | 50,42 | 1,00× | -0,23 | ruído |
| kosarak_x4 | 0.002 | 33,64 | 33,19 | 1,01× | -0,45 | ruído |
| kosarak_x8 | 0.00085 | 273,21 | 271,80 | 1,01× | -1,41 | ruído |
| kosarak_x8 | 0.001 | 71,35 | 71,42 | 1,00× | 0,08 | ruído |
| kosarak_x8 | 0.002 | 49,18 | 49,18 | 1,00× | -0,01 | ruído |
| webdocs | 0.08 | 1.862,39 | 1.859,22 | 1,00× | -3,17 | ruído |
| webdocs | 0.1 | 765,49 | 773,89 | 0,99× | 8,40 | ruído |
| webdocs | 0.2 | 84,09 | 69,45 | 1,21× | -14,64 | melhor |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,21×); soma 7.721,8 → 7.702,2 ms; 3 melhores, 2 piores, 16 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 651,56 | 658,51 | 0,99× | 6,95 | ruído |
| T10I4D10M | 0.0002 | 518,55 | 527,68 | 0,98× | 9,13 | ruído |
| T10I4D10M | 0.001 | 342,50 | 333,96 | 1,03× | -8,54 | ruído |
| T40I10D1M | 0.0025 | 1.820,98 | 1.812,19 | 1,00× | -8,79 | ruído |
| T40I10D1M | 0.005 | 735,14 | 742,61 | 0,99× | 7,47 | pior |
| T40I10D1M | 0.01 | 352,07 | 343,94 | 1,02× | -8,13 | melhor |
| kosarak | 0.00085 | 351,31 | 350,16 | 1,00× | -1,15 | ruído |
| kosarak | 0.001 | 64,16 | 63,93 | 1,00× | -0,23 | ruído |
| kosarak | 0.002 | 39,65 | 39,86 | 0,99× | 0,20 | ruído |
| kosarak_x2 | 0.00085 | 379,52 | 376,91 | 1,01× | -2,61 | ruído |
| kosarak_x2 | 0.001 | 87,90 | 87,73 | 1,00× | -0,17 | ruído |
| kosarak_x2 | 0.002 | 62,43 | 62,83 | 0,99× | 0,41 | ruído |
| kosarak_x4 | 0.00085 | 421,29 | 416,62 | 1,01× | -4,67 | melhor |
| kosarak_x4 | 0.001 | 130,12 | 128,47 | 1,01× | -1,65 | ruído |
| kosarak_x4 | 0.002 | 103,26 | 102,68 | 1,01× | -0,58 | ruído |
| kosarak_x8 | 0.00085 | 506,32 | 498,50 | 1,02× | -7,82 | melhor |
| kosarak_x8 | 0.001 | 213,63 | 213,47 | 1,00× | -0,16 | ruído |
| kosarak_x8 | 0.002 | 183,97 | 182,13 | 1,01× | -1,84 | ruído |
| webdocs | 0.08 | 2.204,68 | 2.232,32 | 0,99× | 27,64 | ruído |
| webdocs | 0.1 | 1.107,21 | 1.122,75 | 0,99× | 15,54 | ruído |
| webdocs | 0.2 | 422,74 | 399,14 | 1,06× | -23,61 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,06×); soma 10.699,0 → 10.696,4 ms; 3 melhores, 1 piores, 17 dentro do ruído.

