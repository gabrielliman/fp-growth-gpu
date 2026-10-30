Comparação `results/pre_213/low_support/raw.csv` (cpu_borgelt) → rodada das correções 1 e 2 (low, não versionada) (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 15,78 | 15,56 | 1,01× | -0,23 | ruído |
| T10I4D100K | 5e-05 | 14,91 | 16,68 | 0,89× | 1,77 | ruído |
| T10I4D100K | 0.0001 | 14,88 | 14,90 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.0002 | 15,44 | 15,86 | 0,97× | 0,42 | ruído |
| accidents | 0.1 | 207,42 | 207,74 | 1,00× | 0,32 | ruído |
| accidents | 0.15 | 198,32 | 200,72 | 0,99× | 2,40 | ruído |
| accidents | 0.2 | 184,55 | 184,97 | 1,00× | 0,41 | ruído |
| accidents | 0.3 | 171,67 | 173,00 | 0,99× | 1,33 | ruído |
| chess | 0.35 | 1,28 | 1,27 | 1,01× | -0,01 | ruído |
| chess | 0.4 | 1,32 | 1,32 | 1,00× | -0,00 | ruído |
| chess | 0.45 | 1,30 | 1,29 | 1,01× | -0,01 | ruído |
| chess | 0.5 | 1,42 | 1,39 | 1,02× | -0,03 | ruído |
| kosarak | 0.00085 | 186,89 | 185,86 | 1,01× | -1,04 | melhor |
| kosarak | 0.0009 | 185,88 | 186,17 | 1,00× | 0,28 | ruído |
| kosarak | 0.001 | 184,07 | 184,33 | 1,00× | 0,26 | ruído |
| kosarak | 0.002 | 173,35 | 173,18 | 1,00× | -0,16 | ruído |
| mushroom | 0.01 | 1,67 | 1,68 | 0,99× | 0,01 | ruído |
| mushroom | 0.02 | 1,69 | 1,70 | 1,00× | 0,00 | ruído |
| mushroom | 0.03 | 1,69 | 1,69 | 1,00× | 0,01 | ruído |
| mushroom | 0.05 | 1,70 | 1,64 | 1,04× | -0,06 | ruído |
| retail | 3e-05 | 16,66 | 16,75 | 0,99× | 0,09 | ruído |
| retail | 5e-05 | 15,88 | 16,36 | 0,97× | 0,48 | ruído |
| retail | 0.0001 | 15,72 | 15,80 | 1,00× | 0,08 | ruído |
| retail | 0.0002 | 14,95 | 14,50 | 1,03× | -0,45 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,89×, máx. 1,04×); soma 1.628,4 → 1.634,4 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 647,70 | 648,35 | 1,00× | 0,65 | ruído |
| T10I4D100K | 5e-05 | 409,61 | 413,05 | 0,99× | 3,44 | ruído |
| T10I4D100K | 0.0001 | 276,06 | 275,50 | 1,00× | -0,56 | ruído |
| T10I4D100K | 0.0002 | 210,48 | 205,83 | 1,02× | -4,65 | ruído |
| accidents | 0.1 | 2.439,32 | 2.445,98 | 1,00× | 6,66 | ruído |
| accidents | 0.15 | 1.310,32 | 1.320,11 | 0,99× | 9,79 | ruído |
| accidents | 0.2 | 861,48 | 860,93 | 1,00× | -0,56 | ruído |
| accidents | 0.3 | 438,82 | 439,27 | 1,00× | 0,45 | ruído |
| chess | 0.35 | 383,05 | 385,20 | 0,99× | 2,15 | ruído |
| chess | 0.4 | 175,86 | 176,41 | 1,00× | 0,54 | ruído |
| chess | 0.45 | 83,29 | 82,50 | 1,01× | -0,79 | ruído |
| chess | 0.5 | 42,58 | 42,49 | 1,00× | -0,08 | ruído |
| kosarak | 0.00085 | 2.083,30 | 2.080,21 | 1,00× | -3,09 | ruído |
| kosarak | 0.0009 | 1.776,61 | 1.782,64 | 1,00× | 6,03 | ruído |
| kosarak | 0.001 | 1.596,46 | 1.593,51 | 1,00× | -2,95 | ruído |
| kosarak | 0.002 | 956,59 | 956,42 | 1,00× | -0,16 | ruído |
| mushroom | 0.01 | 1.642,16 | 1.662,88 | 0,99× | 20,73 | pior |
| mushroom | 0.02 | 412,82 | 416,03 | 0,99× | 3,21 | pior |
| mushroom | 0.03 | 189,69 | 189,78 | 1,00× | 0,09 | ruído |
| mushroom | 0.05 | 76,86 | 75,39 | 1,02× | -1,47 | ruído |
| retail | 3e-05 | 806,70 | 814,82 | 0,99× | 8,11 | ruído |
| retail | 5e-05 | 263,20 | 264,16 | 1,00× | 0,97 | ruído |
| retail | 0.0001 | 165,28 | 165,62 | 1,00× | 0,34 | ruído |
| retail | 0.0002 | 125,06 | 122,10 | 1,02× | -2,96 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,02×); soma 17.373,3 → 17.419,2 ms; 0 melhores, 2 piores, 22 dentro do ruído.

