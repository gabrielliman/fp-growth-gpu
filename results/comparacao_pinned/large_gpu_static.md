Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/pin_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 191,50 | 177,55 | 1,08× | -13,95 | ruído |
| T10I4D10M | 0.0002 | 195,62 | 181,44 | 1,08× | -14,19 | ruído |
| T10I4D10M | 0.001 | 194,25 | 182,86 | 1,06× | -11,38 | ruído |
| T40I10D1M | 0.0025 | 64,00 | 58,15 | 1,10× | -5,85 | melhor |
| T40I10D1M | 0.005 | 62,67 | 57,94 | 1,08× | -4,74 | ruído |
| T40I10D1M | 0.01 | 63,28 | 59,06 | 1,07× | -4,22 | melhor |
| kosarak | 0.00085 | 21,42 | 20,07 | 1,07× | -1,34 | melhor |
| kosarak | 0.001 | 21,45 | 20,10 | 1,07× | -1,34 | ruído |
| kosarak | 0.002 | 21,07 | 20,34 | 1,04× | -0,73 | melhor |
| kosarak_x2 | 0.00085 | 41,16 | 41,12 | 1,00× | -0,04 | ruído |
| kosarak_x2 | 0.001 | 39,95 | 41,16 | 0,97× | 1,21 | ruído |
| kosarak_x2 | 0.002 | 41,45 | 41,16 | 1,01× | -0,28 | ruído |
| kosarak_x4 | 0.00085 | 81,14 | 79,06 | 1,03× | -2,08 | ruído |
| kosarak_x4 | 0.001 | 80,20 | 78,26 | 1,02× | -1,93 | ruído |
| kosarak_x4 | 0.002 | 81,43 | 80,84 | 1,01× | -0,60 | ruído |
| kosarak_x8 | 0.00085 | 163,33 | 159,00 | 1,03× | -4,34 | ruído |
| kosarak_x8 | 0.001 | 158,90 | 150,96 | 1,05× | -7,94 | ruído |
| kosarak_x8 | 0.002 | 163,35 | 154,09 | 1,06× | -9,26 | ruído |
| webdocs | 0.08 | 384,32 | 359,41 | 1,07× | -24,91 | ruído |
| webdocs | 0.1 | 386,74 | 351,77 | 1,10× | -34,97 | melhor |
| webdocs | 0.2 | 397,56 | 372,92 | 1,07× | -24,64 | ruído |

**Resumo (leitura):** 21 configurações; média geométrica da razão 1,05× (mín. 0,97×, máx. 1,10×); soma 2.854,8 → 2.687,3 ms; 5 melhores, 0 piores, 16 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 25,26 | 24,27 | 1,04× | -0,99 | melhor |
| T10I4D10M | 0.0002 | 13,38 | 13,41 | 1,00× | 0,04 | ruído |
| T10I4D10M | 0.001 | 1,11 | 1,04 | 1,06× | -0,06 | melhor |
| T40I10D1M | 0.0025 | 79,74 | 64,97 | 1,23× | -14,76 | melhor |
| T40I10D1M | 0.005 | 35,03 | 31,43 | 1,11× | -3,61 | melhor |
| T40I10D1M | 0.01 | 9,05 | 8,96 | 1,01× | -0,09 | ruído |
| kosarak | 0.00085 | 56,54 | 35,16 | 1,61× | -21,38 | melhor |
| kosarak | 0.001 | 15,17 | 3,76 | 4,04× | -11,41 | melhor |
| kosarak | 0.002 | 1,28 | 1,09 | 1,17× | -0,19 | melhor |
| kosarak_x2 | 0.00085 | 57,47 | 35,47 | 1,62× | -22,00 | melhor |
| kosarak_x2 | 0.001 | 15,32 | 3,85 | 3,98× | -11,47 | melhor |
| kosarak_x2 | 0.002 | 1,45 | 1,12 | 1,29× | -0,33 | melhor |
| kosarak_x4 | 0.00085 | 57,66 | 35,62 | 1,62× | -22,04 | melhor |
| kosarak_x4 | 0.001 | 15,71 | 3,84 | 4,09× | -11,87 | melhor |
| kosarak_x4 | 0.002 | 1,22 | 1,12 | 1,08× | -0,09 | ruído |
| kosarak_x8 | 0.00085 | 57,60 | 35,63 | 1,62× | -21,97 | melhor |
| kosarak_x8 | 0.001 | 15,34 | 3,90 | 3,94× | -11,45 | melhor |
| kosarak_x8 | 0.002 | 1,19 | 1,09 | 1,09× | -0,09 | melhor |
| webdocs | 0.08 | 66,23 | 62,31 | 1,06× | -3,92 | melhor |
| webdocs | 0.1 | 25,79 | 23,96 | 1,08× | -1,84 | melhor |
| webdocs | 0.2 | 0,60 | 0,61 | 0,98× | 0,01 | ruído |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 1,51× (mín. 0,98×, máx. 4,09×); soma 552,1 → 392,6 ms; 17 melhores, 0 piores, 4 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2,51 | 4,15 | 0,60× | 1,64 | pior |
| T10I4D10M | 0.0002 | 1,72 | 1,43 | 1,20× | -0,29 | melhor |
| T10I4D10M | 0.001 | 0,89 | 0,55 | 1,62× | -0,34 | melhor |
| T40I10D1M | 0.0025 | 35,92 | 45,67 | 0,79× | 9,76 | pior |
| T40I10D1M | 0.005 | 9,32 | 15,68 | 0,59× | 6,36 | pior |
| T40I10D1M | 0.01 | 1,42 | 0,46 | 3,06× | -0,96 | melhor |
| kosarak | 0.00085 | 48,26 | 59,12 | 0,82× | 10,86 | pior |
| kosarak | 0.001 | 5,93 | 11,37 | 0,52× | 5,44 | pior |
| kosarak | 0.002 | 1,82 | 0,89 | 2,06× | -0,94 | melhor |
| kosarak_x2 | 0.00085 | 49,37 | 59,73 | 0,83× | 10,36 | pior |
| kosarak_x2 | 0.001 | 5,89 | 10,98 | 0,54× | 5,09 | pior |
| kosarak_x2 | 0.002 | 1,83 | 1,04 | 1,76× | -0,79 | melhor |
| kosarak_x4 | 0.00085 | 48,26 | 59,66 | 0,81× | 11,40 | pior |
| kosarak_x4 | 0.001 | 5,62 | 10,43 | 0,54× | 4,81 | pior |
| kosarak_x4 | 0.002 | 1,62 | 0,79 | 2,04× | -0,82 | melhor |
| kosarak_x8 | 0.00085 | 47,57 | 59,26 | 0,80× | 11,70 | pior |
| kosarak_x8 | 0.001 | 4,91 | 9,40 | 0,52× | 4,49 | pior |
| kosarak_x8 | 0.002 | 1,09 | 0,79 | 1,38× | -0,30 | melhor |
| webdocs | 0.08 | 9,04 | 15,01 | 0,60× | 5,97 | pior |
| webdocs | 0.1 | 2,67 | 4,76 | 0,56× | 2,09 | pior |
| webdocs | 0.2 | 1,61 | 0,19 | 8,40× | -1,42 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,03× (mín. 0,52×, máx. 8,40×); soma 287,2 → 371,4 ms; 8 melhores, 13 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.983,35 | 2.969,32 | 1,00× | -14,03 | ruído |
| T10I4D10M | 0.0002 | 1.353,81 | 1.351,58 | 1,00× | -2,23 | ruído |
| T10I4D10M | 0.001 | 454,36 | 443,58 | 1,02× | -10,78 | melhor |
| T40I10D1M | 0.0025 | 8.916,68 | 8.890,43 | 1,00× | -26,25 | melhor |
| T40I10D1M | 0.005 | 2.718,48 | 2.725,79 | 1,00× | 7,30 | ruído |
| T40I10D1M | 0.01 | 689,54 | 683,92 | 1,01× | -5,61 | melhor |
| kosarak | 0.00085 | 9.558,66 | 9.569,08 | 1,00× | 10,42 | ruído |
| kosarak | 0.001 | 572,37 | 566,32 | 1,01× | -6,05 | ruído |
| kosarak | 0.002 | 71,13 | 69,27 | 1,03× | -1,86 | ruído |
| kosarak_x2 | 0.00085 | 9.546,60 | 9.544,02 | 1,00× | -2,58 | ruído |
| kosarak_x2 | 0.001 | 601,84 | 597,06 | 1,01× | -4,78 | ruído |
| kosarak_x2 | 0.002 | 99,12 | 101,18 | 0,98× | 2,06 | ruído |
| kosarak_x4 | 0.00085 | 9.626,33 | 9.601,18 | 1,00× | -25,15 | ruído |
| kosarak_x4 | 0.001 | 657,22 | 650,46 | 1,01× | -6,76 | melhor |
| kosarak_x4 | 0.002 | 158,85 | 156,45 | 1,02× | -2,40 | ruído |
| kosarak_x8 | 0.00085 | 9.770,08 | 9.742,88 | 1,00× | -27,20 | ruído |
| kosarak_x8 | 0.001 | 774,14 | 758,39 | 1,02× | -15,75 | melhor |
| kosarak_x8 | 0.002 | 268,79 | 260,01 | 1,03× | -8,79 | ruído |
| webdocs | 0.08 | 11.874,93 | 11.809,25 | 1,01× | -65,67 | melhor |
| webdocs | 0.1 | 4.251,99 | 4.227,91 | 1,01× | -24,08 | ruído |
| webdocs | 0.2 | 652,99 | 627,07 | 1,04× | -25,92 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,04×); soma 75.601,3 → 75.345,1 ms; 6 melhores, 0 piores, 15 dentro do ruído.

