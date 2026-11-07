Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/gi4_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,37 | 2,32 | 1,02× | -0,05 | ruído |
| T10I4D100K | 0.002 | 1,95 | 2,06 | 0,95× | 0,11 | ruído |
| T10I4D100K | 0.005 | 1,55 | 1,53 | 1,01× | -0,01 | ruído |
| T10I4D100K | 0.01 | 1,41 | 1,35 | 1,05× | -0,06 | ruído |
| accidents | 0.3 | 11,70 | 11,11 | 1,05× | -0,59 | ruído |
| accidents | 0.4 | 7,85 | 7,71 | 1,02× | -0,14 | melhor |
| accidents | 0.6 | 3,47 | 3,39 | 1,02× | -0,08 | melhor |
| accidents | 0.8 | 0,64 | 0,64 | 1,00× | -0,00 | ruído |
| chess | 0.5 | 16,91 | 16,94 | 1,00× | 0,03 | ruído |
| chess | 0.6 | 4,91 | 4,82 | 1,02× | -0,09 | ruído |
| chess | 0.7 | 1,67 | 1,66 | 1,01× | -0,01 | ruído |
| chess | 0.8 | 0,98 | 0,98 | 1,01× | -0,01 | ruído |
| kosarak | 0.001 | 28,30 | 27,97 | 1,01× | -0,33 | ruído |
| kosarak | 0.002 | 14,12 | 14,19 | 1,00× | 0,07 | ruído |
| kosarak | 0.005 | 6,23 | 6,46 | 0,97× | 0,22 | ruído |
| kosarak | 0.01 | 4,99 | 4,96 | 1,01× | -0,03 | ruído |
| mushroom | 0.05 | 9,24 | 9,12 | 1,01× | -0,12 | ruído |
| mushroom | 0.1 | 2,29 | 2,21 | 1,04× | -0,09 | ruído |
| mushroom | 0.2 | 1,16 | 1,15 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 0,82 | 0,83 | 0,98× | 0,01 | ruído |
| retail | 0.001 | 1,65 | 1,63 | 1,01× | -0,02 | ruído |
| retail | 0.002 | 1,14 | 1,25 | 0,91× | 0,11 | ruído |
| retail | 0.005 | 0,91 | 0,82 | 1,11× | -0,09 | ruído |
| retail | 0.01 | 0,74 | 0,82 | 0,90× | 0,08 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,90×, máx. 1,11×); soma 127,0 → 125,9 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,88 | 3,82 | 1,02× | -0,06 | ruído |
| T10I4D100K | 0.002 | 3,47 | 3,56 | 0,97× | 0,09 | ruído |
| T10I4D100K | 0.005 | 3,06 | 3,03 | 1,01× | -0,03 | ruído |
| T10I4D100K | 0.01 | 2,85 | 2,78 | 1,02× | -0,07 | ruído |
| accidents | 0.3 | 15,14 | 14,65 | 1,03× | -0,49 | ruído |
| accidents | 0.4 | 11,30 | 11,17 | 1,01× | -0,13 | melhor |
| accidents | 0.6 | 6,32 | 6,25 | 1,01× | -0,07 | ruído |
| accidents | 0.8 | 2,75 | 2,75 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 18,50 | 18,53 | 1,00× | 0,03 | ruído |
| chess | 0.6 | 6,49 | 6,41 | 1,01× | -0,08 | ruído |
| chess | 0.7 | 2,95 | 2,94 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 2,03 | 2,04 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 33,86 | 33,54 | 1,01× | -0,32 | ruído |
| kosarak | 0.002 | 18,77 | 18,86 | 0,99× | 0,10 | ruído |
| kosarak | 0.005 | 10,49 | 10,69 | 0,98× | 0,21 | ruído |
| kosarak | 0.01 | 8,94 | 8,91 | 1,00× | -0,03 | ruído |
| mushroom | 0.05 | 10,67 | 10,57 | 1,01× | -0,11 | ruído |
| mushroom | 0.1 | 3,72 | 3,65 | 1,02× | -0,07 | ruído |
| mushroom | 0.2 | 2,56 | 2,55 | 1,00× | -0,01 | ruído |
| mushroom | 0.3 | 1,92 | 1,93 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 3,21 | 3,18 | 1,01× | -0,03 | ruído |
| retail | 0.002 | 2,65 | 2,76 | 0,96× | 0,11 | ruído |
| retail | 0.005 | 2,32 | 2,21 | 1,05× | -0,11 | ruído |
| retail | 0.01 | 2,10 | 2,18 | 0,96× | 0,08 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,05×); soma 180,0 → 179,0 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,17 | 11,50 | 1,06× | -0,67 | ruído |
| T10I4D100K | 0.002 | 11,65 | 12,18 | 0,96× | 0,53 | ruído |
| T10I4D100K | 0.005 | 9,69 | 11,19 | 0,87× | 1,50 | ruído |
| T10I4D100K | 0.01 | 9,04 | 10,43 | 0,87× | 1,39 | ruído |
| accidents | 0.3 | 34,32 | 34,78 | 0,99× | 0,46 | ruído |
| accidents | 0.4 | 28,19 | 28,80 | 0,98× | 0,61 | ruído |
| accidents | 0.6 | 21,93 | 22,61 | 0,97× | 0,68 | pior |
| accidents | 0.8 | 18,70 | 18,55 | 1,01× | -0,15 | ruído |
| chess | 0.5 | 34,59 | 34,19 | 1,01× | -0,40 | ruído |
| chess | 0.6 | 15,36 | 15,39 | 1,00× | 0,03 | ruído |
| chess | 0.7 | 6,92 | 7,00 | 0,99× | 0,08 | ruído |
| chess | 0.8 | 4,73 | 4,91 | 0,96× | 0,17 | ruído |
| kosarak | 0.001 | 65,05 | 64,01 | 1,02× | -1,04 | ruído |
| kosarak | 0.002 | 39,12 | 39,97 | 0,98× | 0,85 | ruído |
| kosarak | 0.005 | 29,49 | 29,66 | 0,99× | 0,17 | ruído |
| kosarak | 0.01 | 27,59 | 28,06 | 0,98× | 0,47 | ruído |
| mushroom | 0.05 | 53,54 | 53,23 | 1,01× | -0,31 | ruído |
| mushroom | 0.1 | 13,70 | 13,26 | 1,03× | -0,44 | ruído |
| mushroom | 0.2 | 7,24 | 7,31 | 0,99× | 0,07 | ruído |
| mushroom | 0.3 | 4,70 | 4,78 | 0,98× | 0,08 | ruído |
| retail | 0.001 | 12,04 | 11,15 | 1,08× | -0,88 | ruído |
| retail | 0.002 | 10,34 | 9,47 | 1,09× | -0,87 | ruído |
| retail | 0.005 | 8,66 | 9,95 | 0,87× | 1,29 | ruído |
| retail | 0.01 | 8,78 | 11,12 | 0,79× | 2,34 | pior |

**Resumo (total):** 24 configurações; média geométrica da razão 0,98× (mín. 0,79×, máx. 1,09×); soma 487,5 → 493,5 ms; 0 melhores, 2 piores, 22 dentro do ruído.

