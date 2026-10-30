Comparação `results/pre_e43/low_support/raw.csv` (cpu_borgelt) → `results/low_support/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 15,57 | 14,97 | 1,04× | -0,60 | ruído |
| T10I4D100K | 5e-05 | 15,14 | 14,90 | 1,02× | -0,23 | ruído |
| T10I4D100K | 0.0001 | 15,69 | 15,53 | 1,01× | -0,16 | ruído |
| T10I4D100K | 0.0002 | 15,17 | 15,57 | 0,97× | 0,40 | ruído |
| accidents | 0.1 | 208,44 | 207,18 | 1,01× | -1,26 | ruído |
| accidents | 0.15 | 199,28 | 198,06 | 1,01× | -1,22 | ruído |
| accidents | 0.2 | 188,25 | 187,22 | 1,01× | -1,02 | ruído |
| accidents | 0.3 | 174,30 | 171,42 | 1,02× | -2,87 | ruído |
| chess | 0.35 | 1,30 | 1,28 | 1,01× | -0,01 | ruído |
| chess | 0.4 | 1,40 | 1,28 | 1,10× | -0,12 | ruído |
| chess | 0.45 | 1,35 | 1,29 | 1,05× | -0,07 | ruído |
| chess | 0.5 | 1,37 | 1,40 | 0,98× | 0,03 | ruído |
| kosarak | 0.00085 | 187,56 | 186,85 | 1,00× | -0,71 | ruído |
| kosarak | 0.0009 | 186,04 | 185,63 | 1,00× | -0,41 | ruído |
| kosarak | 0.001 | 184,98 | 183,62 | 1,01× | -1,36 | ruído |
| kosarak | 0.002 | 172,91 | 173,51 | 1,00× | 0,60 | pior |
| mushroom | 0.01 | 1,69 | 1,69 | 1,00× | 0,00 | ruído |
| mushroom | 0.02 | 1,70 | 1,64 | 1,03× | -0,06 | ruído |
| mushroom | 0.03 | 1,71 | 1,69 | 1,01× | -0,01 | ruído |
| mushroom | 0.05 | 1,71 | 1,69 | 1,01× | -0,01 | ruído |
| retail | 3e-05 | 16,74 | 16,08 | 1,04× | -0,66 | ruído |
| retail | 5e-05 | 15,94 | 16,09 | 0,99× | 0,15 | ruído |
| retail | 0.0001 | 16,72 | 15,14 | 1,10× | -1,58 | ruído |
| retail | 0.0002 | 15,17 | 15,00 | 1,01× | -0,17 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,02× (mín. 0,97×, máx. 1,10×); soma 1.640,1 → 1.628,8 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 663,87 | 649,67 | 1,02× | -14,20 | melhor |
| T10I4D100K | 5e-05 | 416,82 | 409,87 | 1,02× | -6,95 | melhor |
| T10I4D100K | 0.0001 | 279,90 | 273,31 | 1,02× | -6,60 | ruído |
| T10I4D100K | 0.0002 | 210,01 | 205,01 | 1,02× | -5,01 | ruído |
| accidents | 0.1 | 2.511,25 | 2.441,41 | 1,03× | -69,83 | melhor |
| accidents | 0.15 | 1.352,79 | 1.319,51 | 1,03× | -33,29 | melhor |
| accidents | 0.2 | 892,27 | 862,41 | 1,03× | -29,87 | ruído |
| accidents | 0.3 | 444,49 | 437,63 | 1,02× | -6,86 | melhor |
| chess | 0.35 | 413,56 | 386,44 | 1,07× | -27,11 | melhor |
| chess | 0.4 | 185,34 | 176,57 | 1,05× | -8,77 | ruído |
| chess | 0.45 | 89,23 | 84,12 | 1,06× | -5,11 | melhor |
| chess | 0.5 | 43,53 | 43,94 | 0,99× | 0,41 | ruído |
| kosarak | 0.00085 | 2.122,77 | 2.085,97 | 1,02× | -36,80 | melhor |
| kosarak | 0.0009 | 1.802,04 | 1.788,39 | 1,01× | -13,65 | ruído |
| kosarak | 0.001 | 1.594,95 | 1.594,51 | 1,00× | -0,44 | ruído |
| kosarak | 0.002 | 974,14 | 962,36 | 1,01× | -11,79 | ruído |
| mushroom | 0.01 | 1.791,77 | 1.660,99 | 1,08× | -130,78 | melhor |
| mushroom | 0.02 | 446,36 | 416,24 | 1,07× | -30,13 | melhor |
| mushroom | 0.03 | 201,68 | 192,18 | 1,05× | -9,49 | melhor |
| mushroom | 0.05 | 82,59 | 80,30 | 1,03× | -2,29 | ruído |
| retail | 3e-05 | 851,81 | 807,80 | 1,05× | -44,01 | melhor |
| retail | 5e-05 | 266,63 | 262,61 | 1,02× | -4,03 | ruído |
| retail | 0.0001 | 168,24 | 163,03 | 1,03× | -5,21 | melhor |
| retail | 0.0002 | 129,63 | 125,59 | 1,03× | -4,04 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,03× (mín. 0,99×, máx. 1,08×); soma 17.935,7 → 17.429,8 ms; 13 melhores, 0 piores, 11 dentro do ruído.

