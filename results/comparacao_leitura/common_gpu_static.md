Comparação `results/raw.csv` (gpu_static) → `results/tmp/read_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 8,17 | 5,46 | 1,50× | -2,72 | ruído |
| T10I4D100K | 0.002 | 8,38 | 7,20 | 1,16× | -1,18 | ruído |
| T10I4D100K | 0.005 | 8,40 | 6,94 | 1,21× | -1,45 | ruído |
| T10I4D100K | 0.01 | 8,26 | 5,34 | 1,55× | -2,91 | melhor |
| accidents | 0.3 | 84,15 | 18,66 | 4,51× | -65,48 | melhor |
| accidents | 0.4 | 85,76 | 18,97 | 4,52× | -66,80 | melhor |
| accidents | 0.6 | 84,56 | 18,16 | 4,66× | -66,40 | melhor |
| accidents | 0.8 | 86,09 | 18,86 | 4,57× | -67,23 | melhor |
| chess | 0.5 | 0,89 | 0,81 | 1,09× | -0,07 | melhor |
| chess | 0.6 | 0,91 | 0,79 | 1,15× | -0,12 | melhor |
| chess | 0.7 | 0,91 | 0,81 | 1,13× | -0,10 | melhor |
| chess | 0.8 | 0,92 | 0,82 | 1,12× | -0,10 | melhor |
| kosarak | 0.001 | 151,88 | 21,18 | 7,17× | -130,70 | melhor |
| kosarak | 0.002 | 151,27 | 21,03 | 7,19× | -130,24 | melhor |
| kosarak | 0.005 | 152,25 | 21,74 | 7,00× | -130,50 | melhor |
| kosarak | 0.01 | 150,56 | 21,07 | 7,14× | -129,49 | melhor |
| mushroom | 0.05 | 1,15 | 1,00 | 1,14× | -0,14 | melhor |
| mushroom | 0.1 | 1,15 | 0,99 | 1,16× | -0,16 | melhor |
| mushroom | 0.2 | 1,17 | 1,00 | 1,17× | -0,17 | melhor |
| mushroom | 0.3 | 1,17 | 0,99 | 1,18× | -0,17 | melhor |
| retail | 0.001 | 9,17 | 7,33 | 1,25× | -1,84 | ruído |
| retail | 0.002 | 9,00 | 5,30 | 1,70× | -3,71 | ruído |
| retail | 0.005 | 9,17 | 8,15 | 1,12× | -1,01 | melhor |
| retail | 0.01 | 9,15 | 6,95 | 1,32× | -2,20 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,06× (mín. 1,09×, máx. 7,19×); soma 1.024,5 → 219,6 ms; 18 melhores, 0 piores, 6 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,46 | 4,46 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.002 | 4,30 | 4,32 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.005 | 2,64 | 2,65 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.01 | 2,45 | 2,48 | 0,99× | 0,03 | ruído |
| accidents | 0.3 | 103,90 | 103,75 | 1,00× | -0,15 | ruído |
| accidents | 0.4 | 28,17 | 28,32 | 0,99× | 0,15 | ruído |
| accidents | 0.6 | 9,50 | 9,46 | 1,00× | -0,04 | ruído |
| accidents | 0.8 | 4,74 | 4,72 | 1,00× | -0,02 | ruído |
| chess | 0.5 | 458,48 | 458,51 | 1,00× | 0,03 | ruído |
| chess | 0.6 | 128,92 | 123,44 | 1,04× | -5,48 | ruído |
| chess | 0.7 | 28,29 | 28,29 | 1,00× | 0,01 | ruído |
| chess | 0.8 | 7,93 | 7,76 | 1,02× | -0,17 | ruído |
| kosarak | 0.001 | 528,70 | 525,62 | 1,01× | -3,08 | ruído |
| kosarak | 0.002 | 46,42 | 46,31 | 1,00× | -0,12 | ruído |
| kosarak | 0.005 | 9,71 | 9,67 | 1,00× | -0,03 | ruído |
| kosarak | 0.01 | 7,98 | 8,03 | 0,99× | 0,05 | ruído |
| mushroom | 0.05 | 241,42 | 242,61 | 1,00× | 1,20 | pior |
| mushroom | 0.1 | 24,20 | 24,20 | 1,00× | -0,00 | ruído |
| mushroom | 0.2 | 8,39 | 8,38 | 1,00× | -0,01 | ruído |
| mushroom | 0.3 | 3,16 | 3,14 | 1,01× | -0,02 | ruído |
| retail | 0.001 | 2,81 | 2,79 | 1,01× | -0,02 | ruído |
| retail | 0.002 | 2,45 | 2,41 | 1,02× | -0,04 | ruído |
| retail | 0.005 | 2,05 | 2,09 | 0,98× | 0,04 | ruído |
| retail | 0.01 | 1,94 | 2,02 | 0,96× | 0,08 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,04×); soma 1.663,0 → 1.655,4 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 17,61 | 15,08 | 1,17× | -2,53 | ruído |
| T10I4D100K | 0.002 | 16,44 | 15,85 | 1,04× | -0,58 | ruído |
| T10I4D100K | 0.005 | 13,66 | 12,54 | 1,09× | -1,12 | ruído |
| T10I4D100K | 0.01 | 13,15 | 10,68 | 1,23× | -2,47 | melhor |
| accidents | 0.3 | 217,91 | 150,94 | 1,44× | -66,97 | melhor |
| accidents | 0.4 | 122,89 | 56,34 | 2,18× | -66,55 | melhor |
| accidents | 0.6 | 99,11 | 32,89 | 3,01× | -66,22 | melhor |
| accidents | 0.8 | 95,78 | 28,70 | 3,34× | -67,08 | melhor |
| chess | 0.5 | 721,92 | 719,96 | 1,00× | -1,96 | ruído |
| chess | 0.6 | 175,65 | 169,35 | 1,04× | -6,30 | ruído |
| chess | 0.7 | 38,63 | 38,78 | 1,00× | 0,15 | ruído |
| chess | 0.8 | 12,21 | 12,11 | 1,01× | -0,10 | ruído |
| kosarak | 0.001 | 866,40 | 736,48 | 1,18× | -129,93 | melhor |
| kosarak | 0.002 | 207,85 | 77,40 | 2,69× | -130,46 | melhor |
| kosarak | 0.005 | 166,51 | 35,95 | 4,63× | -130,56 | melhor |
| kosarak | 0.01 | 162,94 | 33,67 | 4,84× | -129,27 | melhor |
| mushroom | 0.05 | 1.084,60 | 1.086,08 | 1,00× | 1,48 | ruído |
| mushroom | 0.1 | 141,21 | 138,49 | 1,02× | -2,72 | ruído |
| mushroom | 0.2 | 20,68 | 20,69 | 1,00× | 0,01 | ruído |
| mushroom | 0.3 | 7,18 | 7,07 | 1,02× | -0,12 | ruído |
| retail | 0.001 | 14,97 | 13,39 | 1,12× | -1,58 | ruído |
| retail | 0.002 | 14,19 | 10,64 | 1,33× | -3,55 | ruído |
| retail | 0.005 | 13,67 | 13,24 | 1,03× | -0,43 | melhor |
| retail | 0.01 | 13,63 | 11,64 | 1,17× | -1,99 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,45× (mín. 1,00×, máx. 4,84×); soma 4.258,8 → 3.448,0 ms; 10 melhores, 0 piores, 14 dentro do ruído.

