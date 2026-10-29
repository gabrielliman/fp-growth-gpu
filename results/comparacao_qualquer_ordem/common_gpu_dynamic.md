Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/any_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,78 | 0,20 | 18,72× | -3,58 | melhor |
| T10I4D100K | 0.002 | 2,49 | 0,14 | 17,50× | -2,35 | melhor |
| T10I4D100K | 0.005 | 1,61 | 0,10 | 15,83× | -1,51 | melhor |
| T10I4D100K | 0.01 | 1,55 | 0,09 | 17,02× | -1,46 | melhor |
| accidents | 0.3 | 23,47 | 0,71 | 33,11× | -22,76 | melhor |
| accidents | 0.4 | 5,30 | 0,26 | 20,28× | -5,04 | melhor |
| accidents | 0.6 | 1,74 | 0,13 | 13,12× | -1,60 | melhor |
| accidents | 0.8 | 1,69 | 0,12 | 14,57× | -1,58 | melhor |
| chess | 0.5 | 243,29 | 5,83 | 41,72× | -237,46 | melhor |
| chess | 0.6 | 40,82 | 1,14 | 35,92× | -39,69 | melhor |
| chess | 0.7 | 7,98 | 0,29 | 27,25× | -7,68 | melhor |
| chess | 0.8 | 2,36 | 0,21 | 11,31× | -2,15 | melhor |
| kosarak | 0.001 | 183,51 | 4,29 | 42,77× | -179,22 | melhor |
| kosarak | 0.002 | 6,90 | 0,28 | 24,95× | -6,62 | melhor |
| kosarak | 0.005 | 1,68 | 0,12 | 13,53× | -1,56 | melhor |
| kosarak | 0.01 | 1,57 | 0,11 | 13,74× | -1,46 | melhor |
| mushroom | 0.05 | 771,32 | 18,58 | 41,51× | -752,74 | melhor |
| mushroom | 0.1 | 103,16 | 2,69 | 38,31× | -100,46 | melhor |
| mushroom | 0.2 | 9,08 | 0,33 | 27,44× | -8,75 | melhor |
| mushroom | 0.3 | 1,89 | 0,12 | 16,19× | -1,77 | melhor |
| retail | 0.001 | 1,93 | 0,12 | 16,22× | -1,81 | melhor |
| retail | 0.002 | 1,77 | 0,10 | 17,84× | -1,67 | melhor |
| retail | 0.005 | 1,62 | 0,09 | 17,67× | -1,53 | melhor |
| retail | 0.01 | 1,65 | 0,08 | 19,94× | -1,57 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 21,29× (mín. 11,31×, máx. 42,77×); soma 1.422,1 → 36,1 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,37 | 0,11 | 3,27× | -0,26 | melhor |
| T10I4D100K | 0.002 | 0,35 | 0,11 | 3,16× | -0,24 | melhor |
| T10I4D100K | 0.005 | 0,17 | 0,06 | 2,87× | -0,11 | melhor |
| T10I4D100K | 0.01 | 0,16 | 0,06 | 2,85× | -0,10 | melhor |
| accidents | 0.3 | 2,39 | 2,00 | 1,19× | -0,39 | melhor |
| accidents | 0.4 | 0,40 | 0,15 | 2,75× | -0,26 | melhor |
| accidents | 0.6 | 0,18 | 0,07 | 2,47× | -0,11 | melhor |
| accidents | 0.8 | 0,17 | 0,06 | 2,94× | -0,11 | melhor |
| chess | 0.5 | 21,59 | 3,84 | 5,63× | -17,76 | melhor |
| chess | 0.6 | 4,16 | 2,95 | 1,41× | -1,20 | melhor |
| chess | 0.7 | 0,86 | 0,41 | 2,07× | -0,44 | melhor |
| chess | 0.8 | 0,30 | 0,08 | 3,75× | -0,22 | melhor |
| kosarak | 0.001 | 13,08 | 12,70 | 1,03× | -0,38 | ruído |
| kosarak | 0.002 | 0,65 | 0,41 | 1,60× | -0,25 | melhor |
| kosarak | 0.005 | 0,18 | 0,06 | 2,86× | -0,12 | melhor |
| kosarak | 0.01 | 0,17 | 0,06 | 2,76× | -0,11 | melhor |
| mushroom | 0.05 | 65,41 | 11,61 | 5,63× | -53,80 | melhor |
| mushroom | 0.1 | 9,66 | 7,66 | 1,26× | -2,00 | melhor |
| mushroom | 0.2 | 0,98 | 0,73 | 1,34× | -0,25 | melhor |
| mushroom | 0.3 | 0,26 | 0,06 | 4,19× | -0,20 | melhor |
| retail | 0.001 | 0,29 | 0,08 | 3,73× | -0,21 | melhor |
| retail | 0.002 | 0,27 | 0,07 | 3,71× | -0,20 | melhor |
| retail | 0.005 | 0,17 | 0,06 | 3,01× | -0,12 | melhor |
| retail | 0.01 | 0,16 | 0,06 | 2,86× | -0,10 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 2,58× (mín. 1,03×, máx. 5,63×); soma 122,4 → 43,5 ms; 23 melhores, 0 piores, 1 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,50 | 10,39 | 1,49× | -5,11 | melhor |
| T10I4D100K | 0.002 | 15,20 | 9,64 | 1,58× | -5,56 | ruído |
| T10I4D100K | 0.005 | 11,72 | 10,61 | 1,11× | -1,12 | ruído |
| T10I4D100K | 0.01 | 12,66 | 9,64 | 1,31× | -3,02 | melhor |
| accidents | 0.3 | 104,49 | 88,88 | 1,18× | -15,61 | ruído |
| accidents | 0.4 | 61,37 | 57,90 | 1,06× | -3,47 | ruído |
| accidents | 0.6 | 36,97 | 35,77 | 1,03× | -1,20 | ruído |
| accidents | 0.8 | 28,75 | 27,14 | 1,06× | -1,61 | ruído |
| chess | 0.5 | 285,61 | 30,27 | 9,44× | -255,34 | melhor |
| chess | 0.6 | 53,68 | 12,78 | 4,20× | -40,90 | melhor |
| chess | 0.7 | 14,43 | 6,25 | 2,31× | -8,18 | melhor |
| chess | 0.8 | 7,39 | 5,01 | 1,47× | -2,38 | melhor |
| kosarak | 0.001 | 254,32 | 75,16 | 3,38× | -179,16 | melhor |
| kosarak | 0.002 | 52,37 | 46,01 | 1,14× | -6,37 | melhor |
| kosarak | 0.005 | 38,22 | 36,07 | 1,06× | -2,15 | ruído |
| kosarak | 0.01 | 35,53 | 34,59 | 1,03× | -0,94 | ruído |
| mushroom | 0.05 | 864,33 | 56,61 | 15,27× | -807,71 | melhor |
| mushroom | 0.1 | 125,19 | 22,76 | 5,50× | -102,43 | melhor |
| mushroom | 0.2 | 18,72 | 9,62 | 1,95× | -9,11 | melhor |
| mushroom | 0.3 | 7,28 | 5,37 | 1,36× | -1,92 | melhor |
| retail | 0.001 | 13,56 | 13,07 | 1,04× | -0,49 | ruído |
| retail | 0.002 | 11,47 | 10,04 | 1,14× | -1,42 | ruído |
| retail | 0.005 | 12,16 | 9,63 | 1,26× | -2,53 | melhor |
| retail | 0.01 | 10,53 | 8,98 | 1,17× | -1,54 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,78× (mín. 1,03×, máx. 15,27×); soma 2.091,5 → 632,2 ms; 13 melhores, 0 piores, 11 dentro do ruído.

