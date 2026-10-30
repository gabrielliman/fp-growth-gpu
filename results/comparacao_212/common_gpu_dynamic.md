Comparação `results/pre_212/raw.csv` (gpu_dynamic) → `results/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,51 | 2,32 | 1,08× | -0,19 | ruído |
| T10I4D100K | 0.002 | 2,12 | 1,98 | 1,07× | -0,14 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,54 | 1,01× | -0,01 | ruído |
| T10I4D100K | 0.01 | 1,28 | 1,30 | 0,98× | 0,02 | ruído |
| accidents | 0.3 | 16,00 | 15,99 | 1,00× | -0,01 | ruído |
| accidents | 0.4 | 10,17 | 10,12 | 1,00× | -0,05 | ruído |
| accidents | 0.6 | 4,13 | 4,12 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 0,64 | 0,63 | 1,01× | -0,00 | ruído |
| chess | 0.5 | 16,98 | 17,04 | 1,00× | 0,06 | ruído |
| chess | 0.6 | 5,12 | 5,17 | 0,99× | 0,05 | ruído |
| chess | 0.7 | 1,73 | 1,72 | 1,01× | -0,01 | ruído |
| chess | 0.8 | 0,97 | 1,00 | 0,98× | 0,02 | ruído |
| kosarak | 0.001 | 28,15 | 28,13 | 1,00× | -0,02 | ruído |
| kosarak | 0.002 | 14,82 | 14,55 | 1,02× | -0,27 | ruído |
| kosarak | 0.005 | 8,34 | 8,44 | 0,99× | 0,09 | ruído |
| kosarak | 0.01 | 5,30 | 5,40 | 0,98× | 0,10 | ruído |
| mushroom | 0.05 | 10,52 | 10,56 | 1,00× | 0,04 | ruído |
| mushroom | 0.1 | 2,34 | 2,29 | 1,02× | -0,04 | ruído |
| mushroom | 0.2 | 1,31 | 1,28 | 1,02× | -0,03 | ruído |
| mushroom | 0.3 | 0,95 | 0,97 | 0,98× | 0,02 | ruído |
| retail | 0.001 | 1,64 | 1,64 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 1,24 | 1,16 | 1,07× | -0,09 | melhor |
| retail | 0.005 | 0,82 | 0,81 | 1,00× | -0,00 | ruído |
| retail | 0.01 | 0,71 | 0,72 | 0,98× | 0,01 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,08×); soma 139,3 → 138,9 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,04 | 3,84 | 1,05× | -0,19 | ruído |
| T10I4D100K | 0.002 | 3,64 | 3,48 | 1,05× | -0,16 | ruído |
| T10I4D100K | 0.005 | 3,04 | 3,03 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.01 | 2,72 | 2,74 | 0,99× | 0,02 | ruído |
| accidents | 0.3 | 19,44 | 19,39 | 1,00× | -0,06 | ruído |
| accidents | 0.4 | 13,63 | 13,58 | 1,00× | -0,05 | ruído |
| accidents | 0.6 | 7,00 | 6,98 | 1,00× | -0,02 | ruído |
| accidents | 0.8 | 2,76 | 2,77 | 1,00× | 0,01 | ruído |
| chess | 0.5 | 18,57 | 18,62 | 1,00× | 0,05 | ruído |
| chess | 0.6 | 6,71 | 6,75 | 0,99× | 0,04 | ruído |
| chess | 0.7 | 3,01 | 3,00 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 2,03 | 2,04 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 33,70 | 33,68 | 1,00× | -0,02 | ruído |
| kosarak | 0.002 | 19,43 | 19,21 | 1,01× | -0,22 | ruído |
| kosarak | 0.005 | 12,59 | 12,68 | 0,99× | 0,10 | ruído |
| kosarak | 0.01 | 9,24 | 9,38 | 0,99× | 0,13 | ruído |
| mushroom | 0.05 | 11,96 | 11,99 | 1,00× | 0,03 | ruído |
| mushroom | 0.1 | 3,78 | 3,72 | 1,02× | -0,06 | ruído |
| mushroom | 0.2 | 2,70 | 2,67 | 1,01× | -0,03 | ruído |
| mushroom | 0.3 | 2,04 | 2,05 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 3,20 | 3,19 | 1,00× | -0,01 | ruído |
| retail | 0.002 | 2,78 | 2,69 | 1,04× | -0,10 | ruído |
| retail | 0.005 | 2,23 | 2,21 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 2,08 | 2,09 | 0,99× | 0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,05×); soma 192,3 → 191,8 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,69 | 11,03 | 1,06× | -0,66 | ruído |
| T10I4D100K | 0.002 | 12,35 | 10,24 | 1,21× | -2,11 | ruído |
| T10I4D100K | 0.005 | 11,26 | 11,10 | 1,01× | -0,16 | ruído |
| T10I4D100K | 0.01 | 9,10 | 10,04 | 0,91× | 0,94 | ruído |
| accidents | 0.3 | 38,77 | 39,02 | 0,99× | 0,25 | ruído |
| accidents | 0.4 | 29,98 | 30,29 | 0,99× | 0,32 | ruído |
| accidents | 0.6 | 22,98 | 23,36 | 0,98× | 0,37 | ruído |
| accidents | 0.8 | 18,14 | 19,04 | 0,95× | 0,91 | ruído |
| chess | 0.5 | 34,42 | 34,44 | 1,00× | 0,02 | ruído |
| chess | 0.6 | 15,61 | 15,71 | 0,99× | 0,11 | ruído |
| chess | 0.7 | 7,01 | 7,02 | 1,00× | 0,01 | ruído |
| chess | 0.8 | 4,88 | 4,82 | 1,01× | -0,06 | ruído |
| kosarak | 0.001 | 64,85 | 65,09 | 1,00× | 0,25 | ruído |
| kosarak | 0.002 | 39,70 | 40,19 | 0,99× | 0,49 | ruído |
| kosarak | 0.005 | 31,59 | 31,22 | 1,01× | -0,37 | ruído |
| kosarak | 0.01 | 27,95 | 28,59 | 0,98× | 0,64 | ruído |
| mushroom | 0.05 | 52,47 | 52,31 | 1,00× | -0,16 | ruído |
| mushroom | 0.1 | 13,45 | 13,31 | 1,01× | -0,13 | ruído |
| mushroom | 0.2 | 7,40 | 7,35 | 1,01× | -0,05 | ruído |
| mushroom | 0.3 | 4,74 | 4,81 | 0,98× | 0,07 | ruído |
| retail | 0.001 | 12,26 | 9,88 | 1,24× | -2,38 | ruído |
| retail | 0.002 | 10,47 | 9,86 | 1,06× | -0,62 | ruído |
| retail | 0.005 | 9,79 | 10,77 | 0,91× | 0,98 | ruído |
| retail | 0.01 | 8,87 | 10,08 | 0,88× | 1,21 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,88×, máx. 1,24×); soma 499,7 → 499,6 ms; 0 melhores, 0 piores, 24 dentro do ruído.

