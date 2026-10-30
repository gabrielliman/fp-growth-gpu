Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/e4_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

Sem configurações em comum.

### mineracao

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 106,72 | 104,64 | 1,02× | -2,08 | ruído |
| T10I4D100K | 0.002 | 89,53 | 89,79 | 1,00× | 0,27 | ruído |
| T10I4D100K | 0.005 | 71,66 | 71,26 | 1,01× | -0,40 | ruído |
| T10I4D100K | 0.01 | 62,03 | 57,26 | 1,08× | -4,76 | ruído |
| accidents | 0.3 | 443,86 | 439,92 | 1,01× | -3,94 | ruído |
| accidents | 0.4 | 407,56 | 395,05 | 1,03× | -12,52 | melhor |
| accidents | 0.6 | 313,08 | 304,07 | 1,03× | -9,01 | ruído |
| accidents | 0.8 | 250,00 | 245,28 | 1,02× | -4,72 | ruído |
| chess | 0.5 | 44,97 | 44,29 | 1,02× | -0,68 | ruído |
| chess | 0.6 | 13,11 | 12,84 | 1,02× | -0,27 | ruído |
| chess | 0.7 | 4,30 | 4,41 | 0,97× | 0,11 | ruído |
| chess | 0.8 | 2,76 | 3,06 | 0,90× | 0,30 | ruído |
| kosarak | 0.001 | 1.720,17 | 1.611,43 | 1,07× | -108,74 | melhor |
| kosarak | 0.002 | 1.045,00 | 1.006,38 | 1,04× | -38,61 | melhor |
| kosarak | 0.005 | 590,35 | 533,93 | 1,11× | -56,43 | ruído |
| kosarak | 0.01 | 427,71 | 416,37 | 1,03× | -11,34 | ruído |
| mushroom | 0.05 | 79,16 | 81,04 | 0,98× | 1,88 | ruído |
| mushroom | 0.1 | 17,78 | 18,12 | 0,98× | 0,34 | ruído |
| mushroom | 0.2 | 6,40 | 5,91 | 1,08× | -0,49 | ruído |
| mushroom | 0.3 | 4,11 | 4,10 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 78,27 | 75,15 | 1,04× | -3,11 | ruído |
| retail | 0.002 | 60,71 | 59,57 | 1,02× | -1,14 | ruído |
| retail | 0.005 | 43,37 | 43,29 | 1,00× | -0,08 | ruído |
| retail | 0.01 | 38,50 | 38,32 | 1,00× | -0,18 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,90×, máx. 1,11×); soma 5.921,1 → 5.665,5 ms; 3 melhores, 0 piores, 21 dentro do ruído.

