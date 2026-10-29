Comparação `results/raw.csv` (seq) → `results/tmp/read_common/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 8,92 | 3,72 | 2,40× | -5,21 | melhor |
| T10I4D100K | 0.002 | 8,72 | 3,66 | 2,38× | -5,06 | melhor |
| T10I4D100K | 0.005 | 9,12 | 3,79 | 2,41× | -5,33 | melhor |
| T10I4D100K | 0.01 | 8,93 | 3,84 | 2,33× | -5,09 | melhor |
| accidents | 0.3 | 88,64 | 16,71 | 5,31× | -71,93 | melhor |
| accidents | 0.4 | 88,47 | 16,37 | 5,40× | -72,10 | melhor |
| accidents | 0.6 | 87,60 | 16,74 | 5,23× | -70,86 | melhor |
| accidents | 0.8 | 88,21 | 16,57 | 5,32× | -71,64 | melhor |
| chess | 0.5 | 1,02 | 0,83 | 1,24× | -0,20 | ruído |
| chess | 0.6 | 0,98 | 0,78 | 1,26× | -0,20 | melhor |
| chess | 0.7 | 1,04 | 0,80 | 1,30× | -0,24 | melhor |
| chess | 0.8 | 1,07 | 0,79 | 1,35× | -0,28 | melhor |
| kosarak | 0.001 | 154,67 | 20,18 | 7,66× | -134,48 | melhor |
| kosarak | 0.002 | 153,43 | 20,23 | 7,58× | -133,20 | melhor |
| kosarak | 0.005 | 155,05 | 20,26 | 7,65× | -134,79 | melhor |
| kosarak | 0.01 | 155,46 | 20,31 | 7,65× | -135,15 | melhor |
| mushroom | 0.05 | 1,35 | 0,98 | 1,38× | -0,37 | melhor |
| mushroom | 0.1 | 1,32 | 0,97 | 1,36× | -0,35 | melhor |
| mushroom | 0.2 | 1,33 | 0,99 | 1,35× | -0,34 | melhor |
| mushroom | 0.3 | 1,31 | 0,98 | 1,34× | -0,33 | melhor |
| retail | 0.001 | 9,83 | 3,87 | 2,54× | -5,96 | melhor |
| retail | 0.002 | 9,57 | 3,90 | 2,45× | -5,67 | melhor |
| retail | 0.005 | 10,30 | 3,95 | 2,61× | -6,35 | melhor |
| retail | 0.01 | 9,58 | 3,89 | 2,46× | -5,68 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,74× (mín. 1,24×, máx. 7,66×); soma 1.055,9 → 185,1 ms; 23 melhores, 0 piores, 1 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 128,74 | 130,47 | 0,99× | 1,73 | ruído |
| T10I4D100K | 0.002 | 112,60 | 111,60 | 1,01× | -1,00 | ruído |
| T10I4D100K | 0.005 | 89,58 | 90,02 | 1,00× | 0,44 | ruído |
| T10I4D100K | 0.01 | 57,99 | 58,23 | 1,00× | 0,24 | ruído |
| accidents | 0.3 | 326,87 | 316,18 | 1,03× | -10,69 | melhor |
| accidents | 0.4 | 216,14 | 205,13 | 1,05× | -11,01 | melhor |
| accidents | 0.6 | 94,13 | 89,32 | 1,05× | -4,81 | ruído |
| accidents | 0.8 | 48,01 | 46,67 | 1,03× | -1,34 | ruído |
| chess | 0.5 | 239,55 | 232,85 | 1,03× | -6,70 | ruído |
| chess | 0.6 | 49,67 | 50,82 | 0,98× | 1,15 | ruído |
| chess | 0.7 | 11,07 | 11,06 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 2,44 | 2,40 | 1,01× | -0,03 | ruído |
| kosarak | 0.001 | 1.511,14 | 1.527,41 | 0,99× | 16,28 | ruído |
| kosarak | 0.002 | 615,00 | 608,44 | 1,01× | -6,56 | ruído |
| kosarak | 0.005 | 217,78 | 218,73 | 1,00× | 0,95 | ruído |
| kosarak | 0.01 | 91,04 | 94,71 | 0,96× | 3,68 | pior |
| mushroom | 0.05 | 259,68 | 259,62 | 1,00× | -0,06 | ruído |
| mushroom | 0.1 | 51,39 | 50,90 | 1,01× | -0,49 | ruído |
| mushroom | 0.2 | 6,53 | 6,84 | 0,95× | 0,31 | ruído |
| mushroom | 0.3 | 1,94 | 1,97 | 0,98× | 0,03 | ruído |
| retail | 0.001 | 65,40 | 64,97 | 1,01× | -0,43 | ruído |
| retail | 0.002 | 45,59 | 44,71 | 1,02× | -0,87 | ruído |
| retail | 0.005 | 15,30 | 15,46 | 0,99× | 0,15 | ruído |
| retail | 0.01 | 6,66 | 7,03 | 0,95× | 0,37 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,05×); soma 4.264,2 → 4.245,6 ms; 2 melhores, 1 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 142,11 | 137,83 | 1,03× | -4,28 | ruído |
| T10I4D100K | 0.002 | 122,77 | 117,66 | 1,04× | -5,11 | melhor |
| T10I4D100K | 0.005 | 99,66 | 94,22 | 1,06× | -5,44 | melhor |
| T10I4D100K | 0.01 | 66,99 | 62,98 | 1,06× | -4,01 | ruído |
| accidents | 0.3 | 446,21 | 363,95 | 1,23× | -82,26 | melhor |
| accidents | 0.4 | 312,42 | 228,37 | 1,37× | -84,04 | melhor |
| accidents | 0.6 | 184,55 | 108,46 | 1,70× | -76,10 | melhor |
| accidents | 0.8 | 138,48 | 65,44 | 2,12× | -73,04 | melhor |
| chess | 0.5 | 563,92 | 553,58 | 1,02× | -10,34 | ruído |
| chess | 0.6 | 102,14 | 104,13 | 0,98× | 1,98 | ruído |
| chess | 0.7 | 21,83 | 21,51 | 1,01× | -0,32 | ruído |
| chess | 0.8 | 6,30 | 5,79 | 1,09× | -0,52 | melhor |
| kosarak | 0.001 | 1.947,17 | 1.806,06 | 1,08× | -141,11 | melhor |
| kosarak | 0.002 | 776,16 | 633,19 | 1,23× | -142,97 | melhor |
| kosarak | 0.005 | 375,03 | 241,11 | 1,56× | -133,93 | melhor |
| kosarak | 0.01 | 246,89 | 116,46 | 2,12× | -130,42 | melhor |
| mushroom | 0.05 | 1.256,58 | 1.255,32 | 1,00× | -1,26 | ruído |
| mushroom | 0.1 | 182,09 | 181,78 | 1,00× | -0,32 | ruído |
| mushroom | 0.2 | 18,82 | 19,00 | 0,99× | 0,18 | ruído |
| mushroom | 0.3 | 5,14 | 4,82 | 1,07× | -0,32 | melhor |
| retail | 0.001 | 76,77 | 71,27 | 1,08× | -5,49 | ruído |
| retail | 0.002 | 55,29 | 50,54 | 1,09× | -4,75 | ruído |
| retail | 0.005 | 27,37 | 21,09 | 1,30× | -6,28 | melhor |
| retail | 0.01 | 17,69 | 12,37 | 1,43× | -5,32 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,20× (mín. 0,98×, máx. 2,12×); soma 7.192,4 → 6.276,9 ms; 14 melhores, 0 piores, 10 dentro do ruído.

