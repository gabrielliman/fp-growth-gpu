Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/write_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 39,50 | 2,38 | 16,56× | -37,11 | melhor |
| T10I4D10M | 0.0002 | 11,28 | 1,14 | 9,90× | -10,14 | melhor |
| T10I4D10M | 0.001 | 3,65 | 1,14 | 3,21× | -2,52 | melhor |
| T40I10D1M | 0.0025 | 1.626,62 | 35,98 | 45,21× | -1.590,64 | melhor |
| T40I10D1M | 0.005 | 384,13 | 8,98 | 42,75× | -375,14 | melhor |
| T40I10D1M | 0.01 | 3,36 | 0,90 | 3,72× | -2,46 | melhor |
| kosarak | 0.00085 | 2.365,65 | 48,00 | 49,29× | -2.317,65 | melhor |
| kosarak | 0.001 | 185,85 | 6,07 | 30,60× | -179,77 | melhor |
| kosarak | 0.002 | 6,99 | 1,80 | 3,88× | -5,19 | melhor |
| kosarak_x2 | 0.00085 | 2.365,54 | 49,44 | 47,84× | -2.316,10 | melhor |
| kosarak_x2 | 0.001 | 185,44 | 6,11 | 30,35× | -179,33 | melhor |
| kosarak_x2 | 0.002 | 6,74 | 1,82 | 3,71× | -4,93 | melhor |
| kosarak_x4 | 0.00085 | 2.367,84 | 49,68 | 47,66× | -2.318,16 | melhor |
| kosarak_x4 | 0.001 | 186,46 | 5,96 | 31,30× | -180,50 | melhor |
| kosarak_x4 | 0.002 | 6,76 | 1,59 | 4,25× | -5,17 | melhor |
| kosarak_x8 | 0.00085 | 2.373,84 | 48,47 | 48,98× | -2.325,37 | melhor |
| kosarak_x8 | 0.001 | 185,18 | 5,27 | 35,17× | -179,91 | melhor |
| kosarak_x8 | 0.002 | 6,23 | 1,32 | 4,71× | -4,91 | melhor |
| webdocs | 0.08 | 340,43 | 7,76 | 43,86× | -332,66 | melhor |
| webdocs | 0.1 | 38,63 | 1,53 | 25,20× | -37,09 | melhor |
| webdocs | 0.2 | 1,73 | 1,64 | 1,05× | -0,09 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 15,26× (mín. 1,05×, máx. 49,29×); soma 12.691,8 → 287,0 ms; 20 melhores, 0 piores, 1 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 51,73 | 24,46 | 2,11× | -27,27 | melhor |
| T10I4D10M | 0.0002 | 26,18 | 13,63 | 1,92× | -12,55 | melhor |
| T10I4D10M | 0.001 | 0,36 | 1,12 | 0,32× | 0,76 | pior |
| T40I10D1M | 0.0025 | 278,89 | 80,34 | 3,47× | -198,55 | melhor |
| T40I10D1M | 0.005 | 101,27 | 35,33 | 2,87× | -65,93 | melhor |
| T40I10D1M | 0.01 | 18,00 | 9,15 | 1,97× | -8,86 | melhor |
| kosarak | 0.00085 | 120,16 | 57,15 | 2,10× | -63,00 | melhor |
| kosarak | 0.001 | 13,14 | 15,72 | 0,84× | 2,58 | pior |
| kosarak | 0.002 | 0,65 | 1,41 | 0,46× | 0,76 | pior |
| kosarak_x2 | 0.00085 | 117,23 | 58,30 | 2,01× | -58,93 | melhor |
| kosarak_x2 | 0.001 | 13,26 | 15,84 | 0,84× | 2,57 | pior |
| kosarak_x2 | 0.002 | 0,67 | 1,57 | 0,43× | 0,89 | pior |
| kosarak_x4 | 0.00085 | 118,01 | 59,26 | 1,99× | -58,75 | melhor |
| kosarak_x4 | 0.001 | 13,00 | 15,50 | 0,84× | 2,50 | pior |
| kosarak_x4 | 0.002 | 0,58 | 1,43 | 0,41× | 0,85 | pior |
| kosarak_x8 | 0.00085 | 116,13 | 58,66 | 1,98× | -57,47 | melhor |
| kosarak_x8 | 0.001 | 12,38 | 15,60 | 0,79× | 3,22 | pior |
| kosarak_x8 | 0.002 | 0,42 | 1,18 | 0,35× | 0,76 | pior |
| webdocs | 0.08 | 190,99 | 66,23 | 2,88× | -124,76 | melhor |
| webdocs | 0.1 | 53,64 | 25,99 | 2,06× | -27,64 | melhor |
| webdocs | 0.2 | 5,11 | 3,06 | 1,67× | -2,05 | melhor |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 1,21× (mín. 0,32×, máx. 3,47×); soma 1.251,8 → 560,9 ms; 12 melhores, 9 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.859,52 | 2.802,29 | 1,02× | -57,23 | melhor |
| T10I4D10M | 0.0002 | 1.378,29 | 1.370,72 | 1,01× | -7,57 | ruído |
| T10I4D10M | 0.001 | 457,29 | 450,55 | 1,01× | -6,74 | ruído |
| T40I10D1M | 0.0025 | 6.151,83 | 4.350,30 | 1,41× | -1.801,52 | melhor |
| T40I10D1M | 0.005 | 2.512,35 | 2.083,33 | 1,21× | -429,02 | melhor |
| T40I10D1M | 0.01 | 724,36 | 717,69 | 1,01× | -6,67 | ruído |
| kosarak | 0.00085 | 2.806,53 | 426,44 | 6,58× | -2.380,09 | melhor |
| kosarak | 0.001 | 256,27 | 80,06 | 3,20× | -176,21 | melhor |
| kosarak | 0.002 | 52,92 | 47,95 | 1,10× | -4,97 | melhor |
| kosarak_x2 | 0.00085 | 2.832,23 | 457,25 | 6,19× | -2.374,98 | melhor |
| kosarak_x2 | 0.001 | 287,04 | 108,69 | 2,64× | -178,35 | melhor |
| kosarak_x2 | 0.002 | 80,84 | 76,26 | 1,06× | -4,59 | melhor |
| kosarak_x4 | 0.00085 | 2.896,12 | 517,92 | 5,59× | -2.378,19 | melhor |
| kosarak_x4 | 0.001 | 343,74 | 166,44 | 2,07× | -177,30 | melhor |
| kosarak_x4 | 0.002 | 137,11 | 134,83 | 1,02× | -2,28 | ruído |
| kosarak_x8 | 0.00085 | 3.017,80 | 632,19 | 4,77× | -2.385,61 | melhor |
| kosarak_x8 | 0.001 | 459,07 | 279,65 | 1,64× | -179,42 | melhor |
| kosarak_x8 | 0.002 | 249,87 | 248,36 | 1,01× | -1,52 | ruído |
| webdocs | 0.08 | 12.957,65 | 12.247,65 | 1,06× | -710,00 | melhor |
| webdocs | 0.1 | 4.422,36 | 4.341,44 | 1,02× | -80,92 | melhor |
| webdocs | 0.2 | 813,71 | 786,64 | 1,03× | -27,07 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,71× (mín. 1,01×, máx. 6,58×); soma 45.696,9 → 32.326,6 ms; 16 melhores, 0 piores, 5 dentro do ruído.

