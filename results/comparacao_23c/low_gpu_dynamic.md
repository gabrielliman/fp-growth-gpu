Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/g23c_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 112,85 | 112,06 | 1,01× | -0,79 | ruído |
| T10I4D100K | 5e-05 | 32,13 | 32,57 | 0,99× | 0,44 | ruído |
| T10I4D100K | 0.0001 | 12,23 | 12,23 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0002 | 5,19 | 5,23 | 0,99× | 0,04 | ruído |
| accidents | 0.1 | 332,26 | 319,99 | 1,04× | -12,27 | ruído |
| accidents | 0.15 | 76,96 | 76,57 | 1,01× | -0,38 | ruído |
| accidents | 0.2 | 47,79 | 49,00 | 0,98× | 1,21 | ruído |
| accidents | 0.3 | 13,91 | 12,12 | 1,15× | -1,79 | melhor |
| chess | 0.35 | 171,34 | 169,83 | 1,01× | -1,51 | ruído |
| chess | 0.4 | 94,61 | 93,18 | 1,02× | -1,43 | ruído |
| chess | 0.45 | 34,39 | 33,98 | 1,01× | -0,41 | melhor |
| chess | 0.5 | 17,50 | 16,97 | 1,03× | -0,53 | melhor |
| kosarak | 0.00085 | 225,82 | 228,23 | 0,99× | 2,40 | ruído |
| kosarak | 0.0009 | 49,22 | 49,58 | 0,99× | 0,37 | ruído |
| kosarak | 0.001 | 28,16 | 28,06 | 1,00× | -0,11 | ruído |
| kosarak | 0.002 | 14,35 | 14,17 | 1,01× | -0,17 | ruído |
| mushroom | 0.01 | 159,11 | 159,38 | 1,00× | 0,27 | ruído |
| mushroom | 0.02 | 41,40 | 41,59 | 1,00× | 0,19 | ruído |
| mushroom | 0.03 | 13,25 | 12,98 | 1,02× | -0,27 | ruído |
| mushroom | 0.05 | 9,26 | 8,89 | 1,04× | -0,37 | melhor |
| retail | 3e-05 | 111,28 | 112,17 | 0,99× | 0,89 | ruído |
| retail | 5e-05 | 22,66 | 22,42 | 1,01× | -0,24 | ruído |
| retail | 0.0001 | 9,02 | 9,04 | 1,00× | 0,02 | ruído |
| retail | 0.0002 | 4,76 | 4,74 | 1,00× | -0,02 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,15×); soma 1.639,5 → 1.625,0 ms; 4 melhores, 0 piores, 20 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 114,29 | 113,49 | 1,01× | -0,81 | ruído |
| T10I4D100K | 5e-05 | 33,64 | 34,11 | 0,99× | 0,46 | ruído |
| T10I4D100K | 0.0001 | 13,77 | 13,74 | 1,00× | -0,03 | ruído |
| T10I4D100K | 0.0002 | 6,72 | 6,74 | 1,00× | 0,02 | ruído |
| accidents | 0.1 | 336,90 | 324,64 | 1,04× | -12,26 | ruído |
| accidents | 0.15 | 81,13 | 80,75 | 1,00× | -0,38 | ruído |
| accidents | 0.2 | 51,74 | 52,96 | 0,98× | 1,22 | ruído |
| accidents | 0.3 | 17,31 | 15,67 | 1,11× | -1,65 | melhor |
| chess | 0.35 | 172,88 | 171,36 | 1,01× | -1,52 | ruído |
| chess | 0.4 | 96,16 | 94,72 | 1,02× | -1,44 | ruído |
| chess | 0.45 | 35,97 | 35,56 | 1,01× | -0,41 | melhor |
| chess | 0.5 | 19,08 | 18,56 | 1,03× | -0,53 | melhor |
| kosarak | 0.00085 | 231,47 | 233,84 | 0,99× | 2,37 | ruído |
| kosarak | 0.0009 | 54,76 | 55,17 | 0,99× | 0,41 | ruído |
| kosarak | 0.001 | 33,73 | 33,60 | 1,00× | -0,14 | ruído |
| kosarak | 0.002 | 18,99 | 18,80 | 1,01× | -0,18 | ruído |
| mushroom | 0.01 | 160,50 | 160,77 | 1,00× | 0,27 | ruído |
| mushroom | 0.02 | 42,79 | 42,98 | 1,00× | 0,19 | ruído |
| mushroom | 0.03 | 14,68 | 14,41 | 1,02× | -0,27 | ruído |
| mushroom | 0.05 | 10,69 | 10,32 | 1,04× | -0,37 | melhor |
| retail | 3e-05 | 112,93 | 113,83 | 0,99× | 0,89 | ruído |
| retail | 5e-05 | 24,30 | 24,07 | 1,01× | -0,23 | ruído |
| retail | 0.0001 | 10,75 | 10,78 | 1,00× | 0,03 | ruído |
| retail | 0.0002 | 6,46 | 6,45 | 1,00× | -0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,11×); soma 1.701,7 → 1.687,3 ms; 4 melhores, 0 piores, 20 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 164,26 | 163,49 | 1,00× | -0,77 | ruído |
| T10I4D100K | 5e-05 | 54,27 | 54,64 | 0,99× | 0,37 | ruído |
| T10I4D100K | 0.0001 | 28,24 | 28,23 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0002 | 17,92 | 16,67 | 1,07× | -1,24 | ruído |
| accidents | 0.1 | 470,95 | 456,53 | 1,03× | -14,42 | ruído |
| accidents | 0.15 | 123,67 | 123,35 | 1,00× | -0,31 | ruído |
| accidents | 0.2 | 77,51 | 79,27 | 0,98× | 1,76 | ruído |
| accidents | 0.3 | 36,73 | 35,59 | 1,03× | -1,14 | ruído |
| chess | 0.35 | 329,71 | 331,56 | 0,99× | 1,86 | ruído |
| chess | 0.4 | 162,47 | 162,31 | 1,00× | -0,16 | ruído |
| chess | 0.45 | 66,07 | 64,63 | 1,02× | -1,44 | melhor |
| chess | 0.5 | 34,48 | 34,04 | 1,01× | -0,44 | melhor |
| kosarak | 0.00085 | 346,38 | 349,25 | 0,99× | 2,86 | ruído |
| kosarak | 0.0009 | 97,62 | 99,08 | 0,99× | 1,46 | ruído |
| kosarak | 0.001 | 64,15 | 64,18 | 1,00× | 0,03 | ruído |
| kosarak | 0.002 | 39,49 | 39,84 | 0,99× | 0,35 | ruído |
| mushroom | 0.01 | 1.100,02 | 1.107,05 | 0,99× | 7,03 | pior |
| mushroom | 0.02 | 267,89 | 268,90 | 1,00× | 1,01 | ruído |
| mushroom | 0.03 | 112,79 | 113,23 | 1,00× | 0,44 | ruído |
| mushroom | 0.05 | 50,62 | 50,11 | 1,01× | -0,51 | ruído |
| retail | 3e-05 | 373,10 | 374,41 | 1,00× | 1,31 | ruído |
| retail | 5e-05 | 45,63 | 48,14 | 0,95× | 2,51 | ruído |
| retail | 0.0001 | 22,85 | 22,13 | 1,03× | -0,73 | ruído |
| retail | 0.0002 | 15,59 | 14,33 | 1,09× | -1,26 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,95×, máx. 1,09×); soma 4.102,4 → 4.101,0 ms; 2 melhores, 1 piores, 21 dentro do ruído.

