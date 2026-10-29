Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/pin_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 6,08 | 5,85 | 1,04× | -0,23 | ruído |
| T10I4D100K | 0.002 | 5,44 | 6,52 | 0,83× | 1,08 | ruído |
| T10I4D100K | 0.005 | 6,11 | 5,83 | 1,05× | -0,28 | ruído |
| T10I4D100K | 0.01 | 4,64 | 5,78 | 0,80× | 1,14 | ruído |
| accidents | 0.3 | 18,25 | 16,74 | 1,09× | -1,50 | melhor |
| accidents | 0.4 | 18,31 | 16,45 | 1,11× | -1,86 | ruído |
| accidents | 0.6 | 18,45 | 17,23 | 1,07× | -1,22 | ruído |
| accidents | 0.8 | 18,59 | 16,96 | 1,10× | -1,64 | melhor |
| chess | 0.5 | 0,79 | 0,75 | 1,06× | -0,04 | ruído |
| chess | 0.6 | 0,79 | 0,75 | 1,06× | -0,04 | melhor |
| chess | 0.7 | 0,79 | 0,77 | 1,04× | -0,03 | melhor |
| chess | 0.8 | 0,79 | 0,76 | 1,04× | -0,03 | ruído |
| kosarak | 0.001 | 21,90 | 20,05 | 1,09× | -1,84 | ruído |
| kosarak | 0.002 | 21,36 | 21,40 | 1,00× | 0,04 | ruído |
| kosarak | 0.005 | 21,97 | 20,21 | 1,09× | -1,76 | ruído |
| kosarak | 0.01 | 21,29 | 20,72 | 1,03× | -0,57 | ruído |
| mushroom | 0.05 | 0,99 | 0,95 | 1,04× | -0,04 | melhor |
| mushroom | 0.1 | 0,99 | 0,92 | 1,07× | -0,07 | ruído |
| mushroom | 0.2 | 0,99 | 0,94 | 1,05× | -0,05 | ruído |
| mushroom | 0.3 | 1,00 | 0,94 | 1,06× | -0,06 | melhor |
| retail | 0.001 | 4,92 | 5,34 | 0,92× | 0,42 | ruído |
| retail | 0.002 | 6,22 | 6,01 | 1,04× | -0,21 | ruído |
| retail | 0.005 | 7,24 | 5,42 | 1,34× | -1,82 | ruído |
| retail | 0.01 | 4,62 | 6,93 | 0,67× | 2,31 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,02× (mín. 0,67×, máx. 1,34×); soma 212,5 → 204,2 ms; 6 melhores, 0 piores, 18 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,12 | 1,05 | 1,07× | -0,07 | melhor |
| T10I4D100K | 0.002 | 0,83 | 0,77 | 1,07× | -0,06 | melhor |
| T10I4D100K | 0.005 | 0,58 | 0,58 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 0,35 | 0,33 | 1,05× | -0,02 | melhor |
| accidents | 0.3 | 3,13 | 1,29 | 2,43× | -1,84 | melhor |
| accidents | 0.4 | 0,91 | 0,84 | 1,09× | -0,07 | melhor |
| accidents | 0.6 | 0,59 | 0,59 | 1,01× | -0,00 | ruído |
| accidents | 0.8 | 0,35 | 0,34 | 1,03× | -0,01 | ruído |
| chess | 0.5 | 7,04 | 3,82 | 1,84× | -3,21 | melhor |
| chess | 0.6 | 4,50 | 1,49 | 3,02× | -3,01 | melhor |
| chess | 0.7 | 1,48 | 1,13 | 1,30× | -0,34 | melhor |
| chess | 0.8 | 0,79 | 0,77 | 1,04× | -0,03 | melhor |
| kosarak | 0.001 | 15,22 | 3,73 | 4,08× | -11,49 | melhor |
| kosarak | 0.002 | 1,43 | 1,09 | 1,31× | -0,33 | melhor |
| kosarak | 0.005 | 0,37 | 0,35 | 1,05× | -0,02 | melhor |
| kosarak | 0.01 | 0,36 | 0,35 | 1,04× | -0,01 | melhor |
| mushroom | 0.05 | 20,32 | 11,43 | 1,78× | -8,89 | melhor |
| mushroom | 0.1 | 9,50 | 2,25 | 4,23× | -7,25 | melhor |
| mushroom | 0.2 | 1,80 | 1,14 | 1,57× | -0,65 | melhor |
| mushroom | 0.3 | 0,68 | 0,68 | 1,01× | -0,01 | ruído |
| retail | 0.001 | 0,47 | 0,44 | 1,06× | -0,03 | melhor |
| retail | 0.002 | 0,45 | 0,43 | 1,06× | -0,02 | melhor |
| retail | 0.005 | 0,35 | 0,33 | 1,06× | -0,02 | melhor |
| retail | 0.01 | 0,35 | 0,34 | 1,05× | -0,02 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,38× (mín. 1,00×, máx. 4,23×); soma 73,0 → 35,6 ms; 20 melhores, 0 piores, 4 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,73 | 0,44 | 3,90× | -1,29 | melhor |
| T10I4D100K | 0.002 | 1,70 | 0,30 | 5,62× | -1,40 | melhor |
| T10I4D100K | 0.005 | 1,73 | 0,12 | 14,37× | -1,61 | melhor |
| T10I4D100K | 0.01 | 1,59 | 0,11 | 14,16× | -1,48 | melhor |
| accidents | 0.3 | 2,28 | 2,62 | 0,87× | 0,35 | pior |
| accidents | 0.4 | 1,85 | 0,65 | 2,85× | -1,20 | melhor |
| accidents | 0.6 | 1,74 | 0,18 | 9,51× | -1,55 | melhor |
| accidents | 0.8 | 1,64 | 0,12 | 13,16× | -1,52 | melhor |
| chess | 0.5 | 7,34 | 13,65 | 0,54× | 6,31 | pior |
| chess | 0.6 | 2,87 | 5,23 | 0,55× | 2,36 | pior |
| chess | 0.7 | 1,90 | 1,14 | 1,66× | -0,76 | melhor |
| chess | 0.8 | 1,72 | 0,23 | 7,42× | -1,49 | melhor |
| kosarak | 0.001 | 6,00 | 10,33 | 0,58× | 4,32 | pior |
| kosarak | 0.002 | 1,82 | 0,99 | 1,83× | -0,83 | melhor |
| kosarak | 0.005 | 1,67 | 0,15 | 11,44× | -1,53 | melhor |
| kosarak | 0.01 | 1,64 | 0,13 | 12,20× | -1,51 | melhor |
| mushroom | 0.05 | 19,92 | 32,60 | 0,61× | 12,68 | pior |
| mushroom | 0.1 | 4,16 | 8,24 | 0,50× | 4,08 | pior |
| mushroom | 0.2 | 1,98 | 1,53 | 1,30× | -0,45 | melhor |
| mushroom | 0.3 | 1,68 | 0,16 | 10,43× | -1,52 | melhor |
| retail | 0.001 | 1,70 | 0,18 | 9,59× | -1,52 | melhor |
| retail | 0.002 | 1,62 | 0,14 | 11,36× | -1,47 | melhor |
| retail | 0.005 | 1,70 | 0,11 | 15,92× | -1,59 | melhor |
| retail | 0.01 | 1,64 | 0,11 | 15,35× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 3,80× (mín. 0,50×, máx. 15,92×); soma 73,6 → 79,5 ms; 18 melhores, 6 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 14,22 | 12,61 | 1,13× | -1,61 | ruído |
| T10I4D100K | 0.002 | 12,89 | 12,45 | 1,04× | -0,44 | ruído |
| T10I4D100K | 0.005 | 12,57 | 10,97 | 1,15× | -1,60 | ruído |
| T10I4D100K | 0.01 | 10,56 | 10,07 | 1,05× | -0,48 | ruído |
| accidents | 0.3 | 88,58 | 80,90 | 1,09× | -7,68 | ruído |
| accidents | 0.4 | 56,71 | 53,65 | 1,06× | -3,06 | melhor |
| accidents | 0.6 | 36,75 | 34,09 | 1,08× | -2,66 | ruído |
| accidents | 0.8 | 28,70 | 25,76 | 1,11× | -2,94 | melhor |
| chess | 0.5 | 34,61 | 37,76 | 0,92× | 3,15 | pior |
| chess | 0.6 | 16,27 | 15,35 | 1,06× | -0,92 | ruído |
| chess | 0.7 | 9,23 | 7,89 | 1,17× | -1,34 | melhor |
| chess | 0.8 | 7,15 | 5,62 | 1,27× | -1,53 | melhor |
| kosarak | 0.001 | 79,70 | 70,38 | 1,13× | -9,32 | melhor |
| kosarak | 0.002 | 48,24 | 47,13 | 1,02× | -1,11 | ruído |
| kosarak | 0.005 | 38,47 | 35,29 | 1,09× | -3,18 | ruído |
| kosarak | 0.01 | 36,25 | 34,47 | 1,05× | -1,79 | melhor |
| mushroom | 0.05 | 67,30 | 71,11 | 0,95× | 3,81 | pior |
| mushroom | 0.1 | 26,12 | 22,92 | 1,14× | -3,20 | melhor |
| mushroom | 0.2 | 12,41 | 11,23 | 1,11× | -1,18 | melhor |
| mushroom | 0.3 | 7,48 | 5,98 | 1,25× | -1,50 | melhor |
| retail | 0.001 | 11,51 | 10,53 | 1,09× | -0,98 | ruído |
| retail | 0.002 | 12,37 | 10,44 | 1,18× | -1,93 | ruído |
| retail | 0.005 | 12,56 | 9,24 | 1,36× | -3,32 | ruído |
| retail | 0.01 | 9,78 | 10,59 | 0,92× | 0,81 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,10× (mín. 0,92×, máx. 1,36×); soma 690,4 → 646,4 ms; 9 melhores, 2 piores, 13 dentro do ruído.

