Comparação rodada das correções 1 e 2 (common, não versionada) (cpu_borgelt) → rodada da correção 3 sem o ajuste (common, não versionada) (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,69 | 14,88 | 1,05× | -0,81 | melhor |
| T10I4D100K | 0.002 | 14,77 | 14,76 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.005 | 14,23 | 14,70 | 0,97× | 0,48 | ruído |
| T10I4D100K | 0.01 | 12,68 | 13,04 | 0,97× | 0,36 | ruído |
| accidents | 0.3 | 172,01 | 172,13 | 1,00× | 0,12 | ruído |
| accidents | 0.4 | 169,05 | 167,37 | 1,01× | -1,68 | ruído |
| accidents | 0.6 | 133,44 | 134,81 | 0,99× | 1,37 | ruído |
| accidents | 0.8 | 84,90 | 84,56 | 1,00× | -0,34 | ruído |
| chess | 0.5 | 1,39 | 1,40 | 1,00× | 0,00 | ruído |
| chess | 0.6 | 1,20 | 1,20 | 1,00× | 0,00 | ruído |
| chess | 0.7 | 0,65 | 0,66 | 0,99× | 0,01 | ruído |
| chess | 0.8 | 0,51 | 0,50 | 1,00× | -0,00 | ruído |
| kosarak | 0.001 | 184,12 | 183,62 | 1,00× | -0,50 | ruído |
| kosarak | 0.002 | 173,00 | 174,10 | 0,99× | 1,10 | ruído |
| kosarak | 0.005 | 157,22 | 157,86 | 1,00× | 0,64 | pior |
| kosarak | 0.01 | 149,64 | 149,55 | 1,00× | -0,09 | ruído |
| mushroom | 0.05 | 1,70 | 1,67 | 1,01× | -0,02 | ruído |
| mushroom | 0.1 | 1,73 | 1,76 | 0,98× | 0,03 | ruído |
| mushroom | 0.2 | 1,65 | 1,67 | 0,99× | 0,02 | ruído |
| mushroom | 0.3 | 1,20 | 1,18 | 1,02× | -0,02 | ruído |
| retail | 0.001 | 11,58 | 11,59 | 1,00× | 0,01 | ruído |
| retail | 0.002 | 10,22 | 9,93 | 1,03× | -0,29 | ruído |
| retail | 0.005 | 7,81 | 7,44 | 1,05× | -0,38 | ruído |
| retail | 0.01 | 7,15 | 7,09 | 1,01× | -0,06 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,05×); soma 1.327,5 → 1.327,5 ms; 1 melhores, 1 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 103,96 | 103,08 | 1,01× | -0,88 | ruído |
| T10I4D100K | 0.002 | 87,49 | 86,84 | 1,01× | -0,66 | ruído |
| T10I4D100K | 0.005 | 71,27 | 72,02 | 0,99× | 0,75 | ruído |
| T10I4D100K | 0.01 | 55,90 | 57,80 | 0,97× | 1,90 | ruído |
| accidents | 0.3 | 440,14 | 440,71 | 1,00× | 0,57 | ruído |
| accidents | 0.4 | 393,33 | 392,84 | 1,00× | -0,49 | ruído |
| accidents | 0.6 | 299,27 | 301,35 | 0,99× | 2,08 | ruído |
| accidents | 0.8 | 247,45 | 246,62 | 1,00× | -0,83 | ruído |
| chess | 0.5 | 41,80 | 43,28 | 0,97× | 1,48 | ruído |
| chess | 0.6 | 12,77 | 12,72 | 1,00× | -0,05 | ruído |
| chess | 0.7 | 4,37 | 4,24 | 1,03× | -0,13 | ruído |
| chess | 0.8 | 2,56 | 2,54 | 1,01× | -0,02 | ruído |
| kosarak | 0.001 | 1.598,07 | 1.590,10 | 1,01× | -7,98 | ruído |
| kosarak | 0.002 | 960,21 | 959,12 | 1,00× | -1,09 | ruído |
| kosarak | 0.005 | 519,32 | 518,45 | 1,00× | -0,86 | ruído |
| kosarak | 0.01 | 414,38 | 413,35 | 1,00× | -1,03 | ruído |
| mushroom | 0.05 | 76,49 | 76,84 | 1,00× | 0,36 | ruído |
| mushroom | 0.1 | 16,37 | 16,68 | 0,98× | 0,30 | ruído |
| mushroom | 0.2 | 5,82 | 6,08 | 0,96× | 0,26 | ruído |
| mushroom | 0.3 | 4,05 | 4,06 | 1,00× | 0,01 | ruído |
| retail | 0.001 | 76,21 | 73,94 | 1,03× | -2,27 | ruído |
| retail | 0.002 | 58,70 | 58,33 | 1,01× | -0,37 | ruído |
| retail | 0.005 | 44,42 | 41,36 | 1,07× | -3,06 | ruído |
| retail | 0.01 | 38,20 | 39,40 | 0,97× | 1,19 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,07×); soma 5.572,5 → 5.561,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

