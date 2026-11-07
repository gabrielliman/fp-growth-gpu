Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/gi4_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 657,91 | 656,17 | 1,00× | -1,74 | ruído |
| T10I4D100K | 5e-05 | 415,74 | 412,54 | 1,01× | -3,20 | ruído |
| T10I4D100K | 0.0001 | 278,57 | 274,98 | 1,01× | -3,59 | ruído |
| T10I4D100K | 0.0002 | 205,38 | 209,28 | 0,98× | 3,90 | ruído |
| accidents | 0.1 | 2.451,31 | 2.462,47 | 1,00× | 11,16 | ruído |
| accidents | 0.15 | 1.315,70 | 1.316,63 | 1,00× | 0,93 | ruído |
| accidents | 0.2 | 865,84 | 860,62 | 1,01× | -5,23 | melhor |
| accidents | 0.3 | 440,98 | 439,70 | 1,00× | -1,28 | ruído |
| chess | 0.35 | 412,99 | 401,81 | 1,03× | -11,18 | melhor |
| chess | 0.4 | 186,82 | 181,22 | 1,03× | -5,60 | ruído |
| chess | 0.45 | 87,30 | 85,70 | 1,02× | -1,60 | ruído |
| chess | 0.5 | 43,59 | 42,94 | 1,02× | -0,65 | ruído |
| kosarak | 0.00085 | 2.087,48 | 2.099,07 | 0,99× | 11,59 | ruído |
| kosarak | 0.0009 | 1.775,56 | 1.777,89 | 1,00× | 2,33 | ruído |
| kosarak | 0.001 | 1.587,31 | 1.587,91 | 1,00× | 0,61 | ruído |
| kosarak | 0.002 | 958,84 | 958,56 | 1,00× | -0,28 | ruído |
| mushroom | 0.01 | 1.746,91 | 1.751,90 | 1,00× | 4,99 | ruído |
| mushroom | 0.02 | 452,72 | 442,35 | 1,02× | -10,37 | melhor |
| mushroom | 0.03 | 207,76 | 199,40 | 1,04× | -8,36 | melhor |
| mushroom | 0.05 | 81,61 | 79,47 | 1,03× | -2,14 | ruído |
| retail | 3e-05 | 838,98 | 845,29 | 0,99× | 6,31 | ruído |
| retail | 5e-05 | 265,69 | 264,56 | 1,00× | -1,13 | ruído |
| retail | 0.0001 | 165,46 | 166,73 | 0,99× | 1,27 | ruído |
| retail | 0.0002 | 121,38 | 123,49 | 0,98× | 2,11 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,04×); soma 17.651,8 → 17.640,7 ms; 4 melhores, 0 piores, 20 dentro do ruído.

