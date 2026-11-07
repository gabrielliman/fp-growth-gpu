Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/gm3_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.589,85 | 2.581,56 | 1,00× | -8,29 | melhor |
| T10I4D10M | 0.0002 | 982,55 | 981,69 | 1,00× | -0,86 | ruído |
| T10I4D10M | 0.001 | 121,31 | 123,10 | 0,99× | 1,79 | ruído |
| T40I10D1M | 0.0025 | 7.212,17 | 7.155,73 | 1,01× | -56,44 | melhor |
| T40I10D1M | 0.005 | 2.560,44 | 2.545,36 | 1,01× | -15,08 | ruído |
| T40I10D1M | 0.01 | 562,44 | 558,94 | 1,01× | -3,50 | ruído |
| kosarak | 0.00085 | 5.502,58 | 5.416,93 | 1,02× | -85,65 | melhor |
| kosarak | 0.001 | 535,69 | 533,20 | 1,00× | -2,49 | ruído |
| kosarak | 0.002 | 39,73 | 38,40 | 1,03× | -1,34 | ruído |
| kosarak_x2 | 0.00085 | 5.483,89 | 5.418,94 | 1,01× | -64,94 | melhor |
| kosarak_x2 | 0.001 | 536,14 | 528,33 | 1,01× | -7,81 | melhor |
| kosarak_x2 | 0.002 | 38,81 | 38,41 | 1,01× | -0,40 | melhor |
| kosarak_x4 | 0.00085 | 5.487,50 | 5.422,25 | 1,01× | -65,26 | melhor |
| kosarak_x4 | 0.001 | 535,78 | 531,57 | 1,01× | -4,22 | ruído |
| kosarak_x4 | 0.002 | 38,85 | 38,61 | 1,01× | -0,24 | ruído |
| kosarak_x8 | 0.00085 | 5.502,48 | 5.425,94 | 1,01× | -76,54 | melhor |
| kosarak_x8 | 0.001 | 536,04 | 530,31 | 1,01× | -5,73 | melhor |
| kosarak_x8 | 0.002 | 38,62 | 38,24 | 1,01× | -0,39 | melhor |
| webdocs | 0.08 | 9.343,16 | 9.338,93 | 1,00× | -4,23 | ruído |
| webdocs | 0.1 | 3.135,86 | 3.133,69 | 1,00× | -2,17 | ruído |
| webdocs | 0.2 | 126,48 | 126,22 | 1,00× | -0,26 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,03×); soma 50.910,4 → 50.506,3 ms; 10 melhores, 0 piores, 11 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.649,72 | 2.641,43 | 1,00× | -8,29 | melhor |
| T10I4D10M | 0.0002 | 1.042,43 | 1.041,55 | 1,00× | -0,88 | ruído |
| T10I4D10M | 0.001 | 181,05 | 182,83 | 0,99× | 1,78 | ruído |
| T40I10D1M | 0.0025 | 7.238,05 | 7.181,62 | 1,01× | -56,43 | melhor |
| T40I10D1M | 0.005 | 2.586,11 | 2.571,18 | 1,01× | -14,94 | ruído |
| T40I10D1M | 0.01 | 587,52 | 584,03 | 1,01× | -3,50 | ruído |
| kosarak | 0.00085 | 5.508,23 | 5.422,59 | 1,02× | -85,64 | melhor |
| kosarak | 0.001 | 541,23 | 538,74 | 1,00× | -2,49 | ruído |
| kosarak | 0.002 | 44,38 | 43,09 | 1,03× | -1,29 | ruído |
| kosarak_x2 | 0.00085 | 5.497,29 | 5.432,33 | 1,01× | -64,96 | melhor |
| kosarak_x2 | 0.001 | 549,00 | 541,18 | 1,01× | -7,82 | melhor |
| kosarak_x2 | 0.002 | 49,51 | 49,15 | 1,01× | -0,36 | ruído |
| kosarak_x4 | 0.00085 | 5.511,31 | 5.446,12 | 1,01× | -65,19 | melhor |
| kosarak_x4 | 0.001 | 558,64 | 554,46 | 1,01× | -4,18 | ruído |
| kosarak_x4 | 0.002 | 57,74 | 57,52 | 1,00× | -0,23 | ruído |
| kosarak_x8 | 0.00085 | 5.548,22 | 5.471,69 | 1,01× | -76,53 | melhor |
| kosarak_x8 | 0.001 | 580,20 | 574,48 | 1,01× | -5,72 | melhor |
| kosarak_x8 | 0.002 | 73,76 | 73,34 | 1,01× | -0,42 | melhor |
| webdocs | 0.08 | 9.439,27 | 9.435,07 | 1,00× | -4,20 | ruído |
| webdocs | 0.1 | 3.216,14 | 3.214,00 | 1,00× | -2,14 | ruído |
| webdocs | 0.2 | 166,77 | 166,50 | 1,00× | -0,27 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,03×); soma 51.626,6 → 51.222,9 ms; 9 melhores, 0 piores, 12 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.864,33 | 2.850,44 | 1,00× | -13,89 | ruído |
| T10I4D10M | 0.0002 | 1.225,38 | 1.218,19 | 1,01× | -7,19 | ruído |
| T10I4D10M | 0.001 | 332,13 | 326,27 | 1,02× | -5,86 | ruído |
| T40I10D1M | 0.0025 | 7.463,47 | 7.407,69 | 1,01× | -55,78 | melhor |
| T40I10D1M | 0.005 | 2.721,35 | 2.705,69 | 1,01× | -15,67 | ruído |
| T40I10D1M | 0.01 | 667,02 | 658,79 | 1,01× | -8,23 | melhor |
| kosarak | 0.00085 | 5.622,47 | 5.539,77 | 1,01× | -82,70 | melhor |
| kosarak | 0.001 | 571,28 | 568,76 | 1,00× | -2,51 | ruído |
| kosarak | 0.002 | 64,77 | 63,55 | 1,02× | -1,22 | ruído |
| kosarak_x2 | 0.00085 | 5.628,28 | 5.570,11 | 1,01× | -58,18 | melhor |
| kosarak_x2 | 0.001 | 597,01 | 587,83 | 1,02× | -9,19 | melhor |
| kosarak_x2 | 0.002 | 86,96 | 85,89 | 1,01× | -1,07 | ruído |
| kosarak_x4 | 0.00085 | 5.676,40 | 5.612,78 | 1,01× | -63,61 | melhor |
| kosarak_x4 | 0.001 | 638,35 | 631,52 | 1,01× | -6,83 | melhor |
| kosarak_x4 | 0.002 | 127,22 | 125,16 | 1,02× | -2,06 | melhor |
| kosarak_x8 | 0.00085 | 5.775,12 | 5.705,44 | 1,01× | -69,68 | melhor |
| kosarak_x8 | 0.001 | 722,91 | 715,68 | 1,01× | -7,23 | ruído |
| kosarak_x8 | 0.002 | 207,28 | 203,01 | 1,02× | -4,27 | ruído |
| webdocs | 0.08 | 9.939,41 | 9.945,78 | 1,00× | 6,37 | ruído |
| webdocs | 0.1 | 3.624,83 | 3.613,12 | 1,00× | -11,72 | ruído |
| webdocs | 0.2 | 503,47 | 493,69 | 1,02× | -9,78 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,01× (mín. 1,00×, máx. 1,02×); soma 55.059,4 → 54.629,2 ms; 9 melhores, 0 piores, 12 dentro do ruído.

