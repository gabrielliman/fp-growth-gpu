Comparação `results/large/raw.csv` (gpu_eclat) → `results/tmp/read_large/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 826,78 | 179,77 | 4,60× | -647,02 | melhor |
| T10I4D10M | 0.0002 | 820,37 | 177,59 | 4,62× | -642,79 | melhor |
| T10I4D10M | 0.001 | 813,23 | 178,11 | 4,57× | -635,11 | melhor |
| T40I10D1M | 0.0025 | 319,26 | 57,79 | 5,52× | -261,48 | melhor |
| T40I10D1M | 0.005 | 318,22 | 56,24 | 5,66× | -261,98 | melhor |
| T40I10D1M | 0.01 | 318,13 | 57,98 | 5,49× | -260,15 | melhor |
| kosarak | 0.00085 | 152,00 | 20,15 | 7,55× | -131,86 | melhor |
| kosarak | 0.001 | 150,46 | 20,36 | 7,39× | -130,10 | melhor |
| kosarak | 0.002 | 149,91 | 20,00 | 7,50× | -129,91 | melhor |
| kosarak_x2 | 0.00085 | 299,73 | 38,64 | 7,76× | -261,09 | melhor |
| kosarak_x2 | 0.001 | 296,01 | 38,30 | 7,73× | -257,71 | melhor |
| kosarak_x2 | 0.002 | 304,01 | 39,60 | 7,68× | -264,41 | melhor |
| kosarak_x4 | 0.00085 | 602,64 | 75,68 | 7,96× | -526,96 | melhor |
| kosarak_x4 | 0.001 | 596,63 | 75,93 | 7,86× | -520,69 | melhor |
| kosarak_x4 | 0.002 | 597,12 | 74,85 | 7,98× | -522,28 | melhor |
| kosarak_x8 | 0.00085 | 1.200,14 | 149,23 | 8,04× | -1.050,91 | melhor |
| kosarak_x8 | 0.001 | 1.201,36 | 151,04 | 7,95× | -1.050,32 | melhor |
| kosarak_x8 | 0.002 | 1.197,83 | 149,50 | 8,01× | -1.048,33 | melhor |
| webdocs | 0.08 | 3.071,76 | 359,49 | 8,54× | -2.712,27 | melhor |
| webdocs | 0.1 | 3.078,82 | 361,09 | 8,53× | -2.717,74 | melhor |
| webdocs | 0.2 | 3.081,47 | 368,20 | 8,37× | -2.713,27 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 6,96× (mín. 4,57×, máx. 8,54×); soma 19.395,9 → 2.649,5 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 34.233,95 | 34.104,41 | 1,00× | -129,54 | melhor |
| T10I4D10M | 0.0002 | 9.201,07 | 9.079,66 | 1,01× | -121,42 | melhor |
| T10I4D10M | 0.001 | 2.380,28 | 2.260,22 | 1,05× | -120,06 | melhor |
| T40I10D1M | 0.0025 | 5.358,18 | 5.297,78 | 1,01× | -60,40 | melhor |
| T40I10D1M | 0.005 | 1.788,60 | 1.728,94 | 1,03× | -59,66 | melhor |
| T40I10D1M | 0.01 | 727,58 | 678,67 | 1,07× | -48,91 | melhor |
| kosarak | 0.00085 | 4.605,14 | 4.594,32 | 1,00× | -10,82 | ruído |
| kosarak | 0.001 | 841,95 | 841,79 | 1,00× | -0,16 | ruído |
| kosarak | 0.002 | 159,93 | 160,06 | 1,00× | 0,13 | ruído |
| kosarak_x2 | 0.00085 | 8.003,11 | 7.980,20 | 1,00× | -22,91 | melhor |
| kosarak_x2 | 0.001 | 1.586,34 | 1.573,00 | 1,01× | -13,34 | melhor |
| kosarak_x2 | 0.002 | 304,90 | 289,48 | 1,05× | -15,41 | melhor |
| kosarak_x4 | 0.00085 | 16.871,96 | 16.845,87 | 1,00× | -26,09 | melhor |
| kosarak_x4 | 0.001 | 2.952,92 | 2.918,37 | 1,01× | -34,56 | melhor |
| kosarak_x4 | 0.002 | 603,49 | 571,45 | 1,06× | -32,04 | melhor |
| kosarak_x8 | 0.00085 | 37.045,31 | 36.994,32 | 1,00× | -50,98 | melhor |
| kosarak_x8 | 0.001 | 5.792,77 | 5.738,56 | 1,01× | -54,21 | melhor |
| kosarak_x8 | 0.002 | 1.189,92 | 1.139,26 | 1,04× | -50,66 | melhor |
| webdocs | 0.08 | 5.317,03 | 5.175,28 | 1,03× | -141,75 | melhor |
| webdocs | 0.1 | 2.233,30 | 2.120,92 | 1,05× | -112,39 | melhor |
| webdocs | 0.2 | 916,41 | 856,67 | 1,07× | -59,74 | melhor |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,02× (mín. 1,00×, máx. 1,07×); soma 142.114,2 → 140.949,2 ms; 18 melhores, 0 piores, 3 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 35.214,38 | 34.443,06 | 1,02× | -771,32 | melhor |
| T10I4D10M | 0.0002 | 10.140,09 | 9.377,38 | 1,08× | -762,71 | melhor |
| T10I4D10M | 0.001 | 3.292,77 | 2.536,78 | 1,30× | -755,99 | melhor |
| T40I10D1M | 0.0025 | 7.809,89 | 7.539,15 | 1,04× | -270,74 | melhor |
| T40I10D1M | 0.005 | 2.616,35 | 2.300,02 | 1,14× | -316,32 | melhor |
| T40I10D1M | 0.01 | 1.059,75 | 749,93 | 1,41× | -309,82 | melhor |
| kosarak | 0.00085 | 7.830,14 | 7.784,94 | 1,01× | -45,20 | ruído |
| kosarak | 0.001 | 1.241,22 | 1.122,44 | 1,11× | -118,78 | melhor |
| kosarak | 0.002 | 324,85 | 194,73 | 1,67× | -130,12 | melhor |
| kosarak_x2 | 0.00085 | 11.358,40 | 11.234,13 | 1,01× | -124,27 | melhor |
| kosarak_x2 | 0.001 | 2.148,93 | 1.890,17 | 1,14× | -258,76 | melhor |
| kosarak_x2 | 0.002 | 632,41 | 351,71 | 1,80× | -280,70 | melhor |
| kosarak_x4 | 0.00085 | 20.604,23 | 20.178,35 | 1,02× | -425,88 | melhor |
| kosarak_x4 | 0.001 | 3.842,62 | 3.296,65 | 1,17× | -545,96 | melhor |
| kosarak_x4 | 0.002 | 1.236,68 | 679,52 | 1,82× | -557,16 | melhor |
| kosarak_x8 | 0.00085 | 41.428,95 | 40.481,71 | 1,02× | -947,24 | melhor |
| kosarak_x8 | 0.001 | 7.340,90 | 6.255,73 | 1,17× | -1.085,17 | melhor |
| kosarak_x8 | 0.002 | 2.446,25 | 1.351,02 | 1,81× | -1.095,23 | melhor |
| webdocs | 0.08 | 8.838,79 | 6.000,38 | 1,47× | -2.838,41 | melhor |
| webdocs | 0.1 | 5.359,97 | 2.535,64 | 2,11× | -2.824,33 | melhor |
| webdocs | 0.2 | 4.002,03 | 1.229,92 | 3,25× | -2.772,11 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,34× (mín. 1,01×, máx. 3,25×); soma 178.769,6 → 161.533,4 ms; 20 melhores, 0 piores, 1 dentro do ruído.

