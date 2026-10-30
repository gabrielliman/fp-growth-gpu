Comparação rodada das correções 1 e 2 (large, não versionada) (gpu_static) → rodada da correção 3 sem o ajuste (large, não versionada) (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.582,84 | 2.587,75 | 1,00× | 4,91 | ruído |
| T10I4D10M | 0.0002 | 980,77 | 981,18 | 1,00× | 0,41 | ruído |
| T10I4D10M | 0.001 | 121,12 | 121,25 | 1,00× | 0,13 | ruído |
| T40I10D1M | 0.0025 | 8.690,57 | 7.220,25 | 1,20× | -1.470,33 | melhor |
| T40I10D1M | 0.005 | 2.538,97 | 2.562,54 | 0,99× | 23,57 | pior |
| T40I10D1M | 0.01 | 562,18 | 562,22 | 1,00× | 0,04 | ruído |
| kosarak | 0.00085 | 9.525,52 | 5.478,87 | 1,74× | -4.046,65 | melhor |
| kosarak | 0.001 | 526,54 | 538,14 | 0,98× | 11,61 | pior |
| kosarak | 0.002 | 38,57 | 38,73 | 1,00× | 0,16 | ruído |
| kosarak_x2 | 0.00085 | 9.492,19 | 5.478,76 | 1,73× | -4.013,43 | melhor |
| kosarak_x2 | 0.001 | 526,92 | 536,96 | 0,98× | 10,05 | pior |
| kosarak_x2 | 0.002 | 38,25 | 41,67 | 0,92× | 3,42 | ruído |
| kosarak_x4 | 0.00085 | 9.503,04 | 5.465,44 | 1,74× | -4.037,60 | melhor |
| kosarak_x4 | 0.001 | 527,63 | 536,96 | 0,98× | 9,33 | pior |
| kosarak_x4 | 0.002 | 40,47 | 41,54 | 0,97× | 1,07 | ruído |
| kosarak_x8 | 0.00085 | 9.528,55 | 5.481,29 | 1,74× | -4.047,26 | melhor |
| kosarak_x8 | 0.001 | 524,77 | 538,60 | 0,97× | 13,83 | pior |
| kosarak_x8 | 0.002 | 37,88 | 38,61 | 0,98× | 0,74 | pior |
| webdocs | 0.08 | 9.333,77 | 9.355,64 | 1,00× | 21,86 | pior |
| webdocs | 0.1 | 3.139,51 | 3.140,00 | 1,00× | 0,49 | ruído |
| webdocs | 0.2 | 125,79 | 126,10 | 1,00× | 0,31 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,11× (mín. 0,92×, máx. 1,74×); soma 68.385,9 → 50.872,5 ms; 5 melhores, 7 piores, 9 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.642,70 | 2.647,63 | 1,00× | 4,93 | ruído |
| T10I4D10M | 0.0002 | 1.040,66 | 1.041,05 | 1,00× | 0,39 | ruído |
| T10I4D10M | 0.001 | 180,98 | 181,00 | 1,00× | 0,02 | ruído |
| T40I10D1M | 0.0025 | 8.716,48 | 7.246,11 | 1,20× | -1.470,37 | melhor |
| T40I10D1M | 0.005 | 2.564,76 | 2.588,25 | 0,99× | 23,49 | pior |
| T40I10D1M | 0.01 | 587,26 | 587,30 | 1,00× | 0,04 | ruído |
| kosarak | 0.00085 | 9.531,14 | 5.484,49 | 1,74× | -4.046,65 | melhor |
| kosarak | 0.001 | 532,07 | 543,68 | 0,98× | 11,61 | pior |
| kosarak | 0.002 | 43,28 | 43,37 | 1,00× | 0,09 | ruído |
| kosarak_x2 | 0.00085 | 9.505,59 | 5.492,13 | 1,73× | -4.013,46 | melhor |
| kosarak_x2 | 0.001 | 539,77 | 549,82 | 0,98× | 10,05 | pior |
| kosarak_x2 | 0.002 | 49,00 | 52,85 | 0,93× | 3,85 | ruído |
| kosarak_x4 | 0.00085 | 9.526,85 | 5.489,24 | 1,74× | -4.037,60 | melhor |
| kosarak_x4 | 0.001 | 550,50 | 559,84 | 0,98× | 9,34 | pior |
| kosarak_x4 | 0.002 | 60,08 | 61,16 | 0,98× | 1,09 | ruído |
| kosarak_x8 | 0.00085 | 9.574,31 | 5.527,04 | 1,73× | -4.047,27 | melhor |
| kosarak_x8 | 0.001 | 568,95 | 582,82 | 0,98× | 13,87 | pior |
| kosarak_x8 | 0.002 | 72,98 | 73,69 | 0,99× | 0,71 | pior |
| webdocs | 0.08 | 9.429,88 | 9.451,73 | 1,00× | 21,85 | pior |
| webdocs | 0.1 | 3.219,75 | 3.220,28 | 1,00× | 0,53 | ruído |
| webdocs | 0.2 | 166,07 | 166,36 | 1,00× | 0,29 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,11× (mín. 0,93×, máx. 1,74×); soma 69.103,1 → 51.589,8 ms; 5 melhores, 7 piores, 9 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.851,83 | 2.862,47 | 1,00× | 10,64 | ruído |
| T10I4D10M | 0.0002 | 1.221,67 | 1.222,08 | 1,00× | 0,41 | ruído |
| T10I4D10M | 0.001 | 327,22 | 331,69 | 0,99× | 4,47 | ruído |
| T40I10D1M | 0.0025 | 8.943,74 | 7.473,62 | 1,20× | -1.470,12 | melhor |
| T40I10D1M | 0.005 | 2.697,79 | 2.723,15 | 0,99× | 25,35 | pior |
| T40I10D1M | 0.01 | 662,58 | 663,40 | 1,00× | 0,82 | ruído |
| kosarak | 0.00085 | 9.644,85 | 5.601,12 | 1,72× | -4.043,73 | melhor |
| kosarak | 0.001 | 562,00 | 574,86 | 0,98× | 12,86 | pior |
| kosarak | 0.002 | 63,88 | 63,78 | 1,00× | -0,09 | ruído |
| kosarak_x2 | 0.00085 | 9.639,23 | 5.630,97 | 1,71× | -4.008,26 | melhor |
| kosarak_x2 | 0.001 | 586,31 | 595,83 | 0,98× | 9,52 | pior |
| kosarak_x2 | 0.002 | 85,56 | 90,07 | 0,95× | 4,51 | ruído |
| kosarak_x4 | 0.00085 | 9.691,84 | 5.659,65 | 1,71× | -4.032,19 | melhor |
| kosarak_x4 | 0.001 | 626,99 | 638,63 | 0,98× | 11,65 | pior |
| kosarak_x4 | 0.002 | 128,24 | 130,43 | 0,98× | 2,19 | ruído |
| kosarak_x8 | 0.00085 | 9.799,53 | 5.754,76 | 1,70× | -4.044,78 | melhor |
| kosarak_x8 | 0.001 | 709,38 | 724,76 | 0,98× | 15,38 | pior |
| kosarak_x8 | 0.002 | 204,57 | 206,72 | 0,99× | 2,15 | pior |
| webdocs | 0.08 | 9.933,33 | 9.955,12 | 1,00× | 21,78 | ruído |
| webdocs | 0.1 | 3.605,86 | 3.612,37 | 1,00× | 6,50 | ruído |
| webdocs | 0.2 | 487,54 | 499,67 | 0,98× | 12,14 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,11× (mín. 0,95×, máx. 1,72×); soma 72.473,9 → 55.015,1 ms; 5 melhores, 6 piores, 10 dentro do ruído.

