Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/e3_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 200,68 | 147,77 | 1,36× | -52,92 | melhor |
| T10I4D10M | 0.0002 | 203,39 | 143,68 | 1,42× | -59,72 | melhor |
| T10I4D10M | 0.001 | 186,12 | 143,17 | 1,30× | -42,94 | melhor |
| T40I10D1M | 0.0025 | 63,33 | 53,03 | 1,19× | -10,30 | melhor |
| T40I10D1M | 0.005 | 64,31 | 49,86 | 1,29× | -14,45 | melhor |
| T40I10D1M | 0.01 | 64,28 | 53,57 | 1,20× | -10,70 | melhor |
| kosarak | 0.00085 | 21,62 | 16,72 | 1,29× | -4,90 | melhor |
| kosarak | 0.001 | 21,83 | 16,66 | 1,31× | -5,16 | melhor |
| kosarak | 0.002 | 21,41 | 16,86 | 1,27× | -4,54 | melhor |
| kosarak_x2 | 0.00085 | 40,94 | 32,86 | 1,25× | -8,08 | melhor |
| kosarak_x2 | 0.001 | 40,91 | 33,12 | 1,24× | -7,79 | melhor |
| kosarak_x2 | 0.002 | 41,26 | 32,81 | 1,26× | -8,45 | melhor |
| kosarak_x4 | 0.00085 | 80,84 | 64,93 | 1,25× | -15,91 | melhor |
| kosarak_x4 | 0.001 | 80,76 | 66,33 | 1,22× | -14,43 | melhor |
| kosarak_x4 | 0.002 | 83,05 | 65,00 | 1,28× | -18,05 | melhor |
| kosarak_x8 | 0.00085 | 162,56 | 128,57 | 1,26× | -33,99 | melhor |
| kosarak_x8 | 0.001 | 159,68 | 127,90 | 1,25× | -31,78 | melhor |
| kosarak_x8 | 0.002 | 165,21 | 127,00 | 1,30× | -38,21 | melhor |
| webdocs | 0.08 | 401,51 | 337,01 | 1,19× | -64,50 | melhor |
| webdocs | 0.1 | 385,50 | 336,88 | 1,14× | -48,62 | ruído |
| webdocs | 0.2 | 395,18 | 324,95 | 1,22× | -70,24 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 1,26× (mín. 1,14×, máx. 1,42×); soma 2.884,4 → 2.318,7 ms; 20 melhores, 0 piores, 1 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 22,92 | 2,14 | 10,71× | -20,78 | melhor |
| T10I4D10M | 0.0002 | 22,58 | 2,11 | 10,70× | -20,47 | melhor |
| T10I4D10M | 0.001 | 22,58 | 2,12 | 10,64× | -20,45 | melhor |
| T40I10D1M | 0.0025 | 8,24 | 0,88 | 9,39× | -7,36 | melhor |
| T40I10D1M | 0.005 | 8,21 | 0,89 | 9,24× | -7,32 | melhor |
| T40I10D1M | 0.01 | 8,31 | 0,90 | 9,23× | -7,41 | melhor |
| kosarak | 0.00085 | 1,92 | 0,29 | 6,66× | -1,63 | melhor |
| kosarak | 0.001 | 1,93 | 0,31 | 6,17× | -1,62 | melhor |
| kosarak | 0.002 | 1,90 | 0,29 | 6,59× | -1,61 | melhor |
| kosarak_x2 | 0.00085 | 3,85 | 0,49 | 7,94× | -3,37 | melhor |
| kosarak_x2 | 0.001 | 3,82 | 0,49 | 7,73× | -3,32 | melhor |
| kosarak_x2 | 0.002 | 3,79 | 0,51 | 7,41× | -3,28 | melhor |
| kosarak_x4 | 0.00085 | 7,41 | 0,79 | 9,39× | -6,62 | melhor |
| kosarak_x4 | 0.001 | 7,38 | 0,80 | 9,21× | -6,58 | melhor |
| kosarak_x4 | 0.002 | 7,29 | 0,78 | 9,38× | -6,51 | melhor |
| kosarak_x8 | 0.00085 | 15,06 | 1,48 | 10,19× | -13,58 | melhor |
| kosarak_x8 | 0.001 | 14,79 | 1,46 | 10,10× | -13,32 | melhor |
| kosarak_x8 | 0.002 | 14,92 | 1,49 | 9,99× | -13,42 | melhor |
| webdocs | 0.08 | 60,86 | 5,31 | 11,46× | -55,55 | melhor |
| webdocs | 0.1 | 61,07 | 5,34 | 11,44× | -55,74 | melhor |
| webdocs | 0.2 | 61,55 | 5,32 | 11,58× | -56,24 | melhor |

**Resumo (transferencia_h2d):** 21 configurações; média geométrica da razão 9,14× (mín. 6,17×, máx. 11,58×); soma 360,4 → 34,2 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 0,53 | 1,03 | 0,52× | 0,50 | pior |
| T10I4D10M | 0.0002 | 0,53 | 1,03 | 0,52× | 0,50 | pior |
| T10I4D10M | 0.001 | 0,53 | 1,03 | 0,51× | 0,50 | pior |
| T40I10D1M | 0.0025 | 0,22 | 0,43 | 0,52× | 0,21 | pior |
| T40I10D1M | 0.005 | 0,21 | 0,43 | 0,50× | 0,22 | pior |
| T40I10D1M | 0.01 | 0,22 | 0,43 | 0,51× | 0,21 | pior |
| kosarak | 0.00085 | 0,11 | 0,15 | 0,77× | 0,03 | pior |
| kosarak | 0.001 | 0,11 | 0,15 | 0,72× | 0,04 | pior |
| kosarak | 0.002 | 0,12 | 0,15 | 0,78× | 0,03 | pior |
| kosarak_x2 | 0.00085 | 0,18 | 0,28 | 0,65× | 0,10 | pior |
| kosarak_x2 | 0.001 | 0,18 | 0,28 | 0,64× | 0,10 | pior |
| kosarak_x2 | 0.002 | 0,18 | 0,28 | 0,65× | 0,10 | pior |
| kosarak_x4 | 0.00085 | 0,67 | 0,86 | 0,77× | 0,20 | pior |
| kosarak_x4 | 0.001 | 0,68 | 0,86 | 0,79× | 0,18 | pior |
| kosarak_x4 | 0.002 | 0,68 | 0,86 | 0,78× | 0,19 | pior |
| kosarak_x8 | 0.00085 | 1,32 | 1,65 | 0,80× | 0,33 | pior |
| kosarak_x8 | 0.001 | 1,32 | 1,65 | 0,80× | 0,33 | pior |
| kosarak_x8 | 0.002 | 1,32 | 1,65 | 0,80× | 0,33 | pior |
| webdocs | 0.08 | 12,47 | 10,99 | 1,14× | -1,48 | melhor |
| webdocs | 0.1 | 12,40 | 11,05 | 1,12× | -1,35 | melhor |
| webdocs | 0.2 | 12,31 | 10,99 | 1,12× | -1,32 | melhor |

**Resumo (contagem):** 21 configurações; média geométrica da razão 0,71× (mín. 0,50×, máx. 1,14×); soma 46,3 → 46,2 ms; 3 melhores, 18 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 24,46 | 24,40 | 1,00× | -0,06 | ruído |
| T10I4D10M | 0.0002 | 13,63 | 13,42 | 1,02× | -0,21 | ruído |
| T10I4D10M | 0.001 | 1,12 | 1,07 | 1,05× | -0,05 | melhor |
| T40I10D1M | 0.0025 | 80,34 | 64,14 | 1,25× | -16,20 | melhor |
| T40I10D1M | 0.005 | 35,33 | 31,45 | 1,12× | -3,88 | melhor |
| T40I10D1M | 0.01 | 9,15 | 9,13 | 1,00× | -0,02 | ruído |
| kosarak | 0.00085 | 57,15 | 35,86 | 1,59× | -21,30 | melhor |
| kosarak | 0.001 | 15,72 | 3,81 | 4,13× | -11,92 | melhor |
| kosarak | 0.002 | 1,41 | 1,09 | 1,29× | -0,32 | melhor |
| kosarak_x2 | 0.00085 | 58,30 | 36,17 | 1,61× | -22,13 | melhor |
| kosarak_x2 | 0.001 | 15,84 | 3,78 | 4,19× | -12,06 | melhor |
| kosarak_x2 | 0.002 | 1,57 | 1,10 | 1,43× | -0,47 | melhor |
| kosarak_x4 | 0.00085 | 59,26 | 36,30 | 1,63× | -22,96 | melhor |
| kosarak_x4 | 0.001 | 15,50 | 3,78 | 4,10× | -11,72 | melhor |
| kosarak_x4 | 0.002 | 1,43 | 1,09 | 1,31× | -0,34 | melhor |
| kosarak_x8 | 0.00085 | 58,66 | 36,23 | 1,62× | -22,43 | melhor |
| kosarak_x8 | 0.001 | 15,60 | 3,78 | 4,12× | -11,81 | melhor |
| kosarak_x8 | 0.002 | 1,18 | 1,08 | 1,09× | -0,09 | melhor |
| webdocs | 0.08 | 66,23 | 63,35 | 1,05× | -2,89 | melhor |
| webdocs | 0.1 | 25,99 | 23,90 | 1,09× | -2,10 | melhor |
| webdocs | 0.2 | 3,06 | 3,08 | 1,00× | 0,01 | ruído |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 1,54× (mín. 1,00×, máx. 4,19×); soma 560,9 → 398,0 ms; 17 melhores, 0 piores, 4 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2,38 | 3,17 | 0,75× | 0,79 | pior |
| T10I4D10M | 0.0002 | 1,14 | 1,38 | 0,82× | 0,24 | pior |
| T10I4D10M | 0.001 | 1,14 | 0,78 | 1,46× | -0,36 | melhor |
| T40I10D1M | 0.0025 | 35,98 | 52,07 | 0,69× | 16,09 | pior |
| T40I10D1M | 0.005 | 8,98 | 17,32 | 0,52× | 8,34 | pior |
| T40I10D1M | 0.01 | 0,90 | 0,45 | 1,99× | -0,45 | melhor |
| kosarak | 0.00085 | 48,00 | 68,83 | 0,70× | 20,84 | pior |
| kosarak | 0.001 | 6,07 | 14,41 | 0,42× | 8,33 | pior |
| kosarak | 0.002 | 1,80 | 1,22 | 1,48× | -0,58 | melhor |
| kosarak_x2 | 0.00085 | 49,44 | 70,56 | 0,70× | 21,12 | pior |
| kosarak_x2 | 0.001 | 6,11 | 14,64 | 0,42× | 8,53 | pior |
| kosarak_x2 | 0.002 | 1,82 | 1,18 | 1,54× | -0,64 | melhor |
| kosarak_x4 | 0.00085 | 49,68 | 67,59 | 0,74× | 17,91 | pior |
| kosarak_x4 | 0.001 | 5,96 | 13,93 | 0,43× | 7,98 | pior |
| kosarak_x4 | 0.002 | 1,59 | 1,07 | 1,49× | -0,52 | melhor |
| kosarak_x8 | 0.00085 | 48,47 | 68,88 | 0,70× | 20,41 | pior |
| kosarak_x8 | 0.001 | 5,27 | 13,03 | 0,40× | 7,76 | pior |
| kosarak_x8 | 0.002 | 1,32 | 1,14 | 1,16× | -0,18 | melhor |
| webdocs | 0.08 | 7,76 | 17,98 | 0,43× | 10,22 | pior |
| webdocs | 0.1 | 1,53 | 3,42 | 0,45× | 1,88 | pior |
| webdocs | 0.2 | 1,64 | 0,25 | 6,61× | -1,39 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 0,84× (mín. 0,40×, máx. 6,61×); soma 287,0 → 433,3 ms; 7 melhores, 14 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.802,29 | 2.732,74 | 1,03× | -69,54 | melhor |
| T10I4D10M | 0.0002 | 1.370,72 | 1.298,69 | 1,06× | -72,03 | melhor |
| T10I4D10M | 0.001 | 450,55 | 384,89 | 1,17× | -65,66 | melhor |
| T40I10D1M | 0.0025 | 4.350,30 | 4.409,59 | 0,99× | 59,29 | ruído |
| T40I10D1M | 0.005 | 2.083,33 | 2.055,28 | 1,01× | -28,05 | melhor |
| T40I10D1M | 0.01 | 717,69 | 695,96 | 1,03× | -21,73 | melhor |
| kosarak | 0.00085 | 426,44 | 419,22 | 1,02× | -7,22 | melhor |
| kosarak | 0.001 | 80,06 | 69,97 | 1,14× | -10,09 | melhor |
| kosarak | 0.002 | 47,95 | 40,98 | 1,17× | -6,97 | melhor |
| kosarak_x2 | 0.00085 | 457,25 | 444,35 | 1,03× | -12,90 | melhor |
| kosarak_x2 | 0.001 | 108,69 | 93,73 | 1,16× | -14,96 | melhor |
| kosarak_x2 | 0.002 | 76,26 | 64,31 | 1,19× | -11,95 | melhor |
| kosarak_x4 | 0.00085 | 517,92 | 490,95 | 1,05× | -26,97 | melhor |
| kosarak_x4 | 0.001 | 166,44 | 141,84 | 1,17× | -24,60 | melhor |
| kosarak_x4 | 0.002 | 134,83 | 109,27 | 1,23× | -25,56 | melhor |
| kosarak_x8 | 0.00085 | 632,19 | 583,89 | 1,08× | -48,30 | melhor |
| kosarak_x8 | 0.001 | 279,65 | 230,15 | 1,22× | -49,49 | melhor |
| kosarak_x8 | 0.002 | 248,36 | 196,23 | 1,27× | -52,12 | melhor |
| webdocs | 0.08 | 12.247,65 | 12.129,95 | 1,01× | -117,70 | ruído |
| webdocs | 0.1 | 4.341,44 | 4.239,11 | 1,02× | -102,34 | melhor |
| webdocs | 0.2 | 786,64 | 657,57 | 1,20× | -129,07 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,10× (mín. 0,99×, máx. 1,27×); soma 32.326,6 → 31.488,7 ms; 19 melhores, 0 piores, 2 dentro do ruído.

