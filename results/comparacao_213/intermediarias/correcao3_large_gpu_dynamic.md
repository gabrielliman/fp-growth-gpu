Comparação rodada das correções 1 e 2 (large, não versionada) (gpu_dynamic) → rodada da correção 3 sem o ajuste (large, não versionada) (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 447,12 | 447,28 | 1,00× | 0,16 | ruído |
| T10I4D10M | 0.0002 | 321,89 | 320,84 | 1,00× | -1,04 | ruído |
| T10I4D10M | 0.001 | 158,76 | 157,54 | 1,01× | -1,22 | ruído |
| T40I10D1M | 0.0025 | 1.978,14 | 1.664,10 | 1,19× | -314,05 | melhor |
| T40I10D1M | 0.005 | 663,50 | 665,26 | 1,00× | 1,76 | ruído |
| T40I10D1M | 0.01 | 302,01 | 303,06 | 1,00× | 1,05 | ruído |
| kosarak | 0.00085 | 308,95 | 228,63 | 1,35× | -80,33 | melhor |
| kosarak | 0.001 | 27,79 | 28,00 | 0,99× | 0,20 | ruído |
| kosarak | 0.002 | 14,16 | 14,27 | 0,99× | 0,12 | ruído |
| kosarak_x2 | 0.00085 | 312,61 | 228,79 | 1,37× | -83,82 | melhor |
| kosarak_x2 | 0.001 | 27,95 | 28,04 | 1,00× | 0,09 | ruído |
| kosarak_x2 | 0.002 | 14,17 | 14,46 | 0,98× | 0,29 | ruído |
| kosarak_x4 | 0.00085 | 309,16 | 229,03 | 1,35× | -80,13 | melhor |
| kosarak_x4 | 0.001 | 27,46 | 27,58 | 1,00× | 0,13 | ruído |
| kosarak_x4 | 0.002 | 14,10 | 14,33 | 0,98× | 0,23 | ruído |
| kosarak_x8 | 0.00085 | 314,25 | 227,96 | 1,38× | -86,29 | melhor |
| kosarak_x8 | 0.001 | 26,75 | 27,35 | 0,98× | 0,60 | pior |
| kosarak_x8 | 0.002 | 13,90 | 14,02 | 0,99× | 0,12 | ruído |
| webdocs | 0.08 | 3.516,18 | 3.512,75 | 1,00× | -3,44 | ruído |
| webdocs | 0.1 | 1.545,56 | 1.547,40 | 1,00× | 1,84 | ruído |
| webdocs | 0.2 | 89,90 | 90,23 | 1,00× | 0,33 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,06× (mín. 0,98×, máx. 1,38×); soma 10.434,3 → 9.790,9 ms; 5 melhores, 1 piores, 15 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 507,03 | 507,18 | 1,00× | 0,14 | ruído |
| T10I4D10M | 0.0002 | 381,73 | 380,75 | 1,00× | -0,98 | ruído |
| T10I4D10M | 0.001 | 218,49 | 217,27 | 1,01× | -1,22 | ruído |
| T40I10D1M | 0.0025 | 2.004,03 | 1.689,99 | 1,19× | -314,04 | melhor |
| T40I10D1M | 0.005 | 689,26 | 690,96 | 1,00× | 1,70 | ruído |
| T40I10D1M | 0.01 | 327,07 | 328,17 | 1,00× | 1,10 | ruído |
| kosarak | 0.00085 | 314,58 | 234,27 | 1,34× | -80,31 | melhor |
| kosarak | 0.001 | 33,33 | 33,54 | 0,99× | 0,21 | ruído |
| kosarak | 0.002 | 18,81 | 18,91 | 0,99× | 0,10 | ruído |
| kosarak_x2 | 0.00085 | 326,01 | 242,18 | 1,35× | -83,84 | melhor |
| kosarak_x2 | 0.001 | 40,79 | 40,92 | 1,00× | 0,13 | ruído |
| kosarak_x2 | 0.002 | 24,87 | 25,15 | 0,99× | 0,28 | ruído |
| kosarak_x4 | 0.00085 | 332,98 | 252,90 | 1,32× | -80,08 | melhor |
| kosarak_x4 | 0.001 | 50,33 | 50,46 | 1,00× | 0,13 | ruído |
| kosarak_x4 | 0.002 | 33,00 | 33,27 | 0,99× | 0,28 | ruído |
| kosarak_x8 | 0.00085 | 360,01 | 273,86 | 1,31× | -86,15 | melhor |
| kosarak_x8 | 0.001 | 70,91 | 71,52 | 0,99× | 0,61 | ruído |
| kosarak_x8 | 0.002 | 49,00 | 49,12 | 1,00× | 0,12 | ruído |
| webdocs | 0.08 | 3.612,42 | 3.608,83 | 1,00× | -3,59 | ruído |
| webdocs | 0.1 | 1.625,75 | 1.627,66 | 1,00× | 1,91 | ruído |
| webdocs | 0.2 | 130,14 | 130,52 | 1,00× | 0,39 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,06× (mín. 0,99×, máx. 1,35×); soma 11.150,5 → 10.507,4 ms; 5 melhores, 0 piores, 16 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 667,80 | 677,22 | 0,99× | 9,42 | ruído |
| T10I4D10M | 0.0002 | 527,66 | 533,51 | 0,99× | 5,84 | ruído |
| T10I4D10M | 0.001 | 360,32 | 364,60 | 0,99× | 4,28 | ruído |
| T40I10D1M | 0.0025 | 2.154,68 | 1.842,13 | 1,17× | -312,55 | melhor |
| T40I10D1M | 0.005 | 764,58 | 765,81 | 1,00× | 1,23 | ruído |
| T40I10D1M | 0.01 | 380,23 | 384,73 | 0,99× | 4,50 | ruído |
| kosarak | 0.00085 | 431,08 | 352,81 | 1,22× | -78,27 | melhor |
| kosarak | 0.001 | 63,20 | 64,09 | 0,99× | 0,89 | ruído |
| kosarak | 0.002 | 40,50 | 39,13 | 1,03× | -1,36 | ruído |
| kosarak_x2 | 0.00085 | 459,82 | 379,38 | 1,21× | -80,45 | melhor |
| kosarak_x2 | 0.001 | 87,24 | 87,23 | 1,00× | -0,00 | ruído |
| kosarak_x2 | 0.002 | 62,10 | 62,77 | 0,99× | 0,67 | ruído |
| kosarak_x4 | 0.00085 | 496,74 | 420,88 | 1,18× | -75,86 | melhor |
| kosarak_x4 | 0.001 | 126,78 | 129,13 | 0,98× | 2,35 | pior |
| kosarak_x4 | 0.002 | 101,38 | 103,24 | 0,98× | 1,85 | ruído |
| kosarak_x8 | 0.00085 | 587,09 | 503,45 | 1,17× | -83,64 | melhor |
| kosarak_x8 | 0.001 | 210,80 | 212,94 | 0,99× | 2,14 | ruído |
| kosarak_x8 | 0.002 | 180,82 | 182,98 | 0,99× | 2,16 | ruído |
| webdocs | 0.08 | 4.041,11 | 4.041,06 | 1,00× | -0,04 | ruído |
| webdocs | 0.1 | 2.012,66 | 2.001,03 | 1,01× | -11,63 | ruído |
| webdocs | 0.2 | 462,64 | 473,12 | 0,98× | 10,48 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,04× (mín. 0,98×, máx. 1,22×); soma 14.219,2 → 13.621,2 ms; 5 melhores, 1 piores, 15 dentro do ruído.

