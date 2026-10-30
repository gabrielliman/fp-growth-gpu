Comparação rodada das correções 1 e 2 (low, não versionada) (cpu_borgelt) → rodada da correção 3 sem o ajuste (low, não versionada) (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 15,56 | 15,58 | 1,00× | 0,02 | ruído |
| T10I4D100K | 5e-05 | 16,68 | 14,89 | 1,12× | -1,80 | ruído |
| T10I4D100K | 0.0001 | 14,90 | 15,58 | 0,96× | 0,68 | ruído |
| T10I4D100K | 0.0002 | 15,86 | 14,90 | 1,06× | -0,96 | ruído |
| accidents | 0.1 | 207,74 | 208,14 | 1,00× | 0,41 | ruído |
| accidents | 0.15 | 200,72 | 199,35 | 1,01× | -1,37 | ruído |
| accidents | 0.2 | 184,97 | 185,33 | 1,00× | 0,36 | ruído |
| accidents | 0.3 | 173,00 | 173,56 | 1,00× | 0,56 | ruído |
| chess | 0.35 | 1,27 | 1,27 | 1,00× | 0,00 | ruído |
| chess | 0.4 | 1,32 | 1,32 | 1,00× | -0,00 | ruído |
| chess | 0.45 | 1,29 | 1,31 | 0,98× | 0,02 | ruído |
| chess | 0.5 | 1,39 | 1,39 | 1,00× | -0,00 | ruído |
| kosarak | 0.00085 | 185,86 | 186,55 | 1,00× | 0,69 | ruído |
| kosarak | 0.0009 | 186,17 | 185,96 | 1,00× | -0,21 | ruído |
| kosarak | 0.001 | 184,33 | 183,89 | 1,00× | -0,44 | ruído |
| kosarak | 0.002 | 173,18 | 172,92 | 1,00× | -0,27 | ruído |
| mushroom | 0.01 | 1,68 | 1,69 | 0,99× | 0,01 | ruído |
| mushroom | 0.02 | 1,70 | 1,68 | 1,01× | -0,01 | ruído |
| mushroom | 0.03 | 1,69 | 1,66 | 1,02× | -0,03 | ruído |
| mushroom | 0.05 | 1,64 | 1,69 | 0,97× | 0,05 | ruído |
| retail | 3e-05 | 16,75 | 16,73 | 1,00× | -0,02 | ruído |
| retail | 5e-05 | 16,36 | 15,71 | 1,04× | -0,66 | ruído |
| retail | 0.0001 | 15,80 | 15,71 | 1,01× | -0,10 | ruído |
| retail | 0.0002 | 14,50 | 14,46 | 1,00× | -0,04 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,12×); soma 1.634,4 → 1.631,3 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 648,35 | 648,23 | 1,00× | -0,12 | ruído |
| T10I4D100K | 5e-05 | 413,05 | 414,47 | 1,00× | 1,42 | ruído |
| T10I4D100K | 0.0001 | 275,50 | 274,87 | 1,00× | -0,62 | ruído |
| T10I4D100K | 0.0002 | 205,83 | 205,07 | 1,00× | -0,76 | ruído |
| accidents | 0.1 | 2.445,98 | 2.496,98 | 0,98× | 51,00 | ruído |
| accidents | 0.15 | 1.320,11 | 1.341,87 | 0,98× | 21,76 | ruído |
| accidents | 0.2 | 860,93 | 878,01 | 0,98× | 17,08 | ruído |
| accidents | 0.3 | 439,27 | 439,33 | 1,00× | 0,06 | ruído |
| chess | 0.35 | 385,20 | 384,41 | 1,00× | -0,79 | ruído |
| chess | 0.4 | 176,41 | 174,53 | 1,01× | -1,88 | ruído |
| chess | 0.45 | 82,50 | 84,29 | 0,98× | 1,79 | ruído |
| chess | 0.5 | 42,49 | 41,75 | 1,02× | -0,75 | ruído |
| kosarak | 0.00085 | 2.080,21 | 2.089,76 | 1,00× | 9,56 | ruído |
| kosarak | 0.0009 | 1.782,64 | 1.782,90 | 1,00× | 0,26 | ruído |
| kosarak | 0.001 | 1.593,51 | 1.592,98 | 1,00× | -0,53 | ruído |
| kosarak | 0.002 | 956,42 | 960,18 | 1,00× | 3,75 | ruído |
| mushroom | 0.01 | 1.662,88 | 1.654,10 | 1,01× | -8,78 | ruído |
| mushroom | 0.02 | 416,03 | 416,06 | 1,00× | 0,03 | ruído |
| mushroom | 0.03 | 189,78 | 189,72 | 1,00× | -0,06 | ruído |
| mushroom | 0.05 | 75,39 | 75,59 | 1,00× | 0,20 | ruído |
| retail | 3e-05 | 814,82 | 808,80 | 1,01× | -6,01 | ruído |
| retail | 5e-05 | 264,16 | 262,28 | 1,01× | -1,88 | ruído |
| retail | 0.0001 | 165,62 | 167,72 | 0,99× | 2,10 | ruído |
| retail | 0.0002 | 122,10 | 122,95 | 0,99× | 0,85 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 17.419,2 → 17.506,9 ms; 0 melhores, 0 piores, 24 dentro do ruído.

