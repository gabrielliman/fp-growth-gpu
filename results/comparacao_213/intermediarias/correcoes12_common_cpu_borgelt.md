Comparação `results/pre_213/raw.csv` (cpu_borgelt) → rodada das correções 1 e 2 (common, não versionada) (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,31 | 15,69 | 0,98× | 0,38 | ruído |
| T10I4D100K | 0.002 | 15,36 | 14,77 | 1,04× | -0,59 | ruído |
| T10I4D100K | 0.005 | 14,09 | 14,23 | 0,99× | 0,13 | ruído |
| T10I4D100K | 0.01 | 13,85 | 12,68 | 1,09× | -1,17 | ruído |
| accidents | 0.3 | 175,03 | 172,01 | 1,02× | -3,02 | ruído |
| accidents | 0.4 | 167,63 | 169,05 | 0,99× | 1,42 | ruído |
| accidents | 0.6 | 135,35 | 133,44 | 1,01× | -1,92 | ruído |
| accidents | 0.8 | 84,42 | 84,90 | 0,99× | 0,48 | ruído |
| chess | 0.5 | 1,39 | 1,39 | 1,00× | 0,00 | ruído |
| chess | 0.6 | 1,20 | 1,20 | 1,00× | 0,00 | ruído |
| chess | 0.7 | 0,68 | 0,65 | 1,04× | -0,03 | ruído |
| chess | 0.8 | 0,51 | 0,51 | 1,00× | -0,00 | ruído |
| kosarak | 0.001 | 183,80 | 184,12 | 1,00× | 0,32 | ruído |
| kosarak | 0.002 | 173,85 | 173,00 | 1,00× | -0,85 | ruído |
| kosarak | 0.005 | 157,42 | 157,22 | 1,00× | -0,20 | ruído |
| kosarak | 0.01 | 150,17 | 149,64 | 1,00× | -0,53 | ruído |
| mushroom | 0.05 | 1,68 | 1,70 | 0,99× | 0,02 | ruído |
| mushroom | 0.1 | 1,72 | 1,73 | 0,99× | 0,01 | ruído |
| mushroom | 0.2 | 1,62 | 1,65 | 0,99× | 0,02 | ruído |
| mushroom | 0.3 | 1,19 | 1,20 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 11,55 | 11,58 | 1,00× | 0,03 | ruído |
| retail | 0.002 | 10,68 | 10,22 | 1,04× | -0,46 | ruído |
| retail | 0.005 | 7,80 | 7,81 | 1,00× | 0,01 | ruído |
| retail | 0.01 | 7,15 | 7,15 | 1,00× | 0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,09×); soma 1.333,5 → 1.327,5 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 105,09 | 103,96 | 1,01× | -1,13 | ruído |
| T10I4D100K | 0.002 | 90,48 | 87,49 | 1,03× | -2,99 | ruído |
| T10I4D100K | 0.005 | 71,59 | 71,27 | 1,00× | -0,32 | ruído |
| T10I4D100K | 0.01 | 60,02 | 55,90 | 1,07× | -4,12 | melhor |
| accidents | 0.3 | 443,57 | 440,14 | 1,01× | -3,44 | ruído |
| accidents | 0.4 | 393,69 | 393,33 | 1,00× | -0,35 | ruído |
| accidents | 0.6 | 303,01 | 299,27 | 1,01× | -3,74 | ruído |
| accidents | 0.8 | 246,62 | 247,45 | 1,00× | 0,83 | ruído |
| chess | 0.5 | 42,21 | 41,80 | 1,01× | -0,42 | ruído |
| chess | 0.6 | 12,68 | 12,77 | 0,99× | 0,09 | ruído |
| chess | 0.7 | 4,38 | 4,37 | 1,00× | -0,02 | ruído |
| chess | 0.8 | 2,55 | 2,56 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 1.595,05 | 1.598,07 | 1,00× | 3,03 | ruído |
| kosarak | 0.002 | 963,18 | 960,21 | 1,00× | -2,97 | ruído |
| kosarak | 0.005 | 519,26 | 519,32 | 1,00× | 0,06 | ruído |
| kosarak | 0.01 | 417,93 | 414,38 | 1,01× | -3,55 | ruído |
| mushroom | 0.05 | 77,40 | 76,49 | 1,01× | -0,91 | ruído |
| mushroom | 0.1 | 16,90 | 16,37 | 1,03× | -0,53 | ruído |
| mushroom | 0.2 | 5,81 | 5,82 | 1,00× | 0,01 | ruído |
| mushroom | 0.3 | 4,04 | 4,05 | 1,00× | 0,01 | ruído |
| retail | 0.001 | 73,05 | 76,21 | 0,96× | 3,16 | ruído |
| retail | 0.002 | 59,43 | 58,70 | 1,01× | -0,72 | ruído |
| retail | 0.005 | 43,62 | 44,42 | 0,98× | 0,80 | ruído |
| retail | 0.01 | 37,99 | 38,20 | 0,99× | 0,21 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,07×); soma 5.589,6 → 5.572,5 ms; 1 melhores, 0 piores, 23 dentro do ruído.

