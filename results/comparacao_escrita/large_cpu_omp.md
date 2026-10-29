Comparação `results/large/raw.csv` (cpu_omp) → `results/tmp/write_large/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 46,05 | 20,99 | 2,19× | -25,06 | melhor |
| T10I4D10M | 0.0002 | 12,76 | 10,70 | 1,19× | -2,06 | melhor |
| T10I4D10M | 0.001 | 5,37 | 5,55 | 0,97× | 0,19 | ruído |
| T40I10D1M | 0.0025 | 2.064,78 | 824,77 | 2,50× | -1.240,01 | melhor |
| T40I10D1M | 0.005 | 482,92 | 200,10 | 2,41× | -282,82 | melhor |
| T40I10D1M | 0.01 | 3,55 | 3,80 | 0,93× | 0,25 | ruído |
| kosarak | 0.00085 | 3.247,20 | 1.405,17 | 2,31× | -1.842,02 | melhor |
| kosarak | 0.001 | 276,10 | 105,28 | 2,62× | -170,82 | melhor |
| kosarak | 0.002 | 7,66 | 6,91 | 1,11× | -0,75 | ruído |
| kosarak_x2 | 0.00085 | 3.267,13 | 1.414,97 | 2,31× | -1.852,16 | melhor |
| kosarak_x2 | 0.001 | 275,13 | 105,03 | 2,62× | -170,11 | melhor |
| kosarak_x2 | 0.002 | 7,54 | 7,41 | 1,02× | -0,12 | ruído |
| kosarak_x4 | 0.00085 | 3.260,33 | 1.423,66 | 2,29× | -1.836,67 | melhor |
| kosarak_x4 | 0.001 | 277,32 | 103,97 | 2,67× | -173,35 | melhor |
| kosarak_x4 | 0.002 | 7,60 | 7,43 | 1,02× | -0,18 | ruído |
| kosarak_x8 | 0.00085 | 3.262,87 | 1.432,57 | 2,28× | -1.830,30 | melhor |
| kosarak_x8 | 0.001 | 281,96 | 110,18 | 2,56× | -171,78 | melhor |
| kosarak_x8 | 0.002 | 7,62 | 7,72 | 0,99× | 0,11 | ruído |
| webdocs | 0.08 | 488,50 | 229,19 | 2,13× | -259,31 | melhor |
| webdocs | 0.1 | 47,99 | 19,15 | 2,51× | -28,83 | melhor |
| webdocs | 0.2 | 0,45 | 0,50 | 0,89× | 0,05 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,73× (mín. 0,89×, máx. 2,67×); soma 17.330,8 → 7.445,1 ms; 14 melhores, 0 piores, 7 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 13.691,98 | 13.763,07 | 0,99× | 71,08 | pior |
| T10I4D10M | 0.0002 | 12.305,23 | 12.354,48 | 1,00× | 49,25 | ruído |
| T10I4D10M | 0.001 | 10.797,26 | 10.743,53 | 1,01× | -53,72 | ruído |
| T40I10D1M | 0.0025 | 22.229,74 | 21.013,78 | 1,06× | -1.215,96 | melhor |
| T40I10D1M | 0.005 | 13.725,78 | 13.192,61 | 1,04× | -533,18 | melhor |
| T40I10D1M | 0.01 | 7.717,54 | 7.794,85 | 0,99× | 77,31 | ruído |
| kosarak | 0.00085 | 4.770,44 | 2.910,46 | 1,64× | -1.859,98 | melhor |
| kosarak | 0.001 | 721,13 | 550,68 | 1,31× | -170,45 | melhor |
| kosarak | 0.002 | 256,32 | 258,21 | 0,99× | 1,89 | ruído |
| kosarak_x2 | 0.00085 | 5.079,74 | 3.222,51 | 1,58× | -1.857,24 | melhor |
| kosarak_x2 | 0.001 | 1.010,52 | 836,17 | 1,21× | -174,35 | melhor |
| kosarak_x2 | 0.002 | 421,80 | 409,48 | 1,03× | -12,33 | ruído |
| kosarak_x4 | 0.00085 | 5.653,22 | 3.795,27 | 1,49× | -1.857,95 | melhor |
| kosarak_x4 | 0.001 | 1.556,68 | 1.373,42 | 1,13× | -183,26 | melhor |
| kosarak_x4 | 0.002 | 751,44 | 732,64 | 1,03× | -18,80 | ruído |
| kosarak_x8 | 0.00085 | 6.797,24 | 4.988,53 | 1,36× | -1.808,71 | melhor |
| kosarak_x8 | 0.001 | 2.675,81 | 2.563,64 | 1,04× | -112,17 | melhor |
| kosarak_x8 | 0.002 | 1.387,60 | 1.456,36 | 0,95× | 68,75 | ruído |
| webdocs | 0.08 | 17.733,16 | 17.446,08 | 1,02× | -287,07 | melhor |
| webdocs | 0.1 | 11.295,78 | 10.996,10 | 1,03× | -299,68 | ruído |
| webdocs | 0.2 | 2.538,14 | 2.475,35 | 1,03× | -62,79 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,12× (mín. 0,95×, máx. 1,64×); soma 143.116,6 → 132.877,2 ms; 12 melhores, 1 piores, 8 dentro do ruído.

