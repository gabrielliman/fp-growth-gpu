Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/e4_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 90,16 | 37,79 | 2,39× | -52,36 | melhor |
| T10I4D10M | 0.0002 | 90,18 | 37,84 | 2,38× | -52,34 | melhor |
| T10I4D10M | 0.001 | 89,85 | 37,68 | 2,38× | -52,16 | melhor |
| T40I10D1M | 0.0025 | 24,70 | 20,39 | 1,21× | -4,32 | melhor |
| T40I10D1M | 0.005 | 24,57 | 20,23 | 1,21× | -4,34 | melhor |
| T40I10D1M | 0.01 | 23,83 | 19,61 | 1,22× | -4,22 | melhor |
| kosarak | 0.00085 | 4,20 | 3,45 | 1,22× | -0,75 | melhor |
| kosarak | 0.001 | 4,20 | 3,37 | 1,25× | -0,83 | melhor |
| kosarak | 0.002 | 3,63 | 2,67 | 1,36× | -0,96 | melhor |
| kosarak_x2 | 0.00085 | 9,19 | 8,81 | 1,04× | -0,38 | melhor |
| kosarak_x2 | 0.001 | 8,93 | 8,35 | 1,07× | -0,58 | melhor |
| kosarak_x2 | 0.002 | 7,78 | 6,57 | 1,18× | -1,21 | melhor |
| kosarak_x4 | 0.00085 | 20,05 | 14,54 | 1,38× | -5,51 | melhor |
| kosarak_x4 | 0.001 | 19,38 | 13,78 | 1,41× | -5,61 | melhor |
| kosarak_x4 | 0.002 | 16,71 | 10,57 | 1,58× | -6,14 | melhor |
| kosarak_x8 | 0.00085 | 40,08 | 27,56 | 1,45× | -12,53 | melhor |
| kosarak_x8 | 0.001 | 38,80 | 26,34 | 1,47× | -12,46 | melhor |
| kosarak_x8 | 0.002 | 33,72 | 18,70 | 1,80× | -15,03 | melhor |
| webdocs | 0.08 | 62,12 | 44,63 | 1,39× | -17,49 | melhor |
| webdocs | 0.1 | 53,21 | 35,92 | 1,48× | -17,29 | melhor |
| webdocs | 0.2 | 25,85 | 8,73 | 2,96× | -17,12 | melhor |

**Resumo (construcao):** 21 configurações; média geométrica da razão 1,50× (mín. 1,04×, máx. 2,96×); soma 691,1 → 407,5 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.373,71 | 442,60 | 5,36× | -1.931,11 | melhor |
| T10I4D10M | 0.0002 | 990,37 | 323,13 | 3,06× | -667,24 | melhor |
| T10I4D10M | 0.001 | 124,91 | 157,08 | 0,80× | 32,17 | pior |
| T40I10D1M | 0.0025 | 4.052,72 | 2.069,77 | 1,96× | -1.982,95 | melhor |
| T40I10D1M | 0.005 | 1.864,63 | 667,21 | 2,79× | -1.197,42 | melhor |
| T40I10D1M | 0.01 | 578,40 | 302,59 | 1,91× | -275,80 | melhor |
| kosarak | 0.00085 | 287,24 | 290,26 | 0,99× | 3,01 | pior |
| kosarak | 0.001 | 26,77 | 26,80 | 1,00× | 0,03 | ruído |
| kosarak | 0.002 | 14,73 | 14,37 | 1,02× | -0,36 | ruído |
| kosarak_x2 | 0.00085 | 287,35 | 291,74 | 0,98× | 4,39 | pior |
| kosarak_x2 | 0.001 | 26,82 | 26,80 | 1,00× | -0,02 | ruído |
| kosarak_x2 | 0.002 | 14,43 | 14,47 | 1,00× | 0,04 | ruído |
| kosarak_x4 | 0.00085 | 287,17 | 290,97 | 0,99× | 3,80 | pior |
| kosarak_x4 | 0.001 | 26,58 | 26,41 | 1,01× | -0,18 | ruído |
| kosarak_x4 | 0.002 | 14,63 | 15,47 | 0,95× | 0,84 | ruído |
| kosarak_x8 | 0.00085 | 286,55 | 290,55 | 0,99× | 4,00 | pior |
| kosarak_x8 | 0.001 | 26,00 | 25,92 | 1,00× | -0,08 | ruído |
| kosarak_x8 | 0.002 | 14,84 | 14,36 | 1,03× | -0,48 | ruído |
| webdocs | 0.08 | 11.428,44 | 11.133,74 | 1,03× | -294,70 | melhor |
| webdocs | 0.1 | 3.666,90 | 3.321,25 | 1,10× | -345,66 | melhor |
| webdocs | 0.2 | 250,82 | 89,83 | 2,79× | -160,98 | melhor |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,33× (mín. 0,80×, máx. 5,36×); soma 26.644,0 → 19.835,3 ms; 8 melhores, 5 piores, 8 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.705,28 | 663,88 | 4,07× | -2.041,40 | melhor |
| T10I4D10M | 0.0002 | 1.278,90 | 535,67 | 2,39× | -743,23 | melhor |
| T10I4D10M | 0.001 | 375,18 | 360,67 | 1,04× | -14,51 | melhor |
| T40I10D1M | 0.0025 | 4.328,72 | 2.243,82 | 1,93× | -2.084,90 | melhor |
| T40I10D1M | 0.005 | 2.044,91 | 769,63 | 2,66× | -1.275,27 | melhor |
| T40I10D1M | 0.01 | 690,00 | 384,59 | 1,79× | -305,41 | melhor |
| kosarak | 0.00085 | 403,49 | 408,29 | 0,99× | 4,80 | pior |
| kosarak | 0.001 | 62,73 | 63,10 | 0,99× | 0,37 | ruído |
| kosarak | 0.002 | 41,38 | 40,16 | 1,03× | -1,22 | ruído |
| kosarak_x2 | 0.00085 | 428,75 | 437,05 | 0,98× | 8,30 | pior |
| kosarak_x2 | 0.001 | 87,74 | 87,67 | 1,00× | -0,07 | ruído |
| kosarak_x2 | 0.002 | 64,12 | 62,79 | 1,02× | -1,33 | ruído |
| kosarak_x4 | 0.00085 | 512,46 | 477,16 | 1,07× | -35,30 | ruído |
| kosarak_x4 | 0.001 | 132,02 | 132,55 | 1,00× | 0,54 | ruído |
| kosarak_x4 | 0.002 | 109,06 | 104,80 | 1,04× | -4,26 | ruído |
| kosarak_x8 | 0.00085 | 566,30 | 561,63 | 1,01× | -4,66 | ruído |
| kosarak_x8 | 0.001 | 219,70 | 212,53 | 1,03× | -7,17 | melhor |
| kosarak_x8 | 0.002 | 196,12 | 182,05 | 1,08× | -14,07 | melhor |
| webdocs | 0.08 | 12.080,19 | 11.758,34 | 1,03× | -321,85 | melhor |
| webdocs | 0.1 | 4.168,57 | 3.796,25 | 1,10× | -372,32 | melhor |
| webdocs | 0.2 | 645,98 | 471,50 | 1,37× | -174,48 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,28× (mín. 0,98×, máx. 4,07×); soma 31.141,6 → 23.754,1 ms; 11 melhores, 2 piores, 8 dentro do ruído.

