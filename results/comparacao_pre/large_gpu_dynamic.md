Comparação `results/pre_pre/large/raw.csv` (gpu_dynamic) → `results/large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 435,34 | 432,18 | 1,01× | -3,16 | ruído |
| T10I4D10M | 0.0002 | 310,72 | 307,40 | 1,01× | -3,32 | melhor |
| T10I4D10M | 0.001 | 143,60 | 142,14 | 1,01× | -1,46 | ruído |
| T40I10D1M | 0.0025 | 1.644,23 | 1.641,92 | 1,00× | -2,31 | ruído |
| T40I10D1M | 0.005 | 640,68 | 633,82 | 1,01× | -6,86 | ruído |
| T40I10D1M | 0.01 | 277,21 | 271,42 | 1,02× | -5,79 | melhor |
| kosarak | 0.00085 | 226,84 | 227,29 | 1,00× | 0,44 | ruído |
| kosarak | 0.001 | 28,31 | 28,03 | 1,01× | -0,28 | ruído |
| kosarak | 0.002 | 14,61 | 14,22 | 1,03× | -0,38 | ruído |
| kosarak_x2 | 0.00085 | 229,21 | 227,75 | 1,01× | -1,46 | ruído |
| kosarak_x2 | 0.001 | 28,12 | 28,09 | 1,00× | -0,03 | ruído |
| kosarak_x2 | 0.002 | 14,53 | 14,25 | 1,02× | -0,28 | ruído |
| kosarak_x4 | 0.00085 | 227,13 | 230,50 | 0,99× | 3,37 | ruído |
| kosarak_x4 | 0.001 | 27,60 | 27,77 | 0,99× | 0,17 | ruído |
| kosarak_x4 | 0.002 | 14,29 | 14,72 | 0,97× | 0,43 | ruído |
| kosarak_x8 | 0.00085 | 225,46 | 227,48 | 0,99× | 2,01 | ruído |
| kosarak_x8 | 0.001 | 27,18 | 27,18 | 1,00× | 0,00 | ruído |
| kosarak_x8 | 0.002 | 13,88 | 14,07 | 0,99× | 0,19 | ruído |
| webdocs | 0.08 | 1.783,63 | 1.766,24 | 1,01× | -17,39 | ruído |
| webdocs | 0.1 | 705,51 | 685,17 | 1,03× | -20,34 | ruído |
| webdocs | 0.2 | 44,48 | 43,80 | 1,02× | -0,68 | melhor |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,03×); soma 7.062,6 → 7.005,4 ms; 3 melhores, 0 piores, 18 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 495,26 | 492,03 | 1,01× | -3,23 | ruído |
| T10I4D10M | 0.0002 | 370,60 | 367,30 | 1,01× | -3,29 | melhor |
| T10I4D10M | 0.001 | 203,36 | 201,89 | 1,01× | -1,47 | ruído |
| T40I10D1M | 0.0025 | 1.670,16 | 1.667,82 | 1,00× | -2,34 | ruído |
| T40I10D1M | 0.005 | 666,37 | 659,53 | 1,01× | -6,85 | ruído |
| T40I10D1M | 0.01 | 302,32 | 296,51 | 1,02× | -5,81 | melhor |
| kosarak | 0.00085 | 232,47 | 232,92 | 1,00× | 0,45 | ruído |
| kosarak | 0.001 | 33,85 | 33,57 | 1,01× | -0,29 | ruído |
| kosarak | 0.002 | 19,25 | 18,86 | 1,02× | -0,39 | ruído |
| kosarak_x2 | 0.00085 | 242,59 | 241,14 | 1,01× | -1,45 | ruído |
| kosarak_x2 | 0.001 | 40,98 | 40,93 | 1,00× | -0,05 | ruído |
| kosarak_x2 | 0.002 | 25,25 | 24,95 | 1,01× | -0,30 | ruído |
| kosarak_x4 | 0.00085 | 250,94 | 254,34 | 0,99× | 3,39 | ruído |
| kosarak_x4 | 0.001 | 50,45 | 50,65 | 1,00× | 0,20 | ruído |
| kosarak_x4 | 0.002 | 33,18 | 33,64 | 0,99× | 0,45 | ruído |
| kosarak_x8 | 0.00085 | 271,21 | 273,21 | 0,99× | 2,00 | ruído |
| kosarak_x8 | 0.001 | 71,36 | 71,35 | 1,00× | -0,01 | ruído |
| kosarak_x8 | 0.002 | 48,96 | 49,18 | 1,00× | 0,22 | ruído |
| webdocs | 0.08 | 1.879,88 | 1.862,39 | 1,01× | -17,49 | ruído |
| webdocs | 0.1 | 785,84 | 765,49 | 1,03× | -20,35 | ruído |
| webdocs | 0.2 | 84,78 | 84,09 | 1,01× | -0,69 | melhor |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,03×); soma 7.779,1 → 7.721,8 ms; 3 melhores, 0 piores, 18 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 666,77 | 651,56 | 1,02× | -15,21 | melhor |
| T10I4D10M | 0.0002 | 522,31 | 518,55 | 1,01× | -3,77 | ruído |
| T10I4D10M | 0.001 | 355,60 | 342,50 | 1,04× | -13,10 | ruído |
| T40I10D1M | 0.0025 | 1.819,69 | 1.820,98 | 1,00× | 1,29 | ruído |
| T40I10D1M | 0.005 | 742,69 | 735,14 | 1,01× | -7,55 | ruído |
| T40I10D1M | 0.01 | 356,19 | 352,07 | 1,01× | -4,12 | melhor |
| kosarak | 0.00085 | 350,67 | 351,31 | 1,00× | 0,64 | ruído |
| kosarak | 0.001 | 64,98 | 64,16 | 1,01× | -0,83 | ruído |
| kosarak | 0.002 | 39,97 | 39,65 | 1,01× | -0,32 | ruído |
| kosarak_x2 | 0.00085 | 379,30 | 379,52 | 1,00× | 0,22 | ruído |
| kosarak_x2 | 0.001 | 88,41 | 87,90 | 1,01× | -0,52 | ruído |
| kosarak_x2 | 0.002 | 62,85 | 62,43 | 1,01× | -0,43 | ruído |
| kosarak_x4 | 0.00085 | 420,68 | 421,29 | 1,00× | 0,62 | ruído |
| kosarak_x4 | 0.001 | 129,92 | 130,12 | 1,00× | 0,20 | ruído |
| kosarak_x4 | 0.002 | 102,78 | 103,26 | 1,00× | 0,48 | ruído |
| kosarak_x8 | 0.00085 | 504,77 | 506,32 | 1,00× | 1,55 | ruído |
| kosarak_x8 | 0.001 | 217,90 | 213,63 | 1,02× | -4,28 | ruído |
| kosarak_x8 | 0.002 | 184,04 | 183,97 | 1,00× | -0,07 | ruído |
| webdocs | 0.08 | 2.239,65 | 2.204,68 | 1,02× | -34,97 | ruído |
| webdocs | 0.1 | 1.128,57 | 1.107,21 | 1,02× | -21,37 | ruído |
| webdocs | 0.2 | 429,83 | 422,74 | 1,02× | -7,09 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,01× (mín. 1,00×, máx. 1,04×); soma 10.807,6 → 10.699,0 ms; 2 melhores, 0 piores, 19 dentro do ruído.

