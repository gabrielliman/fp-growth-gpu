# Ablação e memória de pico

Gerado por `scripts/relatorio_ablacao.py` a partir de `ablacao.csv` e `memoria.csv` de `results/` (suportes padrão), `results/low_support/` (reduzidos) e `results/large/` (bases grandes). Mesma GPU, mesmo binário e mesma rodada para todas as variantes.

## 1. Ablação

A versão final é a GPU dinâmica com todas as otimizações (`fpg_gpu --mine=dynamic`, padrões). Cada variante desliga uma otimização por uma opção de linha de comando; a saída de toda execução é comparada byte a byte com a do sequencial (2760 execuções, nenhuma inválida). Valores: mediana de 5 execuções, depois de 1 de aquecimento. A razão é **variante / final** (> 1: a otimização ajuda), na etapa que a otimização afeta e no núcleo (contagem + pré-processamento + construção + mineração).

| Variante | Otimização desligada |
| --- | --- |
| `estatica` | fila dinâmica com blocos persistentes (→ um bloco por item raiz) |
| `grain_64` | `grain` automático (→ grain fixo 64, o padrão anterior) |
| `sem_preconstrucao` | pré-construção das árvores condicionais gigantes |
| `estouros_serie` | estouros de arena em lote (→ um por vez) |
| `duas_passadas` | passada única otimista na saída (→ contagem + escrita) |
| `construcao_merge` | ordenação da construção por radix híbrido (→ merge sort) |
| `contagem_v1` | histograma por bloco em memória compartilhada (→ atomicAdd global) |

### 1.1 Suportes padrão (24 configurações)

| Variante | Etapa | Etapa: média geom. | Etapa: pior (configuração) | Núcleo: média geom. | Núcleo: pior | Total: média geom. | Configurações > 1,05× no núcleo | < 0,95× |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: |
| `estatica` | mineração | 2,68× | 27,96× (chess 0,5) | 2,43× | 25,61× | 1,82× | 14 | 8 |
| `grain_64` | mineração | 1,21× | 3,76× (mushroom 0,1) | 1,14× | 2,68× | 1,08× | 9 | 0 |
| `sem_preconstrucao` | mineração | 1,13× | 4,50× (accidents 0,3) | 1,11× | 3,65× | 1,09× | 6 | 0 |
| `estouros_serie` | mineração | 0,98× | 1,05× (kosarak 0,005) | 0,99× | 1,05× | 1,02× | 0 | 1 |
| `duas_passadas` | mineração | 1,36× | 1,87× (chess 0,5) | 1,23× | 1,79× | 1,13× | 21 | 0 |
| `construcao_merge` | construção | 1,40× | 3,50× (accidents 0,8) | 1,11× | 1,67× | 1,07× | 11 | 0 |
| `contagem_v1` | contagem | 3,63× | 19,81× (accidents 0,3) | 1,07× | 1,67× | 1,05× | 8 | 0 |

### 1.2 Suportes reduzidos (24 configurações)

| Variante | Etapa | Etapa: média geom. | Etapa: pior (configuração) | Núcleo: média geom. | Núcleo: pior | Total: média geom. | Configurações > 1,05× no núcleo | < 0,95× |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: |
| `estatica` | mineração | 9,50× | 30,28× (chess 0,5) | 8,90× | 28,98× | 4,63× | 23 | 1 |
| `grain_64` | mineração | 1,11× | 2,13× (retail 0,00003) | 1,10× | 2,11× | 1,04× | 9 | 0 |
| `sem_preconstrucao` | mineração | 1,19× | 4,15× (accidents 0,3) | 1,18× | 3,39× | 1,12× | 5 | 1 |
| `estouros_serie` | mineração | 1,00× | 1,06× (chess 0,5) | 1,00× | 1,06× | 1,00× | 1 | 0 |
| `duas_passadas` | mineração | 1,54× | 1,97× (chess 0,5) | 1,48× | 1,88× | 1,23× | 23 | 1 |
| `construcao_merge` | construção | 1,28× | 2,74× (accidents 0,3) | 1,02× | 1,17× | 1,02× | 6 | 1 |
| `contagem_v1` | contagem | 3,58× | 19,03× (accidents 0,3) | 1,01× | 1,12× | 1,02× | 4 | 0 |

### 1.3 Bases grandes (21 configurações)

| Variante | Etapa | Etapa: média geom. | Etapa: pior (configuração) | Núcleo: média geom. | Núcleo: pior | Total: média geom. | Configurações > 1,05× no núcleo | < 0,95× |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: |
| `estatica` | mineração | 6,85× | 23,91× (kosarak_x2 0,00085) | 5,42× | 23,09× | 3,73× | 20 | 0 |
| `grain_64` | mineração | 1,02× | 1,23× (T40I10D1M 0,0025) | 1,02× | 1,23× | 1,02× | 5 | 0 |
| `sem_preconstrucao` | mineração | 1,08× | 2,54× (webdocs 0,2) | 1,05× | 1,62× | 1,03× | 6 | 0 |
| `estouros_serie` | mineração | 1,06× | 2,10× (webdocs 0,1) | 1,06× | 1,98× | 1,05× | 2 | 0 |
| `duas_passadas` | mineração | 1,50× | 1,84× (T10I4D10M 0,001) | 1,36× | 1,65× | 1,22× | 20 | 0 |
| `construcao_merge` | construção | 1,50× | 2,97× (webdocs 0,2) | 1,08× | 1,31× | 1,04× | 8 | 0 |
| `contagem_v1` | contagem | 5,19× | 9,15× (T10I4D10M 0,001) | 1,04× | 1,14× | 1,02× | 6 | 0 |

### Onde cada otimização mais pesa (3 maiores razões no núcleo, todos os conjuntos)

| Variante | Conjunto | Configuração | Núcleo final (ms) | Razão no núcleo | Razão na etapa |
| --- | --- | --- | ---: | ---: | ---: |
| `estatica` | low | mushroom 0,01 | 165 | 28,98× | 29,22× |
| `estatica` | low | chess 0,5 | 17,7 | 27,47× | 30,28× |
| `estatica` | low | retail 0,00003 | 113 | 26,94× | 27,32× |
| `grain_64` | common | mushroom 0,1 | 3,66 | 2,68× | 3,76× |
| `grain_64` | common | mushroom 0,2 | 2,56 | 2,20× | 3,68× |
| `grain_64` | low | retail 0,00003 | 113 | 2,11× | 2,13× |
| `sem_preconstrucao` | common | accidents 0,3 | 14,6 | 3,65× | 4,50× |
| `sem_preconstrucao` | low | accidents 0,3 | 14,8 | 3,39× | 4,15× |
| `sem_preconstrucao` | low | accidents 0,2 | 43,9 | 3,35× | 3,59× |
| `estouros_serie` | large | webdocs 0,1 | 708 | 1,98× | 2,10× |
| `estouros_serie` | large | webdocs 0,08 | 1.687 | 1,70× | 1,74× |
| `estouros_serie` | low | chess 0,5 | 17,7 | 1,06× | 1,06× |
| `duas_passadas` | low | chess 0,5 | 17,7 | 1,88× | 1,97× |
| `duas_passadas` | common | chess 0,5 | 18,4 | 1,79× | 1,87× |
| `duas_passadas` | low | T10I4D100K 0,00005 | 33,6 | 1,75× | 1,78× |
| `construcao_merge` | common | accidents 0,8 | 2,78 | 1,67× | 3,50× |
| `construcao_merge` | common | accidents 0,6 | 6,23 | 1,52× | 3,44× |
| `construcao_merge` | common | mushroom 0,3 | 2,01 | 1,38× | 1,94× |
| `contagem_v1` | common | accidents 0,8 | 2,78 | 1,67× | 18,99× |
| `contagem_v1` | common | accidents 0,6 | 6,23 | 1,31× | 19,45× |
| `contagem_v1` | common | accidents 0,4 | 11,2 | 1,17× | 19,30× |

![ablação](../results/fig_j_ablacao.png)

## 2. Memória de pico

Uma execução por implementação e configuração, com a saída validada como no benchmark (483 execuções, nenhuma inválida). **RSS** é o pico de memória residente do processo no host (`/usr/bin/time`), incluindo a saída guardada para a escrita; **VRAM** é o pico de memória da GPU do `fpg_gpu` (`cudaMemGetInfo`, reflete o crescimento do memory pool, não cada alocação). A memória de GPU do Apriori e do Eclat não é medida.


### Suportes padrão: RSS de pico do host (MB)

| Configuração | Sequencial | Borgelt | OpenMP | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | VRAM GPU dinâmica |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,8 | 6 | 13 | 6 | 98 | 228 | 145 | 145 | 256 |
| chess 0,7 | 11 | 14 | 13 | 103 | 228 | 146 | 146 | 288 |
| chess 0,6 | 36 | 39 | 45 | 130 | 228 | 154 | 153 | 640 |
| chess 0,5 | 154 | 156 | 180 | 251 | 263 | 164 | 164 | 768 |
| mushroom 0,3 | 6 | 13 | 6 | 97 | 129 | 144 | 145 | 288 |
| mushroom 0,2 | 13 | 15 | 15 | 105 | 133 | 147 | 147 | 416 |
| mushroom 0,1 | 76 | 78 | 85 | 171 | 179 | 165 | 164 | 512 |
| mushroom 0,05 | 444 | 445 | 532 | 563 | 534 | 164 | 165 | 1.920 |
| accidents 0,8 | 81 | 61 | 81 | 202 | 201 | 220 | 220 | 320 |
| accidents 0,6 | 82 | 63 | 81 | 212 | 212 | 221 | 221 | 896 |
| accidents 0,4 | 112 | 79 | 112 | 218 | 218 | 220 | 220 | 1.664 |
| accidents 0,3 | 142 | 93 | 170 | 235 | 234 | 220 | 221 | 3.552 |
| T10I4D100K 0,01 | 44 | 30 | 44 | 112 | 113 | 151 | 151 | 672 |
| T10I4D100K 0,005 | 74 | 35 | 72 | 115 | 114 | 152 | 151 | 768 |
| T10I4D100K 0,002 | 75 | 38 | 72 | 117 | 117 | 151 | 152 | 832 |
| T10I4D100K 0,001 | 75 | 42 | 72 | 117 | 117 | 151 | 151 | 832 |
| retail 0,01 | 14 | 16 | 12 | 105 | 111 | 151 | 151 | 320 |
| retail 0,005 | 20 | 16 | 19 | 107 | 111 | 150 | 150 | 320 |
| retail 0,002 | 42 | 22 | 41 | 115 | 115 | 150 | 150 | 416 |
| retail 0,001 | 44 | 29 | 42 | 154 | 127 | 150 | 151 | 640 |
| kosarak 0,01 | 90 | 93 | 84 | 189 | 190 | 213 | 211 | 2.688 |
| kosarak 0,005 | 129 | 114 | 124 | 203 | 204 | 212 | 213 | 3.360 |
| kosarak 0,002 | 190 | 160 | 190 | 254 | 254 | 212 | 213 | 5.824 |
| kosarak 0,001 | 342 | 263 | 431 | 339 | 338 | 211 | 212 | 5.984 |

Máximo do conjunto: Sequencial 444 MB; Borgelt 445 MB; OpenMP 532 MB; Apriori GPU 563 MB; Eclat GPU 534 MB; GPU estática 221 MB; GPU dinâmica 221 MB.


### Suportes reduzidos: RSS de pico do host (MB)

| Configuração | Sequencial | Borgelt | OpenMP | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | VRAM GPU dinâmica |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,5 | 153 | 156 | 179 | 252 | 263 | 164 | 164 | 768 |
| chess 0,45 | 342 | 344 | 407 | 450 | 432 | 164 | 165 | 768 |
| chess 0,4 | 774 | 775 | 934 | 932 | 865 | 165 | 165 | 2.176 |
| chess 0,35 | 1.830 | 1.832 | 2.101 | 2.060 | 1.921 | 164 | 164 | 2.208 |
| mushroom 0,05 | 443 | 444 | 524 | 563 | 534 | 164 | 164 | 1.920 |
| mushroom 0,03 | 1.173 | 1.174 | 1.402 | 1.347 | 1.263 | 164 | 164 | 1.920 |
| mushroom 0,02 | 2.633 | 2.657 | 3.284 | 2.812 | 2.747 | 164 | 165 | 1.920 |
| mushroom 0,01 | 11.050 | 10.436 | 12.102 | 11.784 | 11.141 | 165 | 165 | 7.584 |
| accidents 0,3 | 142 | 93 | 171 | 235 | 234 | 221 | 222 | 3.552 |
| accidents 0,2 | 282 | 158 | 414 | 298 | 296 | 220 | 220 | 9.024 |
| accidents 0,15 | 591 | 325 | 875 | 546 | 491 | 220 | 221 | 9.536 |
| accidents 0,1 | 1.553 | 1.279 | 2.151 | 1.456 | 1.452 | 221 | 220 | 11.008 |
| T10I4D100K 0,0002 | 75 | 99 | 87 | 189 | 120 | 152 | 152 | 832 |
| T10I4D100K 0,0001 | 97 | 125 | 121 | 301 | 153 | 158 | 158 | 832 |
| T10I4D100K 0,00005 | 223 | 172 | 296 | 646 | 277 | 168 | 168 | 832 |
| T10I4D100K 0,00003 | 615 | 567 | 812 | 996 | 666 | 168 | 169 | 1.984 |
| retail 0,0002 | 75 | 41 | 74 | 366 | 176 | 151 | 150 | 1.760 |
| retail 0,0001 | 79 | 55 | 93 | 623 | 200 | 151 | 153 | 2.592 |
| retail 0,00005 | 214 | 158 | 283 | 898 | 255 | 168 | 169 | 3.392 |
| retail 0,00003 | 2.501 | 2.450 | 3.217 | 2.632 | 2.559 | 168 | 169 | 4.800 |
| kosarak 0,002 | 188 | 160 | 192 | 254 | 255 | 213 | 212 | 5.824 |
| kosarak 0,001 | 344 | 263 | 435 | 339 | 339 | 212 | 211 | 5.984 |
| kosarak 0,0009 | 469 | 294 | 622 | 389 | 378 | 212 | 213 | 5.952 |
| kosarak 0,00085 | 1.096 | 856 | 1.461 | 1.055 | 1.001 | 211 | 212 | 7.424 |

Máximo do conjunto: Sequencial 11.050 MB; Borgelt 10.436 MB; OpenMP 12.102 MB; Apriori GPU 11.784 MB; Eclat GPU 11.141 MB; GPU estática 221 MB; GPU dinâmica 222 MB.


### Bases grandes: RSS de pico do host (MB)

| Configuração | Sequencial | Borgelt | OpenMP | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | VRAM GPU dinâmica |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs 0,2 | 2.603 | 2.084 | 2.599 | 2.693 | 2.694 | 2.737 | 2.743 | 5.056 |
| webdocs 0,1 | 4.576 | 4.863 | 6.263 | 2.697 | 2.695 | 2.746 | 2.743 | 13.248 |
| webdocs 0,08 | 4.865 | 8.391 | 8.972 | 2.694 | 2.699 | 2.740 | 2.742 | 14.752 |
| T10I4D10M 0,001 | 4.085 | 2.689 | 4.100 | 2.070 | 1.894 | 989 | 990 | 11.168 |
| T10I4D10M 0,0002 | 4.101 | 5.556 | 4.385 | 2.186 | 2.108 | 990 | 989 | 12.960 |
| T10I4D10M 0,0001 | 3.960 | 7.584 | 4.394 | 2.214 | 2.096 | 990 | 989 | 14.112 |
| T40I10D1M 0,01 | 3.416 | 3.953 | 3.881 | 504 | 503 | 446 | 446 | 11.744 |
| T40I10D1M 0,005 | 3.405 | 9.931 | 4.347 | 638 | 601 | 447 | 447 | 15.168 |
| T40I10D1M 0,0025 | 3.432 | 15.986 | 5.742 | 1.245 | 1.137 | 446 | 447 | 19.872 |
| kosarak 0,002 | 189 | 160 | 183 | 254 | 255 | 213 | 212 | 5.824 |
| kosarak 0,001 | 344 | 263 | 433 | 339 | 339 | 212 | 212 | 5.984 |
| kosarak 0,00085 | 1.097 | 856 | 1.459 | 1.054 | 1.001 | 212 | 213 | 7.424 |
| kosarak_x2 0,002 | 244 | 234 | 241 | 342 | 343 | 282 | 283 | 5.888 |
| kosarak_x2 0,001 | 403 | 337 | 501 | 511 | 511 | 283 | 282 | 6.048 |
| kosarak_x2 0,00085 | 1.164 | 862 | 1.539 | 1.122 | 1.068 | 283 | 284 | 7.488 |
| kosarak_x4 0,002 | 358 | 385 | 359 | 620 | 647 | 425 | 425 | 6.016 |
| kosarak_x4 0,001 | 526 | 487 | 620 | 972 | 945 | 425 | 424 | 6.144 |
| kosarak_x4 0,00085 | 1.283 | 862 | 1.638 | 1.245 | 1.191 | 425 | 425 | 7.616 |
| kosarak_x8 0,002 | 644 | 685 | 721 | 1.183 | 1.090 | 707 | 707 | 6.240 |
| kosarak_x8 0,001 | 848 | 788 | 900 | 1.871 | 1.777 | 708 | 707 | 6.368 |
| kosarak_x8 0,00085 | 1.536 | 862 | 2.006 | 1.943 | 2.010 | 707 | 707 | 7.872 |

Máximo do conjunto: Sequencial 4.865 MB; Borgelt 15.986 MB; OpenMP 8.972 MB; Apriori GPU 2.697 MB; Eclat GPU 2.699 MB; GPU estática 2.746 MB; GPU dinâmica 2.743 MB.

![memória](../results/fig_k_memoria.png)

