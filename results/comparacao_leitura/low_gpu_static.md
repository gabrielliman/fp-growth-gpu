Comparação `results/pre_read/low_support/raw.csv` (gpu_static) → `results/low_support/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 8,38 | 4,67 | 1,79× | -3,71 | ruído |
| T10I4D100K | 5e-05 | 8,25 | 4,93 | 1,67× | -3,33 | ruído |
| T10I4D100K | 0.0001 | 8,37 | 6,60 | 1,27× | -1,77 | ruído |
| T10I4D100K | 0.0002 | 8,34 | 5,21 | 1,60× | -3,13 | ruído |
| accidents | 0.1 | 86,02 | 18,82 | 4,57× | -67,19 | melhor |
| accidents | 0.15 | 83,81 | 18,31 | 4,58× | -65,50 | melhor |
| accidents | 0.2 | 85,88 | 18,00 | 4,77× | -67,88 | melhor |
| accidents | 0.3 | 84,29 | 18,88 | 4,46× | -65,41 | melhor |
| chess | 0.35 | 0,91 | 0,78 | 1,17× | -0,13 | melhor |
| chess | 0.4 | 0,91 | 0,78 | 1,16× | -0,12 | melhor |
| chess | 0.45 | 0,89 | 0,78 | 1,15× | -0,12 | melhor |
| chess | 0.5 | 0,92 | 0,79 | 1,16× | -0,12 | melhor |
| kosarak | 0.00085 | 152,21 | 21,94 | 6,94× | -130,27 | melhor |
| kosarak | 0.0009 | 151,13 | 21,51 | 7,03× | -129,62 | melhor |
| kosarak | 0.001 | 152,26 | 21,91 | 6,95× | -130,35 | melhor |
| kosarak | 0.002 | 151,36 | 21,87 | 6,92× | -129,49 | melhor |
| mushroom | 0.01 | 1,17 | 0,99 | 1,18× | -0,18 | melhor |
| mushroom | 0.02 | 1,17 | 1,00 | 1,18× | -0,18 | melhor |
| mushroom | 0.03 | 1,16 | 1,00 | 1,17× | -0,17 | melhor |
| mushroom | 0.05 | 1,15 | 1,00 | 1,15× | -0,15 | melhor |
| retail | 3e-05 | 9,16 | 6,28 | 1,46× | -2,88 | ruído |
| retail | 5e-05 | 8,98 | 6,05 | 1,49× | -2,94 | melhor |
| retail | 0.0001 | 9,20 | 6,14 | 1,50× | -3,06 | melhor |
| retail | 0.0002 | 9,19 | 5,63 | 1,63× | -3,56 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,17× (mín. 1,15×, máx. 7,03×); soma 1.025,1 → 213,8 ms; 19 melhores, 0 piores, 5 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 285,12 | 284,67 | 1,00× | -0,45 | ruído |
| T10I4D100K | 5e-05 | 54,67 | 54,77 | 1,00× | 0,10 | ruído |
| T10I4D100K | 0.0001 | 17,61 | 17,57 | 1,00× | -0,04 | ruído |
| T10I4D100K | 0.0002 | 7,47 | 7,49 | 1,00× | 0,02 | ruído |
| accidents | 0.1 | 9.529,71 | 9.517,46 | 1,00× | -12,26 | melhor |
| accidents | 0.15 | 1.081,20 | 1.081,67 | 1,00× | 0,47 | pior |
| accidents | 0.2 | 543,38 | 543,29 | 1,00× | -0,10 | ruído |
| accidents | 0.3 | 103,89 | 103,75 | 1,00× | -0,14 | melhor |
| chess | 0.35 | 6.079,78 | 6.075,31 | 1,00× | -4,48 | ruído |
| chess | 0.4 | 2.836,65 | 2.842,14 | 1,00× | 5,49 | ruído |
| chess | 0.45 | 881,89 | 882,19 | 1,00× | 0,30 | pior |
| chess | 0.5 | 458,55 | 460,97 | 0,99× | 2,42 | pior |
| kosarak | 0.00085 | 9.421,25 | 9.485,42 | 0,99× | 64,17 | ruído |
| kosarak | 0.0009 | 936,53 | 937,00 | 1,00× | 0,46 | ruído |
| kosarak | 0.001 | 527,78 | 528,89 | 1,00× | 1,12 | ruído |
| kosarak | 0.002 | 43,60 | 43,67 | 1,00× | 0,07 | ruído |
| mushroom | 0.01 | 5.979,31 | 5.973,68 | 1,00× | -5,62 | ruído |
| mushroom | 0.02 | 977,36 | 981,40 | 1,00× | 4,04 | ruído |
| mushroom | 0.03 | 377,63 | 376,07 | 1,00× | -1,56 | ruído |
| mushroom | 0.05 | 241,48 | 241,40 | 1,00× | -0,08 | ruído |
| retail | 3e-05 | 5.637,62 | 5.643,40 | 1,00× | 5,78 | ruído |
| retail | 5e-05 | 403,42 | 402,83 | 1,00× | -0,60 | ruído |
| retail | 0.0001 | 32,41 | 32,37 | 1,00× | -0,04 | ruído |
| retail | 0.0002 | 5,51 | 5,54 | 1,00× | 0,02 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,00×); soma 46.463,8 → 46.522,9 ms; 2 melhores, 3 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.107,14 | 1.121,19 | 0,99× | 14,06 | pior |
| T10I4D100K | 5e-05 | 283,74 | 283,04 | 1,00× | -0,70 | ruído |
| T10I4D100K | 0.0001 | 69,26 | 66,26 | 1,05× | -3,00 | ruído |
| T10I4D100K | 0.0002 | 30,00 | 27,32 | 1,10× | -2,68 | ruído |
| accidents | 0.1 | 12.599,69 | 12.677,09 | 0,99× | 77,41 | pior |
| accidents | 0.15 | 1.806,85 | 1.764,99 | 1,02× | -41,86 | melhor |
| accidents | 0.2 | 815,80 | 756,19 | 1,08× | -59,61 | melhor |
| accidents | 0.3 | 216,58 | 152,43 | 1,42× | -64,15 | melhor |
| chess | 0.35 | 9.978,03 | 10.198,17 | 0,98× | 220,14 | pior |
| chess | 0.4 | 4.364,69 | 4.467,18 | 0,98× | 102,49 | pior |
| chess | 0.45 | 1.508,73 | 1.543,45 | 0,98× | 34,72 | pior |
| chess | 0.5 | 722,15 | 735,39 | 0,98× | 13,24 | pior |
| kosarak | 0.00085 | 11.876,21 | 11.942,90 | 0,99× | 66,69 | ruído |
| kosarak | 0.0009 | 1.591,60 | 1.492,25 | 1,07× | -99,35 | melhor |
| kosarak | 0.001 | 867,94 | 749,11 | 1,16× | -118,83 | melhor |
| kosarak | 0.002 | 205,09 | 75,87 | 2,70× | -129,22 | melhor |
| mushroom | 0.01 | 43.398,41 | 35.688,37 | 1,22× | -7.710,04 | ruído |
| mushroom | 0.02 | 6.602,16 | 6.947,43 | 0,95× | 345,27 | pior |
| mushroom | 0.03 | 2.721,51 | 2.860,43 | 0,95× | 138,92 | pior |
| mushroom | 0.05 | 1.091,14 | 1.134,49 | 0,96× | 43,35 | pior |
| retail | 3e-05 | 11.683,68 | 12.001,97 | 0,97× | 318,29 | pior |
| retail | 5e-05 | 689,16 | 695,48 | 0,99× | 6,31 | ruído |
| retail | 0.0001 | 68,40 | 65,64 | 1,04× | -2,76 | melhor |
| retail | 0.0002 | 22,64 | 19,03 | 1,19× | -3,62 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,08× (mín. 0,95×, máx. 2,70×); soma 114.320,6 → 107.465,7 ms; 8 melhores, 10 piores, 6 dentro do ruído.

