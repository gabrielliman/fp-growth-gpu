Comparação `results/tmp/read_low/raw.csv` (seq) → `results/tmp/any_low/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.370,40 | 145,76 | 9,40× | -1.224,65 | melhor |
| T10I4D100K | 5e-05 | 355,84 | 42,49 | 8,37× | -313,34 | melhor |
| T10I4D100K | 0.0001 | 52,02 | 8,26 | 6,30× | -43,76 | melhor |
| T10I4D100K | 0.0002 | 15,83 | 3,37 | 4,70× | -12,46 | melhor |
| accidents | 0.1 | 4.763,19 | 370,44 | 12,86× | -4.392,75 | melhor |
| accidents | 0.15 | 940,14 | 86,47 | 10,87× | -853,67 | melhor |
| accidents | 0.2 | 254,04 | 27,26 | 9,32× | -226,78 | melhor |
| accidents | 0.3 | 31,71 | 5,54 | 5,72× | -26,17 | melhor |
| chess | 0.35 | 5.061,04 | 527,36 | 9,60× | -4.533,68 | melhor |
| chess | 0.4 | 1.997,25 | 217,88 | 9,17× | -1.779,37 | melhor |
| chess | 0.45 | 808,40 | 93,28 | 8,67× | -715,12 | melhor |
| chess | 0.5 | 330,22 | 39,94 | 8,27× | -290,27 | melhor |
| kosarak | 0.00085 | 3.172,58 | 312,35 | 10,16× | -2.860,23 | melhor |
| kosarak | 0.0009 | 744,50 | 75,20 | 9,90× | -669,30 | melhor |
| kosarak | 0.001 | 267,20 | 29,68 | 9,00× | -237,52 | melhor |
| kosarak | 0.002 | 6,66 | 1,22 | 5,46× | -5,44 | melhor |
| mushroom | 0.01 | 31.799,64 | 3.228,74 | 9,85× | -28.570,90 | melhor |
| mushroom | 0.02 | 7.014,97 | 775,89 | 9,04× | -6.239,07 | melhor |
| mushroom | 0.03 | 2.876,57 | 336,33 | 8,55× | -2.540,24 | melhor |
| mushroom | 0.05 | 1.033,25 | 124,21 | 8,32× | -909,04 | melhor |
| retail | 3e-05 | 10.565,37 | 910,78 | 11,60× | -9.654,58 | melhor |
| retail | 5e-05 | 445,37 | 48,56 | 9,17× | -396,81 | melhor |
| retail | 0.0001 | 33,43 | 5,26 | 6,36× | -28,17 | melhor |
| retail | 0.0002 | 7,76 | 1,21 | 6,42× | -6,55 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 8,39× (mín. 4,70×, máx. 12,86×); soma 73.947,4 → 7.417,5 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 3.082,08 | 1.865,32 | 1,65× | -1.216,75 | melhor |
| T10I4D100K | 5e-05 | 1.194,00 | 885,71 | 1,35× | -308,30 | melhor |
| T10I4D100K | 0.0001 | 449,87 | 405,45 | 1,11× | -44,43 | melhor |
| T10I4D100K | 0.0002 | 268,70 | 261,15 | 1,03× | -7,55 | melhor |
| accidents | 0.1 | 10.291,95 | 5.857,70 | 1,76× | -4.434,25 | melhor |
| accidents | 0.15 | 3.033,31 | 2.176,50 | 1,39× | -856,82 | melhor |
| accidents | 0.2 | 1.279,47 | 1.043,99 | 1,23× | -235,48 | melhor |
| accidents | 0.3 | 368,46 | 340,27 | 1,08× | -28,18 | melhor |
| chess | 0.35 | 7.500,15 | 2.988,72 | 2,51× | -4.511,43 | melhor |
| chess | 0.4 | 3.193,78 | 1.374,85 | 2,32× | -1.818,92 | melhor |
| chess | 0.45 | 1.296,44 | 593,77 | 2,18× | -702,67 | melhor |
| chess | 0.5 | 565,67 | 277,34 | 2,04× | -288,33 | melhor |
| kosarak | 0.00085 | 9.246,36 | 6.404,74 | 1,44× | -2.841,62 | melhor |
| kosarak | 0.0009 | 3.092,28 | 2.394,86 | 1,29× | -697,42 | melhor |
| kosarak | 0.001 | 1.830,18 | 1.579,32 | 1,16× | -250,86 | melhor |
| kosarak | 0.002 | 649,50 | 640,77 | 1,01× | -8,72 | ruído |
| mushroom | 0.01 | 38.359,86 | 9.717,31 | 3,95× | -28.642,55 | melhor |
| mushroom | 0.02 | 8.769,77 | 2.511,83 | 3,49× | -6.257,94 | melhor |
| mushroom | 0.03 | 3.696,84 | 1.153,08 | 3,21× | -2.543,76 | melhor |
| mushroom | 0.05 | 1.293,98 | 384,28 | 3,37× | -909,70 | melhor |
| retail | 3e-05 | 13.784,05 | 4.155,36 | 3,32× | -9.628,70 | melhor |
| retail | 5e-05 | 1.017,89 | 623,82 | 1,63× | -394,07 | melhor |
| retail | 0.0001 | 283,01 | 257,85 | 1,10× | -25,15 | melhor |
| retail | 0.0002 | 165,83 | 168,54 | 0,98× | 2,71 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,71× (mín. 0,98×, máx. 3,95×); soma 114.713,4 → 48.062,5 ms; 22 melhores, 0 piores, 2 dentro do ruído.

