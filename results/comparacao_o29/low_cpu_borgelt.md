Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/go29_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 656,17 | 652,62 | 1,01× | -3,55 | ruído |
| T10I4D100K | 5e-05 | 412,54 | 415,57 | 0,99× | 3,04 | ruído |
| T10I4D100K | 0.0001 | 274,98 | 280,03 | 0,98× | 5,05 | ruído |
| T10I4D100K | 0.0002 | 209,28 | 208,87 | 1,00× | -0,41 | ruído |
| accidents | 0.1 | 2.462,47 | 2.464,15 | 1,00× | 1,68 | ruído |
| accidents | 0.15 | 1.316,63 | 1.311,43 | 1,00× | -5,20 | ruído |
| accidents | 0.2 | 860,62 | 858,28 | 1,00× | -2,34 | ruído |
| accidents | 0.3 | 439,70 | 442,23 | 0,99× | 2,53 | ruído |
| chess | 0.35 | 401,81 | 401,74 | 1,00× | -0,07 | ruído |
| chess | 0.4 | 181,22 | 181,15 | 1,00× | -0,08 | ruído |
| chess | 0.45 | 85,70 | 87,18 | 0,98× | 1,48 | pior |
| chess | 0.5 | 42,94 | 43,65 | 0,98× | 0,71 | ruído |
| kosarak | 0.00085 | 2.099,07 | 2.082,05 | 1,01× | -17,02 | ruído |
| kosarak | 0.0009 | 1.777,89 | 1.775,12 | 1,00× | -2,77 | ruído |
| kosarak | 0.001 | 1.587,91 | 1.574,86 | 1,01× | -13,05 | ruído |
| kosarak | 0.002 | 958,56 | 958,59 | 1,00× | 0,03 | ruído |
| mushroom | 0.01 | 1.751,90 | 1.758,51 | 1,00× | 6,61 | ruído |
| mushroom | 0.02 | 442,35 | 443,86 | 1,00× | 1,51 | ruído |
| mushroom | 0.03 | 199,40 | 199,13 | 1,00× | -0,27 | ruído |
| mushroom | 0.05 | 79,47 | 79,71 | 1,00× | 0,24 | ruído |
| retail | 3e-05 | 845,29 | 847,31 | 1,00× | 2,02 | ruído |
| retail | 5e-05 | 264,56 | 265,23 | 1,00× | 0,67 | ruído |
| retail | 0.0001 | 166,73 | 167,67 | 0,99× | 0,94 | ruído |
| retail | 0.0002 | 123,49 | 122,99 | 1,00× | -0,50 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,01×); soma 17.640,7 → 17.621,9 ms; 0 melhores, 1 piores, 23 dentro do ruído.

