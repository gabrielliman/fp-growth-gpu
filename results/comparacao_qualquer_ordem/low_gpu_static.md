Comparação `results/tmp/read_low/raw.csv` (gpu_static) → `results/tmp/any_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 754,78 | 19,44 | 38,82× | -735,34 | melhor |
| T10I4D100K | 5e-05 | 201,05 | 5,42 | 37,06× | -195,62 | melhor |
| T10I4D100K | 0.0001 | 36,99 | 1,17 | 31,68× | -35,83 | melhor |
| T10I4D100K | 0.0002 | 11,89 | 0,43 | 27,80× | -11,47 | melhor |
| accidents | 0.1 | 2.925,40 | 56,40 | 51,87× | -2.868,99 | melhor |
| accidents | 0.15 | 615,90 | 12,83 | 48,01× | -603,07 | melhor |
| accidents | 0.2 | 177,20 | 4,04 | 43,84× | -173,16 | melhor |
| accidents | 0.3 | 24,34 | 0,70 | 34,53× | -23,63 | melhor |
| chess | 0.35 | 3.812,57 | 77,52 | 49,18× | -3.735,05 | melhor |
| chess | 0.4 | 1.497,85 | 32,52 | 46,05× | -1.465,33 | melhor |
| chess | 0.45 | 609,42 | 13,62 | 44,76× | -595,80 | melhor |
| chess | 0.5 | 250,98 | 5,75 | 43,68× | -245,23 | melhor |
| kosarak | 0.00085 | 2.308,08 | 46,25 | 49,90× | -2.261,83 | melhor |
| kosarak | 0.0009 | 498,83 | 10,65 | 46,83× | -488,18 | melhor |
| kosarak | 0.001 | 183,48 | 4,17 | 43,98× | -179,31 | melhor |
| kosarak | 0.002 | 6,75 | 0,27 | 25,43× | -6,48 | melhor |
| mushroom | 0.01 | 26.358,68 | 473,54 | 55,66× | -25.885,15 | melhor |
| mushroom | 0.02 | 5.524,92 | 111,29 | 49,64× | -5.413,63 | melhor |
| mushroom | 0.03 | 2.289,68 | 50,28 | 45,54× | -2.239,41 | melhor |
| mushroom | 0.05 | 821,92 | 18,45 | 44,55× | -803,47 | melhor |
| retail | 3e-05 | 5.996,36 | 125,20 | 47,89× | -5.871,16 | melhor |
| retail | 5e-05 | 265,26 | 6,16 | 43,08× | -259,10 | melhor |
| retail | 0.0001 | 23,12 | 0,78 | 29,79× | -22,35 | melhor |
| retail | 0.0002 | 6,04 | 0,27 | 22,12× | -5,77 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 40,68× (mín. 22,12×, máx. 55,66×); soma 55.201,5 → 1.077,2 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 73,26 | 11,96 | 6,12× | -61,30 | melhor |
| T10I4D100K | 5e-05 | 20,85 | 3,88 | 5,37× | -16,97 | melhor |
| T10I4D100K | 0.0001 | 4,00 | 3,22 | 1,24× | -0,78 | melhor |
| T10I4D100K | 0.0002 | 1,20 | 1,12 | 1,07× | -0,08 | melhor |
| accidents | 0.1 | 207,68 | 34,09 | 6,09× | -173,59 | melhor |
| accidents | 0.15 | 45,92 | 8,19 | 5,61× | -37,73 | melhor |
| accidents | 0.2 | 14,72 | 12,04 | 1,22× | -2,68 | melhor |
| accidents | 0.3 | 2,31 | 1,88 | 1,22× | -0,42 | melhor |
| chess | 0.35 | 305,17 | 47,64 | 6,41× | -257,53 | melhor |
| chess | 0.4 | 125,82 | 19,43 | 6,47× | -106,39 | melhor |
| chess | 0.45 | 50,21 | 8,74 | 5,74× | -41,47 | melhor |
| chess | 0.5 | 21,87 | 3,89 | 5,62× | -17,98 | melhor |
| kosarak | 0.00085 | 121,32 | 28,61 | 4,24× | -92,71 | melhor |
| kosarak | 0.0009 | 32,00 | 7,10 | 4,51× | -24,90 | melhor |
| kosarak | 0.001 | 12,96 | 12,02 | 1,08× | -0,94 | melhor |
| kosarak | 0.002 | 0,56 | 0,28 | 1,98× | -0,28 | melhor |
| mushroom | 0.01 | 3.346,02 | 492,42 | 6,80× | -2.853,60 | melhor |
| mushroom | 0.02 | 436,12 | 69,80 | 6,25× | -366,31 | melhor |
| mushroom | 0.03 | 189,26 | 30,23 | 6,26× | -159,04 | melhor |
| mushroom | 0.05 | 68,12 | 11,46 | 5,94× | -56,66 | melhor |
| retail | 3e-05 | 355,95 | 75,56 | 4,71× | -280,39 | melhor |
| retail | 5e-05 | 19,40 | 5,03 | 3,85× | -14,37 | melhor |
| retail | 0.0001 | 2,83 | 2,03 | 1,40× | -0,81 | melhor |
| retail | 0.0002 | 0,73 | 0,52 | 1,40× | -0,21 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 3,43× (mín. 1,07×, máx. 6,80×); soma 5.458,3 → 891,2 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.121,19 | 323,17 | 3,47× | -798,02 | melhor |
| T10I4D100K | 5e-05 | 283,04 | 70,15 | 4,03× | -212,89 | melhor |
| T10I4D100K | 0.0001 | 66,26 | 29,17 | 2,27× | -37,09 | melhor |
| T10I4D100K | 0.0002 | 27,32 | 16,08 | 1,70× | -11,25 | melhor |
| accidents | 0.1 | 12.677,09 | 9.683,70 | 1,31× | -2.993,40 | melhor |
| accidents | 0.15 | 1.764,99 | 1.129,96 | 1,56× | -635,03 | melhor |
| accidents | 0.2 | 756,19 | 583,47 | 1,30× | -172,72 | melhor |
| accidents | 0.3 | 152,43 | 128,59 | 1,19× | -23,83 | melhor |
| chess | 0.35 | 10.198,17 | 6.190,71 | 1,65× | -4.007,46 | melhor |
| chess | 0.4 | 4.467,18 | 2.879,00 | 1,55× | -1.588,18 | melhor |
| chess | 0.45 | 1.543,45 | 906,09 | 1,70× | -637,36 | melhor |
| chess | 0.5 | 735,39 | 469,78 | 1,57× | -265,61 | melhor |
| kosarak | 0.00085 | 11.942,90 | 9.571,20 | 1,25× | -2.371,70 | melhor |
| kosarak | 0.0009 | 1.492,25 | 978,26 | 1,53× | -513,99 | melhor |
| kosarak | 0.001 | 749,11 | 567,29 | 1,32× | -181,82 | melhor |
| kosarak | 0.002 | 75,87 | 69,08 | 1,10× | -6,79 | melhor |
| mushroom | 0.01 | 35.688,37 | 6.945,85 | 5,14× | -28.742,52 | melhor |
| mushroom | 0.02 | 6.947,43 | 1.151,84 | 6,03× | -5.795,59 | melhor |
| mushroom | 0.03 | 2.860,43 | 444,99 | 6,43× | -2.415,43 | melhor |
| mushroom | 0.05 | 1.134,49 | 273,51 | 4,15× | -860,98 | melhor |
| retail | 3e-05 | 12.001,97 | 5.843,64 | 2,05× | -6.158,33 | melhor |
| retail | 5e-05 | 695,48 | 423,32 | 1,64× | -272,16 | melhor |
| retail | 0.0001 | 65,64 | 42,85 | 1,53× | -22,80 | melhor |
| retail | 0.0002 | 19,03 | 12,99 | 1,47× | -6,04 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 2,01× (mín. 1,10×, máx. 6,43×); soma 107.465,7 → 48.734,7 ms; 24 melhores, 0 piores, 0 dentro do ruído.

