Comparação `results/raw.csv` (seq) → `results/tmp/any_common/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,86 | 0,66 | 4,34× | -2,20 | melhor |
| T10I4D100K | 0.002 | 1,47 | 0,38 | 3,91× | -1,09 | melhor |
| T10I4D100K | 0.005 | 0,30 | 0,11 | 2,73× | -0,19 | melhor |
| T10I4D100K | 0.01 | 1,29 | 0,12 | 10,87× | -1,17 | melhor |
| accidents | 0.3 | 30,32 | 5,58 | 5,43× | -24,74 | melhor |
| accidents | 0.4 | 6,33 | 1,26 | 5,04× | -5,08 | melhor |
| accidents | 0.6 | 1,85 | 0,26 | 7,20× | -1,59 | melhor |
| accidents | 0.8 | 1,67 | 0,10 | 16,61× | -1,57 | melhor |
| chess | 0.5 | 319,83 | 39,45 | 8,11× | -280,38 | melhor |
| chess | 0.6 | 51,72 | 9,20 | 5,62× | -42,53 | melhor |
| chess | 0.7 | 9,60 | 1,70 | 5,64× | -7,90 | melhor |
| chess | 0.8 | 2,60 | 0,41 | 6,39× | -2,20 | melhor |
| kosarak | 0.001 | 260,49 | 30,00 | 8,68× | -230,50 | melhor |
| kosarak | 0.002 | 6,55 | 1,24 | 5,29× | -5,31 | melhor |
| kosarak | 0.005 | 1,52 | 0,14 | 10,69× | -1,38 | melhor |
| kosarak | 0.01 | 1,30 | 0,11 | 11,50× | -1,18 | melhor |
| mushroom | 0.05 | 993,70 | 123,58 | 8,04× | -870,12 | melhor |
| mushroom | 0.1 | 128,45 | 19,33 | 6,64× | -109,12 | melhor |
| mushroom | 0.2 | 10,90 | 2,12 | 5,15× | -8,79 | melhor |
| mushroom | 0.3 | 1,86 | 0,16 | 11,27× | -1,69 | melhor |
| retail | 0.001 | 1,84 | 0,25 | 7,23× | -1,59 | melhor |
| retail | 0.002 | 1,39 | 0,15 | 9,23× | -1,24 | melhor |
| retail | 0.005 | 1,63 | 0,09 | 18,04× | -1,54 | melhor |
| retail | 0.01 | 1,54 | 0,06 | 24,55× | -1,48 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 7,61× (mín. 2,73×, máx. 24,55×); soma 1.841,0 → 236,5 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 137,83 | 139,99 | 0,98× | 2,15 | ruído |
| T10I4D100K | 0.002 | 117,66 | 122,72 | 0,96× | 5,06 | pior |
| T10I4D100K | 0.005 | 94,22 | 101,98 | 0,92× | 7,76 | pior |
| T10I4D100K | 0.01 | 62,98 | 67,51 | 0,93× | 4,53 | ruído |
| accidents | 0.3 | 363,95 | 341,37 | 1,07× | -22,57 | melhor |
| accidents | 0.4 | 228,37 | 226,27 | 1,01× | -2,10 | ruído |
| accidents | 0.6 | 108,46 | 108,67 | 1,00× | 0,21 | ruído |
| accidents | 0.8 | 65,44 | 64,51 | 1,01× | -0,93 | ruído |
| chess | 0.5 | 553,58 | 276,31 | 2,00× | -277,27 | melhor |
| chess | 0.6 | 104,13 | 62,35 | 1,67× | -41,77 | melhor |
| chess | 0.7 | 21,51 | 13,85 | 1,55× | -7,65 | melhor |
| chess | 0.8 | 5,79 | 4,46 | 1,30× | -1,32 | melhor |
| kosarak | 0.001 | 1.806,06 | 1.607,83 | 1,12× | -198,23 | melhor |
| kosarak | 0.002 | 633,19 | 642,49 | 0,99× | 9,30 | ruído |
| kosarak | 0.005 | 241,11 | 239,02 | 1,01× | -2,09 | ruído |
| kosarak | 0.01 | 116,46 | 114,62 | 1,02× | -1,84 | ruído |
| mushroom | 0.05 | 1.255,32 | 384,04 | 3,27× | -871,28 | melhor |
| mushroom | 0.1 | 181,78 | 70,07 | 2,59× | -111,71 | melhor |
| mushroom | 0.2 | 19,00 | 10,19 | 1,87× | -8,82 | melhor |
| mushroom | 0.3 | 4,82 | 3,20 | 1,50× | -1,62 | melhor |
| retail | 0.001 | 71,27 | 74,07 | 0,96× | 2,80 | ruído |
| retail | 0.002 | 50,54 | 54,96 | 0,92× | 4,42 | ruído |
| retail | 0.005 | 21,09 | 23,88 | 0,88× | 2,78 | pior |
| retail | 0.01 | 12,37 | 15,05 | 0,82× | 2,68 | pior |

**Resumo (total):** 24 configurações; média geométrica da razão 1,21× (mín. 0,82×, máx. 3,27×); soma 6.276,9 → 4.769,4 ms; 10 melhores, 4 piores, 10 dentro do ruído.

