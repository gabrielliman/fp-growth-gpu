Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/write_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,78 | 1,73 | 2,18× | -2,05 | melhor |
| T10I4D100K | 0.002 | 2,49 | 1,70 | 1,46× | -0,79 | melhor |
| T10I4D100K | 0.005 | 1,61 | 1,73 | 0,93× | 0,12 | ruído |
| T10I4D100K | 0.01 | 1,55 | 1,59 | 0,97× | 0,04 | ruído |
| accidents | 0.3 | 23,47 | 2,28 | 10,31× | -21,19 | melhor |
| accidents | 0.4 | 5,30 | 1,85 | 2,86× | -3,45 | melhor |
| accidents | 0.6 | 1,74 | 1,74 | 1,00× | 0,00 | ruído |
| accidents | 0.8 | 1,69 | 1,64 | 1,03× | -0,05 | ruído |
| chess | 0.5 | 243,29 | 7,34 | 33,14× | -235,95 | melhor |
| chess | 0.6 | 40,82 | 2,87 | 14,20× | -37,95 | melhor |
| chess | 0.7 | 7,98 | 1,90 | 4,19× | -6,07 | melhor |
| chess | 0.8 | 2,36 | 1,72 | 1,37× | -0,64 | melhor |
| kosarak | 0.001 | 183,51 | 6,00 | 30,58× | -177,51 | melhor |
| kosarak | 0.002 | 6,90 | 1,82 | 3,80× | -5,08 | melhor |
| kosarak | 0.005 | 1,68 | 1,67 | 1,01× | -0,01 | ruído |
| kosarak | 0.01 | 1,57 | 1,64 | 0,96× | 0,07 | ruído |
| mushroom | 0.05 | 771,32 | 19,92 | 38,71× | -751,39 | melhor |
| mushroom | 0.1 | 103,16 | 4,16 | 24,80× | -99,00 | melhor |
| mushroom | 0.2 | 9,08 | 1,98 | 4,58× | -7,10 | melhor |
| mushroom | 0.3 | 1,89 | 1,68 | 1,13× | -0,21 | melhor |
| retail | 0.001 | 1,93 | 1,70 | 1,13× | -0,23 | melhor |
| retail | 0.002 | 1,77 | 1,62 | 1,10× | -0,16 | ruído |
| retail | 0.005 | 1,62 | 1,70 | 0,95× | 0,08 | ruído |
| retail | 0.01 | 1,65 | 1,64 | 1,00× | -0,01 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,93× (mín. 0,93×, máx. 38,71×); soma 1.422,1 → 73,6 ms; 15 melhores, 0 piores, 9 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,37 | 1,12 | 0,33× | 0,75 | pior |
| T10I4D100K | 0.002 | 0,35 | 0,83 | 0,42× | 0,48 | pior |
| T10I4D100K | 0.005 | 0,17 | 0,58 | 0,30× | 0,41 | pior |
| T10I4D100K | 0.01 | 0,16 | 0,35 | 0,45× | 0,19 | pior |
| accidents | 0.3 | 2,39 | 3,13 | 0,76× | 0,74 | pior |
| accidents | 0.4 | 0,40 | 0,91 | 0,44× | 0,51 | pior |
| accidents | 0.6 | 0,18 | 0,59 | 0,31× | 0,41 | pior |
| accidents | 0.8 | 0,17 | 0,35 | 0,48× | 0,18 | pior |
| chess | 0.5 | 21,59 | 7,04 | 3,07× | -14,55 | melhor |
| chess | 0.6 | 4,16 | 4,50 | 0,92× | 0,35 | pior |
| chess | 0.7 | 0,86 | 1,48 | 0,58× | 0,62 | pior |
| chess | 0.8 | 0,30 | 0,79 | 0,37× | 0,50 | pior |
| kosarak | 0.001 | 13,08 | 15,22 | 0,86× | 2,14 | pior |
| kosarak | 0.002 | 0,65 | 1,43 | 0,46× | 0,77 | pior |
| kosarak | 0.005 | 0,18 | 0,37 | 0,49× | 0,19 | pior |
| kosarak | 0.01 | 0,17 | 0,36 | 0,46× | 0,19 | pior |
| mushroom | 0.05 | 65,41 | 20,32 | 3,22× | -45,09 | melhor |
| mushroom | 0.1 | 9,66 | 9,50 | 1,02× | -0,17 | ruído |
| mushroom | 0.2 | 0,98 | 1,80 | 0,54× | 0,82 | pior |
| mushroom | 0.3 | 0,26 | 0,68 | 0,39× | 0,42 | pior |
| retail | 0.001 | 0,29 | 0,47 | 0,62× | 0,18 | pior |
| retail | 0.002 | 0,27 | 0,45 | 0,59× | 0,19 | pior |
| retail | 0.005 | 0,17 | 0,35 | 0,49× | 0,18 | pior |
| retail | 0.01 | 0,16 | 0,35 | 0,45× | 0,19 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 0,59× (mín. 0,30×, máx. 3,22×); soma 122,4 → 73,0 ms; 2 melhores, 21 piores, 1 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,50 | 14,22 | 1,09× | -1,28 | ruído |
| T10I4D100K | 0.002 | 15,20 | 12,89 | 1,18× | -2,31 | melhor |
| T10I4D100K | 0.005 | 11,72 | 12,57 | 0,93× | 0,84 | ruído |
| T10I4D100K | 0.01 | 12,66 | 10,56 | 1,20× | -2,11 | ruído |
| accidents | 0.3 | 104,49 | 88,58 | 1,18× | -15,92 | ruído |
| accidents | 0.4 | 61,37 | 56,71 | 1,08× | -4,66 | ruído |
| accidents | 0.6 | 36,97 | 36,75 | 1,01× | -0,22 | ruído |
| accidents | 0.8 | 28,75 | 28,70 | 1,00× | -0,05 | ruído |
| chess | 0.5 | 285,61 | 34,61 | 8,25× | -251,01 | melhor |
| chess | 0.6 | 53,68 | 16,27 | 3,30× | -37,41 | melhor |
| chess | 0.7 | 14,43 | 9,23 | 1,56× | -5,20 | melhor |
| chess | 0.8 | 7,39 | 7,15 | 1,03× | -0,25 | ruído |
| kosarak | 0.001 | 254,32 | 79,70 | 3,19× | -174,61 | melhor |
| kosarak | 0.002 | 52,37 | 48,24 | 1,09× | -4,13 | melhor |
| kosarak | 0.005 | 38,22 | 38,47 | 0,99× | 0,24 | ruído |
| kosarak | 0.01 | 35,53 | 36,25 | 0,98× | 0,72 | ruído |
| mushroom | 0.05 | 864,33 | 67,30 | 12,84× | -797,03 | melhor |
| mushroom | 0.1 | 125,19 | 26,12 | 4,79× | -99,07 | melhor |
| mushroom | 0.2 | 18,72 | 12,41 | 1,51× | -6,31 | melhor |
| mushroom | 0.3 | 7,28 | 7,48 | 0,97× | 0,20 | ruído |
| retail | 0.001 | 13,56 | 11,51 | 1,18× | -2,05 | ruído |
| retail | 0.002 | 11,47 | 12,37 | 0,93× | 0,90 | ruído |
| retail | 0.005 | 12,16 | 12,56 | 0,97× | 0,39 | ruído |
| retail | 0.01 | 10,53 | 9,78 | 1,08× | -0,75 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,53× (mín. 0,93×, máx. 12,84×); soma 2.091,5 → 690,4 ms; 9 melhores, 0 piores, 15 dentro do ruído.

