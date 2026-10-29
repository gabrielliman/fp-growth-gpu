Comparação `results/low_support/raw.csv` (seq) → `results/tmp/e3_low/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 3,97 | 6,88 | 0,58× | 2,91 | pior |
| T10I4D100K | 5e-05 | 3,97 | 7,05 | 0,56× | 3,08 | pior |
| T10I4D100K | 0.0001 | 3,90 | 6,96 | 0,56× | 3,07 | pior |
| T10I4D100K | 0.0002 | 3,88 | 7,08 | 0,55× | 3,21 | pior |
| accidents | 0.1 | 17,17 | 17,84 | 0,96× | 0,67 | ruído |
| accidents | 0.15 | 17,39 | 18,12 | 0,96× | 0,74 | ruído |
| accidents | 0.2 | 17,05 | 18,07 | 0,94× | 1,02 | ruído |
| accidents | 0.3 | 17,23 | 17,04 | 1,01× | -0,19 | ruído |
| chess | 0.35 | 0,81 | 0,79 | 1,02× | -0,02 | ruído |
| chess | 0.4 | 0,81 | 0,82 | 0,99× | 0,01 | ruído |
| chess | 0.45 | 0,83 | 0,96 | 0,86× | 0,13 | ruído |
| chess | 0.5 | 0,81 | 0,82 | 0,98× | 0,01 | ruído |
| kosarak | 0.00085 | 20,24 | 19,91 | 1,02× | -0,33 | ruído |
| kosarak | 0.0009 | 20,64 | 20,20 | 1,02× | -0,45 | ruído |
| kosarak | 0.001 | 20,32 | 20,18 | 1,01× | -0,14 | ruído |
| kosarak | 0.002 | 20,66 | 20,01 | 1,03× | -0,65 | ruído |
| mushroom | 0.01 | 0,99 | 1,02 | 0,97× | 0,03 | ruído |
| mushroom | 0.02 | 0,99 | 0,96 | 1,03× | -0,03 | ruído |
| mushroom | 0.03 | 1,00 | 0,98 | 1,02× | -0,02 | ruído |
| mushroom | 0.05 | 1,01 | 1,00 | 1,01× | -0,01 | ruído |
| retail | 3e-05 | 3,89 | 7,78 | 0,50× | 3,89 | pior |
| retail | 5e-05 | 3,70 | 7,85 | 0,47× | 4,15 | pior |
| retail | 0.0001 | 3,89 | 7,60 | 0,51× | 3,70 | pior |
| retail | 0.0002 | 3,93 | 7,77 | 0,51× | 3,84 | pior |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,80× (mín. 0,47×, máx. 1,03×); soma 189,1 → 217,7 ms; 0 melhores, 8 piores, 16 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,41 | 0,50 | 0,82× | 0,09 | ruído |
| T10I4D100K | 5e-05 | 0,41 | 0,50 | 0,82× | 0,09 | pior |
| T10I4D100K | 0.0001 | 0,41 | 0,51 | 0,80× | 0,10 | ruído |
| T10I4D100K | 0.0002 | 0,40 | 0,50 | 0,80× | 0,10 | pior |
| accidents | 0.1 | 4,53 | 4,61 | 0,98× | 0,08 | ruído |
| accidents | 0.15 | 4,87 | 4,64 | 1,05× | -0,22 | ruído |
| accidents | 0.2 | 4,68 | 4,75 | 0,99× | 0,07 | ruído |
| accidents | 0.3 | 4,61 | 4,49 | 1,03× | -0,13 | ruído |
| chess | 0.35 | 0,05 | 0,05 | 0,98× | 0,00 | ruído |
| chess | 0.4 | 0,05 | 0,05 | 0,98× | 0,00 | pior |
| chess | 0.45 | 0,05 | 0,06 | 0,82× | 0,01 | ruído |
| chess | 0.5 | 0,05 | 0,05 | 0,99× | 0,00 | ruído |
| kosarak | 0.00085 | 4,32 | 4,22 | 1,03× | -0,11 | ruído |
| kosarak | 0.0009 | 4,34 | 4,15 | 1,05× | -0,19 | ruído |
| kosarak | 0.001 | 4,23 | 4,09 | 1,03× | -0,14 | melhor |
| kosarak | 0.002 | 4,11 | 4,05 | 1,01× | -0,06 | ruído |
| mushroom | 0.01 | 0,07 | 0,07 | 1,01× | -0,00 | ruído |
| mushroom | 0.02 | 0,07 | 0,07 | 1,01× | -0,00 | ruído |
| mushroom | 0.03 | 0,07 | 0,07 | 1,01× | -0,00 | ruído |
| mushroom | 0.05 | 0,07 | 0,07 | 0,99× | 0,00 | ruído |
| retail | 3e-05 | 0,39 | 0,48 | 0,82× | 0,08 | pior |
| retail | 5e-05 | 0,39 | 0,47 | 0,83× | 0,08 | pior |
| retail | 0.0001 | 0,39 | 0,39 | 1,00× | 0,00 | ruído |
| retail | 0.0002 | 0,39 | 0,45 | 0,87× | 0,06 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,94× (mín. 0,80×, máx. 1,05×); soma 39,4 → 39,3 ms; 1 melhores, 5 piores, 18 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 625,27 | 629,10 | 0,99× | 3,83 | ruído |
| T10I4D100K | 5e-05 | 161,38 | 166,97 | 0,97× | 5,60 | ruído |
| T10I4D100K | 0.0001 | 25,12 | 24,91 | 1,01× | -0,21 | ruído |
| T10I4D100K | 0.0002 | 12,33 | 12,18 | 1,01× | -0,15 | ruído |
| accidents | 0.1 | 2.454,19 | 2.432,31 | 1,01× | -21,88 | ruído |
| accidents | 0.15 | 463,71 | 463,63 | 1,00× | -0,08 | ruído |
| accidents | 0.2 | 105,88 | 106,92 | 0,99× | 1,04 | ruído |
| accidents | 0.3 | 17,54 | 17,65 | 0,99× | 0,11 | ruído |
| chess | 0.35 | 2.074,02 | 2.119,58 | 0,98× | 45,56 | ruído |
| chess | 0.4 | 799,18 | 803,72 | 0,99× | 4,54 | ruído |
| chess | 0.45 | 333,74 | 335,27 | 1,00× | 1,53 | ruído |
| chess | 0.5 | 132,83 | 141,09 | 0,94× | 8,26 | pior |
| kosarak | 0.00085 | 1.425,93 | 1.408,13 | 1,01× | -17,80 | melhor |
| kosarak | 0.0009 | 307,44 | 297,39 | 1,03× | -10,05 | ruído |
| kosarak | 0.001 | 101,87 | 100,84 | 1,01× | -1,03 | ruído |
| kosarak | 0.002 | 7,05 | 8,31 | 0,85× | 1,26 | ruído |
| mushroom | 0.01 | 11.359,30 | 11.352,24 | 1,00× | -7,06 | ruído |
| mushroom | 0.02 | 2.547,49 | 2.506,44 | 1,02× | -41,05 | ruído |
| mushroom | 0.03 | 1.067,59 | 1.055,31 | 1,01× | -12,28 | ruído |
| mushroom | 0.05 | 384,50 | 383,07 | 1,00× | -1,44 | ruído |
| retail | 3e-05 | 5.833,94 | 5.707,44 | 1,02× | -126,50 | ruído |
| retail | 5e-05 | 232,53 | 234,57 | 0,99× | 2,04 | ruído |
| retail | 0.0001 | 18,02 | 18,64 | 0,97× | 0,62 | pior |
| retail | 0.0002 | 8,78 | 6,65 | 1,32× | -2,14 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,00× (mín. 0,85×, máx. 1,32×); soma 30.499,7 → 30.332,4 ms; 2 melhores, 2 piores, 20 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 2.357,71 | 2.362,97 | 1,00× | 5,26 | ruído |
| T10I4D100K | 5e-05 | 1.006,44 | 1.016,06 | 0,99× | 9,62 | ruído |
| T10I4D100K | 0.0001 | 423,24 | 425,30 | 1,00× | 2,06 | ruído |
| T10I4D100K | 0.0002 | 269,74 | 273,69 | 0,99× | 3,96 | ruído |
| accidents | 0.1 | 8.016,72 | 7.933,26 | 1,01× | -83,46 | ruído |
| accidents | 0.15 | 2.581,24 | 2.564,32 | 1,01× | -16,92 | ruído |
| accidents | 0.2 | 1.129,71 | 1.146,52 | 0,99× | 16,81 | ruído |
| accidents | 0.3 | 353,97 | 354,54 | 1,00× | 0,58 | ruído |
| chess | 0.35 | 4.561,25 | 4.623,40 | 0,99× | 62,15 | ruído |
| chess | 0.4 | 1.968,83 | 1.965,35 | 1,00× | -3,48 | ruído |
| chess | 0.45 | 817,67 | 828,61 | 0,99× | 10,94 | ruído |
| chess | 0.5 | 373,92 | 386,30 | 0,97× | 12,38 | ruído |
| kosarak | 0.00085 | 7.581,74 | 7.575,25 | 1,00× | -6,49 | ruído |
| kosarak | 0.0009 | 2.644,82 | 2.647,84 | 1,00× | 3,02 | ruído |
| kosarak | 0.001 | 1.660,18 | 1.669,20 | 0,99× | 9,02 | ruído |
| kosarak | 0.002 | 646,92 | 649,30 | 1,00× | 2,38 | ruído |
| mushroom | 0.01 | 17.862,60 | 17.784,06 | 1,00× | -78,54 | ruído |
| mushroom | 0.02 | 4.306,37 | 4.243,07 | 1,01× | -63,30 | ruído |
| mushroom | 0.03 | 1.886,82 | 1.871,82 | 1,01× | -15,00 | ruído |
| mushroom | 0.05 | 646,50 | 645,64 | 1,00× | -0,86 | ruído |
| retail | 3e-05 | 9.108,32 | 8.974,80 | 1,01× | -133,52 | ruído |
| retail | 5e-05 | 808,74 | 819,89 | 0,99× | 11,15 | ruído |
| retail | 0.0001 | 269,89 | 274,16 | 0,98× | 4,27 | ruído |
| retail | 0.0002 | 169,14 | 171,82 | 0,98× | 2,68 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,01×); soma 71.452,5 → 71.207,2 ms; 0 melhores, 0 piores, 24 dentro do ruído.

