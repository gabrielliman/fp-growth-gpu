Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/gm3_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 112,06 | 111,97 | 1,00× | -0,08 | ruído |
| T10I4D100K | 5e-05 | 32,57 | 31,71 | 1,03× | -0,86 | ruído |
| T10I4D100K | 0.0001 | 12,23 | 12,22 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0002 | 5,23 | 5,86 | 0,89× | 0,63 | ruído |
| accidents | 0.1 | 319,99 | 331,05 | 0,97× | 11,06 | ruído |
| accidents | 0.15 | 76,57 | 78,20 | 0,98× | 1,63 | ruído |
| accidents | 0.2 | 49,00 | 47,70 | 1,03× | -1,29 | ruído |
| accidents | 0.3 | 12,12 | 11,88 | 1,02× | -0,23 | ruído |
| chess | 0.35 | 169,83 | 170,82 | 0,99× | 0,99 | ruído |
| chess | 0.4 | 93,18 | 92,40 | 1,01× | -0,78 | ruído |
| chess | 0.45 | 33,98 | 33,81 | 1,00× | -0,17 | ruído |
| chess | 0.5 | 16,97 | 17,02 | 1,00× | 0,05 | ruído |
| kosarak | 0.00085 | 228,23 | 227,14 | 1,00× | -1,09 | ruído |
| kosarak | 0.0009 | 49,58 | 48,67 | 1,02× | -0,91 | ruído |
| kosarak | 0.001 | 28,06 | 27,76 | 1,01× | -0,30 | ruído |
| kosarak | 0.002 | 14,17 | 14,25 | 0,99× | 0,08 | ruído |
| mushroom | 0.01 | 159,38 | 163,46 | 0,98× | 4,08 | pior |
| mushroom | 0.02 | 41,59 | 23,39 | 1,78× | -18,20 | melhor |
| mushroom | 0.03 | 12,98 | 13,64 | 0,95× | 0,66 | pior |
| mushroom | 0.05 | 8,89 | 9,44 | 0,94× | 0,55 | ruído |
| retail | 3e-05 | 112,17 | 111,01 | 1,01× | -1,16 | ruído |
| retail | 5e-05 | 22,42 | 22,31 | 1,00× | -0,11 | ruído |
| retail | 0.0001 | 9,04 | 9,03 | 1,00× | -0,01 | ruído |
| retail | 0.0002 | 4,74 | 4,80 | 0,99× | 0,06 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,02× (mín. 0,89×, máx. 1,78×); soma 1.625,0 → 1.619,6 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 113,49 | 113,41 | 1,00× | -0,08 | ruído |
| T10I4D100K | 5e-05 | 34,11 | 33,24 | 1,03× | -0,87 | ruído |
| T10I4D100K | 0.0001 | 13,74 | 13,73 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.0002 | 6,74 | 7,38 | 0,91× | 0,63 | ruído |
| accidents | 0.1 | 324,64 | 335,69 | 0,97× | 11,04 | ruído |
| accidents | 0.15 | 80,75 | 82,40 | 0,98× | 1,64 | ruído |
| accidents | 0.2 | 52,96 | 51,65 | 1,03× | -1,31 | ruído |
| accidents | 0.3 | 15,67 | 15,38 | 1,02× | -0,29 | ruído |
| chess | 0.35 | 171,36 | 172,35 | 0,99× | 0,99 | ruído |
| chess | 0.4 | 94,72 | 93,94 | 1,01× | -0,78 | ruído |
| chess | 0.45 | 35,56 | 35,40 | 1,00× | -0,16 | ruído |
| chess | 0.5 | 18,56 | 18,61 | 1,00× | 0,05 | ruído |
| kosarak | 0.00085 | 233,84 | 232,79 | 1,00× | -1,06 | ruído |
| kosarak | 0.0009 | 55,17 | 54,24 | 1,02× | -0,94 | ruído |
| kosarak | 0.001 | 33,60 | 33,31 | 1,01× | -0,29 | ruído |
| kosarak | 0.002 | 18,80 | 18,92 | 0,99× | 0,11 | ruído |
| mushroom | 0.01 | 160,77 | 164,85 | 0,98× | 4,08 | pior |
| mushroom | 0.02 | 42,98 | 24,79 | 1,73× | -18,19 | melhor |
| mushroom | 0.03 | 14,41 | 15,07 | 0,96× | 0,66 | pior |
| mushroom | 0.05 | 10,32 | 10,87 | 0,95× | 0,55 | ruído |
| retail | 3e-05 | 113,83 | 112,68 | 1,01× | -1,15 | ruído |
| retail | 5e-05 | 24,07 | 23,96 | 1,00× | -0,10 | ruído |
| retail | 0.0001 | 10,78 | 10,76 | 1,00× | -0,02 | ruído |
| retail | 0.0002 | 6,45 | 6,51 | 0,99× | 0,06 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,02× (mín. 0,91×, máx. 1,73×); soma 1.687,3 → 1.681,9 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 163,49 | 164,20 | 1,00× | 0,70 | ruído |
| T10I4D100K | 5e-05 | 54,64 | 52,19 | 1,05× | -2,44 | melhor |
| T10I4D100K | 0.0001 | 28,23 | 27,47 | 1,03× | -0,76 | ruído |
| T10I4D100K | 0.0002 | 16,67 | 18,39 | 0,91× | 1,72 | ruído |
| accidents | 0.1 | 456,53 | 473,08 | 0,97× | 16,55 | ruído |
| accidents | 0.15 | 123,35 | 124,85 | 0,99× | 1,50 | ruído |
| accidents | 0.2 | 79,27 | 77,27 | 1,03× | -2,01 | ruído |
| accidents | 0.3 | 35,59 | 34,80 | 1,02× | -0,79 | ruído |
| chess | 0.35 | 331,56 | 341,05 | 0,97× | 9,49 | ruído |
| chess | 0.4 | 162,31 | 166,55 | 0,97× | 4,24 | pior |
| chess | 0.45 | 64,63 | 66,57 | 0,97× | 1,95 | ruído |
| chess | 0.5 | 34,04 | 34,31 | 0,99× | 0,28 | ruído |
| kosarak | 0.00085 | 349,25 | 352,50 | 0,99× | 3,25 | ruído |
| kosarak | 0.0009 | 99,08 | 97,53 | 1,02× | -1,55 | ruído |
| kosarak | 0.001 | 64,18 | 63,37 | 1,01× | -0,80 | ruído |
| kosarak | 0.002 | 39,84 | 39,48 | 1,01× | -0,36 | ruído |
| mushroom | 0.01 | 1.107,05 | 1.137,73 | 0,97× | 30,68 | pior |
| mushroom | 0.02 | 268,90 | 259,87 | 1,03× | -9,03 | melhor |
| mushroom | 0.03 | 113,23 | 120,13 | 0,94× | 6,90 | pior |
| mushroom | 0.05 | 50,11 | 54,16 | 0,93× | 4,05 | pior |
| retail | 3e-05 | 374,41 | 390,39 | 0,96× | 15,99 | pior |
| retail | 5e-05 | 48,14 | 46,71 | 1,03× | -1,43 | ruído |
| retail | 0.0001 | 22,13 | 23,96 | 0,92× | 1,83 | ruído |
| retail | 0.0002 | 14,33 | 14,44 | 0,99× | 0,11 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,91×, máx. 1,05×); soma 4.101,0 → 4.181,0 ms; 2 melhores, 5 piores, 17 dentro do ruído.

