Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/e3_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 191,50 | 144,85 | 1,32× | -46,65 | melhor |
| T10I4D10M | 0.0002 | 195,62 | 146,65 | 1,33× | -48,97 | melhor |
| T10I4D10M | 0.001 | 194,25 | 137,53 | 1,41× | -56,72 | melhor |
| T40I10D1M | 0.0025 | 64,00 | 49,72 | 1,29× | -14,28 | melhor |
| T40I10D1M | 0.005 | 62,67 | 50,36 | 1,24× | -12,31 | melhor |
| T40I10D1M | 0.01 | 63,28 | 52,22 | 1,21× | -11,06 | melhor |
| kosarak | 0.00085 | 21,42 | 17,23 | 1,24× | -4,18 | melhor |
| kosarak | 0.001 | 21,45 | 16,43 | 1,31× | -5,02 | melhor |
| kosarak | 0.002 | 21,07 | 16,21 | 1,30× | -4,86 | melhor |
| kosarak_x2 | 0.00085 | 41,16 | 33,05 | 1,25× | -8,11 | melhor |
| kosarak_x2 | 0.001 | 39,95 | 33,28 | 1,20× | -6,67 | melhor |
| kosarak_x2 | 0.002 | 41,45 | 32,98 | 1,26× | -8,47 | melhor |
| kosarak_x4 | 0.00085 | 81,14 | 64,88 | 1,25× | -16,26 | melhor |
| kosarak_x4 | 0.001 | 80,20 | 65,13 | 1,23× | -15,06 | melhor |
| kosarak_x4 | 0.002 | 81,43 | 65,27 | 1,25× | -16,16 | melhor |
| kosarak_x8 | 0.00085 | 163,33 | 129,07 | 1,27× | -34,26 | melhor |
| kosarak_x8 | 0.001 | 158,90 | 127,12 | 1,25× | -31,78 | melhor |
| kosarak_x8 | 0.002 | 163,35 | 128,02 | 1,28× | -35,33 | melhor |
| webdocs | 0.08 | 384,32 | 325,66 | 1,18× | -58,66 | melhor |
| webdocs | 0.1 | 386,74 | 329,33 | 1,17× | -57,41 | melhor |
| webdocs | 0.2 | 397,56 | 327,57 | 1,21× | -69,98 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 1,26× (mín. 1,17×, máx. 1,41×); soma 2.854,8 → 2.292,6 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 22,70 | 2,11 | 10,74× | -20,58 | melhor |
| T10I4D10M | 0.0002 | 22,59 | 2,16 | 10,47× | -20,43 | melhor |
| T10I4D10M | 0.001 | 22,60 | 2,12 | 10,67× | -20,48 | melhor |
| T40I10D1M | 0.0025 | 8,19 | 0,88 | 9,29× | -7,30 | melhor |
| T40I10D1M | 0.005 | 8,33 | 0,87 | 9,58× | -7,46 | melhor |
| T40I10D1M | 0.01 | 8,17 | 0,88 | 9,24× | -7,29 | melhor |
| kosarak | 0.00085 | 1,91 | 0,30 | 6,29× | -1,61 | melhor |
| kosarak | 0.001 | 1,94 | 0,31 | 6,35× | -1,64 | melhor |
| kosarak | 0.002 | 1,90 | 0,32 | 6,01× | -1,58 | melhor |
| kosarak_x2 | 0.00085 | 3,78 | 0,49 | 7,73× | -3,29 | melhor |
| kosarak_x2 | 0.001 | 3,77 | 0,49 | 7,77× | -3,28 | melhor |
| kosarak_x2 | 0.002 | 3,81 | 0,50 | 7,64× | -3,31 | melhor |
| kosarak_x4 | 0.00085 | 7,30 | 0,80 | 9,14× | -6,50 | melhor |
| kosarak_x4 | 0.001 | 7,34 | 0,79 | 9,29× | -6,55 | melhor |
| kosarak_x4 | 0.002 | 7,32 | 0,81 | 9,04× | -6,51 | melhor |
| kosarak_x8 | 0.00085 | 14,86 | 1,50 | 9,89× | -13,35 | melhor |
| kosarak_x8 | 0.001 | 14,78 | 1,47 | 10,03× | -13,30 | melhor |
| kosarak_x8 | 0.002 | 14,74 | 1,48 | 9,99× | -13,27 | melhor |
| webdocs | 0.08 | 60,84 | 5,30 | 11,47× | -55,53 | melhor |
| webdocs | 0.1 | 61,06 | 5,33 | 11,46× | -55,73 | melhor |
| webdocs | 0.2 | 61,59 | 5,32 | 11,58× | -56,27 | melhor |

**Resumo (transferencia_h2d):** 21 configurações; média geométrica da razão 9,06× (mín. 6,01×, máx. 11,58×); soma 359,5 → 34,2 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 0,53 | 1,03 | 0,52× | 0,50 | pior |
| T10I4D10M | 0.0002 | 0,53 | 1,03 | 0,52× | 0,50 | pior |
| T10I4D10M | 0.001 | 0,53 | 1,03 | 0,51× | 0,50 | pior |
| T40I10D1M | 0.0025 | 0,22 | 0,43 | 0,51× | 0,21 | pior |
| T40I10D1M | 0.005 | 0,22 | 0,43 | 0,51× | 0,21 | pior |
| T40I10D1M | 0.01 | 0,21 | 0,43 | 0,49× | 0,22 | pior |
| kosarak | 0.00085 | 0,10 | 0,15 | 0,70× | 0,04 | pior |
| kosarak | 0.001 | 0,12 | 0,15 | 0,78× | 0,03 | pior |
| kosarak | 0.002 | 0,12 | 0,15 | 0,77× | 0,03 | pior |
| kosarak_x2 | 0.00085 | 0,18 | 0,28 | 0,65× | 0,10 | pior |
| kosarak_x2 | 0.001 | 0,18 | 0,28 | 0,64× | 0,10 | pior |
| kosarak_x2 | 0.002 | 0,18 | 0,28 | 0,64× | 0,10 | pior |
| kosarak_x4 | 0.00085 | 0,67 | 0,86 | 0,78× | 0,19 | pior |
| kosarak_x4 | 0.001 | 0,67 | 0,86 | 0,78× | 0,19 | pior |
| kosarak_x4 | 0.002 | 0,69 | 0,88 | 0,78× | 0,19 | pior |
| kosarak_x8 | 0.00085 | 1,32 | 1,65 | 0,80× | 0,33 | pior |
| kosarak_x8 | 0.001 | 1,32 | 1,65 | 0,80× | 0,33 | pior |
| kosarak_x8 | 0.002 | 1,32 | 1,65 | 0,80× | 0,33 | pior |
| webdocs | 0.08 | 12,47 | 10,99 | 1,13× | -1,48 | melhor |
| webdocs | 0.1 | 12,40 | 10,98 | 1,13× | -1,41 | melhor |
| webdocs | 0.2 | 12,32 | 10,98 | 1,12× | -1,33 | melhor |

**Resumo (contagem):** 21 configurações; média geométrica da razão 0,71× (mín. 0,49×, máx. 1,13×); soma 46,3 → 46,2 ms; 3 melhores, 18 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 25,26 | 24,11 | 1,05× | -1,15 | melhor |
| T10I4D10M | 0.0002 | 13,38 | 13,59 | 0,98× | 0,21 | pior |
| T10I4D10M | 0.001 | 1,11 | 1,05 | 1,05× | -0,06 | melhor |
| T40I10D1M | 0.0025 | 79,74 | 63,94 | 1,25× | -15,79 | melhor |
| T40I10D1M | 0.005 | 35,03 | 31,05 | 1,13× | -3,98 | melhor |
| T40I10D1M | 0.01 | 9,05 | 9,42 | 0,96× | 0,37 | ruído |
| kosarak | 0.00085 | 56,54 | 35,16 | 1,61× | -21,38 | melhor |
| kosarak | 0.001 | 15,17 | 3,87 | 3,92× | -11,30 | melhor |
| kosarak | 0.002 | 1,28 | 1,11 | 1,16× | -0,17 | melhor |
| kosarak_x2 | 0.00085 | 57,47 | 35,48 | 1,62× | -21,99 | melhor |
| kosarak_x2 | 0.001 | 15,32 | 3,77 | 4,06× | -11,55 | melhor |
| kosarak_x2 | 0.002 | 1,45 | 1,11 | 1,30× | -0,33 | melhor |
| kosarak_x4 | 0.00085 | 57,66 | 35,61 | 1,62× | -22,05 | melhor |
| kosarak_x4 | 0.001 | 15,71 | 3,81 | 4,12× | -11,90 | melhor |
| kosarak_x4 | 0.002 | 1,22 | 1,13 | 1,08× | -0,09 | melhor |
| kosarak_x8 | 0.00085 | 57,60 | 35,52 | 1,62× | -22,08 | melhor |
| kosarak_x8 | 0.001 | 15,34 | 3,74 | 4,10× | -11,61 | melhor |
| kosarak_x8 | 0.002 | 1,19 | 1,09 | 1,09× | -0,10 | melhor |
| webdocs | 0.08 | 66,23 | 62,39 | 1,06× | -3,84 | melhor |
| webdocs | 0.1 | 25,79 | 23,76 | 1,09× | -2,04 | melhor |
| webdocs | 0.2 | 0,60 | 0,58 | 1,02× | -0,01 | ruído |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 1,51× (mín. 0,96×, máx. 4,12×); soma 552,1 → 391,3 ms; 18 melhores, 1 piores, 2 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2,51 | 4,08 | 0,61× | 1,57 | pior |
| T10I4D10M | 0.0002 | 1,72 | 1,47 | 1,17× | -0,25 | melhor |
| T10I4D10M | 0.001 | 0,89 | 0,72 | 1,24× | -0,17 | melhor |
| T40I10D1M | 0.0025 | 35,92 | 51,69 | 0,69× | 15,77 | pior |
| T40I10D1M | 0.005 | 9,32 | 19,29 | 0,48× | 9,97 | pior |
| T40I10D1M | 0.01 | 1,42 | 0,52 | 2,73× | -0,90 | melhor |
| kosarak | 0.00085 | 48,26 | 68,86 | 0,70× | 20,60 | pior |
| kosarak | 0.001 | 5,93 | 14,12 | 0,42× | 8,19 | pior |
| kosarak | 0.002 | 1,82 | 1,24 | 1,47× | -0,59 | melhor |
| kosarak_x2 | 0.00085 | 49,37 | 69,99 | 0,71× | 20,62 | pior |
| kosarak_x2 | 0.001 | 5,89 | 14,23 | 0,41× | 8,34 | pior |
| kosarak_x2 | 0.002 | 1,83 | 1,19 | 1,54× | -0,64 | melhor |
| kosarak_x4 | 0.00085 | 48,26 | 68,45 | 0,71× | 20,19 | pior |
| kosarak_x4 | 0.001 | 5,62 | 13,50 | 0,42× | 7,88 | pior |
| kosarak_x4 | 0.002 | 1,62 | 0,86 | 1,87× | -0,75 | melhor |
| kosarak_x8 | 0.00085 | 47,57 | 69,40 | 0,69× | 21,83 | pior |
| kosarak_x8 | 0.001 | 4,91 | 12,86 | 0,38× | 7,95 | pior |
| kosarak_x8 | 0.002 | 1,09 | 1,13 | 0,96× | 0,04 | ruído |
| webdocs | 0.08 | 9,04 | 17,90 | 0,51× | 8,86 | pior |
| webdocs | 0.1 | 2,67 | 4,93 | 0,54× | 2,26 | pior |
| webdocs | 0.2 | 1,61 | 0,17 | 9,47× | -1,44 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 0,87× (mín. 0,38×, máx. 9,47×); soma 287,2 → 436,6 ms; 7 melhores, 13 piores, 1 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.983,35 | 2.911,66 | 1,02× | -71,69 | melhor |
| T10I4D10M | 0.0002 | 1.353,81 | 1.289,36 | 1,05× | -64,45 | melhor |
| T10I4D10M | 0.001 | 454,36 | 376,16 | 1,21× | -78,20 | melhor |
| T40I10D1M | 0.0025 | 8.916,68 | 8.980,74 | 0,99× | 64,06 | ruído |
| T40I10D1M | 0.005 | 2.718,48 | 2.705,37 | 1,00× | -13,11 | melhor |
| T40I10D1M | 0.01 | 689,54 | 715,12 | 0,96× | 25,58 | ruído |
| kosarak | 0.00085 | 9.558,66 | 9.643,06 | 0,99× | 84,40 | ruído |
| kosarak | 0.001 | 572,37 | 563,12 | 1,02× | -9,26 | melhor |
| kosarak | 0.002 | 71,13 | 63,70 | 1,12× | -7,43 | melhor |
| kosarak_x2 | 0.00085 | 9.546,60 | 9.561,72 | 1,00× | 15,12 | ruído |
| kosarak_x2 | 0.001 | 601,84 | 588,00 | 1,02× | -13,84 | melhor |
| kosarak_x2 | 0.002 | 99,12 | 87,68 | 1,13× | -11,44 | melhor |
| kosarak_x4 | 0.00085 | 9.626,33 | 9.612,01 | 1,00× | -14,32 | ruído |
| kosarak_x4 | 0.001 | 657,22 | 634,92 | 1,04× | -22,30 | melhor |
| kosarak_x4 | 0.002 | 158,85 | 135,47 | 1,17× | -23,38 | melhor |
| kosarak_x8 | 0.00085 | 9.770,08 | 9.703,14 | 1,01× | -66,94 | ruído |
| kosarak_x8 | 0.001 | 774,14 | 722,95 | 1,07× | -51,19 | melhor |
| kosarak_x8 | 0.002 | 268,79 | 221,38 | 1,21× | -47,42 | melhor |
| webdocs | 0.08 | 11.874,93 | 11.730,73 | 1,01× | -144,20 | melhor |
| webdocs | 0.1 | 4.251,99 | 4.139,12 | 1,03× | -112,87 | melhor |
| webdocs | 0.2 | 652,99 | 523,83 | 1,25× | -129,15 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,06× (mín. 0,96×, máx. 1,25×); soma 75.601,3 → 74.909,2 ms; 15 melhores, 0 piores, 6 dentro do ruído.

