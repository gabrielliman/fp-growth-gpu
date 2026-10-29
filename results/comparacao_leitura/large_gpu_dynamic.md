Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/read_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 836,64 | 200,82 | 4,17× | -635,83 | melhor |
| T10I4D10M | 0.0002 | 817,14 | 189,02 | 4,32× | -628,12 | melhor |
| T10I4D10M | 0.001 | 828,19 | 194,47 | 4,26× | -633,72 | melhor |
| T40I10D1M | 0.0025 | 327,36 | 64,33 | 5,09× | -263,02 | melhor |
| T40I10D1M | 0.005 | 326,38 | 66,15 | 4,93× | -260,24 | melhor |
| T40I10D1M | 0.01 | 322,48 | 62,31 | 5,18× | -260,17 | melhor |
| kosarak | 0.00085 | 152,52 | 21,83 | 6,99× | -130,70 | melhor |
| kosarak | 0.001 | 151,18 | 21,41 | 7,06× | -129,77 | melhor |
| kosarak | 0.002 | 152,63 | 21,67 | 7,04× | -130,97 | melhor |
| kosarak_x2 | 0.00085 | 304,33 | 41,13 | 7,40× | -263,20 | melhor |
| kosarak_x2 | 0.001 | 303,48 | 41,32 | 7,35× | -262,17 | melhor |
| kosarak_x2 | 0.002 | 302,34 | 41,02 | 7,37× | -261,33 | melhor |
| kosarak_x4 | 0.00085 | 605,64 | 82,01 | 7,39× | -523,64 | melhor |
| kosarak_x4 | 0.001 | 602,10 | 78,91 | 7,63× | -523,18 | melhor |
| kosarak_x4 | 0.002 | 603,61 | 81,35 | 7,42× | -522,26 | melhor |
| kosarak_x8 | 0.00085 | 1.210,91 | 162,02 | 7,47× | -1.048,89 | melhor |
| kosarak_x8 | 0.001 | 1.211,49 | 161,31 | 7,51× | -1.050,19 | melhor |
| kosarak_x8 | 0.002 | 1.208,77 | 162,74 | 7,43× | -1.046,03 | melhor |
| webdocs | 0.08 | 2.894,90 | 413,22 | 7,01× | -2.481,68 | melhor |
| webdocs | 0.1 | 2.863,60 | 411,62 | 6,96× | -2.451,97 | melhor |
| webdocs | 0.2 | 2.856,08 | 422,35 | 6,76× | -2.433,73 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 6,38× (mín. 4,17×, máx. 7,63×); soma 18.881,8 → 2.941,0 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.494,72 | 2.491,84 | 1,00× | -2,88 | ruído |
| T10I4D10M | 0.0002 | 1.100,69 | 1.100,66 | 1,00× | -0,03 | ruído |
| T10I4D10M | 0.001 | 237,22 | 236,76 | 1,00× | -0,46 | ruído |
| T40I10D1M | 0.0025 | 4.081,88 | 4.072,62 | 1,00× | -9,26 | ruído |
| T40I10D1M | 0.005 | 1.898,45 | 1.898,79 | 1,00× | 0,35 | ruído |
| T40I10D1M | 0.01 | 609,12 | 609,61 | 1,00× | 0,49 | ruído |
| kosarak | 0.00085 | 293,90 | 293,66 | 1,00× | -0,24 | ruído |
| kosarak | 0.001 | 33,28 | 33,11 | 1,01× | -0,17 | melhor |
| kosarak | 0.002 | 20,39 | 20,15 | 1,01× | -0,24 | ruído |
| kosarak_x2 | 0.00085 | 301,37 | 302,29 | 1,00× | 0,92 | ruído |
| kosarak_x2 | 0.001 | 40,48 | 40,24 | 1,01× | -0,24 | ruído |
| kosarak_x2 | 0.002 | 26,57 | 27,07 | 0,98× | 0,50 | ruído |
| kosarak_x4 | 0.00085 | 318,20 | 318,44 | 1,00× | 0,24 | ruído |
| kosarak_x4 | 0.001 | 55,38 | 55,28 | 1,00× | -0,10 | ruído |
| kosarak_x4 | 0.002 | 39,88 | 39,54 | 1,01× | -0,34 | ruído |
| kosarak_x8 | 0.00085 | 346,62 | 345,26 | 1,00× | -1,36 | ruído |
| kosarak_x8 | 0.001 | 83,95 | 83,51 | 1,01× | -0,44 | ruído |
| kosarak_x8 | 0.002 | 64,52 | 64,62 | 1,00× | 0,10 | ruído |
| webdocs | 0.08 | 11.482,32 | 11.785,14 | 0,97× | 302,82 | ruído |
| webdocs | 0.1 | 3.791,21 | 3.780,81 | 1,00× | -10,40 | ruído |
| webdocs | 0.2 | 318,19 | 306,74 | 1,04× | -11,45 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,04×); soma 27.638,3 → 27.906,1 ms; 1 melhores, 0 piores, 20 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 3.504,77 | 2.859,52 | 1,23× | -645,26 | melhor |
| T10I4D10M | 0.0002 | 2.012,06 | 1.378,29 | 1,46× | -633,77 | melhor |
| T10I4D10M | 0.001 | 1.093,97 | 457,29 | 2,39× | -636,69 | melhor |
| T40I10D1M | 0.0025 | 6.425,46 | 6.151,83 | 1,04× | -273,63 | melhor |
| T40I10D1M | 0.005 | 2.769,79 | 2.512,35 | 1,10× | -257,44 | melhor |
| T40I10D1M | 0.01 | 984,95 | 724,36 | 1,36× | -260,59 | melhor |
| kosarak | 0.00085 | 2.932,04 | 2.806,53 | 1,04× | -125,50 | melhor |
| kosarak | 0.001 | 385,07 | 256,27 | 1,50× | -128,80 | melhor |
| kosarak | 0.002 | 183,63 | 52,92 | 3,47× | -130,71 | melhor |
| kosarak_x2 | 0.00085 | 3.110,96 | 2.832,23 | 1,10× | -278,74 | melhor |
| kosarak_x2 | 0.001 | 550,87 | 287,04 | 1,92× | -263,83 | melhor |
| kosarak_x2 | 0.002 | 341,87 | 80,84 | 4,23× | -261,03 | melhor |
| kosarak_x4 | 0.00085 | 3.415,69 | 2.896,12 | 1,18× | -519,58 | melhor |
| kosarak_x4 | 0.001 | 864,28 | 343,74 | 2,51× | -520,53 | melhor |
| kosarak_x4 | 0.002 | 659,82 | 137,11 | 4,81× | -522,71 | melhor |
| kosarak_x8 | 0.00085 | 4.048,97 | 3.017,80 | 1,34× | -1.031,18 | melhor |
| kosarak_x8 | 0.001 | 1.508,28 | 459,07 | 3,29× | -1.049,21 | melhor |
| kosarak_x8 | 0.002 | 1.297,09 | 249,87 | 5,19× | -1.047,22 | melhor |
| webdocs | 0.08 | 15.118,24 | 12.957,65 | 1,17× | -2.160,59 | melhor |
| webdocs | 0.1 | 6.897,08 | 4.422,36 | 1,56× | -2.474,72 | melhor |
| webdocs | 0.2 | 3.263,22 | 813,71 | 4,01× | -2.449,51 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,91× (mín. 1,04×, máx. 5,19×); soma 61.368,1 → 45.696,9 ms; 21 melhores, 0 piores, 0 dentro do ruído.

