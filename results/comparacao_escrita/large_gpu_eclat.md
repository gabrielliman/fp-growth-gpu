Comparação `results/large/raw.csv` (gpu_eclat) → `results/tmp/write_large/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 46,25 | 19,84 | 2,33× | -26,41 | melhor |
| T10I4D10M | 0.0002 | 12,03 | 9,64 | 1,25× | -2,39 | melhor |
| T10I4D10M | 0.001 | 3,58 | 3,86 | 0,93× | 0,28 | pior |
| T40I10D1M | 0.0025 | 2.169,69 | 958,52 | 2,26× | -1.211,16 | melhor |
| T40I10D1M | 0.005 | 502,01 | 220,42 | 2,28× | -281,59 | melhor |
| T40I10D1M | 0.01 | 4,12 | 4,34 | 0,95× | 0,22 | ruído |
| kosarak | 0.00085 | 3.149,02 | 1.489,16 | 2,11× | -1.659,86 | melhor |
| kosarak | 0.001 | 241,77 | 96,74 | 2,50× | -145,03 | melhor |
| kosarak | 0.002 | 7,83 | 8,47 | 0,92× | 0,65 | ruído |
| kosarak_x2 | 0.00085 | 3.182,99 | 1.488,81 | 2,14× | -1.694,18 | melhor |
| kosarak_x2 | 0.001 | 246,14 | 97,92 | 2,51× | -148,22 | melhor |
| kosarak_x2 | 0.002 | 7,93 | 7,12 | 1,11× | -0,81 | ruído |
| kosarak_x4 | 0.00085 | 3.183,27 | 1.497,57 | 2,13× | -1.685,70 | melhor |
| kosarak_x4 | 0.001 | 242,86 | 97,13 | 2,50× | -145,73 | melhor |
| kosarak_x4 | 0.002 | 6,75 | 8,31 | 0,81× | 1,55 | ruído |
| kosarak_x8 | 0.00085 | 3.197,18 | 1.488,28 | 2,15× | -1.708,90 | melhor |
| kosarak_x8 | 0.001 | 242,22 | 94,08 | 2,57× | -148,14 | melhor |
| kosarak_x8 | 0.002 | 6,66 | 6,21 | 1,07× | -0,45 | ruído |
| webdocs | 0.08 | 450,09 | 214,73 | 2,10× | -235,36 | melhor |
| webdocs | 0.1 | 44,59 | 22,32 | 2,00× | -22,27 | melhor |
| webdocs | 0.2 | 1,46 | 1,49 | 0,98× | 0,03 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,66× (mín. 0,81×, máx. 2,57×); soma 16.948,5 → 7.835,0 ms; 14 melhores, 1 piores, 6 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 34.443,06 | 34.390,75 | 1,00× | -52,31 | melhor |
| T10I4D10M | 0.0002 | 9.377,38 | 9.369,30 | 1,00× | -8,08 | ruído |
| T10I4D10M | 0.001 | 2.536,78 | 2.522,88 | 1,01× | -13,91 | ruído |
| T40I10D1M | 0.0025 | 7.539,15 | 6.334,12 | 1,19× | -1.205,03 | melhor |
| T40I10D1M | 0.005 | 2.300,02 | 2.021,10 | 1,14× | -278,92 | melhor |
| T40I10D1M | 0.01 | 749,93 | 751,35 | 1,00× | 1,42 | ruído |
| kosarak | 0.00085 | 7.784,94 | 6.137,27 | 1,27× | -1.647,67 | melhor |
| kosarak | 0.001 | 1.122,44 | 974,18 | 1,15× | -148,26 | melhor |
| kosarak | 0.002 | 194,73 | 194,92 | 1,00× | 0,19 | ruído |
| kosarak_x2 | 0.00085 | 11.234,13 | 9.554,44 | 1,18× | -1.679,69 | melhor |
| kosarak_x2 | 0.001 | 1.890,17 | 1.738,26 | 1,09× | -151,90 | melhor |
| kosarak_x2 | 0.002 | 351,71 | 351,06 | 1,00× | -0,65 | ruído |
| kosarak_x4 | 0.00085 | 20.178,35 | 18.487,76 | 1,09× | -1.690,60 | melhor |
| kosarak_x4 | 0.001 | 3.296,65 | 3.153,10 | 1,05× | -143,56 | melhor |
| kosarak_x4 | 0.002 | 679,52 | 679,75 | 1,00× | 0,23 | ruído |
| kosarak_x8 | 0.00085 | 40.481,71 | 38.775,72 | 1,04× | -1.705,99 | melhor |
| kosarak_x8 | 0.001 | 6.255,73 | 6.094,08 | 1,03× | -161,65 | melhor |
| kosarak_x8 | 0.002 | 1.351,02 | 1.342,71 | 1,01× | -8,30 | melhor |
| webdocs | 0.08 | 6.000,38 | 5.751,83 | 1,04× | -248,55 | melhor |
| webdocs | 0.1 | 2.535,64 | 2.520,48 | 1,01× | -15,16 | ruído |
| webdocs | 0.2 | 1.229,92 | 1.211,33 | 1,02× | -18,58 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,06× (mín. 1,00×, máx. 1,27×); soma 161.533,4 → 152.356,4 ms; 13 melhores, 0 piores, 8 dentro do ruído.

