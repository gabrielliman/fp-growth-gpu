Comparação `results/pre_read/low_support/raw.csv` (gpu_eclat) → `results/low_support/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 8,61 | 4,80 | 1,79× | -3,81 | melhor |
| T10I4D100K | 5e-05 | 8,17 | 5,79 | 1,41× | -2,38 | ruído |
| T10I4D100K | 0.0001 | 8,49 | 5,25 | 1,62× | -3,25 | melhor |
| T10I4D100K | 0.0002 | 8,15 | 5,59 | 1,46× | -2,56 | ruído |
| accidents | 0.1 | 82,37 | 16,46 | 5,00× | -65,91 | melhor |
| accidents | 0.15 | 82,84 | 16,71 | 4,96× | -66,12 | melhor |
| accidents | 0.2 | 82,86 | 16,41 | 5,05× | -66,45 | melhor |
| accidents | 0.3 | 83,29 | 16,49 | 5,05× | -66,80 | melhor |
| chess | 0.35 | 0,92 | 0,79 | 1,16× | -0,12 | melhor |
| chess | 0.4 | 0,91 | 0,81 | 1,13× | -0,10 | ruído |
| chess | 0.45 | 0,90 | 0,79 | 1,15× | -0,12 | melhor |
| chess | 0.5 | 0,91 | 0,79 | 1,16× | -0,12 | ruído |
| kosarak | 0.00085 | 150,06 | 19,91 | 7,54× | -130,15 | melhor |
| kosarak | 0.0009 | 150,24 | 19,84 | 7,57× | -130,41 | melhor |
| kosarak | 0.001 | 150,06 | 19,71 | 7,62× | -130,36 | melhor |
| kosarak | 0.002 | 151,13 | 20,01 | 7,55× | -131,12 | melhor |
| mushroom | 0.01 | 1,20 | 0,99 | 1,21× | -0,21 | melhor |
| mushroom | 0.02 | 1,19 | 0,99 | 1,20× | -0,20 | ruído |
| mushroom | 0.03 | 1,15 | 0,98 | 1,17× | -0,17 | melhor |
| mushroom | 0.05 | 1,16 | 0,98 | 1,19× | -0,18 | melhor |
| retail | 3e-05 | 9,27 | 4,35 | 2,13× | -4,92 | melhor |
| retail | 5e-05 | 8,91 | 8,03 | 1,11× | -0,89 | melhor |
| retail | 0.0001 | 8,96 | 5,94 | 1,51× | -3,02 | melhor |
| retail | 0.0002 | 9,01 | 6,16 | 1,46× | -2,85 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,23× (mín. 1,11×, máx. 7,62×); soma 1.010,8 → 198,6 ms; 18 melhores, 0 piores, 6 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 8.862,57 | 8.768,40 | 1,01× | -94,17 | melhor |
| T10I4D100K | 5e-05 | 2.630,66 | 2.597,80 | 1,01× | -32,86 | melhor |
| T10I4D100K | 0.0001 | 518,44 | 511,10 | 1,01× | -7,34 | melhor |
| T10I4D100K | 0.0002 | 139,34 | 138,73 | 1,00× | -0,61 | ruído |
| accidents | 0.1 | 3.113,72 | 3.092,58 | 1,01× | -21,14 | ruído |
| accidents | 0.15 | 831,35 | 816,31 | 1,02× | -15,04 | melhor |
| accidents | 0.2 | 327,36 | 316,72 | 1,03× | -10,64 | melhor |
| accidents | 0.3 | 124,06 | 115,76 | 1,07× | -8,29 | melhor |
| chess | 0.35 | 3.197,51 | 3.216,63 | 0,99× | 19,12 | pior |
| chess | 0.4 | 1.278,25 | 1.270,98 | 1,01× | -7,27 | ruído |
| chess | 0.45 | 584,14 | 581,85 | 1,00× | -2,29 | ruído |
| chess | 0.5 | 302,03 | 302,08 | 1,00× | 0,05 | ruído |
| kosarak | 0.00085 | 4.595,52 | 4.605,62 | 1,00× | 10,10 | ruído |
| kosarak | 0.0009 | 1.490,70 | 1.499,82 | 0,99× | 9,11 | ruído |
| kosarak | 0.001 | 840,99 | 841,96 | 1,00× | 0,97 | ruído |
| kosarak | 0.002 | 159,54 | 159,56 | 1,00× | 0,03 | ruído |
| mushroom | 0.01 | 19.846,27 | 19.641,92 | 1,01× | -204,35 | ruído |
| mushroom | 0.02 | 5.083,60 | 5.097,34 | 1,00× | 13,74 | ruído |
| mushroom | 0.03 | 2.284,59 | 2.280,98 | 1,00× | -3,60 | ruído |
| mushroom | 0.05 | 727,93 | 725,32 | 1,00× | -2,61 | ruído |
| retail | 3e-05 | 8.324,53 | 8.260,65 | 1,01× | -63,87 | ruído |
| retail | 5e-05 | 2.516,08 | 2.462,54 | 1,02× | -53,54 | melhor |
| retail | 0.0001 | 1.332,24 | 1.304,83 | 1,02× | -27,41 | melhor |
| retail | 0.0002 | 648,24 | 637,11 | 1,02× | -11,13 | melhor |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,07×); soma 69.759,7 → 69.246,6 ms; 9 melhores, 1 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 10.332,01 | 10.252,55 | 1,01× | -79,46 | melhor |
| T10I4D100K | 5e-05 | 2.997,56 | 2.970,62 | 1,01× | -26,94 | melhor |
| T10I4D100K | 0.0001 | 579,27 | 571,36 | 1,01× | -7,91 | ruído |
| T10I4D100K | 0.0002 | 163,56 | 161,54 | 1,01× | -2,02 | ruído |
| accidents | 0.1 | 7.889,00 | 7.890,69 | 1,00× | 1,69 | ruído |
| accidents | 0.15 | 1.932,93 | 1.868,71 | 1,03× | -64,23 | melhor |
| accidents | 0.2 | 677,25 | 596,62 | 1,14× | -80,64 | melhor |
| accidents | 0.3 | 238,71 | 164,08 | 1,45× | -74,64 | melhor |
| chess | 0.35 | 9.535,66 | 9.658,92 | 0,99× | 123,26 | pior |
| chess | 0.4 | 3.826,05 | 3.866,99 | 0,99× | 40,94 | pior |
| chess | 0.45 | 1.635,03 | 1.655,27 | 0,99× | 20,24 | ruído |
| chess | 0.5 | 727,88 | 735,26 | 0,99× | 7,38 | ruído |
| kosarak | 0.00085 | 7.805,71 | 7.786,50 | 1,00× | -19,21 | ruído |
| kosarak | 0.0009 | 2.310,13 | 2.206,17 | 1,05× | -103,96 | melhor |
| kosarak | 0.001 | 1.238,85 | 1.121,21 | 1,10× | -117,64 | melhor |
| kosarak | 0.002 | 327,21 | 194,82 | 1,68× | -132,39 | melhor |
| mushroom | 0.01 | 72.850,30 | 64.875,65 | 1,12× | -7.974,65 | melhor |
| mushroom | 0.02 | 14.836,32 | 15.076,15 | 0,98× | 239,84 | pior |
| mushroom | 0.03 | 6.294,33 | 6.353,74 | 0,99× | 59,41 | pior |
| mushroom | 0.05 | 2.077,57 | 2.107,01 | 0,99× | 29,44 | pior |
| retail | 3e-05 | 16.417,38 | 16.567,99 | 0,99× | 150,61 | pior |
| retail | 5e-05 | 2.915,86 | 2.871,41 | 1,02× | -44,45 | melhor |
| retail | 0.0001 | 1.386,23 | 1.356,79 | 1,02× | -29,43 | melhor |
| retail | 0.0002 | 674,58 | 660,86 | 1,02× | -13,71 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,06× (mín. 0,98×, máx. 1,68×); soma 169.669,4 → 161.570,9 ms; 12 melhores, 6 piores, 6 dentro do ruído.

