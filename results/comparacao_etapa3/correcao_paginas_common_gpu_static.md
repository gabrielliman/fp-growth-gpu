Comparação `results/tmp/e3_common/raw.csv` (gpu_static) → `results/tmp/e3b_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,06 | 1,10 | 0,97× | 0,04 | pior |
| T10I4D100K | 0.002 | 0,78 | 0,81 | 0,96× | 0,03 | ruído |
| T10I4D100K | 0.005 | 0,58 | 0,59 | 0,97× | 0,02 | pior |
| T10I4D100K | 0.01 | 0,40 | 0,35 | 1,14× | -0,05 | ruído |
| accidents | 0.3 | 1,36 | 1,47 | 0,92× | 0,11 | ruído |
| accidents | 0.4 | 0,85 | 0,87 | 0,98× | 0,02 | pior |
| accidents | 0.6 | 0,59 | 0,61 | 0,96× | 0,02 | pior |
| accidents | 0.8 | 0,35 | 0,36 | 0,97× | 0,01 | pior |
| chess | 0.5 | 3,88 | 3,89 | 1,00× | 0,01 | ruído |
| chess | 0.6 | 1,45 | 1,46 | 0,99× | 0,01 | ruído |
| chess | 0.7 | 1,13 | 1,16 | 0,97× | 0,03 | pior |
| chess | 0.8 | 0,78 | 0,79 | 0,98× | 0,01 | ruído |
| kosarak | 0.001 | 3,90 | 3,96 | 0,98× | 0,06 | pior |
| kosarak | 0.002 | 1,11 | 1,13 | 0,98× | 0,03 | ruído |
| kosarak | 0.005 | 0,36 | 0,37 | 0,97× | 0,01 | pior |
| kosarak | 0.01 | 0,35 | 0,37 | 0,95× | 0,02 | ruído |
| mushroom | 0.05 | 11,18 | 11,32 | 0,99× | 0,14 | pior |
| mushroom | 0.1 | 2,23 | 2,31 | 0,97× | 0,07 | pior |
| mushroom | 0.2 | 1,16 | 1,19 | 0,97× | 0,03 | ruído |
| mushroom | 0.3 | 0,67 | 0,70 | 0,97× | 0,02 | ruído |
| retail | 0.001 | 0,44 | 0,46 | 0,96× | 0,02 | pior |
| retail | 0.002 | 0,44 | 0,44 | 1,01× | -0,00 | ruído |
| retail | 0.005 | 0,35 | 0,36 | 0,97× | 0,01 | ruído |
| retail | 0.01 | 0,33 | 0,34 | 0,98× | 0,01 | ruído |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 0,98× (mín. 0,92×, máx. 1,14×); soma 35,7 → 36,4 ms; 0 melhores, 11 piores, 13 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,63 | 0,46 | 1,38× | -0,17 | melhor |
| T10I4D100K | 0.002 | 0,39 | 0,28 | 1,36× | -0,10 | ruído |
| T10I4D100K | 0.005 | 0,13 | 0,12 | 1,06× | -0,01 | ruído |
| T10I4D100K | 0.01 | 0,18 | 0,10 | 1,70× | -0,07 | melhor |
| accidents | 0.3 | 2,75 | 2,71 | 1,01× | -0,04 | ruído |
| accidents | 0.4 | 1,04 | 0,64 | 1,62× | -0,40 | melhor |
| accidents | 0.6 | 0,18 | 0,16 | 1,13× | -0,02 | melhor |
| accidents | 0.8 | 0,13 | 0,12 | 1,07× | -0,01 | ruído |
| chess | 0.5 | 15,82 | 9,24 | 1,71× | -6,58 | melhor |
| chess | 0.6 | 5,32 | 5,58 | 0,95× | 0,26 | pior |
| chess | 0.7 | 1,33 | 1,15 | 1,15× | -0,18 | melhor |
| chess | 0.8 | 0,33 | 0,23 | 1,42× | -0,10 | melhor |
| kosarak | 0.001 | 13,56 | 7,37 | 1,84× | -6,19 | melhor |
| kosarak | 0.002 | 1,18 | 0,85 | 1,38× | -0,33 | melhor |
| kosarak | 0.005 | 0,16 | 0,13 | 1,18× | -0,02 | ruído |
| kosarak | 0.01 | 0,14 | 0,12 | 1,15× | -0,02 | ruído |
| mushroom | 0.05 | 29,45 | 23,56 | 1,25× | -5,89 | melhor |
| mushroom | 0.1 | 11,62 | 5,38 | 2,16× | -6,24 | melhor |
| mushroom | 0.2 | 1,57 | 1,56 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 0,18 | 0,15 | 1,18× | -0,03 | ruído |
| retail | 0.001 | 0,23 | 0,25 | 0,91× | 0,02 | ruído |
| retail | 0.002 | 0,19 | 0,13 | 1,44× | -0,06 | ruído |
| retail | 0.005 | 0,12 | 0,11 | 1,08× | -0,01 | ruído |
| retail | 0.01 | 0,11 | 0,10 | 1,08× | -0,01 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,27× (mín. 0,91×, máx. 2,16×); soma 86,7 → 60,5 ms; 11 melhores, 1 piores, 12 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,20 | 13,11 | 0,93× | 0,92 | ruído |
| T10I4D100K | 0.002 | 11,77 | 12,61 | 0,93× | 0,84 | ruído |
| T10I4D100K | 0.005 | 8,03 | 10,55 | 0,76× | 2,53 | ruído |
| T10I4D100K | 0.01 | 14,27 | 9,41 | 1,52× | -4,86 | melhor |
| accidents | 0.3 | 123,83 | 123,25 | 1,00× | -0,58 | ruído |
| accidents | 0.4 | 45,03 | 44,74 | 1,01× | -0,29 | ruído |
| accidents | 0.6 | 25,39 | 24,78 | 1,02× | -0,61 | ruído |
| accidents | 0.8 | 20,20 | 20,11 | 1,00× | -0,10 | ruído |
| chess | 0.5 | 480,15 | 476,17 | 1,01× | -3,98 | melhor |
| chess | 0.6 | 132,15 | 132,95 | 0,99× | 0,81 | pior |
| chess | 0.7 | 32,47 | 32,34 | 1,00× | -0,14 | ruído |
| chess | 0.8 | 10,67 | 10,41 | 1,02× | -0,26 | melhor |
| kosarak | 0.001 | 563,83 | 554,85 | 1,02× | -8,97 | melhor |
| kosarak | 0.002 | 64,47 | 66,01 | 0,98× | 1,54 | ruído |
| kosarak | 0.005 | 27,94 | 28,06 | 1,00× | 0,12 | ruído |
| kosarak | 0.01 | 26,83 | 26,74 | 1,00× | -0,09 | ruído |
| mushroom | 0.05 | 283,57 | 278,93 | 1,02× | -4,63 | melhor |
| mushroom | 0.1 | 39,87 | 33,69 | 1,18× | -6,18 | melhor |
| mushroom | 0.2 | 13,13 | 13,07 | 1,00× | -0,06 | ruído |
| mushroom | 0.3 | 5,82 | 5,86 | 0,99× | 0,04 | ruído |
| retail | 0.001 | 9,19 | 10,58 | 0,87× | 1,39 | ruído |
| retail | 0.002 | 10,39 | 8,62 | 1,21× | -1,77 | ruído |
| retail | 0.005 | 9,44 | 7,77 | 1,22× | -1,67 | ruído |
| retail | 0.01 | 8,76 | 9,51 | 0,92× | 0,75 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,76×, máx. 1,52×); soma 1.979,4 → 1.954,1 ms; 6 melhores, 1 piores, 17 dentro do ruído.

