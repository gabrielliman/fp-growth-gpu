Comparação `results/large/raw.csv` (gpu_eclat) → `results/tmp/e3_large/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 172,97 | 174,37 | 0,99× | 1,40 | ruído |
| T10I4D10M | 0.0002 | 178,17 | 172,44 | 1,03× | -5,73 | ruído |
| T10I4D10M | 0.001 | 173,71 | 185,00 | 0,94× | 11,30 | ruído |
| T40I10D1M | 0.0025 | 55,11 | 59,73 | 0,92× | 4,62 | pior |
| T40I10D1M | 0.005 | 55,41 | 60,08 | 0,92× | 4,67 | pior |
| T40I10D1M | 0.01 | 55,56 | 59,34 | 0,94× | 3,78 | ruído |
| kosarak | 0.00085 | 20,11 | 19,13 | 1,05× | -0,97 | melhor |
| kosarak | 0.001 | 20,19 | 19,42 | 1,04× | -0,76 | ruído |
| kosarak | 0.002 | 19,61 | 19,41 | 1,01× | -0,20 | ruído |
| kosarak_x2 | 0.00085 | 37,54 | 39,48 | 0,95× | 1,94 | ruído |
| kosarak_x2 | 0.001 | 38,24 | 39,98 | 0,96× | 1,74 | pior |
| kosarak_x2 | 0.002 | 37,51 | 38,90 | 0,96× | 1,39 | ruído |
| kosarak_x4 | 0.00085 | 73,23 | 78,15 | 0,94× | 4,92 | pior |
| kosarak_x4 | 0.001 | 75,11 | 77,32 | 0,97× | 2,22 | ruído |
| kosarak_x4 | 0.002 | 73,81 | 76,94 | 0,96× | 3,13 | ruído |
| kosarak_x8 | 0.00085 | 151,59 | 155,34 | 0,98× | 3,75 | ruído |
| kosarak_x8 | 0.001 | 148,67 | 153,76 | 0,97× | 5,09 | ruído |
| kosarak_x8 | 0.002 | 146,17 | 152,31 | 0,96× | 6,14 | ruído |
| webdocs | 0.08 | 342,48 | 375,39 | 0,91× | 32,91 | pior |
| webdocs | 0.1 | 345,51 | 372,83 | 0,93× | 27,32 | pior |
| webdocs | 0.2 | 342,11 | 371,33 | 0,92× | 29,21 | pior |

**Resumo (leitura):** 21 configurações; média geométrica da razão 0,96× (mín. 0,91×, máx. 1,05×); soma 2.562,8 → 2.700,7 ms; 1 melhores, 7 piores, 13 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 51,98 | 52,53 | 0,99× | 0,55 | ruído |
| T10I4D10M | 0.0002 | 51,74 | 52,02 | 0,99× | 0,27 | ruído |
| T10I4D10M | 0.001 | 47,87 | 48,81 | 0,98× | 0,94 | ruído |
| T40I10D1M | 0.0025 | 5,88 | 5,93 | 0,99× | 0,04 | ruído |
| T40I10D1M | 0.005 | 5,69 | 5,75 | 0,99× | 0,06 | ruído |
| T40I10D1M | 0.01 | 5,23 | 5,24 | 1,00× | 0,01 | ruído |
| kosarak | 0.00085 | 9,33 | 9,42 | 0,99× | 0,10 | ruído |
| kosarak | 0.001 | 8,28 | 8,35 | 0,99× | 0,07 | ruído |
| kosarak | 0.002 | 4,03 | 4,08 | 0,99× | 0,05 | ruído |
| kosarak_x2 | 0.00085 | 18,16 | 18,27 | 0,99× | 0,11 | ruído |
| kosarak_x2 | 0.001 | 15,61 | 15,80 | 0,99× | 0,19 | ruído |
| kosarak_x2 | 0.002 | 7,42 | 7,41 | 1,00× | -0,01 | ruído |
| kosarak_x4 | 0.00085 | 35,47 | 35,60 | 1,00× | 0,13 | ruído |
| kosarak_x4 | 0.001 | 30,43 | 30,68 | 0,99× | 0,25 | ruído |
| kosarak_x4 | 0.002 | 13,90 | 14,19 | 0,98× | 0,28 | ruído |
| kosarak_x8 | 0.00085 | 69,55 | 69,42 | 1,00× | -0,13 | ruído |
| kosarak_x8 | 0.001 | 59,89 | 59,63 | 1,00× | -0,26 | ruído |
| kosarak_x8 | 0.002 | 26,97 | 26,78 | 1,01× | -0,19 | ruído |
| webdocs | 0.08 | 4,31 | 4,23 | 1,02× | -0,08 | ruído |
| webdocs | 0.1 | 3,23 | 3,21 | 1,01× | -0,02 | ruído |
| webdocs | 0.2 | 1,06 | 1,06 | 1,00× | 0,00 | ruído |

**Resumo (transferencia_h2d):** 21 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 476,0 → 478,4 ms; 0 melhores, 0 piores, 21 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 42,23 | 42,68 | 0,99× | 0,45 | ruído |
| T10I4D10M | 0.0002 | 42,51 | 43,09 | 0,99× | 0,58 | ruído |
| T10I4D10M | 0.001 | 42,45 | 42,37 | 1,00× | -0,09 | ruído |
| T40I10D1M | 0.0025 | 16,26 | 16,21 | 1,00× | -0,04 | ruído |
| T40I10D1M | 0.005 | 16,29 | 16,46 | 0,99× | 0,17 | ruído |
| T40I10D1M | 0.01 | 16,44 | 16,70 | 0,98× | 0,26 | ruído |
| kosarak | 0.00085 | 4,08 | 3,98 | 1,02× | -0,09 | ruído |
| kosarak | 0.001 | 4,01 | 3,99 | 1,01× | -0,02 | ruído |
| kosarak | 0.002 | 4,00 | 4,03 | 0,99× | 0,03 | ruído |
| kosarak_x2 | 0.00085 | 7,15 | 7,22 | 0,99× | 0,07 | ruído |
| kosarak_x2 | 0.001 | 7,21 | 7,52 | 0,96× | 0,31 | pior |
| kosarak_x2 | 0.002 | 7,41 | 7,24 | 1,02× | -0,17 | ruído |
| kosarak_x4 | 0.00085 | 14,42 | 14,54 | 0,99× | 0,12 | ruído |
| kosarak_x4 | 0.001 | 14,60 | 14,43 | 1,01× | -0,17 | ruído |
| kosarak_x4 | 0.002 | 14,70 | 14,63 | 1,01× | -0,08 | ruído |
| kosarak_x8 | 0.00085 | 29,02 | 29,01 | 1,00× | -0,02 | ruído |
| kosarak_x8 | 0.001 | 28,58 | 28,73 | 0,99× | 0,14 | ruído |
| kosarak_x8 | 0.002 | 28,59 | 28,72 | 1,00× | 0,13 | ruído |
| webdocs | 0.08 | 180,36 | 181,53 | 0,99× | 1,17 | ruído |
| webdocs | 0.1 | 178,99 | 182,80 | 0,98× | 3,81 | pior |
| webdocs | 0.2 | 180,29 | 181,94 | 0,99× | 1,65 | ruído |

**Resumo (contagem):** 21 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,02×); soma 879,6 → 887,8 ms; 0 melhores, 2 piores, 19 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 19,84 | 20,00 | 0,99× | 0,16 | ruído |
| T10I4D10M | 0.0002 | 9,64 | 9,63 | 1,00× | -0,01 | ruído |
| T10I4D10M | 0.001 | 3,86 | 3,71 | 1,04× | -0,14 | melhor |
| T40I10D1M | 0.0025 | 958,52 | 976,52 | 0,98× | 17,99 | ruído |
| T40I10D1M | 0.005 | 220,42 | 224,57 | 0,98× | 4,15 | ruído |
| T40I10D1M | 0.01 | 4,34 | 3,19 | 1,36× | -1,15 | melhor |
| kosarak | 0.00085 | 1.489,16 | 1.514,64 | 0,98× | 25,48 | ruído |
| kosarak | 0.001 | 96,74 | 99,62 | 0,97× | 2,88 | ruído |
| kosarak | 0.002 | 8,47 | 6,90 | 1,23× | -1,57 | ruído |
| kosarak_x2 | 0.00085 | 1.488,81 | 1.529,89 | 0,97× | 41,08 | pior |
| kosarak_x2 | 0.001 | 97,92 | 100,85 | 0,97× | 2,93 | ruído |
| kosarak_x2 | 0.002 | 7,12 | 6,29 | 1,13× | -0,83 | ruído |
| kosarak_x4 | 0.00085 | 1.497,57 | 1.528,10 | 0,98× | 30,53 | ruído |
| kosarak_x4 | 0.001 | 97,13 | 98,06 | 0,99× | 0,93 | ruído |
| kosarak_x4 | 0.002 | 8,31 | 5,46 | 1,52× | -2,85 | ruído |
| kosarak_x8 | 0.00085 | 1.488,28 | 1.514,00 | 0,98× | 25,73 | ruído |
| kosarak_x8 | 0.001 | 94,08 | 94,09 | 1,00× | 0,01 | ruído |
| kosarak_x8 | 0.002 | 6,21 | 6,01 | 1,03× | -0,20 | ruído |
| webdocs | 0.08 | 214,73 | 214,87 | 1,00× | 0,14 | ruído |
| webdocs | 0.1 | 22,32 | 21,91 | 1,02× | -0,41 | ruído |
| webdocs | 0.2 | 1,49 | 0,27 | 5,56× | -1,22 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,14× (mín. 0,97×, máx. 5,56×); soma 7.835,0 → 7.978,6 ms; 3 melhores, 1 piores, 17 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 34.390,75 | 34.436,62 | 1,00× | 45,87 | pior |
| T10I4D10M | 0.0002 | 9.369,30 | 9.394,66 | 1,00× | 25,36 | ruído |
| T10I4D10M | 0.001 | 2.522,88 | 2.576,52 | 0,98× | 53,64 | pior |
| T40I10D1M | 0.0025 | 6.334,12 | 6.356,49 | 1,00× | 22,37 | pior |
| T40I10D1M | 0.005 | 2.021,10 | 2.026,55 | 1,00× | 5,45 | ruído |
| T40I10D1M | 0.01 | 751,35 | 749,18 | 1,00× | -2,17 | ruído |
| kosarak | 0.00085 | 6.137,27 | 6.180,89 | 0,99× | 43,62 | ruído |
| kosarak | 0.001 | 974,18 | 978,74 | 1,00× | 4,55 | ruído |
| kosarak | 0.002 | 194,92 | 194,27 | 1,00× | -0,65 | ruído |
| kosarak_x2 | 0.00085 | 9.554,44 | 9.602,75 | 0,99× | 48,31 | pior |
| kosarak_x2 | 0.001 | 1.738,26 | 1.753,23 | 0,99× | 14,96 | pior |
| kosarak_x2 | 0.002 | 351,06 | 352,60 | 1,00× | 1,54 | ruído |
| kosarak_x4 | 0.00085 | 18.487,76 | 18.554,27 | 1,00× | 66,51 | pior |
| kosarak_x4 | 0.001 | 3.153,10 | 3.180,72 | 0,99× | 27,62 | ruído |
| kosarak_x4 | 0.002 | 679,75 | 690,85 | 0,98× | 11,10 | ruído |
| kosarak_x8 | 0.00085 | 38.775,72 | 38.804,52 | 1,00× | 28,80 | ruído |
| kosarak_x8 | 0.001 | 6.094,08 | 6.091,88 | 1,00× | -2,20 | ruído |
| kosarak_x8 | 0.002 | 1.342,71 | 1.342,03 | 1,00× | -0,68 | ruído |
| webdocs | 0.08 | 5.751,83 | 5.778,66 | 1,00× | 26,82 | ruído |
| webdocs | 0.1 | 2.520,48 | 2.515,67 | 1,00× | -4,81 | ruído |
| webdocs | 0.2 | 1.211,33 | 1.230,66 | 0,98× | 19,33 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,00×); soma 152.356,4 → 152.791,8 ms; 0 melhores, 6 piores, 15 dentro do ruído.

