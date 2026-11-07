Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/go29_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h_ordenacao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,03 | 1,03 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.002 | 0,75 | 0,75 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.005 | 0,55 | 0,14 | 3,98× | -0,41 | melhor |
| T10I4D100K | 0.01 | 0,31 | 0,06 | 4,85× | -0,24 | melhor |
| accidents | 0.3 | 1,25 | 1,21 | 1,04× | -0,04 | ruído |
| accidents | 0.4 | 0,82 | 0,82 | 1,00× | -0,00 | ruído |
| accidents | 0.6 | 0,56 | 0,38 | 1,46× | -0,17 | melhor |
| accidents | 0.8 | 0,29 | 0,07 | 4,05× | -0,22 | melhor |
| chess | 0.5 | 3,35 | 3,33 | 1,01× | -0,02 | melhor |
| chess | 0.6 | 1,39 | 1,37 | 1,01× | -0,01 | ruído |
| chess | 0.7 | 1,08 | 1,09 | 0,99× | 0,01 | ruído |
| chess | 0.8 | 0,74 | 0,74 | 1,00× | -0,00 | ruído |
| kosarak | 0.001 | 3,37 | 3,36 | 1,00× | -0,00 | ruído |
| kosarak | 0.002 | 1,05 | 1,05 | 1,00× | 0,00 | ruído |
| kosarak | 0.005 | 0,31 | 0,19 | 1,61× | -0,12 | melhor |
| kosarak | 0.01 | 0,30 | 0,08 | 3,59× | -0,22 | melhor |
| mushroom | 0.05 | 9,01 | 8,98 | 1,00× | -0,03 | ruído |
| mushroom | 0.1 | 1,89 | 1,89 | 1,01× | -0,01 | ruído |
| mushroom | 0.2 | 1,11 | 1,11 | 1,00× | -0,00 | ruído |
| mushroom | 0.3 | 0,64 | 0,47 | 1,37× | -0,17 | melhor |
| retail | 0.001 | 0,40 | 0,40 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 0,39 | 0,27 | 1,42× | -0,11 | melhor |
| retail | 0.005 | 0,30 | 0,09 | 3,28× | -0,21 | melhor |
| retail | 0.01 | 0,29 | 0,06 | 4,55× | -0,23 | melhor |

**Resumo (transferencia_d2h_ordenacao):** 24 configurações; média geométrica da razão 1,51× (mín. 0,99×, máx. 4,85×); soma 31,2 → 29,0 ms; 11 melhores, 0 piores, 13 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,50 | 12,75 | 0,90× | 1,25 | ruído |
| T10I4D100K | 0.002 | 12,18 | 10,54 | 1,16× | -1,65 | ruído |
| T10I4D100K | 0.005 | 11,19 | 10,21 | 1,10× | -0,98 | ruído |
| T10I4D100K | 0.01 | 10,43 | 10,17 | 1,03× | -0,26 | ruído |
| accidents | 0.3 | 34,78 | 34,14 | 1,02× | -0,64 | ruído |
| accidents | 0.4 | 28,80 | 28,15 | 1,02× | -0,65 | ruído |
| accidents | 0.6 | 22,61 | 21,94 | 1,03× | -0,67 | ruído |
| accidents | 0.8 | 18,55 | 18,40 | 1,01× | -0,14 | ruído |
| chess | 0.5 | 34,19 | 34,16 | 1,00× | -0,02 | ruído |
| chess | 0.6 | 15,39 | 15,33 | 1,00× | -0,06 | ruído |
| chess | 0.7 | 7,00 | 6,95 | 1,01× | -0,05 | ruído |
| chess | 0.8 | 4,91 | 4,79 | 1,02× | -0,12 | ruído |
| kosarak | 0.001 | 64,01 | 63,73 | 1,00× | -0,29 | ruído |
| kosarak | 0.002 | 39,97 | 39,93 | 1,00× | -0,03 | ruído |
| kosarak | 0.005 | 29,66 | 29,05 | 1,02× | -0,61 | ruído |
| kosarak | 0.01 | 28,06 | 27,26 | 1,03× | -0,80 | melhor |
| mushroom | 0.05 | 53,23 | 53,34 | 1,00× | 0,11 | ruído |
| mushroom | 0.1 | 13,26 | 13,22 | 1,00× | -0,04 | ruído |
| mushroom | 0.2 | 7,31 | 7,23 | 1,01× | -0,08 | ruído |
| mushroom | 0.3 | 4,78 | 4,57 | 1,05× | -0,21 | ruído |
| retail | 0.001 | 11,15 | 11,19 | 1,00× | 0,03 | ruído |
| retail | 0.002 | 9,47 | 9,35 | 1,01× | -0,12 | ruído |
| retail | 0.005 | 9,95 | 10,54 | 0,94× | 0,59 | ruído |
| retail | 0.01 | 11,12 | 9,82 | 1,13× | -1,29 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,90×, máx. 1,16×); soma 493,5 → 486,8 ms; 1 melhores, 0 piores, 23 dentro do ruído.

