Comparação rodada das correções 1 e 2 (common, não versionada) (gpu_dynamic) → rodada da correção 3 sem o ajuste (common, não versionada) (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,35 | 2,36 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.002 | 1,95 | 1,95 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.005 | 1,53 | 1,54 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.01 | 1,33 | 1,39 | 0,96× | 0,06 | ruído |
| accidents | 0.3 | 16,28 | 16,11 | 1,01× | -0,16 | ruído |
| accidents | 0.4 | 10,06 | 9,77 | 1,03× | -0,29 | ruído |
| accidents | 0.6 | 4,13 | 4,18 | 0,99× | 0,05 | ruído |
| accidents | 0.8 | 0,65 | 0,65 | 1,00× | -0,00 | ruído |
| chess | 0.5 | 16,33 | 16,56 | 0,99× | 0,23 | ruído |
| chess | 0.6 | 4,90 | 5,11 | 0,96× | 0,21 | ruído |
| chess | 0.7 | 1,72 | 1,73 | 0,99× | 0,01 | ruído |
| chess | 0.8 | 0,97 | 0,98 | 0,99× | 0,01 | ruído |
| kosarak | 0.001 | 27,73 | 28,50 | 0,97× | 0,77 | ruído |
| kosarak | 0.002 | 14,20 | 14,73 | 0,96× | 0,52 | ruído |
| kosarak | 0.005 | 8,53 | 8,32 | 1,02× | -0,21 | ruído |
| kosarak | 0.01 | 5,21 | 5,31 | 0,98× | 0,09 | ruído |
| mushroom | 0.05 | 10,46 | 9,00 | 1,16× | -1,47 | melhor |
| mushroom | 0.1 | 2,28 | 2,32 | 0,98× | 0,04 | ruído |
| mushroom | 0.2 | 1,27 | 1,37 | 0,93× | 0,10 | ruído |
| mushroom | 0.3 | 0,86 | 0,86 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 1,65 | 1,64 | 1,00× | -0,01 | ruído |
| retail | 0.002 | 1,16 | 1,16 | 1,00× | -0,00 | ruído |
| retail | 0.005 | 0,82 | 0,81 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 0,72 | 0,72 | 1,00× | -0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,93×, máx. 1,16×); soma 137,1 → 137,1 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,86 | 3,87 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.002 | 3,49 | 3,46 | 1,01× | -0,02 | ruído |
| T10I4D100K | 0.005 | 3,08 | 3,03 | 1,02× | -0,05 | ruído |
| T10I4D100K | 0.01 | 2,80 | 2,86 | 0,98× | 0,05 | ruído |
| accidents | 0.3 | 19,69 | 19,51 | 1,01× | -0,19 | ruído |
| accidents | 0.4 | 13,53 | 13,11 | 1,03× | -0,42 | ruído |
| accidents | 0.6 | 7,00 | 7,04 | 0,99× | 0,04 | ruído |
| accidents | 0.8 | 2,79 | 2,77 | 1,01× | -0,02 | ruído |
| chess | 0.5 | 17,87 | 18,10 | 0,99× | 0,23 | ruído |
| chess | 0.6 | 6,44 | 6,64 | 0,97× | 0,20 | ruído |
| chess | 0.7 | 3,00 | 3,01 | 1,00× | 0,00 | ruído |
| chess | 0.8 | 2,02 | 2,04 | 0,99× | 0,02 | ruído |
| kosarak | 0.001 | 33,27 | 34,03 | 0,98× | 0,76 | ruído |
| kosarak | 0.002 | 18,82 | 19,35 | 0,97× | 0,53 | ruído |
| kosarak | 0.005 | 12,78 | 12,55 | 1,02× | -0,23 | melhor |
| kosarak | 0.01 | 9,18 | 9,25 | 0,99× | 0,08 | ruído |
| mushroom | 0.05 | 11,89 | 10,42 | 1,14× | -1,47 | melhor |
| mushroom | 0.1 | 3,71 | 3,75 | 0,99× | 0,04 | ruído |
| mushroom | 0.2 | 2,67 | 2,77 | 0,96× | 0,11 | ruído |
| mushroom | 0.3 | 1,95 | 1,96 | 0,99× | 0,02 | ruído |
| retail | 0.001 | 3,21 | 3,20 | 1,00× | -0,01 | ruído |
| retail | 0.002 | 2,68 | 2,68 | 1,00× | 0,00 | ruído |
| retail | 0.005 | 2,23 | 2,21 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 2,08 | 2,08 | 1,00× | -0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,14×); soma 190,0 → 189,7 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,58 | 12,44 | 1,01× | -0,14 | ruído |
| T10I4D100K | 0.002 | 10,77 | 12,04 | 0,89× | 1,28 | ruído |
| T10I4D100K | 0.005 | 9,62 | 11,52 | 0,83× | 1,90 | ruído |
| T10I4D100K | 0.01 | 8,83 | 10,77 | 0,82× | 1,94 | ruído |
| accidents | 0.3 | 39,14 | 39,23 | 1,00× | 0,09 | ruído |
| accidents | 0.4 | 30,77 | 30,53 | 1,01× | -0,24 | ruído |
| accidents | 0.6 | 22,92 | 23,78 | 0,96× | 0,86 | ruído |
| accidents | 0.8 | 18,86 | 18,93 | 1,00× | 0,07 | ruído |
| chess | 0.5 | 32,97 | 33,22 | 0,99× | 0,25 | ruído |
| chess | 0.6 | 15,25 | 15,53 | 0,98× | 0,28 | ruído |
| chess | 0.7 | 6,97 | 7,01 | 0,99× | 0,04 | ruído |
| chess | 0.8 | 4,79 | 4,79 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 63,51 | 64,33 | 0,99× | 0,82 | ruído |
| kosarak | 0.002 | 39,52 | 39,63 | 1,00× | 0,11 | ruído |
| kosarak | 0.005 | 31,36 | 31,37 | 1,00× | 0,01 | ruído |
| kosarak | 0.01 | 28,40 | 28,35 | 1,00× | -0,05 | ruído |
| mushroom | 0.05 | 50,90 | 52,20 | 0,98× | 1,30 | ruído |
| mushroom | 0.1 | 13,24 | 13,29 | 1,00× | 0,06 | ruído |
| mushroom | 0.2 | 7,48 | 7,49 | 1,00× | 0,02 | ruído |
| mushroom | 0.3 | 4,71 | 4,70 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 11,16 | 9,94 | 1,12× | -1,22 | ruído |
| retail | 0.002 | 11,36 | 9,48 | 1,20× | -1,87 | ruído |
| retail | 0.005 | 9,86 | 10,16 | 0,97× | 0,30 | ruído |
| retail | 0.01 | 8,47 | 8,60 | 0,98× | 0,13 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,82×, máx. 1,20×); soma 493,4 → 499,3 ms; 0 melhores, 0 piores, 24 dentro do ruído.

