Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/read_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 8,37 | 6,10 | 1,37× | -2,27 | melhor |
| T10I4D100K | 0.002 | 8,39 | 7,48 | 1,12× | -0,91 | melhor |
| T10I4D100K | 0.005 | 8,54 | 5,84 | 1,46× | -2,70 | ruído |
| T10I4D100K | 0.01 | 8,49 | 7,15 | 1,19× | -1,33 | ruído |
| accidents | 0.3 | 84,84 | 19,05 | 4,45× | -65,79 | melhor |
| accidents | 0.4 | 85,12 | 19,04 | 4,47× | -66,09 | melhor |
| accidents | 0.6 | 84,49 | 18,95 | 4,46× | -65,54 | melhor |
| accidents | 0.8 | 85,80 | 18,87 | 4,55× | -66,94 | melhor |
| chess | 0.5 | 0,89 | 0,81 | 1,10× | -0,08 | melhor |
| chess | 0.6 | 0,91 | 0,82 | 1,12× | -0,09 | melhor |
| chess | 0.7 | 0,91 | 0,81 | 1,12× | -0,10 | melhor |
| chess | 0.8 | 0,91 | 0,81 | 1,12× | -0,10 | melhor |
| kosarak | 0.001 | 151,58 | 21,62 | 7,01× | -129,95 | melhor |
| kosarak | 0.002 | 151,89 | 21,92 | 6,93× | -129,97 | melhor |
| kosarak | 0.005 | 151,22 | 21,53 | 7,03× | -129,69 | melhor |
| kosarak | 0.01 | 152,00 | 20,93 | 7,26× | -131,06 | melhor |
| mushroom | 0.05 | 1,17 | 1,01 | 1,16× | -0,16 | melhor |
| mushroom | 0.1 | 1,16 | 1,00 | 1,16× | -0,16 | melhor |
| mushroom | 0.2 | 1,18 | 0,99 | 1,20× | -0,20 | melhor |
| mushroom | 0.3 | 1,17 | 1,02 | 1,15× | -0,16 | melhor |
| retail | 0.001 | 9,16 | 6,72 | 1,36× | -2,44 | melhor |
| retail | 0.002 | 9,17 | 4,90 | 1,87× | -4,27 | melhor |
| retail | 0.005 | 9,18 | 6,86 | 1,34× | -2,32 | melhor |
| retail | 0.01 | 9,20 | 5,52 | 1,67× | -3,68 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,08× (mín. 1,10×, máx. 7,26×); soma 1.025,7 → 219,7 ms; 21 melhores, 0 piores, 3 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,07 | 4,08 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.002 | 3,69 | 3,80 | 0,97× | 0,11 | pior |
| T10I4D100K | 0.005 | 3,00 | 2,99 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.01 | 2,72 | 2,72 | 1,00× | -0,00 | ruído |
| accidents | 0.3 | 59,74 | 57,12 | 1,05× | -2,62 | ruído |
| accidents | 0.4 | 33,19 | 33,33 | 1,00× | 0,14 | ruído |
| accidents | 0.6 | 12,57 | 12,68 | 0,99× | 0,12 | ruído |
| accidents | 0.8 | 4,72 | 4,72 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 18,85 | 18,73 | 1,01× | -0,12 | ruído |
| chess | 0.6 | 6,89 | 6,85 | 1,01× | -0,04 | ruído |
| chess | 0.7 | 3,77 | 3,73 | 1,01× | -0,03 | ruído |
| chess | 0.8 | 2,82 | 2,76 | 1,02× | -0,06 | ruído |
| kosarak | 0.001 | 33,28 | 33,10 | 1,01× | -0,18 | ruído |
| kosarak | 0.002 | 20,29 | 20,02 | 1,01× | -0,27 | ruído |
| kosarak | 0.005 | 11,86 | 11,59 | 1,02× | -0,27 | ruído |
| kosarak | 0.01 | 10,07 | 10,06 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 24,23 | 24,24 | 1,00× | 0,01 | ruído |
| mushroom | 0.1 | 10,34 | 10,39 | 0,99× | 0,05 | ruído |
| mushroom | 0.2 | 6,58 | 6,50 | 1,01× | -0,07 | ruído |
| mushroom | 0.3 | 3,05 | 3,04 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 3,31 | 3,32 | 1,00× | 0,01 | ruído |
| retail | 0.002 | 2,63 | 2,64 | 1,00× | 0,01 | ruído |
| retail | 0.005 | 2,21 | 2,31 | 0,96× | 0,10 | ruído |
| retail | 0.01 | 2,06 | 2,07 | 0,99× | 0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,05×); soma 285,9 → 282,8 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 17,48 | 15,50 | 1,13× | -1,97 | melhor |
| T10I4D100K | 0.002 | 15,88 | 15,20 | 1,04× | -0,68 | melhor |
| T10I4D100K | 0.005 | 14,44 | 11,72 | 1,23× | -2,72 | melhor |
| T10I4D100K | 0.01 | 13,97 | 12,66 | 1,10× | -1,30 | ruído |
| accidents | 0.3 | 173,46 | 104,49 | 1,66× | -68,96 | melhor |
| accidents | 0.4 | 128,14 | 61,37 | 2,09× | -66,77 | melhor |
| accidents | 0.6 | 102,38 | 36,97 | 2,77× | -65,41 | melhor |
| accidents | 0.8 | 95,76 | 28,75 | 3,33× | -67,01 | melhor |
| chess | 0.5 | 285,73 | 285,61 | 1,00× | -0,12 | ruído |
| chess | 0.6 | 53,98 | 53,68 | 1,01× | -0,31 | ruído |
| chess | 0.7 | 14,49 | 14,43 | 1,00× | -0,06 | ruído |
| chess | 0.8 | 7,28 | 7,39 | 0,98× | 0,11 | ruído |
| kosarak | 0.001 | 383,82 | 254,32 | 1,51× | -129,50 | melhor |
| kosarak | 0.002 | 182,71 | 52,37 | 3,49× | -130,34 | melhor |
| kosarak | 0.005 | 167,94 | 38,22 | 4,39× | -129,71 | melhor |
| kosarak | 0.01 | 166,47 | 35,53 | 4,69× | -130,94 | melhor |
| mushroom | 0.05 | 872,89 | 864,33 | 1,01× | -8,57 | ruído |
| mushroom | 0.1 | 128,29 | 125,19 | 1,02× | -3,10 | ruído |
| mushroom | 0.2 | 19,07 | 18,72 | 1,02× | -0,35 | ruído |
| mushroom | 0.3 | 7,45 | 7,28 | 1,02× | -0,17 | ruído |
| retail | 0.001 | 15,79 | 13,56 | 1,17× | -2,24 | melhor |
| retail | 0.002 | 14,69 | 11,47 | 1,28× | -3,22 | ruído |
| retail | 0.005 | 14,15 | 12,16 | 1,16× | -1,99 | ruído |
| retail | 0.01 | 13,96 | 10,53 | 1,33× | -3,43 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,49× (mín. 0,98×, máx. 4,69×); soma 2.910,2 → 2.091,5 ms; 12 melhores, 0 piores, 12 dentro do ruído.

