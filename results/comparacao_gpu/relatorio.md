# Comparação com FP-Growth em GPU de terceiros

Gerado por `scripts/relatorio_terceiros.py` a partir de `results/comparacao_gpu/` (`scripts/bench_terceiros.sh`). Mesma GPU (RTX 4090, slot x16), mesma campanha; medianas das execuções válidas (saída idêntica à do sequencial). Speedup = tempo da outra / tempo da nossa versão dinâmica.

- **GFPG-LLMA** (Wu et al., 2019): contagem, pré-processamento e árvore na CPU (código de Borgelt); mineração BFS na GPU; os itemsets ficam na GPU (sem transferência nem escrita). Versão com a correção da corrida no hash (`third_party/gfpg/README.md`); a original não dá saída correta.
- **fpgrowth-cuda** (nusyislam, 2026): árvore e recursão na CPU com OpenMP (24 threads); contagens na GPU.
- **cuda-fp-growth** (yhf8377, 2016; desenho de Wang e Yuan 2014): não roda — falha nos próprios testes unitários e nenhuma configuração cabe nos limites (um bloco; tabela de cabeçalho em memória compartilhada). Ver `third_party/README_terceiros.md`.

## common: suportes da literatura

| base | suporte | itemsets | nosso | GFPG-LLMA | fpgrowth-cuda | GFPG-LLMA original |
|---|---|---|---|---|---|---|
| chess | 0.8 | 8227 | ok | ok | ok | diferente |
| chess | 0.7 | 48731 | ok | ok | ok | diferente |
| chess | 0.6 | 254944 | ok | ok | ok | diferente |
| chess | 0.5 | 1272932 | ok | ok | ok | diferente |
| mushroom | 0.3 | 2735 | ok | ok | ok | diferente |
| mushroom | 0.2 | 53583 | ok | ok | ok | diferente |
| mushroom | 0.1 | 574431 | ok | ok | ok | diferente |
| mushroom | 0.05 | 3755511 | ok | ok | ok | diferente |
| accidents | 0.8 | 149 | ok | ok | ok | ok |
| accidents | 0.6 | 2074 | ok | ok | ok | diferente |
| accidents | 0.4 | 32528 | ok | ok | ok | diferente |
| accidents | 0.3 | 149545 | ok | ok | ok | diferente |
| T10I4D100K | 0.01 | 385 | ok | ok | ok | diferente |
| T10I4D100K | 0.005 | 1073 | ok | ok | ok | diferente |
| T10I4D100K | 0.002 | 13255 | ok | ok | ok | diferente |
| T10I4D100K | 0.001 | 27532 | ok | ok | ok | diferente |
| retail | 0.01 | 159 | ok | ok | ok | ok |
| retail | 0.005 | 580 | ok | ok | ok | ok |
| retail | 0.002 | 2691 | ok | ok | ok | ok |
| retail | 0.001 | 7589 | ok | ok | ok | diferente |
| kosarak | 0.01 | 383 | ok | ok | ok | diferente |
| kosarak | 0.005 | 1618 | ok | ok | ok | diferente |
| kosarak | 0.002 | 39464 | ok | ok | ok | diferente |
| kosarak | 0.001 | 759400 | ok | memória da GPU | ok | memória da GPU |

### Mineração

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| chess | 0.8 | 1.0 ms | 3.1 ms | 3.17× | 2.5 ms | 2.55× |
| chess | 0.7 | 1.7 ms | 3.6 ms | 2.16× | 5.1 ms | 3.11× |
| chess | 0.6 | 4.8 ms | 5.2 ms | 1.08× | 12.3 ms | 2.56× |
| chess | 0.5 | 16.9 ms | 11.2 ms | 0.66× | 36.3 ms | 2.15× |
| mushroom | 0.3 | 0.8 ms | 3.0 ms | 3.58× | 2.2 ms | 2.61× |
| mushroom | 0.2 | 1.2 ms | 3.8 ms | 3.31× | 7.7 ms | 6.70× |
| mushroom | 0.1 | 2.3 ms | 6.8 ms | 2.93× | 9.3 ms | 4.01× |
| mushroom | 0.05 | 9.3 ms | 27.6 ms | 2.96× | 50.4 ms | 5.40× |
| accidents | 0.8 | 0.6 ms | 2.8 ms | 4.40× | 1.9 ms | 3.01× |
| accidents | 0.6 | 3.4 ms | 4.8 ms | 1.42× | 3.2 ms | 0.93× |
| accidents | 0.4 | 7.7 ms | 14.8 ms | 1.93× | 20.9 ms | 2.71× |
| accidents | 0.3 | 11.2 ms | 17.8 ms | 1.59× | 41.4 ms | 3.70× |
| T10I4D100K | 0.01 | 1.3 ms | 12.6 ms | 9.79× | 13.2 ms | 10.22× |
| T10I4D100K | 0.005 | 1.5 ms | 17.9 ms | 11.57× | 24.2 ms | 15.65× |
| T10I4D100K | 0.002 | 1.9 ms | 25.8 ms | 13.28× | 21.0 ms | 10.84× |
| T10I4D100K | 0.001 | 2.4 ms | 31.2 ms | 12.76× | 23.3 ms | 9.52× |
| retail | 0.01 | 0.7 ms | 3.1 ms | 4.31× | 3.2 ms | 4.45× |
| retail | 0.005 | 0.9 ms | 4.3 ms | 4.86× | 3.2 ms | 3.55× |
| retail | 0.002 | 1.1 ms | 10.3 ms | 9.04× | 8.2 ms | 7.23× |
| retail | 0.001 | 1.6 ms | 20.3 ms | 12.43× | 21.1 ms | 12.92× |
| kosarak | 0.01 | 4.8 ms | 7.8 ms | 1.62× | 11.4 ms | 2.38× |
| kosarak | 0.005 | 6.3 ms | 19.7 ms | 3.12× | 29.0 ms | 4.60× |
| kosarak | 0.002 | 14.6 ms | 517.2 ms | 35.42× | 91.6 ms | 6.27× |
| kosarak | 0.001 | 28.2 ms | memória da GPU | — | 182.0 ms | 6.46× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 4.02× (23 config.) · fpgrowth-cuda: 4.51× (24 config.).

### Núcleo (contagem + pré-proc. + construção + mineração)

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| chess | 0.8 | 2.0 ms | 3.6 ms | 1.76× | 3.6 ms | 1.76× |
| chess | 0.7 | 2.9 ms | 4.3 ms | 1.47× | 6.5 ms | 2.22× |
| chess | 0.6 | 6.4 ms | 7.0 ms | 1.09× | 14.8 ms | 2.30× |
| chess | 0.5 | 18.5 ms | 13.5 ms | 0.73× | 39.1 ms | 2.11× |
| mushroom | 0.3 | 1.9 ms | 4.1 ms | 2.14× | 4.0 ms | 2.09× |
| mushroom | 0.2 | 2.6 ms | 5.5 ms | 2.15× | 10.5 ms | 4.10× |
| mushroom | 0.1 | 3.8 ms | 9.4 ms | 2.50× | 13.0 ms | 3.45× |
| mushroom | 0.05 | 10.8 ms | 30.9 ms | 2.87× | 54.9 ms | 5.10× |
| accidents | 0.8 | 2.8 ms | 83.4 ms | 29.96× | 46.5 ms | 16.72× |
| accidents | 0.6 | 6.3 ms | 132.0 ms | 21.07× | 107.4 ms | 17.15× |
| accidents | 0.4 | 11.2 ms | 213.0 ms | 19.06× | 240.0 ms | 21.48× |
| accidents | 0.3 | 14.7 ms | 230.8 ms | 15.66× | 291.3 ms | 19.77× |
| T10I4D100K | 0.01 | 2.7 ms | 67.8 ms | 24.75× | 78.2 ms | 28.56× |
| T10I4D100K | 0.005 | 3.0 ms | 85.4 ms | 28.22× | 119.5 ms | 39.49× |
| T10I4D100K | 0.002 | 3.5 ms | 98.5 ms | 28.33× | 125.4 ms | 36.08× |
| T10I4D100K | 0.001 | 4.0 ms | 106.1 ms | 26.47× | 128.4 ms | 32.04× |
| retail | 0.01 | 2.1 ms | 12.7 ms | 6.09× | 10.3 ms | 4.95× |
| retail | 0.005 | 2.3 ms | 20.3 ms | 9.02× | 18.3 ms | 8.13× |
| retail | 0.002 | 2.7 ms | 42.3 ms | 15.94× | 44.6 ms | 16.79× |
| retail | 0.001 | 3.2 ms | 67.6 ms | 21.10× | 74.2 ms | 23.13× |
| kosarak | 0.01 | 8.7 ms | 188.4 ms | 21.56× | 94.0 ms | 10.75× |
| kosarak | 0.005 | 10.6 ms | 270.1 ms | 25.60× | 228.6 ms | 21.66× |
| kosarak | 0.002 | 19.3 ms | 894.6 ms | 46.44× | 711.6 ms | 36.94× |
| kosarak | 0.001 | 33.8 ms | memória da GPU | — | 1.15 s | 33.92× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 8.61× (23 config.) · fpgrowth-cuda: 10.31× (24 config.).

### Total sem saída

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| chess | 0.8 | 3.7 ms | 5.5 ms | 1.49× | 4.9 ms | 1.32× |
| chess | 0.7 | 4.6 ms | 6.0 ms | 1.29× | 7.8 ms | 1.69× |
| chess | 0.6 | 8.2 ms | 8.7 ms | 1.06× | 16.2 ms | 1.98× |
| chess | 0.5 | 20.3 ms | 15.1 ms | 0.75× | 40.4 ms | 2.00× |
| mushroom | 0.3 | 3.9 ms | 7.1 ms | 1.85× | 6.0 ms | 1.55× |
| mushroom | 0.2 | 4.5 ms | 8.4 ms | 1.87× | 12.4 ms | 2.79× |
| mushroom | 0.1 | 5.7 ms | 12.2 ms | 2.13× | 14.9 ms | 2.61× |
| mushroom | 0.05 | 16.1 ms | 33.7 ms | 2.09× | 57.0 ms | 3.53× |
| accidents | 0.8 | 17.0 ms | 251.7 ms | 14.84× | 203.3 ms | 11.98× |
| accidents | 0.6 | 20.3 ms | 301.8 ms | 14.85× | 259.7 ms | 12.78× |
| accidents | 0.4 | 25.9 ms | 381.8 ms | 14.72× | 395.6 ms | 15.25× |
| accidents | 0.3 | 29.4 ms | 398.8 ms | 13.57× | 446.5 ms | 15.19× |
| T10I4D100K | 0.01 | 9.8 ms | 87.6 ms | 8.94× | 92.5 ms | 9.44× |
| T10I4D100K | 0.005 | 8.9 ms | 105.9 ms | 11.95× | 133.9 ms | 15.10× |
| T10I4D100K | 0.002 | 10.8 ms | 118.1 ms | 10.91× | 139.5 ms | 12.88× |
| T10I4D100K | 0.001 | 11.5 ms | 125.7 ms | 10.97× | 142.3 ms | 12.43× |
| retail | 0.01 | 8.1 ms | 44.5 ms | 5.49× | 25.8 ms | 3.18× |
| retail | 0.005 | 8.5 ms | 51.7 ms | 6.08× | 34.0 ms | 4.00× |
| retail | 0.002 | 10.7 ms | 72.6 ms | 6.81× | 59.9 ms | 5.62× |
| retail | 0.001 | 10.7 ms | 99.4 ms | 9.32× | 89.5 ms | 8.39× |
| kosarak | 0.01 | 26.7 ms | 430.8 ms | 16.16× | 314.1 ms | 11.78× |
| kosarak | 0.005 | 28.7 ms | 516.6 ms | 18.00× | 449.6 ms | 15.66× |
| kosarak | 0.002 | 38.0 ms | 1.14 s | 29.89× | 933.3 ms | 24.56× |
| kosarak | 0.001 | 53.5 ms | memória da GPU | — | 1.37 s | 25.57× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 5.70× (23 config.) · fpgrowth-cuda: 6.37× (24 config.).

### Total com saída escrita

| base | suporte | nosso | fpgrowth-cuda | speedup |
|---|---|---|---|---|
| chess | 0.8 | 4.8 ms | 7.6 ms | 1.60× |
| chess | 0.7 | 6.8 ms | 20.3 ms | 2.97× |
| chess | 0.6 | 14.8 ms | 86.6 ms | 5.84× |
| chess | 0.5 | 33.6 ms | 417.2 ms | 12.41× |
| mushroom | 0.3 | 4.5 ms | 6.8 ms | 1.49× |
| mushroom | 0.2 | 7.1 ms | 32.2 ms | 4.51× |
| mushroom | 0.1 | 13.2 ms | 172.9 ms | 13.05× |
| mushroom | 0.05 | 51.0 ms | 1.11 s | 21.75× |
| accidents | 0.8 | 17.2 ms | 203.6 ms | 11.83× |
| accidents | 0.6 | 20.9 ms | 260.3 ms | 12.45× |
| accidents | 0.4 | 27.4 ms | 407.0 ms | 14.85× |
| accidents | 0.3 | 33.2 ms | 489.3 ms | 14.74× |
| T10I4D100K | 0.01 | 10.0 ms | 92.6 ms | 9.25× |
| T10I4D100K | 0.005 | 9.2 ms | 138.6 ms | 15.10× |
| T10I4D100K | 0.002 | 11.9 ms | 142.4 ms | 11.97× |
| T10I4D100K | 0.001 | 13.0 ms | 148.4 ms | 11.43× |
| retail | 0.01 | 8.3 ms | 25.9 ms | 3.11× |
| retail | 0.005 | 8.7 ms | 34.2 ms | 3.91× |
| retail | 0.002 | 11.1 ms | 60.4 ms | 5.43× |
| retail | 0.001 | 11.3 ms | 97.2 ms | 8.60× |
| kosarak | 0.01 | 26.9 ms | 314.9 ms | 11.70× |
| kosarak | 0.005 | 29.1 ms | 450.1 ms | 15.48× |
| kosarak | 0.002 | 40.2 ms | 945.8 ms | 23.53× |
| kosarak | 0.001 | 64.5 ms | 1.62 s | 25.18× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: fpgrowth-cuda: 8.57× (24 config.).

## low: suportes reduzidos

| base | suporte | itemsets | nosso | GFPG-LLMA | fpgrowth-cuda |
|---|---|---|---|---|---|
| chess | 0.5 | 1272932 | ok | ok | ok |
| chess | 0.45 | 2832777 | ok | ok | ok |
| chess | 0.4 | 6439702 | ok | ok | ok |
| chess | 0.35 | 15108722 | ok | ok | ok |
| mushroom | 0.05 | 3755511 | ok | ok | ok |
| mushroom | 0.03 | 9987041 | ok | ok | ok |
| mushroom | 0.02 | 22558049 | ok | acesso ilegal à memória na GPU | ok |
| mushroom | 0.01 | 90751401 | ok | acesso ilegal à memória na GPU | ok |
| accidents | 0.3 | 149545 | ok | ok | ok |
| accidents | 0.2 | 889883 | ok | ok | ok |
| accidents | 0.15 | 2676381 | ok | ok | ok |
| accidents | 0.1 | 10691549 | ok | ok | ok |
| T10I4D100K | 0.0002 | 129875 | ok | memória da GPU | ok |
| T10I4D100K | 0.0001 | 411365 | ok | memória da GPU | ok |
| T10I4D100K | 5e-05 | 1923259 | ok | memória da GPU | ok |
| T10I4D100K | 3e-05 | 6169853 | ok | memória da GPU | ok |
| retail | 0.0002 | 67186 | ok | mais de MAX_FI=2200 itens frequentes | ok |
| retail | 0.0001 | 240852 | ok | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | ok |
| retail | 5e-05 | 1506775 | ok | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | ok |
| retail | 3e-05 | 20647331 | ok | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | ok |
| kosarak | 0.002 | 39464 | ok | ok | ok |
| kosarak | 0.001 | 759400 | ok | memória da GPU | ok |
| kosarak | 0.0009 | 1791642 | ok | memória da GPU | ok |
| kosarak | 0.00085 | 6457878 | ok | memória da GPU | ok |

### Mineração

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| chess | 0.5 | 16.9 ms | 11.2 ms | 0.66× | 37.0 ms | 2.18× |
| chess | 0.45 | 33.9 ms | 22.6 ms | 0.67× | 67.0 ms | 1.98× |
| chess | 0.4 | 92.9 ms | 53.4 ms | 0.58× | 119.1 ms | 1.28× |
| chess | 0.35 | 170.7 ms | 121.0 ms | 0.71× | 236.4 ms | 1.39× |
| mushroom | 0.05 | 9.4 ms | 27.6 ms | 2.95× | 54.2 ms | 5.78× |
| mushroom | 0.03 | 13.6 ms | 82.9 ms | 6.11× | 108.9 ms | 8.03× |
| mushroom | 0.02 | 23.6 ms | acesso ilegal à memória na GPU | — | 251.9 ms | 10.67× |
| mushroom | 0.01 | 163.2 ms | acesso ilegal à memória na GPU | — | 956.3 ms | 5.86× |
| accidents | 0.3 | 11.2 ms | 18.0 ms | 1.61× | 39.7 ms | 3.56× |
| accidents | 0.2 | 39.6 ms | 51.2 ms | 1.29× | 179.9 ms | 4.54× |
| accidents | 0.15 | 72.5 ms | 78.4 ms | 1.08× | 329.3 ms | 4.54× |
| accidents | 0.1 | 308.4 ms | 180.2 ms | 0.58× | 828.8 ms | 2.69× |
| T10I4D100K | 0.0002 | 5.2 ms | memória da GPU | — | 42.3 ms | 8.20× |
| T10I4D100K | 0.0001 | 12.1 ms | memória da GPU | — | 45.8 ms | 3.79× |
| T10I4D100K | 5e-05 | 33.0 ms | memória da GPU | — | 69.7 ms | 2.11× |
| T10I4D100K | 3e-05 | 112.3 ms | memória da GPU | — | 109.2 ms | 0.97× |
| retail | 0.0002 | 4.9 ms | mais de MAX_FI=2200 itens frequentes | — | 107.4 ms | 21.92× |
| retail | 0.0001 | 9.0 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 179.7 ms | 20.00× |
| retail | 5e-05 | 22.3 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 275.8 ms | 12.39× |
| retail | 3e-05 | 110.6 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 587.6 ms | 5.31× |
| kosarak | 0.002 | 14.9 ms | 518.4 ms | 34.73× | 94.8 ms | 6.35× |
| kosarak | 0.001 | 28.3 ms | memória da GPU | — | 189.2 ms | 6.69× |
| kosarak | 0.0009 | 49.8 ms | memória da GPU | — | 235.4 ms | 4.73× |
| kosarak | 0.00085 | 227.5 ms | memória da GPU | — | 348.7 ms | 1.53× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 1.58× (11 config.) · fpgrowth-cuda: 4.38× (24 config.).

### Núcleo (contagem + pré-proc. + construção + mineração)

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| chess | 0.5 | 18.5 ms | 13.3 ms | 0.72× | 39.8 ms | 2.15× |
| chess | 0.45 | 35.5 ms | 24.8 ms | 0.70× | 70.0 ms | 1.97× |
| chess | 0.4 | 94.5 ms | 56.1 ms | 0.59× | 122.2 ms | 1.29× |
| chess | 0.35 | 172.2 ms | 124.0 ms | 0.72× | 240.0 ms | 1.39× |
| mushroom | 0.05 | 10.8 ms | 30.9 ms | 2.84× | 58.7 ms | 5.42× |
| mushroom | 0.03 | 15.0 ms | 86.6 ms | 5.77× | 113.5 ms | 7.57× |
| mushroom | 0.02 | 25.1 ms | acesso ilegal à memória na GPU | — | 256.6 ms | 10.24× |
| mushroom | 0.01 | 164.5 ms | acesso ilegal à memória na GPU | — | 961.1 ms | 5.84× |
| accidents | 0.3 | 14.7 ms | 229.6 ms | 15.61× | 303.1 ms | 20.61× |
| accidents | 0.2 | 43.6 ms | 421.5 ms | 9.66× | 910.8 ms | 20.88× |
| accidents | 0.15 | 76.7 ms | 538.7 ms | 7.02× | 1.28 s | 16.73× |
| accidents | 0.1 | 313.0 ms | 717.4 ms | 2.29× | 2.02 s | 6.46× |
| T10I4D100K | 0.0002 | 6.7 ms | memória da GPU | — | 172.5 ms | 25.68× |
| T10I4D100K | 0.0001 | 13.6 ms | memória da GPU | — | 172.8 ms | 12.70× |
| T10I4D100K | 5e-05 | 34.5 ms | memória da GPU | — | 196.2 ms | 5.69× |
| T10I4D100K | 3e-05 | 113.7 ms | memória da GPU | — | 234.7 ms | 2.06× |
| retail | 0.0002 | 6.6 ms | mais de MAX_FI=2200 itens frequentes | — | 194.9 ms | 29.52× |
| retail | 0.0001 | 10.7 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 272.6 ms | 25.46× |
| retail | 5e-05 | 23.9 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 371.3 ms | 15.53× |
| retail | 3e-05 | 112.2 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 682.8 ms | 6.08× |
| kosarak | 0.002 | 19.8 ms | 896.9 ms | 45.25× | 715.1 ms | 36.08× |
| kosarak | 0.001 | 33.8 ms | memória da GPU | — | 1.18 s | 34.80× |
| kosarak | 0.0009 | 55.3 ms | memória da GPU | — | 1.45 s | 26.17× |
| kosarak | 0.00085 | 233.2 ms | memória da GPU | — | 1.58 s | 6.78× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 3.22× (11 config.) · fpgrowth-cuda: 8.85× (24 config.).

### Total sem saída

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| chess | 0.5 | 20.3 ms | 15.1 ms | 0.74× | 41.1 ms | 2.03× |
| chess | 0.45 | 37.2 ms | 26.6 ms | 0.72× | 71.3 ms | 1.92× |
| chess | 0.4 | 99.6 ms | 58.2 ms | 0.58× | 123.6 ms | 1.24× |
| chess | 0.35 | 177.4 ms | 125.6 ms | 0.71× | 241.4 ms | 1.36× |
| mushroom | 0.05 | 16.2 ms | 33.8 ms | 2.09× | 60.7 ms | 3.75× |
| mushroom | 0.03 | 20.3 ms | 90.0 ms | 4.43× | 115.5 ms | 5.68× |
| mushroom | 0.02 | 30.4 ms | acesso ilegal à memória na GPU | — | 258.6 ms | 8.50× |
| mushroom | 0.01 | 178.3 ms | acesso ilegal à memória na GPU | — | 963.0 ms | 5.40× |
| accidents | 0.3 | 29.2 ms | 396.7 ms | 13.57× | 462.1 ms | 15.80× |
| accidents | 0.2 | 58.5 ms | 584.6 ms | 9.99× | 1.06 s | 18.18× |
| accidents | 0.15 | 91.6 ms | 705.7 ms | 7.71× | 1.44 s | 15.68× |
| accidents | 0.1 | 331.2 ms | 885.8 ms | 2.67× | 2.18 s | 6.57× |
| T10I4D100K | 0.0002 | 13.1 ms | memória da GPU | — | 186.7 ms | 14.22× |
| T10I4D100K | 0.0001 | 20.5 ms | memória da GPU | — | 186.8 ms | 9.10× |
| T10I4D100K | 5e-05 | 41.2 ms | memória da GPU | — | 210.1 ms | 5.11× |
| T10I4D100K | 3e-05 | 122.8 ms | memória da GPU | — | 248.5 ms | 2.02× |
| retail | 0.0002 | 12.8 ms | mais de MAX_FI=2200 itens frequentes | — | 210.1 ms | 16.40× |
| retail | 0.0001 | 17.1 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 287.9 ms | 16.85× |
| retail | 5e-05 | 30.5 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 387.1 ms | 12.69× |
| retail | 3e-05 | 124.4 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 698.4 ms | 5.62× |
| kosarak | 0.002 | 38.2 ms | 1.14 s | 29.84× | 935.8 ms | 24.48× |
| kosarak | 0.001 | 52.0 ms | memória da GPU | — | 1.40 s | 26.83× |
| kosarak | 0.0009 | 73.9 ms | memória da GPU | — | 1.67 s | 22.56× |
| kosarak | 0.00085 | 255.7 ms | memória da GPU | — | 1.80 s | 7.03× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 2.99× (11 config.) · fpgrowth-cuda: 7.30× (24 config.).

### Total com saída escrita

| base | suporte | nosso | fpgrowth-cuda | speedup |
|---|---|---|---|---|
| chess | 0.5 | 33.5 ms | 411.1 ms | 12.28× |
| chess | 0.45 | 63.8 ms | 976.9 ms | 15.32× |
| chess | 0.4 | 161.8 ms | 2.18 s | 13.50× |
| chess | 0.35 | 330.9 ms | 5.26 s | 15.90× |
| mushroom | 0.05 | 50.8 ms | 1.11 s | 21.79× |
| mushroom | 0.03 | 113.2 ms | 2.89 s | 25.51× |
| mushroom | 0.02 | 244.6 ms | 6.80 s | 27.79× |
| mushroom | 0.01 | 1.12 s | 28.58 s | 25.43× |
| accidents | 0.3 | 33.2 ms | 509.2 ms | 15.35× |
| accidents | 0.2 | 68.7 ms | 1.37 s | 19.96× |
| accidents | 0.15 | 118.9 ms | 2.45 s | 20.58× |
| accidents | 0.1 | 446.2 ms | 7.12 s | 15.95× |
| T10I4D100K | 0.0002 | 16.4 ms | 215.5 ms | 13.17× |
| T10I4D100K | 0.0001 | 27.5 ms | 264.6 ms | 9.63× |
| T10I4D100K | 5e-05 | 54.2 ms | 633.5 ms | 11.69× |
| T10I4D100K | 3e-05 | 164.2 ms | 1.71 s | 10.44× |
| retail | 0.0002 | 14.3 ms | 223.1 ms | 15.62× |
| retail | 0.0001 | 21.5 ms | 336.6 ms | 15.64× |
| retail | 5e-05 | 45.9 ms | 825.5 ms | 17.97× |
| retail | 3e-05 | 377.6 ms | 7.53 s | 19.94× |
| kosarak | 0.002 | 40.3 ms | 947.5 ms | 23.49× |
| kosarak | 0.001 | 63.5 ms | 1.65 s | 25.92× |
| kosarak | 0.0009 | 98.8 ms | 2.27 s | 22.99× |
| kosarak | 0.00085 | 349.4 ms | 4.24 s | 12.13× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: fpgrowth-cuda: 17.06× (24 config.).

## large: bases grandes

| base | suporte | itemsets | nosso | GFPG-LLMA | fpgrowth-cuda |
|---|---|---|---|---|---|
| webdocs | 0.2 | 1616 | ok | ok | ok |
| webdocs | 0.1 | 217767 | ok | memória da GPU | ok |
| webdocs | 0.08 | 1484485 | ok | memória da GPU | ok |
| T10I4D10M | 0.001 | 32000 | ok | memória da GPU | ok |
| T10I4D10M | 0.0002 | 116709 | ok | memória da GPU | ok |
| T10I4D10M | 0.0001 | 371286 | ok | memória da GPU | ok |
| T40I10D1M | 0.01 | 27208 | ok | memória da GPU | ok |
| T40I10D1M | 0.005 | 1574040 | ok | memória da GPU | ok |
| T40I10D1M | 0.0025 | 6054671 | ok | memória da GPU | ok |
| kosarak | 0.002 | 39464 | ok | ok | ok |
| kosarak | 0.001 | 759400 | ok | memória da GPU | ok |
| kosarak | 0.00085 | 6457878 | ok | memória da GPU | ok |
| kosarak_x2 | 0.002 | 39464 | ok | ok | ok |
| kosarak_x2 | 0.001 | 759400 | ok | memória da GPU | ok |
| kosarak_x2 | 0.00085 | 6457878 | ok | memória da GPU | ok |
| kosarak_x4 | 0.002 | 39464 | ok | ok | ok |
| kosarak_x4 | 0.001 | 759400 | ok | memória da GPU | ok |
| kosarak_x4 | 0.00085 | 6457878 | ok | memória da GPU | ok |
| kosarak_x8 | 0.002 | 39464 | ok | ok | ok |
| kosarak_x8 | 0.001 | 759400 | ok | memória da GPU | ok |
| kosarak_x8 | 0.00085 | 6457878 | ok | memória da GPU | ok |

### Mineração

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| webdocs | 0.2 | 27.9 ms | 197.0 ms | 7.06× | 941.1 ms | 33.74× |
| webdocs | 0.1 | 628.6 ms | memória da GPU | — | 7.28 s | 11.58× |
| webdocs | 0.08 | 1.59 s | memória da GPU | — | 14.45 s | 9.08× |
| T10I4D10M | 0.001 | 126.6 ms | memória da GPU | — | 5.54 s | 43.74× |
| T10I4D10M | 0.0002 | 275.0 ms | memória da GPU | — | 7.46 s | 27.11× |
| T10I4D10M | 0.0001 | 381.6 ms | memória da GPU | — | 9.04 s | 23.70× |
| T40I10D1M | 0.01 | 234.3 ms | memória da GPU | — | 5.47 s | 23.33× |
| T40I10D1M | 0.005 | 555.0 ms | memória da GPU | — | 11.01 s | 19.84× |
| T40I10D1M | 0.0025 | 1.49 s | memória da GPU | — | 17.41 s | 11.67× |
| kosarak | 0.002 | 14.3 ms | 518.3 ms | 36.23× | 88.7 ms | 6.20× |
| kosarak | 0.001 | 28.1 ms | memória da GPU | — | 188.3 ms | 6.70× |
| kosarak | 0.00085 | 229.3 ms | memória da GPU | — | 358.4 ms | 1.56× |
| kosarak_x2 | 0.002 | 14.4 ms | 517.4 ms | 35.94× | 90.2 ms | 6.27× |
| kosarak_x2 | 0.001 | 28.0 ms | memória da GPU | — | 184.4 ms | 6.59× |
| kosarak_x2 | 0.00085 | 229.0 ms | memória da GPU | — | 356.8 ms | 1.56× |
| kosarak_x4 | 0.002 | 14.1 ms | 527.3 ms | 37.50× | 89.2 ms | 6.34× |
| kosarak_x4 | 0.001 | 27.8 ms | memória da GPU | — | 181.7 ms | 6.54× |
| kosarak_x4 | 0.00085 | 225.2 ms | memória da GPU | — | 356.5 ms | 1.58× |
| kosarak_x8 | 0.002 | 14.0 ms | 526.2 ms | 37.70× | 92.5 ms | 6.63× |
| kosarak_x8 | 0.001 | 27.1 ms | memória da GPU | — | 184.4 ms | 6.80× |
| kosarak_x8 | 0.00085 | 225.7 ms | memória da GPU | — | 355.8 ms | 1.58× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 26.47× (5 config.) · fpgrowth-cuda: 8.05× (21 config.).

### Núcleo (contagem + pré-proc. + construção + mineração)

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| webdocs | 0.2 | 68.2 ms | 3.52 s | 51.68× | 6.90 s | 101.23× |
| webdocs | 0.1 | 708.7 ms | memória da GPU | — | 36.74 s | 51.85× |
| webdocs | 0.08 | 1.69 s | memória da GPU | — | 49.33 s | 29.24× |
| T10I4D10M | 0.001 | 186.3 ms | memória da GPU | — | 37.43 s | 200.90× |
| T10I4D10M | 0.0002 | 335.1 ms | memória da GPU | — | 39.36 s | 117.46× |
| T10I4D10M | 0.0001 | 441.7 ms | memória da GPU | — | 41.01 s | 92.85× |
| T40I10D1M | 0.01 | 259.5 ms | memória da GPU | — | 22.48 s | 86.62× |
| T40I10D1M | 0.005 | 580.8 ms | memória da GPU | — | 28.23 s | 48.61× |
| T40I10D1M | 0.0025 | 1.52 s | memória da GPU | — | 34.72 s | 22.88× |
| kosarak | 0.002 | 18.9 ms | 895.9 ms | 47.29× | 701.7 ms | 37.03× |
| kosarak | 0.001 | 33.6 ms | memória da GPU | — | 1.14 s | 34.04× |
| kosarak | 0.00085 | 235.0 ms | memória da GPU | — | 1.57 s | 6.68× |
| kosarak_x2 | 0.002 | 25.2 ms | 1.13 s | 44.85× | 1.11 s | 44.20× |
| kosarak_x2 | 0.001 | 40.9 ms | memória da GPU | — | 1.78 s | 43.55× |
| kosarak_x2 | 0.00085 | 242.4 ms | memória da GPU | — | 2.25 s | 9.28× |
| kosarak_x4 | 0.002 | 33.0 ms | 1.59 s | 48.09× | 1.90 s | 57.59× |
| kosarak_x4 | 0.001 | 50.7 ms | memória da GPU | — | 3.02 s | 59.50× |
| kosarak_x4 | 0.00085 | 249.2 ms | memória da GPU | — | 3.64 s | 14.59× |
| kosarak_x8 | 0.002 | 49.2 ms | 2.50 s | 50.85× | 3.50 s | 71.20× |
| kosarak_x8 | 0.001 | 71.3 ms | memória da GPU | — | 5.48 s | 76.88× |
| kosarak_x8 | 0.00085 | 271.5 ms | memória da GPU | — | 6.35 s | 23.38× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 48.49× (5 config.) · fpgrowth-cuda: 43.91× (21 config.).

### Total sem saída

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup |
|---|---|---|---|---|---|---|
| webdocs | 0.2 | 388.8 ms | 16.93 s | 43.55× | 12.13 s | 31.21× |
| webdocs | 0.1 | 1.03 s | memória da GPU | — | 41.97 s | 40.66× |
| webdocs | 0.08 | 2.01 s | memória da GPU | — | 54.66 s | 27.13× |
| T10I4D10M | 0.001 | 328.9 ms | memória da GPU | — | 39.11 s | 118.89× |
| T10I4D10M | 0.0002 | 480.2 ms | memória da GPU | — | 41.04 s | 85.48× |
| T10I4D10M | 0.0001 | 603.0 ms | memória da GPU | — | 42.70 s | 70.81× |
| T40I10D1M | 0.01 | 312.7 ms | memória da GPU | — | 23.06 s | 73.77× |
| T40I10D1M | 0.005 | 636.9 ms | memória da GPU | — | 28.83 s | 45.27× |
| T40I10D1M | 0.0025 | 1.60 s | memória da GPU | — | 35.30 s | 22.00× |
| kosarak | 0.002 | 36.9 ms | 1.14 s | 30.83× | 924.1 ms | 25.01× |
| kosarak | 0.001 | 53.5 ms | memória da GPU | — | 1.37 s | 25.53× |
| kosarak | 0.00085 | 257.3 ms | memória da GPU | — | 1.79 s | 6.97× |
| kosarak_x2 | 0.002 | 61.0 ms | 1.61 s | 26.32× | 1.56 s | 25.58× |
| kosarak_x2 | 0.001 | 75.7 ms | memória da GPU | — | 2.23 s | 29.48× |
| kosarak_x2 | 0.00085 | 282.0 ms | memória da GPU | — | 2.70 s | 9.57× |
| kosarak_x4 | 0.002 | 99.4 ms | 2.53 s | 25.43× | 2.81 s | 28.29× |
| kosarak_x4 | 0.001 | 117.1 ms | memória da GPU | — | 3.93 s | 33.56× |
| kosarak_x4 | 0.00085 | 320.0 ms | memória da GPU | — | 4.55 s | 14.20× |
| kosarak_x8 | 0.002 | 178.7 ms | 4.38 s | 24.52× | 5.34 s | 29.85× |
| kosarak_x8 | 0.001 | 200.9 ms | memória da GPU | — | 7.30 s | 36.35× |
| kosarak_x8 | 0.00085 | 403.2 ms | memória da GPU | — | 8.18 s | 20.29× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 29.42× (5 config.) · fpgrowth-cuda: 30.73× (21 config.).

### Total com saída escrita

| base | suporte | nosso | fpgrowth-cuda | speedup |
|---|---|---|---|---|
| webdocs | 0.2 | 389.2 ms | 12.14 s | 31.20× |
| webdocs | 0.1 | 1.04 s | 42.03 s | 40.48× |
| webdocs | 0.08 | 2.03 s | 55.18 s | 27.17× |
| T10I4D10M | 0.001 | 330.5 ms | 39.12 s | 118.36× |
| T10I4D10M | 0.0002 | 482.0 ms | 41.07 s | 85.20× |
| T10I4D10M | 0.0001 | 606.3 ms | 42.77 s | 70.54× |
| T40I10D1M | 0.01 | 314.0 ms | 23.07 s | 73.48× |
| T40I10D1M | 0.005 | 654.2 ms | 29.31 s | 44.80× |
| T40I10D1M | 0.0025 | 1.67 s | 37.23 s | 22.28× |
| kosarak | 0.002 | 39.0 ms | 939.5 ms | 24.08× |
| kosarak | 0.001 | 64.7 ms | 1.61 s | 24.82× |
| kosarak | 0.00085 | 348.9 ms | 4.19 s | 12.01× |
| kosarak_x2 | 0.002 | 63.3 ms | 1.57 s | 24.84× |
| kosarak_x2 | 0.001 | 86.6 ms | 2.48 s | 28.63× |
| kosarak_x2 | 0.00085 | 374.7 ms | 5.05 s | 13.47× |
| kosarak_x4 | 0.002 | 101.5 ms | 2.82 s | 27.82× |
| kosarak_x4 | 0.001 | 127.7 ms | 4.18 s | 32.71× |
| kosarak_x4 | 0.00085 | 410.7 ms | 6.90 s | 16.81× |
| kosarak_x8 | 0.002 | 180.6 ms | 5.35 s | 29.60× |
| kosarak_x8 | 0.001 | 211.7 ms | 7.55 s | 35.68× |
| kosarak_x8 | 0.00085 | 494.7 ms | 10.57 s | 21.36× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: fpgrowth-cuda: 32.07× (21 config.).
