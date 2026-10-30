Comparação `results/pre_212/raw.csv` (cpu_borgelt) → `results/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,58 | 15,31 | 1,02× | -0,27 | ruído |
| T10I4D100K | 0.002 | 14,97 | 15,36 | 0,97× | 0,39 | ruído |
| T10I4D100K | 0.005 | 14,86 | 14,09 | 1,05× | -0,76 | ruído |
| T10I4D100K | 0.01 | 13,34 | 13,85 | 0,96× | 0,51 | ruído |
| accidents | 0.3 | 173,57 | 175,03 | 0,99× | 1,46 | ruído |
| accidents | 0.4 | 168,38 | 167,63 | 1,00× | -0,75 | ruído |
| accidents | 0.6 | 136,00 | 135,35 | 1,00× | -0,65 | ruído |
| accidents | 0.8 | 87,06 | 84,42 | 1,03× | -2,64 | ruído |
| chess | 0.5 | 1,36 | 1,39 | 0,98× | 0,03 | ruído |
| chess | 0.6 | 1,21 | 1,20 | 1,01× | -0,01 | ruído |
| chess | 0.7 | 0,65 | 0,68 | 0,97× | 0,02 | ruído |
| chess | 0.8 | 0,61 | 0,51 | 1,21× | -0,11 | melhor |
| kosarak | 0.001 | 183,83 | 183,80 | 1,00× | -0,03 | ruído |
| kosarak | 0.002 | 173,21 | 173,85 | 1,00× | 0,64 | ruído |
| kosarak | 0.005 | 157,23 | 157,42 | 1,00× | 0,19 | ruído |
| kosarak | 0.01 | 150,07 | 150,17 | 1,00× | 0,10 | ruído |
| mushroom | 0.05 | 1,71 | 1,68 | 1,02× | -0,03 | ruído |
| mushroom | 0.1 | 1,74 | 1,72 | 1,01× | -0,02 | ruído |
| mushroom | 0.2 | 1,62 | 1,62 | 1,00× | -0,00 | ruído |
| mushroom | 0.3 | 1,21 | 1,19 | 1,01× | -0,02 | ruído |
| retail | 0.001 | 12,08 | 11,55 | 1,05× | -0,53 | ruído |
| retail | 0.002 | 9,88 | 10,68 | 0,92× | 0,80 | ruído |
| retail | 0.005 | 7,50 | 7,80 | 0,96× | 0,30 | ruído |
| retail | 0.01 | 6,86 | 7,15 | 0,96× | 0,28 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,92×, máx. 1,21×); soma 1.334,5 → 1.333,5 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 107,18 | 105,09 | 1,02× | -2,10 | ruído |
| T10I4D100K | 0.002 | 87,64 | 90,48 | 0,97× | 2,84 | ruído |
| T10I4D100K | 0.005 | 73,16 | 71,59 | 1,02× | -1,56 | ruído |
| T10I4D100K | 0.01 | 57,38 | 60,02 | 0,96× | 2,64 | ruído |
| accidents | 0.3 | 445,09 | 443,57 | 1,00× | -1,51 | ruído |
| accidents | 0.4 | 396,91 | 393,69 | 1,01× | -3,23 | ruído |
| accidents | 0.6 | 301,93 | 303,01 | 1,00× | 1,08 | ruído |
| accidents | 0.8 | 249,25 | 246,62 | 1,01× | -2,63 | ruído |
| chess | 0.5 | 42,96 | 42,21 | 1,02× | -0,74 | ruído |
| chess | 0.6 | 12,82 | 12,68 | 1,01× | -0,14 | ruído |
| chess | 0.7 | 4,32 | 4,38 | 0,99× | 0,06 | ruído |
| chess | 0.8 | 3,08 | 2,55 | 1,21× | -0,53 | melhor |
| kosarak | 0.001 | 1.595,29 | 1.595,05 | 1,00× | -0,24 | ruído |
| kosarak | 0.002 | 962,76 | 963,18 | 1,00× | 0,42 | ruído |
| kosarak | 0.005 | 522,81 | 519,26 | 1,01× | -3,55 | ruído |
| kosarak | 0.01 | 415,61 | 417,93 | 0,99× | 2,32 | ruído |
| mushroom | 0.05 | 78,36 | 77,40 | 1,01× | -0,96 | ruído |
| mushroom | 0.1 | 17,45 | 16,90 | 1,03× | -0,55 | ruído |
| mushroom | 0.2 | 5,81 | 5,81 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 4,03 | 4,04 | 1,00× | 0,01 | ruído |
| retail | 0.001 | 76,29 | 73,05 | 1,04× | -3,24 | ruído |
| retail | 0.002 | 58,34 | 59,43 | 0,98× | 1,08 | ruído |
| retail | 0.005 | 41,33 | 43,62 | 0,95× | 2,30 | ruído |
| retail | 0.01 | 36,77 | 37,99 | 0,97× | 1,22 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,95×, máx. 1,21×); soma 5.596,6 → 5.589,6 ms; 1 melhores, 0 piores, 23 dentro do ruído.

