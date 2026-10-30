Comparação `results/pre_213/large/raw.csv` (gpu_static) → rodada das correções 1 e 2 (large, não versionada) (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.580,99 | 2.582,84 | 1,00× | 1,85 | ruído |
| T10I4D10M | 0.0002 | 983,82 | 980,77 | 1,00× | -3,05 | melhor |
| T10I4D10M | 0.001 | 121,49 | 121,12 | 1,00× | -0,37 | ruído |
| T40I10D1M | 0.0025 | 8.626,10 | 8.690,57 | 0,99× | 64,47 | pior |
| T40I10D1M | 0.005 | 2.529,22 | 2.538,97 | 1,00× | 9,75 | ruído |
| T40I10D1M | 0.01 | 563,46 | 562,18 | 1,00× | -1,28 | ruído |
| kosarak | 0.00085 | 9.456,25 | 9.525,52 | 0,99× | 69,27 | pior |
| kosarak | 0.001 | 519,86 | 526,54 | 0,99× | 6,68 | pior |
| kosarak | 0.002 | 37,91 | 38,57 | 0,98× | 0,66 | ruído |
| kosarak_x2 | 0.00085 | 9.454,48 | 9.492,19 | 1,00× | 37,72 | ruído |
| kosarak_x2 | 0.001 | 522,02 | 526,92 | 0,99× | 4,89 | ruído |
| kosarak_x2 | 0.002 | 38,20 | 38,25 | 1,00× | 0,05 | ruído |
| kosarak_x4 | 0.00085 | 9.405,70 | 9.503,04 | 0,99× | 97,34 | ruído |
| kosarak_x4 | 0.001 | 523,15 | 527,63 | 0,99× | 4,48 | ruído |
| kosarak_x4 | 0.002 | 37,81 | 40,47 | 0,93× | 2,67 | pior |
| kosarak_x8 | 0.00085 | 9.446,11 | 9.528,55 | 0,99× | 82,44 | ruído |
| kosarak_x8 | 0.001 | 521,09 | 524,77 | 0,99× | 3,68 | ruído |
| kosarak_x8 | 0.002 | 37,48 | 37,88 | 0,99× | 0,40 | pior |
| webdocs | 0.08 | 10.833,05 | 9.333,77 | 1,16× | -1.499,28 | melhor |
| webdocs | 0.1 | 3.442,66 | 3.139,51 | 1,10× | -303,15 | melhor |
| webdocs | 0.2 | 126,03 | 125,79 | 1,00× | -0,25 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,00× (mín. 0,93×, máx. 1,16×); soma 69.806,9 → 68.385,9 ms; 3 melhores, 5 piores, 13 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.641,09 | 2.642,70 | 1,00× | 1,61 | ruído |
| T10I4D10M | 0.0002 | 1.043,87 | 1.040,66 | 1,00× | -3,21 | melhor |
| T10I4D10M | 0.001 | 181,24 | 180,98 | 1,00× | -0,26 | ruído |
| T40I10D1M | 0.0025 | 8.651,94 | 8.716,48 | 0,99× | 64,54 | pior |
| T40I10D1M | 0.005 | 2.554,93 | 2.564,76 | 1,00× | 9,82 | ruído |
| T40I10D1M | 0.01 | 588,60 | 587,26 | 1,00× | -1,35 | ruído |
| kosarak | 0.00085 | 9.461,90 | 9.531,14 | 0,99× | 69,24 | pior |
| kosarak | 0.001 | 525,40 | 532,07 | 0,99× | 6,67 | pior |
| kosarak | 0.002 | 42,54 | 43,28 | 0,98× | 0,74 | ruído |
| kosarak_x2 | 0.00085 | 9.467,86 | 9.505,59 | 1,00× | 37,74 | ruído |
| kosarak_x2 | 0.001 | 534,88 | 539,77 | 0,99× | 4,88 | ruído |
| kosarak_x2 | 0.002 | 48,93 | 49,00 | 1,00× | 0,06 | ruído |
| kosarak_x4 | 0.00085 | 9.429,57 | 9.526,85 | 0,99× | 97,27 | ruído |
| kosarak_x4 | 0.001 | 546,01 | 550,50 | 0,99× | 4,49 | ruído |
| kosarak_x4 | 0.002 | 56,76 | 60,08 | 0,94× | 3,32 | pior |
| kosarak_x8 | 0.00085 | 9.491,86 | 9.574,31 | 0,99× | 82,45 | ruído |
| kosarak_x8 | 0.001 | 565,27 | 568,95 | 0,99× | 3,68 | ruído |
| kosarak_x8 | 0.002 | 72,60 | 72,98 | 0,99× | 0,38 | pior |
| webdocs | 0.08 | 10.929,16 | 9.429,88 | 1,16× | -1.499,28 | melhor |
| webdocs | 0.1 | 3.522,93 | 3.219,75 | 1,09× | -303,18 | melhor |
| webdocs | 0.2 | 166,33 | 166,07 | 1,00× | -0,25 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,94×, máx. 1,16×); soma 70.523,7 → 69.103,1 ms; 3 melhores, 5 piores, 13 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.850,99 | 2.851,83 | 1,00× | 0,84 | ruído |
| T10I4D10M | 0.0002 | 1.225,15 | 1.221,67 | 1,00× | -3,48 | ruído |
| T10I4D10M | 0.001 | 327,55 | 327,22 | 1,00× | -0,33 | ruído |
| T40I10D1M | 0.0025 | 8.875,53 | 8.943,74 | 0,99× | 68,21 | pior |
| T40I10D1M | 0.005 | 2.691,73 | 2.697,79 | 1,00× | 6,06 | ruído |
| T40I10D1M | 0.01 | 668,08 | 662,58 | 1,01× | -5,50 | ruído |
| kosarak | 0.00085 | 9.572,90 | 9.644,85 | 0,99× | 71,95 | pior |
| kosarak | 0.001 | 556,38 | 562,00 | 0,99× | 5,62 | pior |
| kosarak | 0.002 | 63,21 | 63,88 | 0,99× | 0,66 | ruído |
| kosarak_x2 | 0.00085 | 9.596,19 | 9.639,23 | 1,00× | 43,03 | ruído |
| kosarak_x2 | 0.001 | 582,80 | 586,31 | 0,99× | 3,51 | ruído |
| kosarak_x2 | 0.002 | 86,61 | 85,56 | 1,01× | -1,04 | ruído |
| kosarak_x4 | 0.00085 | 9.590,17 | 9.691,84 | 0,99× | 101,67 | ruído |
| kosarak_x4 | 0.001 | 625,23 | 626,99 | 1,00× | 1,75 | ruído |
| kosarak_x4 | 0.002 | 126,39 | 128,24 | 0,99× | 1,86 | ruído |
| kosarak_x8 | 0.00085 | 9.715,12 | 9.799,53 | 0,99× | 84,42 | ruído |
| kosarak_x8 | 0.001 | 706,22 | 709,38 | 1,00× | 3,16 | ruído |
| kosarak_x8 | 0.002 | 206,01 | 204,57 | 1,01× | -1,45 | melhor |
| webdocs | 0.08 | 11.425,88 | 9.933,33 | 1,15× | -1.492,55 | melhor |
| webdocs | 0.1 | 3.930,70 | 3.605,86 | 1,09× | -324,84 | melhor |
| webdocs | 0.2 | 504,88 | 487,54 | 1,04× | -17,34 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,15×); soma 73.927,7 → 72.473,9 ms; 3 melhores, 3 piores, 15 dentro do ruído.

