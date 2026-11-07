Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/g23_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 113,30 | 112,85 | 1,00× | -0,45 | ruído |
| T10I4D100K | 5e-05 | 32,22 | 32,13 | 1,00× | -0,10 | ruído |
| T10I4D100K | 0.0001 | 12,35 | 12,23 | 1,01× | -0,12 | ruído |
| T10I4D100K | 0.0002 | 5,23 | 5,19 | 1,01× | -0,04 | ruído |
| accidents | 0.1 | 322,82 | 332,26 | 0,97× | 9,44 | ruído |
| accidents | 0.15 | 78,82 | 76,96 | 1,02× | -1,86 | ruído |
| accidents | 0.2 | 46,65 | 47,79 | 0,98× | 1,14 | ruído |
| accidents | 0.3 | 14,65 | 13,91 | 1,05× | -0,74 | ruído |
| chess | 0.35 | 173,18 | 171,34 | 1,01× | -1,84 | ruído |
| chess | 0.4 | 91,58 | 94,61 | 0,97× | 3,03 | ruído |
| chess | 0.45 | 34,40 | 34,39 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 17,43 | 17,50 | 1,00× | 0,07 | ruído |
| kosarak | 0.00085 | 230,52 | 225,82 | 1,02× | -4,70 | ruído |
| kosarak | 0.0009 | 49,52 | 49,22 | 1,01× | -0,30 | ruído |
| kosarak | 0.001 | 28,60 | 28,16 | 1,02× | -0,44 | ruído |
| kosarak | 0.002 | 14,62 | 14,35 | 1,02× | -0,28 | ruído |
| mushroom | 0.01 | 159,92 | 159,11 | 1,01× | -0,81 | ruído |
| mushroom | 0.02 | 41,80 | 41,40 | 1,01× | -0,40 | ruído |
| mushroom | 0.03 | 13,15 | 13,25 | 0,99× | 0,10 | ruído |
| mushroom | 0.05 | 9,36 | 9,26 | 1,01× | -0,10 | ruído |
| retail | 3e-05 | 112,75 | 111,28 | 1,01× | -1,47 | ruído |
| retail | 5e-05 | 23,65 | 22,66 | 1,04× | -1,00 | ruído |
| retail | 0.0001 | 8,93 | 9,02 | 0,99× | 0,09 | ruído |
| retail | 0.0002 | 4,74 | 4,76 | 1,00× | 0,01 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,05×); soma 1.640,2 → 1.639,5 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 114,74 | 114,29 | 1,00× | -0,45 | ruído |
| T10I4D100K | 5e-05 | 33,73 | 33,64 | 1,00× | -0,09 | ruído |
| T10I4D100K | 0.0001 | 13,88 | 13,77 | 1,01× | -0,11 | ruído |
| T10I4D100K | 0.0002 | 6,74 | 6,72 | 1,00× | -0,02 | ruído |
| accidents | 0.1 | 327,46 | 336,90 | 0,97× | 9,43 | ruído |
| accidents | 0.15 | 83,01 | 81,13 | 1,02× | -1,87 | ruído |
| accidents | 0.2 | 50,61 | 51,74 | 0,98× | 1,14 | ruído |
| accidents | 0.3 | 18,05 | 17,31 | 1,04× | -0,73 | ruído |
| chess | 0.35 | 174,71 | 172,88 | 1,01× | -1,83 | ruído |
| chess | 0.4 | 93,11 | 96,16 | 0,97× | 3,05 | ruído |
| chess | 0.45 | 35,98 | 35,97 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 19,02 | 19,08 | 1,00× | 0,07 | ruído |
| kosarak | 0.00085 | 236,14 | 231,47 | 1,02× | -4,66 | ruído |
| kosarak | 0.0009 | 55,10 | 54,76 | 1,01× | -0,34 | ruído |
| kosarak | 0.001 | 34,17 | 33,73 | 1,01× | -0,43 | ruído |
| kosarak | 0.002 | 19,24 | 18,99 | 1,01× | -0,25 | ruído |
| mushroom | 0.01 | 161,32 | 160,50 | 1,01× | -0,82 | ruído |
| mushroom | 0.02 | 43,18 | 42,79 | 1,01× | -0,40 | ruído |
| mushroom | 0.03 | 14,58 | 14,68 | 0,99× | 0,10 | ruído |
| mushroom | 0.05 | 10,78 | 10,69 | 1,01× | -0,10 | ruído |
| retail | 3e-05 | 114,39 | 112,93 | 1,01× | -1,46 | ruído |
| retail | 5e-05 | 25,38 | 24,30 | 1,04× | -1,08 | ruído |
| retail | 0.0001 | 10,66 | 10,75 | 0,99× | 0,10 | ruído |
| retail | 0.0002 | 6,47 | 6,46 | 1,00× | -0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,04×); soma 1.702,4 → 1.701,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 165,25 | 164,26 | 1,01× | -0,99 | ruído |
| T10I4D100K | 5e-05 | 53,85 | 54,27 | 0,99× | 0,42 | ruído |
| T10I4D100K | 0.0001 | 27,59 | 28,24 | 0,98× | 0,65 | ruído |
| T10I4D100K | 0.0002 | 17,22 | 17,92 | 0,96× | 0,70 | ruído |
| accidents | 0.1 | 462,51 | 470,95 | 0,98× | 8,45 | ruído |
| accidents | 0.15 | 126,70 | 123,67 | 1,02× | -3,04 | ruído |
| accidents | 0.2 | 76,28 | 77,51 | 0,98× | 1,24 | ruído |
| accidents | 0.3 | 37,98 | 36,73 | 1,03× | -1,25 | ruído |
| chess | 0.35 | 342,02 | 329,71 | 1,04× | -12,31 | melhor |
| chess | 0.4 | 163,12 | 162,47 | 1,00× | -0,65 | ruído |
| chess | 0.45 | 66,02 | 66,07 | 1,00× | 0,05 | ruído |
| chess | 0.5 | 34,64 | 34,48 | 1,00× | -0,16 | ruído |
| kosarak | 0.00085 | 353,52 | 346,38 | 1,02× | -7,14 | ruído |
| kosarak | 0.0009 | 98,27 | 97,62 | 1,01× | -0,65 | ruído |
| kosarak | 0.001 | 65,64 | 64,15 | 1,02× | -1,50 | ruído |
| kosarak | 0.002 | 39,82 | 39,49 | 1,01× | -0,33 | ruído |
| mushroom | 0.01 | 1.127,03 | 1.100,02 | 1,02× | -27,02 | melhor |
| mushroom | 0.02 | 281,55 | 267,89 | 1,05× | -13,67 | melhor |
| mushroom | 0.03 | 118,55 | 112,79 | 1,05× | -5,76 | melhor |
| mushroom | 0.05 | 52,41 | 50,62 | 1,04× | -1,79 | melhor |
| retail | 3e-05 | 390,44 | 373,10 | 1,05× | -17,34 | melhor |
| retail | 5e-05 | 47,65 | 45,63 | 1,04× | -2,02 | ruído |
| retail | 0.0001 | 21,97 | 22,85 | 0,96× | 0,88 | ruído |
| retail | 0.0002 | 17,03 | 15,59 | 1,09× | -1,44 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,96×, máx. 1,09×); soma 4.187,1 → 4.102,4 ms; 6 melhores, 0 piores, 18 dentro do ruído.

