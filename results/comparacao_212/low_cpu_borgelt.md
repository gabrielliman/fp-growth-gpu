Comparação `results/pre_212/low_support/raw.csv` (cpu_borgelt) → `results/low_support/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 14,97 | 15,78 | 0,95× | 0,81 | ruído |
| T10I4D100K | 5e-05 | 14,90 | 14,91 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.0001 | 15,53 | 14,88 | 1,04× | -0,65 | ruído |
| T10I4D100K | 0.0002 | 15,57 | 15,44 | 1,01× | -0,13 | ruído |
| accidents | 0.1 | 207,18 | 207,42 | 1,00× | 0,24 | ruído |
| accidents | 0.15 | 198,06 | 198,32 | 1,00× | 0,27 | ruído |
| accidents | 0.2 | 187,22 | 184,55 | 1,01× | -2,67 | melhor |
| accidents | 0.3 | 171,42 | 171,67 | 1,00× | 0,24 | ruído |
| chess | 0.35 | 1,28 | 1,28 | 1,01× | -0,01 | ruído |
| chess | 0.4 | 1,28 | 1,32 | 0,97× | 0,04 | pior |
| chess | 0.45 | 1,29 | 1,30 | 0,99× | 0,01 | ruído |
| chess | 0.5 | 1,40 | 1,42 | 0,99× | 0,02 | ruído |
| kosarak | 0.00085 | 186,85 | 186,89 | 1,00× | 0,04 | ruído |
| kosarak | 0.0009 | 185,63 | 185,88 | 1,00× | 0,25 | ruído |
| kosarak | 0.001 | 183,62 | 184,07 | 1,00× | 0,44 | pior |
| kosarak | 0.002 | 173,51 | 173,35 | 1,00× | -0,16 | ruído |
| mushroom | 0.01 | 1,69 | 1,67 | 1,01× | -0,02 | ruído |
| mushroom | 0.02 | 1,64 | 1,69 | 0,97× | 0,05 | ruído |
| mushroom | 0.03 | 1,69 | 1,69 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 1,69 | 1,70 | 0,99× | 0,01 | ruído |
| retail | 3e-05 | 16,08 | 16,66 | 0,97× | 0,58 | ruído |
| retail | 5e-05 | 16,09 | 15,88 | 1,01× | -0,21 | ruído |
| retail | 0.0001 | 15,14 | 15,72 | 0,96× | 0,58 | ruído |
| retail | 0.0002 | 15,00 | 14,95 | 1,00× | -0,05 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,04×); soma 1.628,8 → 1.628,4 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 649,67 | 647,70 | 1,00× | -1,97 | ruído |
| T10I4D100K | 5e-05 | 409,87 | 409,61 | 1,00× | -0,27 | ruído |
| T10I4D100K | 0.0001 | 273,31 | 276,06 | 0,99× | 2,75 | ruído |
| T10I4D100K | 0.0002 | 205,01 | 210,48 | 0,97× | 5,47 | ruído |
| accidents | 0.1 | 2.441,41 | 2.439,32 | 1,00× | -2,09 | ruído |
| accidents | 0.15 | 1.319,51 | 1.310,32 | 1,01× | -9,19 | ruído |
| accidents | 0.2 | 862,41 | 861,48 | 1,00× | -0,92 | ruído |
| accidents | 0.3 | 437,63 | 438,82 | 1,00× | 1,19 | ruído |
| chess | 0.35 | 386,44 | 383,05 | 1,01× | -3,39 | ruído |
| chess | 0.4 | 176,57 | 175,86 | 1,00× | -0,71 | ruído |
| chess | 0.45 | 84,12 | 83,29 | 1,01× | -0,83 | ruído |
| chess | 0.5 | 43,94 | 42,58 | 1,03× | -1,36 | ruído |
| kosarak | 0.00085 | 2.085,97 | 2.083,30 | 1,00× | -2,67 | ruído |
| kosarak | 0.0009 | 1.788,39 | 1.776,61 | 1,01× | -11,78 | ruído |
| kosarak | 0.001 | 1.594,51 | 1.596,46 | 1,00× | 1,96 | ruído |
| kosarak | 0.002 | 962,36 | 956,59 | 1,01× | -5,77 | ruído |
| mushroom | 0.01 | 1.660,99 | 1.642,16 | 1,01× | -18,84 | ruído |
| mushroom | 0.02 | 416,24 | 412,82 | 1,01× | -3,41 | ruído |
| mushroom | 0.03 | 192,18 | 189,69 | 1,01× | -2,49 | ruído |
| mushroom | 0.05 | 80,30 | 76,86 | 1,04× | -3,45 | ruído |
| retail | 3e-05 | 807,80 | 806,70 | 1,00× | -1,10 | ruído |
| retail | 5e-05 | 262,61 | 263,20 | 1,00× | 0,59 | ruído |
| retail | 0.0001 | 163,03 | 165,28 | 0,99× | 2,25 | ruído |
| retail | 0.0002 | 125,59 | 125,06 | 1,00× | -0,53 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,04×); soma 17.429,8 → 17.373,3 ms; 0 melhores, 0 piores, 24 dentro do ruído.

