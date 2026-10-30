Comparação `results/pre_213/raw.csv` (gpu_dynamic) → rodada das correções 1 e 2 (common, não versionada) (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,32 | 2,35 | 0,99× | 0,03 | ruído |
| T10I4D100K | 0.002 | 1,98 | 1,95 | 1,01× | -0,02 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,53 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 1,30 | 1,33 | 0,98× | 0,03 | ruído |
| accidents | 0.3 | 15,99 | 16,28 | 0,98× | 0,29 | ruído |
| accidents | 0.4 | 10,12 | 10,06 | 1,01× | -0,06 | ruído |
| accidents | 0.6 | 4,12 | 4,13 | 1,00× | 0,02 | ruído |
| accidents | 0.8 | 0,63 | 0,65 | 0,98× | 0,02 | ruído |
| chess | 0.5 | 17,04 | 16,33 | 1,04× | -0,71 | ruído |
| chess | 0.6 | 5,17 | 4,90 | 1,06× | -0,27 | ruído |
| chess | 0.7 | 1,72 | 1,72 | 1,00× | 0,00 | ruído |
| chess | 0.8 | 1,00 | 0,97 | 1,03× | -0,03 | ruído |
| kosarak | 0.001 | 28,13 | 27,73 | 1,01× | -0,40 | ruído |
| kosarak | 0.002 | 14,55 | 14,20 | 1,02× | -0,34 | ruído |
| kosarak | 0.005 | 8,44 | 8,53 | 0,99× | 0,10 | ruído |
| kosarak | 0.01 | 5,40 | 5,21 | 1,04× | -0,19 | ruído |
| mushroom | 0.05 | 10,56 | 10,46 | 1,01× | -0,10 | ruído |
| mushroom | 0.1 | 2,29 | 2,28 | 1,01× | -0,01 | ruído |
| mushroom | 0.2 | 1,28 | 1,27 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 0,97 | 0,86 | 1,13× | -0,11 | ruído |
| retail | 0.001 | 1,64 | 1,65 | 0,99× | 0,01 | ruído |
| retail | 0.002 | 1,16 | 1,16 | 0,99× | 0,01 | ruído |
| retail | 0.005 | 0,81 | 0,82 | 0,99× | 0,01 | ruído |
| retail | 0.01 | 0,72 | 0,72 | 1,00× | -0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,13×); soma 138,9 → 137,1 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,84 | 3,86 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.002 | 3,48 | 3,49 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.005 | 3,03 | 3,08 | 0,98× | 0,05 | ruído |
| T10I4D100K | 0.01 | 2,74 | 2,80 | 0,98× | 0,06 | ruído |
| accidents | 0.3 | 19,39 | 19,69 | 0,98× | 0,31 | ruído |
| accidents | 0.4 | 13,58 | 13,53 | 1,00× | -0,05 | ruído |
| accidents | 0.6 | 6,98 | 7,00 | 1,00× | 0,02 | ruído |
| accidents | 0.8 | 2,77 | 2,79 | 0,99× | 0,02 | ruído |
| chess | 0.5 | 18,62 | 17,87 | 1,04× | -0,75 | ruído |
| chess | 0.6 | 6,75 | 6,44 | 1,05× | -0,31 | ruído |
| chess | 0.7 | 3,00 | 3,00 | 1,00× | 0,00 | ruído |
| chess | 0.8 | 2,04 | 2,02 | 1,01× | -0,02 | ruído |
| kosarak | 0.001 | 33,68 | 33,27 | 1,01× | -0,42 | ruído |
| kosarak | 0.002 | 19,21 | 18,82 | 1,02× | -0,39 | ruído |
| kosarak | 0.005 | 12,68 | 12,78 | 0,99× | 0,10 | ruído |
| kosarak | 0.01 | 9,38 | 9,18 | 1,02× | -0,20 | ruído |
| mushroom | 0.05 | 11,99 | 11,89 | 1,01× | -0,10 | ruído |
| mushroom | 0.1 | 3,72 | 3,71 | 1,00× | -0,01 | ruído |
| mushroom | 0.2 | 2,67 | 2,67 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 2,05 | 1,95 | 1,05× | -0,10 | ruído |
| retail | 0.001 | 3,19 | 3,21 | 0,99× | 0,02 | ruído |
| retail | 0.002 | 2,69 | 2,68 | 1,00× | -0,00 | ruído |
| retail | 0.005 | 2,21 | 2,23 | 0,99× | 0,01 | ruído |
| retail | 0.01 | 2,09 | 2,08 | 1,00× | -0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,05×); soma 191,8 → 190,0 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,03 | 12,58 | 0,88× | 1,56 | ruído |
| T10I4D100K | 0.002 | 10,24 | 10,77 | 0,95× | 0,53 | ruído |
| T10I4D100K | 0.005 | 11,10 | 9,62 | 1,15× | -1,48 | ruído |
| T10I4D100K | 0.01 | 10,04 | 8,83 | 1,14× | -1,21 | ruído |
| accidents | 0.3 | 39,02 | 39,14 | 1,00× | 0,12 | ruído |
| accidents | 0.4 | 30,29 | 30,77 | 0,98× | 0,48 | ruído |
| accidents | 0.6 | 23,36 | 22,92 | 1,02× | -0,44 | melhor |
| accidents | 0.8 | 19,04 | 18,86 | 1,01× | -0,18 | ruído |
| chess | 0.5 | 34,44 | 32,97 | 1,04× | -1,46 | ruído |
| chess | 0.6 | 15,71 | 15,25 | 1,03× | -0,47 | ruído |
| chess | 0.7 | 7,02 | 6,97 | 1,01× | -0,05 | melhor |
| chess | 0.8 | 4,82 | 4,79 | 1,01× | -0,03 | ruído |
| kosarak | 0.001 | 65,09 | 63,51 | 1,02× | -1,58 | melhor |
| kosarak | 0.002 | 40,19 | 39,52 | 1,02× | -0,66 | ruído |
| kosarak | 0.005 | 31,22 | 31,36 | 1,00× | 0,14 | ruído |
| kosarak | 0.01 | 28,59 | 28,40 | 1,01× | -0,19 | ruído |
| mushroom | 0.05 | 52,31 | 50,90 | 1,03× | -1,40 | melhor |
| mushroom | 0.1 | 13,31 | 13,24 | 1,01× | -0,08 | ruído |
| mushroom | 0.2 | 7,35 | 7,48 | 0,98× | 0,13 | ruído |
| mushroom | 0.3 | 4,81 | 4,71 | 1,02× | -0,11 | ruído |
| retail | 0.001 | 9,88 | 11,16 | 0,89× | 1,28 | ruído |
| retail | 0.002 | 9,86 | 11,36 | 0,87× | 1,50 | pior |
| retail | 0.005 | 10,77 | 9,86 | 1,09× | -0,91 | ruído |
| retail | 0.01 | 10,08 | 8,47 | 1,19× | -1,61 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,87×, máx. 1,19×); soma 499,6 → 493,4 ms; 4 melhores, 1 piores, 19 dentro do ruído.

