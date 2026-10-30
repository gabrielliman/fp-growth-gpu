Comparação `results/pre_212/low_support/raw.csv` (gpu_dynamic) → `results/low_support/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 136,31 | 133,83 | 1,02× | -2,48 | ruído |
| T10I4D100K | 5e-05 | 31,33 | 31,82 | 0,98× | 0,49 | ruído |
| T10I4D100K | 0.0001 | 12,10 | 12,16 | 1,00× | 0,05 | ruído |
| T10I4D100K | 0.0002 | 5,16 | 5,11 | 1,01× | -0,06 | ruído |
| accidents | 0.1 | 421,73 | 424,04 | 0,99× | 2,31 | ruído |
| accidents | 0.15 | 90,23 | 89,06 | 1,01× | -1,17 | ruído |
| accidents | 0.2 | 54,32 | 56,24 | 0,97× | 1,91 | ruído |
| accidents | 0.3 | 16,52 | 16,52 | 1,00× | 0,00 | ruído |
| chess | 0.35 | 275,73 | 278,15 | 0,99× | 2,43 | pior |
| chess | 0.4 | 126,35 | 127,39 | 0,99× | 1,05 | pior |
| chess | 0.45 | 33,53 | 33,87 | 0,99× | 0,34 | ruído |
| chess | 0.5 | 16,91 | 17,07 | 0,99× | 0,16 | ruído |
| kosarak | 0.00085 | 312,68 | 311,06 | 1,01× | -1,62 | ruído |
| kosarak | 0.0009 | 49,73 | 49,61 | 1,00× | -0,12 | ruído |
| kosarak | 0.001 | 28,47 | 28,52 | 1,00× | 0,05 | ruído |
| kosarak | 0.002 | 14,52 | 14,25 | 1,02× | -0,28 | ruído |
| mushroom | 0.01 | 194,80 | 195,65 | 1,00× | 0,85 | ruído |
| mushroom | 0.02 | 39,22 | 39,57 | 0,99× | 0,35 | ruído |
| mushroom | 0.03 | 20,16 | 20,37 | 0,99× | 0,21 | ruído |
| mushroom | 0.05 | 10,44 | 10,69 | 0,98× | 0,24 | pior |
| retail | 3e-05 | 191,77 | 195,84 | 0,98× | 4,07 | ruído |
| retail | 5e-05 | 21,86 | 21,98 | 0,99× | 0,12 | ruído |
| retail | 0.0001 | 8,92 | 8,89 | 1,00× | -0,03 | ruído |
| retail | 0.0002 | 4,74 | 4,70 | 1,01× | -0,03 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,02×); soma 2.117,5 → 2.126,4 ms; 0 melhores, 3 piores, 21 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 137,75 | 135,29 | 1,02× | -2,46 | ruído |
| T10I4D100K | 5e-05 | 32,84 | 33,34 | 0,98× | 0,50 | ruído |
| T10I4D100K | 0.0001 | 13,62 | 13,69 | 0,99× | 0,07 | ruído |
| T10I4D100K | 0.0002 | 6,68 | 6,64 | 1,01× | -0,04 | ruído |
| accidents | 0.1 | 426,35 | 428,67 | 0,99× | 2,32 | ruído |
| accidents | 0.15 | 94,41 | 93,25 | 1,01× | -1,16 | ruído |
| accidents | 0.2 | 58,28 | 60,21 | 0,97× | 1,93 | ruído |
| accidents | 0.3 | 19,93 | 19,93 | 1,00× | 0,00 | ruído |
| chess | 0.35 | 277,26 | 279,68 | 0,99× | 2,42 | pior |
| chess | 0.4 | 127,88 | 128,93 | 0,99× | 1,05 | pior |
| chess | 0.45 | 35,12 | 35,46 | 0,99× | 0,33 | ruído |
| chess | 0.5 | 18,49 | 18,65 | 0,99× | 0,16 | ruído |
| kosarak | 0.00085 | 318,34 | 316,71 | 1,01× | -1,64 | ruído |
| kosarak | 0.0009 | 55,29 | 55,15 | 1,00× | -0,14 | ruído |
| kosarak | 0.001 | 34,04 | 34,05 | 1,00× | 0,01 | ruído |
| kosarak | 0.002 | 19,15 | 18,89 | 1,01× | -0,26 | ruído |
| mushroom | 0.01 | 196,19 | 197,04 | 1,00× | 0,85 | ruído |
| mushroom | 0.02 | 40,61 | 40,96 | 0,99× | 0,34 | ruído |
| mushroom | 0.03 | 21,59 | 21,80 | 0,99× | 0,21 | ruído |
| mushroom | 0.05 | 11,87 | 12,12 | 0,98× | 0,25 | pior |
| retail | 3e-05 | 193,43 | 197,48 | 0,98× | 4,05 | ruído |
| retail | 5e-05 | 23,50 | 23,65 | 0,99× | 0,16 | ruído |
| retail | 0.0001 | 10,65 | 10,65 | 1,00× | -0,01 | ruído |
| retail | 0.0002 | 6,45 | 6,44 | 1,00× | -0,02 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,02×); soma 2.179,7 → 2.188,7 ms; 0 melhores, 3 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 186,96 | 184,90 | 1,01× | -2,06 | ruído |
| T10I4D100K | 5e-05 | 53,69 | 53,59 | 1,00× | -0,09 | ruído |
| T10I4D100K | 0.0001 | 28,57 | 28,38 | 1,01× | -0,20 | ruído |
| T10I4D100K | 0.0002 | 17,07 | 16,92 | 1,01× | -0,15 | ruído |
| accidents | 0.1 | 560,14 | 560,81 | 1,00× | 0,67 | ruído |
| accidents | 0.15 | 138,14 | 136,11 | 1,01× | -2,03 | ruído |
| accidents | 0.2 | 85,68 | 86,06 | 1,00× | 0,38 | ruído |
| accidents | 0.3 | 39,67 | 39,51 | 1,00× | -0,16 | ruído |
| chess | 0.35 | 435,02 | 438,04 | 0,99× | 3,01 | ruído |
| chess | 0.4 | 195,22 | 197,51 | 0,99× | 2,29 | pior |
| chess | 0.45 | 65,98 | 66,25 | 1,00× | 0,27 | ruído |
| chess | 0.5 | 34,27 | 34,42 | 1,00× | 0,15 | ruído |
| kosarak | 0.00085 | 433,88 | 432,37 | 1,00× | -1,51 | ruído |
| kosarak | 0.0009 | 99,10 | 99,19 | 1,00× | 0,09 | ruído |
| kosarak | 0.001 | 64,59 | 64,67 | 1,00× | 0,08 | ruído |
| kosarak | 0.002 | 40,10 | 39,51 | 1,02× | -0,59 | ruído |
| mushroom | 0.01 | 1.140,16 | 1.140,21 | 1,00× | 0,04 | ruído |
| mushroom | 0.02 | 263,23 | 263,92 | 1,00× | 0,69 | ruído |
| mushroom | 0.03 | 121,25 | 121,70 | 1,00× | 0,45 | ruído |
| mushroom | 0.05 | 52,19 | 52,23 | 1,00× | 0,04 | ruído |
| retail | 3e-05 | 458,53 | 458,98 | 1,00× | 0,46 | ruído |
| retail | 5e-05 | 47,73 | 47,39 | 1,01× | -0,34 | ruído |
| retail | 0.0001 | 23,88 | 22,37 | 1,07× | -1,51 | ruído |
| retail | 0.0002 | 15,36 | 15,24 | 1,01× | -0,12 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,07×); soma 4.600,4 → 4.600,3 ms; 0 melhores, 1 piores, 23 dentro do ruído.

