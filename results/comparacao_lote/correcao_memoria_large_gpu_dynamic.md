Comparação `results/pre_lote2/large/raw.csv` (gpu_dynamic) → `results/large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 436,25 | 435,34 | 1,00× | -0,91 | ruído |
| T10I4D10M | 0.0002 | 311,03 | 310,72 | 1,00× | -0,31 | ruído |
| T10I4D10M | 0.001 | 144,18 | 143,60 | 1,00× | -0,58 | ruído |
| T40I10D1M | 0.0025 | 1.634,98 | 1.644,23 | 0,99× | 9,26 | ruído |
| T40I10D1M | 0.005 | 641,12 | 640,68 | 1,00× | -0,44 | ruído |
| T40I10D1M | 0.01 | 278,42 | 277,21 | 1,00× | -1,21 | ruído |
| kosarak | 0.00085 | 228,90 | 226,84 | 1,01× | -2,05 | ruído |
| kosarak | 0.001 | 28,39 | 28,31 | 1,00× | -0,08 | ruído |
| kosarak | 0.002 | 14,31 | 14,61 | 0,98× | 0,30 | ruído |
| kosarak_x2 | 0.00085 | 231,15 | 229,21 | 1,01× | -1,94 | ruído |
| kosarak_x2 | 0.001 | 28,11 | 28,12 | 1,00× | 0,01 | ruído |
| kosarak_x2 | 0.002 | 14,68 | 14,53 | 1,01× | -0,15 | ruído |
| kosarak_x4 | 0.00085 | 226,55 | 227,13 | 1,00× | 0,58 | ruído |
| kosarak_x4 | 0.001 | 27,66 | 27,60 | 1,00× | -0,06 | ruído |
| kosarak_x4 | 0.002 | 14,29 | 14,29 | 1,00× | -0,00 | ruído |
| kosarak_x8 | 0.00085 | 228,79 | 225,46 | 1,01× | -3,32 | ruído |
| kosarak_x8 | 0.001 | 27,25 | 27,18 | 1,00× | -0,07 | ruído |
| kosarak_x8 | 0.002 | 14,08 | 13,88 | 1,01× | -0,20 | ruído |
| webdocs | 0.08 | 1.666,73 | 1.783,63 | 0,93× | 116,90 | pior |
| webdocs | 0.1 | 704,31 | 705,51 | 1,00× | 1,20 | ruído |
| webdocs | 0.2 | 44,40 | 44,48 | 1,00× | 0,09 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,00× (mín. 0,93×, máx. 1,01×); soma 6.945,6 → 7.062,6 ms; 0 melhores, 1 piores, 20 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 496,14 | 495,26 | 1,00× | -0,88 | ruído |
| T10I4D10M | 0.0002 | 370,97 | 370,60 | 1,00× | -0,37 | ruído |
| T10I4D10M | 0.001 | 203,92 | 203,36 | 1,00× | -0,56 | ruído |
| T40I10D1M | 0.0025 | 1.660,84 | 1.670,16 | 0,99× | 9,32 | ruído |
| T40I10D1M | 0.005 | 666,86 | 666,37 | 1,00× | -0,49 | ruído |
| T40I10D1M | 0.01 | 303,52 | 302,32 | 1,00× | -1,20 | ruído |
| kosarak | 0.00085 | 234,52 | 232,47 | 1,01× | -2,04 | ruído |
| kosarak | 0.001 | 33,95 | 33,85 | 1,00× | -0,10 | ruído |
| kosarak | 0.002 | 18,95 | 19,25 | 0,98× | 0,30 | ruído |
| kosarak_x2 | 0.00085 | 244,55 | 242,59 | 1,01× | -1,96 | ruído |
| kosarak_x2 | 0.001 | 40,96 | 40,98 | 1,00× | 0,03 | ruído |
| kosarak_x2 | 0.002 | 25,40 | 25,25 | 1,01× | -0,16 | ruído |
| kosarak_x4 | 0.00085 | 250,40 | 250,94 | 1,00× | 0,54 | ruído |
| kosarak_x4 | 0.001 | 50,51 | 50,45 | 1,00× | -0,06 | ruído |
| kosarak_x4 | 0.002 | 33,24 | 33,18 | 1,00× | -0,05 | ruído |
| kosarak_x8 | 0.00085 | 274,62 | 271,21 | 1,01× | -3,41 | ruído |
| kosarak_x8 | 0.001 | 71,41 | 71,36 | 1,00× | -0,05 | ruído |
| kosarak_x8 | 0.002 | 49,21 | 48,96 | 1,01× | -0,25 | ruído |
| webdocs | 0.08 | 1.762,28 | 1.879,88 | 0,94× | 117,60 | ruído |
| webdocs | 0.1 | 784,61 | 785,84 | 1,00× | 1,23 | ruído |
| webdocs | 0.2 | 84,67 | 84,78 | 1,00× | 0,11 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,94×, máx. 1,01×); soma 7.661,5 → 7.779,1 ms; 0 melhores, 0 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 665,46 | 666,77 | 1,00× | 1,31 | ruído |
| T10I4D10M | 0.0002 | 526,56 | 522,31 | 1,01× | -4,24 | ruído |
| T10I4D10M | 0.001 | 353,99 | 355,60 | 1,00× | 1,61 | ruído |
| T40I10D1M | 0.0025 | 1.810,64 | 1.819,69 | 1,00× | 9,04 | ruído |
| T40I10D1M | 0.005 | 744,46 | 742,69 | 1,00× | -1,76 | ruído |
| T40I10D1M | 0.01 | 358,02 | 356,19 | 1,01× | -1,83 | ruído |
| kosarak | 0.00085 | 352,61 | 350,67 | 1,01× | -1,94 | ruído |
| kosarak | 0.001 | 64,43 | 64,98 | 0,99× | 0,55 | ruído |
| kosarak | 0.002 | 39,79 | 39,97 | 1,00× | 0,18 | ruído |
| kosarak_x2 | 0.00085 | 382,51 | 379,30 | 1,01× | -3,21 | ruído |
| kosarak_x2 | 0.001 | 87,75 | 88,41 | 0,99× | 0,67 | ruído |
| kosarak_x2 | 0.002 | 62,84 | 62,85 | 1,00× | 0,01 | ruído |
| kosarak_x4 | 0.00085 | 417,79 | 420,68 | 0,99× | 2,89 | ruído |
| kosarak_x4 | 0.001 | 129,28 | 129,92 | 1,00× | 0,64 | ruído |
| kosarak_x4 | 0.002 | 102,40 | 102,78 | 1,00× | 0,38 | ruído |
| kosarak_x8 | 0.00085 | 505,29 | 504,77 | 1,00× | -0,52 | ruído |
| kosarak_x8 | 0.001 | 214,74 | 217,90 | 0,99× | 3,16 | ruído |
| kosarak_x8 | 0.002 | 182,44 | 184,04 | 0,99× | 1,59 | ruído |
| webdocs | 0.08 | 2.122,15 | 2.239,65 | 0,95× | 117,50 | ruído |
| webdocs | 0.1 | 1.129,19 | 1.128,57 | 1,00× | -0,62 | ruído |
| webdocs | 0.2 | 419,74 | 429,83 | 0,98× | 10,09 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,01×); soma 10.672,1 → 10.807,6 ms; 0 melhores, 0 piores, 21 dentro do ruído.

