Comparação `results/large/raw.csv` (seq) → `results/tmp/e3_large/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 186,90 | 183,11 | 1,02× | -3,79 | ruído |
| T10I4D10M | 0.0002 | 184,47 | 187,14 | 0,99× | 2,67 | ruído |
| T10I4D10M | 0.001 | 191,30 | 186,87 | 1,02× | -4,43 | ruído |
| T40I10D1M | 0.0025 | 58,49 | 61,50 | 0,95× | 3,01 | ruído |
| T40I10D1M | 0.005 | 58,37 | 63,74 | 0,92× | 5,37 | pior |
| T40I10D1M | 0.01 | 58,41 | 63,44 | 0,92× | 5,03 | pior |
| kosarak | 0.00085 | 20,11 | 19,99 | 1,01× | -0,12 | ruído |
| kosarak | 0.001 | 20,62 | 20,41 | 1,01× | -0,21 | ruído |
| kosarak | 0.002 | 20,45 | 20,15 | 1,01× | -0,30 | ruído |
| kosarak_x2 | 0.00085 | 38,75 | 39,90 | 0,97× | 1,15 | ruído |
| kosarak_x2 | 0.001 | 38,89 | 39,71 | 0,98× | 0,82 | ruído |
| kosarak_x2 | 0.002 | 38,70 | 40,04 | 0,97× | 1,34 | pior |
| kosarak_x4 | 0.00085 | 76,39 | 79,23 | 0,96× | 2,84 | ruído |
| kosarak_x4 | 0.001 | 76,33 | 80,58 | 0,95× | 4,26 | ruído |
| kosarak_x4 | 0.002 | 76,20 | 78,31 | 0,97× | 2,11 | pior |
| kosarak_x8 | 0.00085 | 152,90 | 157,93 | 0,97× | 5,03 | ruído |
| kosarak_x8 | 0.001 | 152,10 | 157,00 | 0,97× | 4,90 | pior |
| kosarak_x8 | 0.002 | 151,68 | 156,61 | 0,97× | 4,94 | ruído |
| webdocs | 0.08 | 363,86 | 380,61 | 0,96× | 16,74 | pior |
| webdocs | 0.1 | 352,60 | 380,24 | 0,93× | 27,64 | pior |
| webdocs | 0.2 | 355,17 | 375,49 | 0,95× | 20,32 | pior |

**Resumo (leitura):** 21 configurações; média geométrica da razão 0,97× (mín. 0,92×, máx. 1,02×); soma 2.672,7 → 2.772,0 ms; 0 melhores, 8 piores, 13 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 42,32 | 42,34 | 1,00× | 0,02 | ruído |
| T10I4D10M | 0.0002 | 42,29 | 42,99 | 0,98× | 0,70 | ruído |
| T10I4D10M | 0.001 | 42,39 | 42,51 | 1,00× | 0,12 | ruído |
| T40I10D1M | 0.0025 | 16,13 | 16,22 | 1,00× | 0,08 | ruído |
| T40I10D1M | 0.005 | 16,17 | 16,55 | 0,98× | 0,38 | ruído |
| T40I10D1M | 0.01 | 16,34 | 16,55 | 0,99× | 0,21 | ruído |
| kosarak | 0.00085 | 4,14 | 4,07 | 1,02× | -0,07 | ruído |
| kosarak | 0.001 | 4,08 | 4,05 | 1,01× | -0,03 | ruído |
| kosarak | 0.002 | 4,44 | 4,18 | 1,06× | -0,26 | ruído |
| kosarak_x2 | 0.00085 | 7,45 | 7,39 | 1,01× | -0,06 | ruído |
| kosarak_x2 | 0.001 | 7,46 | 7,15 | 1,04× | -0,31 | ruído |
| kosarak_x2 | 0.002 | 7,71 | 7,27 | 1,06× | -0,45 | ruído |
| kosarak_x4 | 0.00085 | 15,03 | 14,50 | 1,04× | -0,52 | ruído |
| kosarak_x4 | 0.001 | 14,38 | 14,47 | 0,99× | 0,09 | ruído |
| kosarak_x4 | 0.002 | 14,86 | 15,11 | 0,98× | 0,25 | ruído |
| kosarak_x8 | 0.00085 | 29,60 | 28,98 | 1,02× | -0,62 | melhor |
| kosarak_x8 | 0.001 | 28,97 | 29,36 | 0,99× | 0,39 | ruído |
| kosarak_x8 | 0.002 | 29,98 | 29,23 | 1,03× | -0,75 | ruído |
| webdocs | 0.08 | 175,75 | 179,07 | 0,98× | 3,32 | ruído |
| webdocs | 0.1 | 177,08 | 179,31 | 0,99× | 2,23 | ruído |
| webdocs | 0.2 | 177,81 | 181,59 | 0,98× | 3,77 | ruído |

**Resumo (contagem):** 21 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,06×); soma 874,4 → 882,9 ms; 1 melhores, 0 piores, 20 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 19,88 | 19,71 | 1,01× | -0,18 | ruído |
| T10I4D10M | 0.0002 | 9,42 | 9,31 | 1,01× | -0,11 | ruído |
| T10I4D10M | 0.001 | 4,18 | 3,68 | 1,14× | -0,50 | melhor |
| T40I10D1M | 0.0025 | 820,69 | 810,08 | 1,01× | -10,61 | melhor |
| T40I10D1M | 0.005 | 195,40 | 193,95 | 1,01× | -1,45 | ruído |
| T40I10D1M | 0.01 | 3,07 | 3,03 | 1,02× | -0,05 | ruído |
| kosarak | 0.00085 | 1.430,05 | 1.414,79 | 1,01× | -15,26 | ruído |
| kosarak | 0.001 | 101,34 | 102,69 | 0,99× | 1,35 | ruído |
| kosarak | 0.002 | 6,93 | 8,61 | 0,80× | 1,68 | ruído |
| kosarak_x2 | 0.00085 | 1.440,85 | 1.428,69 | 1,01× | -12,15 | ruído |
| kosarak_x2 | 0.001 | 99,85 | 101,42 | 0,98× | 1,56 | ruído |
| kosarak_x2 | 0.002 | 7,85 | 8,86 | 0,89× | 1,02 | ruído |
| kosarak_x4 | 0.00085 | 1.434,16 | 1.435,97 | 1,00× | 1,81 | ruído |
| kosarak_x4 | 0.001 | 98,80 | 101,94 | 0,97× | 3,14 | ruído |
| kosarak_x4 | 0.002 | 6,67 | 8,91 | 0,75× | 2,23 | pior |
| kosarak_x8 | 0.00085 | 1.431,07 | 1.427,04 | 1,00× | -4,03 | ruído |
| kosarak_x8 | 0.001 | 111,52 | 108,57 | 1,03× | -2,95 | ruído |
| kosarak_x8 | 0.002 | 8,98 | 8,82 | 1,02× | -0,15 | ruído |
| webdocs | 0.08 | 218,25 | 216,21 | 1,01× | -2,05 | ruído |
| webdocs | 0.1 | 19,69 | 19,65 | 1,00× | -0,04 | ruído |
| webdocs | 0.2 | 1,60 | 0,32 | 4,95× | -1,28 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,06× (mín. 0,75×, máx. 4,95×); soma 7.470,2 → 7.432,2 ms; 3 melhores, 1 piores, 17 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 50.177,83 | 50.381,22 | 1,00× | 203,39 | ruído |
| T10I4D10M | 0.0002 | 41.295,97 | 41.402,57 | 1,00× | 106,60 | ruído |
| T10I4D10M | 0.001 | 28.989,52 | 29.276,45 | 0,99× | 286,93 | ruído |
| T40I10D1M | 0.0025 | 105.724,58 | 107.039,03 | 0,99× | 1.314,45 | ruído |
| T40I10D1M | 0.005 | 63.949,03 | 65.139,19 | 0,98× | 1.190,16 | ruído |
| T40I10D1M | 0.01 | 35.116,35 | 35.722,44 | 0,98× | 606,10 | pior |
| kosarak | 0.00085 | 7.603,59 | 7.611,66 | 1,00× | 8,07 | ruído |
| kosarak | 0.001 | 1.657,08 | 1.679,02 | 0,99× | 21,93 | ruído |
| kosarak | 0.002 | 645,46 | 652,80 | 0,99× | 7,34 | ruído |
| kosarak_x2 | 0.00085 | 7.960,67 | 7.972,42 | 1,00× | 11,75 | ruído |
| kosarak_x2 | 0.001 | 1.985,49 | 1.975,84 | 1,00× | -9,65 | ruído |
| kosarak_x2 | 0.002 | 841,26 | 850,65 | 0,99× | 9,39 | ruído |
| kosarak_x4 | 0.00085 | 8.580,20 | 8.635,80 | 0,99× | 55,60 | pior |
| kosarak_x4 | 0.001 | 2.614,87 | 2.650,62 | 0,99× | 35,75 | pior |
| kosarak_x4 | 0.002 | 1.243,72 | 1.274,23 | 0,98× | 30,52 | pior |
| kosarak_x8 | 0.00085 | 10.081,32 | 9.965,35 | 1,01× | -115,97 | melhor |
| kosarak_x8 | 0.001 | 4.081,67 | 3.963,92 | 1,03× | -117,75 | melhor |
| kosarak_x8 | 0.002 | 2.149,56 | 2.102,49 | 1,02× | -47,06 | ruído |
| webdocs | 0.08 | 108.291,17 | 109.387,33 | 0,99× | 1.096,16 | ruído |
| webdocs | 0.1 | 59.686,99 | 60.327,43 | 0,99× | 640,44 | ruído |
| webdocs | 0.2 | 5.812,11 | 5.847,92 | 0,99× | 35,81 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 0,99× (mín. 0,98×, máx. 1,03×); soma 548.488,4 → 553.858,4 ms; 2 melhores, 4 piores, 15 dentro do ruído.

