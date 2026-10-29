Comparação `results/large/raw.csv` (seq) → `results/tmp/write_large/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 44,12 | 19,88 | 2,22× | -24,24 | melhor |
| T10I4D10M | 0.0002 | 11,92 | 9,42 | 1,27× | -2,50 | ruído |
| T10I4D10M | 0.001 | 3,89 | 4,18 | 0,93× | 0,29 | pior |
| T40I10D1M | 0.0025 | 1.956,71 | 820,69 | 2,38× | -1.136,02 | melhor |
| T40I10D1M | 0.005 | 449,02 | 195,40 | 2,30× | -253,62 | melhor |
| T40I10D1M | 0.01 | 2,87 | 3,07 | 0,93× | 0,20 | pior |
| kosarak | 0.00085 | 3.065,90 | 1.430,05 | 2,14× | -1.635,85 | melhor |
| kosarak | 0.001 | 261,70 | 101,34 | 2,58× | -160,37 | melhor |
| kosarak | 0.002 | 6,51 | 6,93 | 0,94× | 0,42 | ruído |
| kosarak_x2 | 0.00085 | 3.076,28 | 1.440,85 | 2,14× | -1.635,43 | melhor |
| kosarak_x2 | 0.001 | 260,41 | 99,85 | 2,61× | -160,56 | melhor |
| kosarak_x2 | 0.002 | 6,42 | 7,85 | 0,82× | 1,43 | ruído |
| kosarak_x4 | 0.00085 | 3.064,41 | 1.434,16 | 2,14× | -1.630,25 | melhor |
| kosarak_x4 | 0.001 | 260,58 | 98,80 | 2,64× | -161,78 | melhor |
| kosarak_x4 | 0.002 | 6,51 | 6,67 | 0,98× | 0,17 | ruído |
| kosarak_x8 | 0.00085 | 3.050,35 | 1.431,07 | 2,13× | -1.619,28 | melhor |
| kosarak_x8 | 0.001 | 263,61 | 111,52 | 2,36× | -152,09 | melhor |
| kosarak_x8 | 0.002 | 6,66 | 8,98 | 0,74× | 2,32 | pior |
| webdocs | 0.08 | 473,23 | 218,25 | 2,17× | -254,98 | melhor |
| webdocs | 0.1 | 41,11 | 19,69 | 2,09× | -21,42 | melhor |
| webdocs | 0.2 | 1,48 | 1,60 | 0,92× | 0,13 | pior |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,63× (mín. 0,74×, máx. 2,64×); soma 16.313,7 → 7.470,2 ms; 13 melhores, 4 piores, 4 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 49.613,27 | 50.177,83 | 0,99× | 564,56 | ruído |
| T10I4D10M | 0.0002 | 41.376,15 | 41.295,97 | 1,00× | -80,18 | ruído |
| T10I4D10M | 0.001 | 28.995,25 | 28.989,52 | 1,00× | -5,72 | ruído |
| T40I10D1M | 0.0025 | 107.698,28 | 105.724,58 | 1,02× | -1.973,69 | melhor |
| T40I10D1M | 0.005 | 65.451,44 | 63.949,03 | 1,02× | -1.502,41 | melhor |
| T40I10D1M | 0.01 | 35.053,46 | 35.116,35 | 1,00× | 62,89 | ruído |
| kosarak | 0.00085 | 9.147,44 | 7.603,59 | 1,20× | -1.543,85 | melhor |
| kosarak | 0.001 | 1.811,11 | 1.657,08 | 1,09× | -154,03 | melhor |
| kosarak | 0.002 | 646,30 | 645,46 | 1,00× | -0,84 | ruído |
| kosarak_x2 | 0.00085 | 9.499,04 | 7.960,67 | 1,19× | -1.538,37 | melhor |
| kosarak_x2 | 0.001 | 2.133,20 | 1.985,49 | 1,07× | -147,71 | melhor |
| kosarak_x2 | 0.002 | 845,86 | 841,26 | 1,01× | -4,60 | ruído |
| kosarak_x4 | 0.00085 | 10.173,79 | 8.580,20 | 1,19× | -1.593,59 | melhor |
| kosarak_x4 | 0.001 | 2.791,59 | 2.614,87 | 1,07× | -176,72 | melhor |
| kosarak_x4 | 0.002 | 1.253,84 | 1.243,72 | 1,01× | -10,13 | ruído |
| kosarak_x8 | 0.00085 | 11.577,28 | 10.081,32 | 1,15× | -1.495,96 | melhor |
| kosarak_x8 | 0.001 | 4.105,05 | 4.081,67 | 1,01× | -23,38 | ruído |
| kosarak_x8 | 0.002 | 2.064,74 | 2.149,56 | 0,96× | 84,81 | ruído |
| webdocs | 0.08 | 108.917,80 | 108.291,17 | 1,01× | -626,63 | ruído |
| webdocs | 0.1 | 59.601,17 | 59.686,99 | 1,00× | 85,82 | ruído |
| webdocs | 0.2 | 5.744,38 | 5.812,11 | 0,99× | 67,73 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,04× (mín. 0,96×, máx. 1,20×); soma 558.500,4 → 548.488,4 ms; 9 melhores, 0 piores, 12 dentro do ruído.

