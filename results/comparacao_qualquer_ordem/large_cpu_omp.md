Comparação `results/large/raw.csv` (cpu_omp) → `results/tmp/any_large/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 46,05 | 9,18 | 5,02× | -36,87 | melhor |
| T10I4D10M | 0.0002 | 12,76 | 3,22 | 3,96× | -9,54 | melhor |
| T10I4D10M | 0.001 | 5,37 | 1,18 | 4,54× | -4,18 | melhor |
| T40I10D1M | 0.0025 | 2.064,78 | 246,26 | 8,38× | -1.818,52 | melhor |
| T40I10D1M | 0.005 | 482,92 | 61,47 | 7,86× | -421,45 | melhor |
| T40I10D1M | 0.01 | 3,55 | 0,87 | 4,10× | -2,69 | melhor |
| kosarak | 0.00085 | 3.247,20 | 319,21 | 10,17× | -2.927,99 | melhor |
| kosarak | 0.001 | 276,10 | 31,83 | 8,67× | -244,27 | melhor |
| kosarak | 0.002 | 7,66 | 1,55 | 4,94× | -6,11 | melhor |
| kosarak_x2 | 0.00085 | 3.267,13 | 323,43 | 10,10× | -2.943,70 | melhor |
| kosarak_x2 | 0.001 | 275,13 | 31,35 | 8,77× | -243,78 | melhor |
| kosarak_x2 | 0.002 | 7,54 | 1,56 | 4,82× | -5,97 | melhor |
| kosarak_x4 | 0.00085 | 3.260,33 | 321,89 | 10,13× | -2.938,44 | melhor |
| kosarak_x4 | 0.001 | 277,32 | 30,78 | 9,01× | -246,54 | melhor |
| kosarak_x4 | 0.002 | 7,60 | 1,57 | 4,85× | -6,04 | melhor |
| kosarak_x8 | 0.00085 | 3.262,87 | 322,34 | 10,12× | -2.940,53 | melhor |
| kosarak_x8 | 0.001 | 281,96 | 32,01 | 8,81× | -249,95 | melhor |
| kosarak_x8 | 0.002 | 7,62 | 1,61 | 4,73× | -6,00 | melhor |
| webdocs | 0.08 | 488,50 | 51,69 | 9,45× | -436,81 | melhor |
| webdocs | 0.1 | 47,99 | 7,79 | 6,16× | -40,20 | melhor |
| webdocs | 0.2 | 0,45 | 0,19 | 2,38× | -0,26 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 6,50× (mín. 2,38×, máx. 10,17×); soma 17.330,8 → 1.801,0 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 13.691,98 | 13.855,71 | 0,99× | 163,73 | pior |
| T10I4D10M | 0.0002 | 12.305,23 | 12.404,14 | 0,99× | 98,91 | ruído |
| T10I4D10M | 0.001 | 10.797,26 | 10.898,82 | 0,99× | 101,57 | ruído |
| T40I10D1M | 0.0025 | 22.229,74 | 20.467,33 | 1,09× | -1.762,41 | melhor |
| T40I10D1M | 0.005 | 13.725,78 | 13.113,76 | 1,05× | -612,02 | melhor |
| T40I10D1M | 0.01 | 7.717,54 | 7.816,64 | 0,99× | 99,10 | ruído |
| kosarak | 0.00085 | 4.770,44 | 1.853,50 | 2,57× | -2.916,93 | melhor |
| kosarak | 0.001 | 721,13 | 485,25 | 1,49× | -235,88 | melhor |
| kosarak | 0.002 | 256,32 | 253,76 | 1,01× | -2,55 | ruído |
| kosarak_x2 | 0.00085 | 5.079,74 | 2.137,05 | 2,38× | -2.942,69 | melhor |
| kosarak_x2 | 0.001 | 1.010,52 | 770,57 | 1,31× | -239,96 | melhor |
| kosarak_x2 | 0.002 | 421,80 | 407,59 | 1,03× | -14,22 | ruído |
| kosarak_x4 | 0.00085 | 5.653,22 | 2.714,28 | 2,08× | -2.938,95 | melhor |
| kosarak_x4 | 0.001 | 1.556,68 | 1.308,85 | 1,19× | -247,83 | melhor |
| kosarak_x4 | 0.002 | 751,44 | 723,31 | 1,04× | -28,13 | ruído |
| kosarak_x8 | 0.00085 | 6.797,24 | 3.871,40 | 1,76× | -2.925,84 | melhor |
| kosarak_x8 | 0.001 | 2.675,81 | 2.386,54 | 1,12× | -289,27 | melhor |
| kosarak_x8 | 0.002 | 1.387,60 | 1.373,57 | 1,01× | -14,04 | ruído |
| webdocs | 0.08 | 17.733,16 | 17.468,71 | 1,02× | -264,45 | melhor |
| webdocs | 0.1 | 11.295,78 | 11.139,93 | 1,01× | -155,85 | melhor |
| webdocs | 0.2 | 2.538,14 | 2.547,92 | 1,00× | 9,78 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,23× (mín. 0,99×, máx. 2,57×); soma 143.116,6 → 127.998,6 ms; 12 melhores, 1 piores, 8 dentro do ruído.

