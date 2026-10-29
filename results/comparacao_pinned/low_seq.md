Comparação `results/low_support/raw.csv` (seq) → `results/tmp/pin_low/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 3,97 | 3,89 | 1,02× | -0,07 | ruído |
| T10I4D100K | 5e-05 | 3,97 | 3,78 | 1,05× | -0,20 | ruído |
| T10I4D100K | 0.0001 | 3,90 | 3,88 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.0002 | 3,88 | 3,71 | 1,05× | -0,17 | ruído |
| accidents | 0.1 | 17,17 | 17,25 | 1,00× | 0,08 | ruído |
| accidents | 0.15 | 17,39 | 17,37 | 1,00× | -0,02 | ruído |
| accidents | 0.2 | 17,05 | 17,22 | 0,99× | 0,17 | ruído |
| accidents | 0.3 | 17,23 | 17,01 | 1,01× | -0,21 | ruído |
| chess | 0.35 | 0,81 | 0,80 | 1,02× | -0,01 | ruído |
| chess | 0.4 | 0,81 | 0,78 | 1,04× | -0,03 | ruído |
| chess | 0.45 | 0,83 | 0,81 | 1,03× | -0,02 | ruído |
| chess | 0.5 | 0,81 | 0,80 | 1,01× | -0,01 | ruído |
| kosarak | 0.00085 | 20,24 | 20,41 | 0,99× | 0,17 | ruído |
| kosarak | 0.0009 | 20,64 | 20,50 | 1,01× | -0,14 | ruído |
| kosarak | 0.001 | 20,32 | 20,52 | 0,99× | 0,20 | ruído |
| kosarak | 0.002 | 20,66 | 20,53 | 1,01× | -0,13 | ruído |
| mushroom | 0.01 | 0,99 | 0,95 | 1,04× | -0,04 | ruído |
| mushroom | 0.02 | 0,99 | 0,96 | 1,03× | -0,03 | ruído |
| mushroom | 0.03 | 1,00 | 0,96 | 1,05× | -0,05 | ruído |
| mushroom | 0.05 | 1,01 | 0,97 | 1,05× | -0,05 | ruído |
| retail | 3e-05 | 3,89 | 3,84 | 1,01× | -0,05 | ruído |
| retail | 5e-05 | 3,70 | 3,91 | 0,95× | 0,21 | ruído |
| retail | 0.0001 | 3,89 | 3,91 | 0,99× | 0,02 | ruído |
| retail | 0.0002 | 3,93 | 3,81 | 1,03× | -0,12 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,01× (mín. 0,95×, máx. 1,05×); soma 189,1 → 188,6 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 625,27 | 659,82 | 0,95× | 34,55 | ruído |
| T10I4D100K | 5e-05 | 161,38 | 171,91 | 0,94× | 10,53 | ruído |
| T10I4D100K | 0.0001 | 25,12 | 25,81 | 0,97× | 0,69 | ruído |
| T10I4D100K | 0.0002 | 12,33 | 12,67 | 0,97× | 0,34 | ruído |
| accidents | 0.1 | 2.454,19 | 2.599,19 | 0,94× | 145,00 | pior |
| accidents | 0.15 | 463,71 | 489,14 | 0,95× | 25,43 | ruído |
| accidents | 0.2 | 105,88 | 121,57 | 0,87× | 15,69 | pior |
| accidents | 0.3 | 17,54 | 18,79 | 0,93× | 1,25 | ruído |
| chess | 0.35 | 2.074,02 | 2.138,19 | 0,97× | 64,17 | ruído |
| chess | 0.4 | 799,18 | 846,55 | 0,94× | 47,37 | pior |
| chess | 0.45 | 333,74 | 325,14 | 1,03× | -8,60 | ruído |
| chess | 0.5 | 132,83 | 138,06 | 0,96× | 5,23 | ruído |
| kosarak | 0.00085 | 1.425,93 | 1.440,82 | 0,99× | 14,88 | ruído |
| kosarak | 0.0009 | 307,44 | 302,95 | 1,01× | -4,50 | ruído |
| kosarak | 0.001 | 101,87 | 106,76 | 0,95× | 4,89 | ruído |
| kosarak | 0.002 | 7,05 | 8,63 | 0,82× | 1,58 | pior |
| mushroom | 0.01 | 11.359,30 | 11.661,79 | 0,97× | 302,49 | ruído |
| mushroom | 0.02 | 2.547,49 | 2.573,95 | 0,99× | 26,46 | ruído |
| mushroom | 0.03 | 1.067,59 | 1.054,71 | 1,01× | -12,88 | ruído |
| mushroom | 0.05 | 384,50 | 412,45 | 0,93× | 27,94 | pior |
| retail | 3e-05 | 5.833,94 | 6.005,61 | 0,97× | 171,67 | pior |
| retail | 5e-05 | 232,53 | 248,83 | 0,93× | 16,30 | pior |
| retail | 0.0001 | 18,02 | 19,39 | 0,93× | 1,37 | pior |
| retail | 0.0002 | 8,78 | 8,42 | 1,04× | -0,36 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,96× (mín. 0,82×, máx. 1,04×); soma 30.499,7 → 31.391,2 ms; 0 melhores, 8 piores, 16 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 2.357,71 | 2.444,92 | 0,96× | 87,21 | ruído |
| T10I4D100K | 5e-05 | 1.006,44 | 1.055,72 | 0,95× | 49,28 | pior |
| T10I4D100K | 0.0001 | 423,24 | 450,66 | 0,94× | 27,43 | pior |
| T10I4D100K | 0.0002 | 269,74 | 282,38 | 0,96× | 12,64 | ruído |
| accidents | 0.1 | 8.016,72 | 8.338,92 | 0,96× | 322,20 | pior |
| accidents | 0.15 | 2.581,24 | 2.655,56 | 0,97× | 74,32 | ruído |
| accidents | 0.2 | 1.129,71 | 1.233,87 | 0,92× | 104,16 | pior |
| accidents | 0.3 | 353,97 | 366,45 | 0,97× | 12,49 | pior |
| chess | 0.35 | 4.561,25 | 4.616,02 | 0,99× | 54,77 | ruído |
| chess | 0.4 | 1.968,83 | 1.969,90 | 1,00× | 1,07 | ruído |
| chess | 0.45 | 817,67 | 808,18 | 1,01× | -9,48 | ruído |
| chess | 0.5 | 373,92 | 371,93 | 1,01× | -1,99 | ruído |
| kosarak | 0.00085 | 7.581,74 | 7.616,55 | 1,00× | 34,81 | ruído |
| kosarak | 0.0009 | 2.644,82 | 2.665,20 | 0,99× | 20,38 | ruído |
| kosarak | 0.001 | 1.660,18 | 1.687,26 | 0,98× | 27,08 | ruído |
| kosarak | 0.002 | 646,92 | 651,83 | 0,99× | 4,91 | ruído |
| mushroom | 0.01 | 17.862,60 | 18.207,95 | 0,98× | 345,35 | pior |
| mushroom | 0.02 | 4.306,37 | 4.315,94 | 1,00× | 9,57 | ruído |
| mushroom | 0.03 | 1.886,82 | 1.873,39 | 1,01× | -13,43 | ruído |
| mushroom | 0.05 | 646,50 | 671,06 | 0,96× | 24,57 | pior |
| retail | 3e-05 | 9.108,32 | 9.324,94 | 0,98× | 216,61 | pior |
| retail | 5e-05 | 808,74 | 858,50 | 0,94× | 49,76 | pior |
| retail | 0.0001 | 269,89 | 285,18 | 0,95× | 15,29 | pior |
| retail | 0.0002 | 169,14 | 174,22 | 0,97× | 5,08 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,97× (mín. 0,92×, máx. 1,01×); soma 71.452,5 → 72.926,5 ms; 0 melhores, 10 piores, 14 dentro do ruído.

