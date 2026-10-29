Comparação `results/large/raw.csv` (cpu_omp) → `results/tmp/e3_large/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 177,95 | 186,24 | 0,96× | 8,29 | pior |
| T10I4D10M | 0.0002 | 179,45 | 184,06 | 0,97× | 4,61 | ruído |
| T10I4D10M | 0.001 | 175,65 | 185,17 | 0,95× | 9,53 | ruído |
| T40I10D1M | 0.0025 | 56,63 | 61,77 | 0,92× | 5,13 | pior |
| T40I10D1M | 0.005 | 55,31 | 61,42 | 0,90× | 6,11 | pior |
| T40I10D1M | 0.01 | 56,37 | 61,60 | 0,92× | 5,23 | pior |
| kosarak | 0.00085 | 20,71 | 19,94 | 1,04× | -0,77 | ruído |
| kosarak | 0.001 | 20,11 | 20,37 | 0,99× | 0,27 | ruído |
| kosarak | 0.002 | 20,10 | 20,10 | 1,00× | 0,00 | ruído |
| kosarak_x2 | 0.00085 | 38,53 | 40,92 | 0,94× | 2,39 | pior |
| kosarak_x2 | 0.001 | 37,89 | 39,99 | 0,95× | 2,10 | pior |
| kosarak_x2 | 0.002 | 38,05 | 40,48 | 0,94× | 2,43 | pior |
| kosarak_x4 | 0.00085 | 75,91 | 78,92 | 0,96× | 3,01 | pior |
| kosarak_x4 | 0.001 | 75,65 | 78,68 | 0,96× | 3,04 | ruído |
| kosarak_x4 | 0.002 | 74,80 | 78,73 | 0,95× | 3,92 | pior |
| kosarak_x8 | 0.00085 | 146,66 | 155,91 | 0,94× | 9,25 | pior |
| kosarak_x8 | 0.001 | 148,26 | 155,13 | 0,96× | 6,87 | ruído |
| kosarak_x8 | 0.002 | 151,51 | 155,60 | 0,97× | 4,09 | ruído |
| webdocs | 0.08 | 350,99 | 373,88 | 0,94× | 22,89 | ruído |
| webdocs | 0.1 | 353,99 | 381,49 | 0,93× | 27,50 | pior |
| webdocs | 0.2 | 343,71 | 374,02 | 0,92× | 30,31 | pior |

**Resumo (leitura):** 21 configurações; média geométrica da razão 0,95× (mín. 0,90×, máx. 1,04×); soma 2.598,2 → 2.754,4 ms; 0 melhores, 12 piores, 9 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 15,16 | 15,22 | 1,00× | 0,06 | ruído |
| T10I4D10M | 0.0002 | 15,16 | 15,42 | 0,98× | 0,26 | ruído |
| T10I4D10M | 0.001 | 15,24 | 15,23 | 1,00× | -0,01 | ruído |
| T40I10D1M | 0.0025 | 6,30 | 6,73 | 0,94× | 0,43 | pior |
| T40I10D1M | 0.005 | 6,56 | 15,32 | 0,43× | 8,76 | pior |
| T40I10D1M | 0.01 | 6,60 | 7,69 | 0,86× | 1,09 | ruído |
| kosarak | 0.00085 | 1,26 | 1,23 | 1,03× | -0,03 | ruído |
| kosarak | 0.001 | 1,28 | 1,28 | 1,01× | -0,01 | ruído |
| kosarak | 0.002 | 1,32 | 1,22 | 1,08× | -0,10 | ruído |
| kosarak_x2 | 0.00085 | 2,19 | 5,51 | 0,40× | 3,32 | ruído |
| kosarak_x2 | 0.001 | 2,14 | 2,29 | 0,94× | 0,14 | ruído |
| kosarak_x2 | 0.002 | 2,34 | 4,86 | 0,48× | 2,52 | ruído |
| kosarak_x4 | 0.00085 | 5,26 | 5,61 | 0,94× | 0,35 | ruído |
| kosarak_x4 | 0.001 | 6,97 | 5,59 | 1,25× | -1,38 | ruído |
| kosarak_x4 | 0.002 | 5,26 | 5,25 | 1,00× | -0,01 | ruído |
| kosarak_x8 | 0.00085 | 10,15 | 12,67 | 0,80× | 2,52 | ruído |
| kosarak_x8 | 0.001 | 10,25 | 10,24 | 1,00× | -0,01 | ruído |
| kosarak_x8 | 0.002 | 10,98 | 10,16 | 1,08× | -0,82 | ruído |
| webdocs | 0.08 | 116,80 | 117,33 | 1,00× | 0,53 | ruído |
| webdocs | 0.1 | 117,08 | 121,07 | 0,97× | 3,99 | ruído |
| webdocs | 0.2 | 122,41 | 121,82 | 1,00× | -0,59 | ruído |

**Resumo (contagem):** 21 configurações; média geométrica da razão 0,88× (mín. 0,40×, máx. 1,25×); soma 480,7 → 501,7 ms; 0 melhores, 2 piores, 19 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 20,99 | 21,56 | 0,97× | 0,57 | ruído |
| T10I4D10M | 0.0002 | 10,70 | 10,52 | 1,02× | -0,18 | ruído |
| T10I4D10M | 0.001 | 5,55 | 4,62 | 1,20× | -0,93 | melhor |
| T40I10D1M | 0.0025 | 824,77 | 817,08 | 1,01× | -7,69 | ruído |
| T40I10D1M | 0.005 | 200,10 | 205,78 | 0,97× | 5,68 | ruído |
| T40I10D1M | 0.01 | 3,80 | 3,72 | 1,02× | -0,08 | ruído |
| kosarak | 0.00085 | 1.405,17 | 1.408,74 | 1,00× | 3,56 | ruído |
| kosarak | 0.001 | 105,28 | 108,07 | 0,97× | 2,80 | ruído |
| kosarak | 0.002 | 6,91 | 7,27 | 0,95× | 0,36 | ruído |
| kosarak_x2 | 0.00085 | 1.414,97 | 1.427,40 | 0,99× | 12,43 | ruído |
| kosarak_x2 | 0.001 | 105,03 | 110,97 | 0,95× | 5,95 | ruído |
| kosarak_x2 | 0.002 | 7,41 | 6,68 | 1,11× | -0,74 | ruído |
| kosarak_x4 | 0.00085 | 1.423,66 | 1.410,33 | 1,01× | -13,32 | ruído |
| kosarak_x4 | 0.001 | 103,97 | 105,79 | 0,98× | 1,83 | ruído |
| kosarak_x4 | 0.002 | 7,43 | 6,89 | 1,08× | -0,53 | ruído |
| kosarak_x8 | 0.00085 | 1.432,57 | 1.423,77 | 1,01× | -8,80 | ruído |
| kosarak_x8 | 0.001 | 110,18 | 110,74 | 0,99× | 0,56 | ruído |
| kosarak_x8 | 0.002 | 7,72 | 7,21 | 1,07× | -0,51 | ruído |
| webdocs | 0.08 | 229,19 | 232,71 | 0,98× | 3,52 | ruído |
| webdocs | 0.1 | 19,15 | 19,59 | 0,98× | 0,44 | ruído |
| webdocs | 0.2 | 0,50 | 0,36 | 1,40× | -0,14 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,03× (mín. 0,95×, máx. 1,40×); soma 7.445,1 → 7.449,8 ms; 2 melhores, 0 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 13.763,07 | 13.813,10 | 1,00× | 50,04 | pior |
| T10I4D10M | 0.0002 | 12.354,48 | 12.513,17 | 0,99× | 158,70 | pior |
| T10I4D10M | 0.001 | 10.743,53 | 10.844,07 | 0,99× | 100,54 | ruído |
| T40I10D1M | 0.0025 | 21.013,78 | 21.138,45 | 0,99× | 124,68 | pior |
| T40I10D1M | 0.005 | 13.192,61 | 13.509,52 | 0,98× | 316,92 | pior |
| T40I10D1M | 0.01 | 7.794,85 | 7.993,02 | 0,98× | 198,17 | ruído |
| kosarak | 0.00085 | 2.910,46 | 2.923,49 | 1,00× | 13,03 | ruído |
| kosarak | 0.001 | 550,68 | 568,07 | 0,97× | 17,40 | ruído |
| kosarak | 0.002 | 258,21 | 259,17 | 1,00× | 0,96 | ruído |
| kosarak_x2 | 0.00085 | 3.222,51 | 3.270,60 | 0,99× | 48,09 | ruído |
| kosarak_x2 | 0.001 | 836,17 | 850,00 | 0,98× | 13,82 | ruído |
| kosarak_x2 | 0.002 | 409,48 | 428,27 | 0,96× | 18,79 | ruído |
| kosarak_x4 | 0.00085 | 3.795,27 | 3.824,99 | 0,99× | 29,72 | ruído |
| kosarak_x4 | 0.001 | 1.373,42 | 1.417,22 | 0,97× | 43,80 | pior |
| kosarak_x4 | 0.002 | 732,64 | 762,55 | 0,96× | 29,91 | ruído |
| kosarak_x8 | 0.00085 | 4.988,53 | 5.002,78 | 1,00× | 14,24 | ruído |
| kosarak_x8 | 0.001 | 2.563,64 | 2.525,84 | 1,01× | -37,80 | melhor |
| kosarak_x8 | 0.002 | 1.456,36 | 1.392,81 | 1,05× | -63,54 | melhor |
| webdocs | 0.08 | 17.446,08 | 17.597,72 | 0,99× | 151,63 | ruído |
| webdocs | 0.1 | 10.996,10 | 11.211,26 | 0,98× | 215,16 | ruído |
| webdocs | 0.2 | 2.475,35 | 2.503,81 | 0,99× | 28,46 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 0,99× (mín. 0,96×, máx. 1,05×); soma 132.877,2 → 134.349,9 ms; 2 melhores, 5 piores, 14 dentro do ruído.

