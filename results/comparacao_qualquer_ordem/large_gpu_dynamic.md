Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/any_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 39,50 | 1,22 | 32,44× | -38,28 | melhor |
| T10I4D10M | 0.0002 | 11,28 | 0,41 | 27,35× | -10,87 | melhor |
| T10I4D10M | 0.001 | 3,65 | 0,23 | 15,88× | -3,42 | melhor |
| T40I10D1M | 0.0025 | 1.626,62 | 36,00 | 45,18× | -1.590,62 | melhor |
| T40I10D1M | 0.005 | 384,13 | 8,66 | 44,38× | -375,47 | melhor |
| T40I10D1M | 0.01 | 3,36 | 0,16 | 21,22× | -3,20 | melhor |
| kosarak | 0.00085 | 2.365,65 | 44,77 | 52,84× | -2.320,88 | melhor |
| kosarak | 0.001 | 185,85 | 4,28 | 43,41× | -181,57 | melhor |
| kosarak | 0.002 | 6,99 | 0,27 | 25,90× | -6,72 | melhor |
| kosarak_x2 | 0.00085 | 2.365,54 | 45,98 | 51,44× | -2.319,56 | melhor |
| kosarak_x2 | 0.001 | 185,44 | 4,34 | 42,72× | -181,10 | melhor |
| kosarak_x2 | 0.002 | 6,74 | 0,27 | 25,07× | -6,47 | melhor |
| kosarak_x4 | 0.00085 | 2.367,84 | 45,63 | 51,89× | -2.322,21 | melhor |
| kosarak_x4 | 0.001 | 186,46 | 4,63 | 40,23× | -181,82 | melhor |
| kosarak_x4 | 0.002 | 6,76 | 0,26 | 26,17× | -6,50 | melhor |
| kosarak_x8 | 0.00085 | 2.373,84 | 46,70 | 50,83× | -2.327,14 | melhor |
| kosarak_x8 | 0.001 | 185,18 | 4,23 | 43,80× | -180,95 | melhor |
| kosarak_x8 | 0.002 | 6,23 | 0,26 | 24,22× | -5,97 | melhor |
| webdocs | 0.08 | 340,43 | 7,37 | 46,17× | -333,05 | melhor |
| webdocs | 0.1 | 38,63 | 1,00 | 38,74× | -37,63 | melhor |
| webdocs | 0.2 | 1,73 | 0,19 | 9,18× | -1,54 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 33,32× (mín. 9,18×, máx. 52,84×); soma 12.691,8 → 256,9 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 51,73 | 21,61 | 2,39× | -30,12 | melhor |
| T10I4D10M | 0.0002 | 26,18 | 9,30 | 2,81× | -16,87 | melhor |
| T10I4D10M | 0.001 | 0,36 | 0,13 | 2,86× | -0,23 | melhor |
| T40I10D1M | 0.0025 | 278,89 | 61,80 | 4,51× | -217,09 | melhor |
| T40I10D1M | 0.005 | 101,27 | 25,83 | 3,92× | -75,44 | melhor |
| T40I10D1M | 0.01 | 18,00 | 6,11 | 2,94× | -11,89 | melhor |
| kosarak | 0.00085 | 120,16 | 28,02 | 4,29× | -92,14 | melhor |
| kosarak | 0.001 | 13,14 | 12,66 | 1,04× | -0,48 | ruído |
| kosarak | 0.002 | 0,65 | 0,41 | 1,57× | -0,24 | melhor |
| kosarak_x2 | 0.00085 | 117,23 | 29,25 | 4,01× | -87,98 | melhor |
| kosarak_x2 | 0.001 | 13,26 | 12,79 | 1,04× | -0,48 | ruído |
| kosarak_x2 | 0.002 | 0,67 | 0,56 | 1,19× | -0,11 | melhor |
| kosarak_x4 | 0.00085 | 118,01 | 29,29 | 4,03× | -88,73 | melhor |
| kosarak_x4 | 0.001 | 13,00 | 12,34 | 1,05× | -0,66 | ruído |
| kosarak_x4 | 0.002 | 0,58 | 0,44 | 1,31× | -0,14 | melhor |
| kosarak_x8 | 0.00085 | 116,13 | 29,33 | 3,96× | -86,79 | melhor |
| kosarak_x8 | 0.001 | 12,38 | 12,53 | 0,99× | 0,16 | ruído |
| kosarak_x8 | 0.002 | 0,42 | 0,17 | 2,44× | -0,25 | melhor |
| webdocs | 0.08 | 190,99 | 69,56 | 2,75× | -121,43 | melhor |
| webdocs | 0.1 | 53,64 | 22,47 | 2,39× | -31,17 | melhor |
| webdocs | 0.2 | 5,11 | 1,67 | 3,05× | -3,44 | melhor |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 2,29× (mín. 0,99×, máx. 4,51×); soma 1.251,8 → 386,3 ms; 17 melhores, 0 piores, 4 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.859,52 | 2.782,01 | 1,03× | -77,51 | melhor |
| T10I4D10M | 0.0002 | 1.378,29 | 1.373,38 | 1,00× | -4,91 | ruído |
| T10I4D10M | 0.001 | 457,29 | 457,31 | 1,00× | 0,03 | ruído |
| T40I10D1M | 0.0025 | 6.151,83 | 4.327,23 | 1,42× | -1.824,59 | melhor |
| T40I10D1M | 0.005 | 2.512,35 | 2.059,58 | 1,22× | -452,77 | melhor |
| T40I10D1M | 0.01 | 724,36 | 703,46 | 1,03× | -20,90 | melhor |
| kosarak | 0.00085 | 2.806,53 | 393,75 | 7,13× | -2.412,78 | melhor |
| kosarak | 0.001 | 256,27 | 74,77 | 3,43× | -181,50 | melhor |
| kosarak | 0.002 | 52,92 | 45,52 | 1,16× | -7,40 | melhor |
| kosarak_x2 | 0.00085 | 2.832,23 | 423,43 | 6,69× | -2.408,80 | melhor |
| kosarak_x2 | 0.001 | 287,04 | 104,04 | 2,76× | -183,00 | melhor |
| kosarak_x2 | 0.002 | 80,84 | 72,90 | 1,11× | -7,95 | melhor |
| kosarak_x4 | 0.00085 | 2.896,12 | 484,20 | 5,98× | -2.411,91 | melhor |
| kosarak_x4 | 0.001 | 343,74 | 162,86 | 2,11× | -180,88 | melhor |
| kosarak_x4 | 0.002 | 137,11 | 129,83 | 1,06× | -7,28 | melhor |
| kosarak_x8 | 0.00085 | 3.017,80 | 601,22 | 5,02× | -2.416,58 | melhor |
| kosarak_x8 | 0.001 | 459,07 | 278,75 | 1,65× | -180,32 | melhor |
| kosarak_x8 | 0.002 | 249,87 | 243,34 | 1,03× | -6,54 | melhor |
| webdocs | 0.08 | 12.957,65 | 12.197,92 | 1,06× | -759,74 | melhor |
| webdocs | 0.1 | 4.422,36 | 4.334,30 | 1,02× | -88,06 | ruído |
| webdocs | 0.2 | 813,71 | 805,04 | 1,01× | -8,68 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,75× (mín. 1,00×, máx. 7,13×); soma 45.696,9 → 32.054,8 ms; 17 melhores, 0 piores, 4 dentro do ruído.

