# NOTES — FP-Growth paralelo em GPU

Diário técnico do projeto. Cada fase registra o que foi feito, as decisões e os
problemas em aberto. Relatórios detalhados por fase estão em `reports/`.

## Ambiente (Fase 0)

| Componente | Versão |
| --- | --- |
| GPU | 2× NVIDIA GeForce RTX 4090 (24 GB, sm_89, 128 SMs); usamos uma por execução |
| Driver | 595.91.07 (suporta CUDA 13.2) |
| CUDA Toolkit | 12.4 (nvcc V12.4.131), Thrust/CUB do próprio toolkit |
| CPU | AMD Ryzen 9 7900, 12 núcleos / 24 threads |
| RAM | 60 GB |
| Compilador host | g++ 13 (g++ 15 é o padrão do sistema, mas nvcc 12.4 não o aceita) |
| CMake | 4.4.4 (instalado via pip em `../.venv`, o sistema não tem cmake) |
| Python | 3.13 (venv `../.venv` com pandas e matplotlib) |
| SO | Linux 7.0.0-28-generic |

A máquina é compartilhada. Antes de rodar algo pesado na GPU, os scripts
verificam `nvidia-smi`; nenhum processo de outro usuário é interrompido.

**GPU fixa (decisão posterior à Fase 6):** as duas RTX 4090 estão em links PCIe
diferentes, `01:00.0` em Gen4 x16 (26,5 GB/s pinned) e `08:00.0` em x4
(6,4 GB/s). A primeira rodada de benchmarks escolhia a GPU mais livre, e por
isso os tempos de transferência variavam entre execuções (H2D de kosarak de
2,5 a 9 ms). Agora todas as medições usam só a placa `00000000:01:00.0` (x16),
passada ao CUDA pelo UUID (`scripts/gpu_env.sh`, `scripts/gpuutil.py`). Se ela
estiver ocupada, os scripts esperam. O `fpg_gpu` imprime `pci=` em cada
execução, e `scripts/relatorio_fases.py` falha se alguma execução tiver rodado
em outra placa. Todos os resultados de `results/` foram refeitos nessa GPU.

## Datasets (Fase 0)

O site original `fimi.uantwerpen.be/data` está fora do ar (404). O script
`scripts/download_data.sh` usa o espelho da Wayback Machine. Para `kosarak` e
`accidents` o `.dat` do espelho vem truncado em 1 MiB, então baixamos o `.dat.gz`.

| Dataset | Transações | Itens distintos | Tam. médio | Tam. máximo | Maior id |
| --- | ---: | ---: | ---: | ---: | ---: |
| chess | 3.196 | 75 | 37,00 | 37 | 75 |
| mushroom | 8.124 | 119 | 23,00 | 23 | 119 |
| retail | 88.162 | 16.470 | 10,31 | 76 | 16.469 |
| T10I4D100K | 100.000 | 870 | 10,10 | 29 | 999 |
| kosarak | 990.002 | 41.270 | 8,10 | 2.497 | 41.270 |
| accidents | 340.183 | 468 | 33,81 | 51 | 468 |

Todos os números batem com as estatísticas publicadas do repositório FIMI
(ex.: chess 3.196 transações de 37 itens; accidents 340.183 transações).
Observação: chess tem 75 ids distintos no total, mas cada transação tem
exatamente 37 itens.

## Decisões gerais

- Formato canônico de saída: `i1 i2 ... ik (suporte)` com um espaço antes do
  parêntese, itens em ordem crescente de id original, arquivo ordenado como
  `LC_ALL=C sort`.
- `minsup` → contagem: `ceil(minsup * n - 1e-9)`, com n incluindo transações
  vazias. O epsilon evita que `0.01 * 100000` vire 1001 por arredondamento.
- Itens repetidos dentro de uma transação são removidos na leitura.
- Offsets em `int32` (o maior dataset tem ~8 M itens).
- CSV de tempos em stdout: `impl,dataset,minsup,etapa,tempo_ms`; logs em stderr.

## Fase 0 — concluída

Feito: estrutura do repositório, `CMakeLists.txt` (alvos `fpg_seq`, `fpg_gpu`,
`tests`; `-O3`; `CMAKE_CUDA_ARCHITECTURES native`; `-Wall -Wextra`), download
dos dados, leitor FIMI → CSR, escritor canônico, `CUDA_CHECK`, cinco datasets
minúsculos com saída esperada calculada à mão (`tests/data/`: exemplo de Han,
Pei e Yin; `small`; `edges` com duplicadas, prefixo e tamanho 1; `identical`;
`singletons`).

Em aberto: nada.

## Fase 1 — concluída

Feito: `src/seq/` com contagem (1.1), tabela de ranks com desempate por id
crescente (1.2), pré-processamento (1.3), FP-tree clássica (1.4), mineração
recursiva com atalho de caminho único (1.5), saída canônica (1.6), timers (1.7)
e dump textual da árvore (`--dump-tree`, 1.9).

Decisões:
- Nós guardados em vetores com índices (equivalente a ponteiros). Filhos numa
  lista de irmãos, mas a busca de filho usa uma tabela hash (pai, item) aberta,
  para não varrer listas longas na raiz (kosarak tem 41 k itens).
- As árvores condicionais mantêm a ordem global de ranks (não reordenam por
  frequência condicional), igual ao que a GPU fará na Fase 4.
- Transações que ficam vazias após a filtragem são descartadas.
- `mine_extensions` minera a partir de um sufixo usando a base projetada; servirá
  para as tarefas de estouro de memória da GPU (Fase 4.8).
- `scripts/canon.py` normaliza a saída do Borgelt e descarta o conjunto vazio,
  que ele emite e que não faz parte da saída deste projeto.

Validação (1.8): 5 datasets minúsculos idênticos à saída feita à mão; 12 casos
idênticos ao `fpgrowth` 6.21 de Christian Borgelt (`scripts/check_reference.sh`):
chess 0,9/0,8/0,7/0,6; mushroom 0,3/0,2/0,1/0,05; retail 0,01/0,005;
T10I4D100K 0,01/0,005.

Tempo por etapa do sequencial (ms, uma execução):

| Dataset | minsup | leitura | contagem | pré-proc. | construção | mineração | escrita | total | nós | itemsets |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,7 | 1,3 | 0,1 | 0,5 | 0,6 | 11,5 | 23,1 | 37,0 | 2.168 | 48.731 |
| chess | 0,5 | 1,3 | 0,1 | 1,0 | 1,3 | 280,6 | 664,6 | 948,9 | 15.653 | 1.272.932 |
| mushroom | 0,1 | 1,4 | 0,1 | 1,0 | 1,7 | 46,7 | 273,8 | 324,7 | 14.322 | 574.431 |
| mushroom | 0,05 | 1,3 | 0,1 | 1,5 | 2,3 | 243,4 | 2.034,6 | 2.283,2 | 22.292 | 3.755.511 |
| accidents | 0,6 | 84,0 | 4,5 | 52,6 | 32,2 | 3,2 | 0,8 | 177,3 | 41.554 | 2.074 |
| accidents | 0,3 | 84,0 | 4,5 | 74,8 | 98,5 | 144,7 | 55,7 | 462,2 | 528.018 | 149.545 |
| T10I4D100K | 0,01 | 9,1 | 0,4 | 7,8 | 28,2 | 21,9 | 0,5 | 67,9 | 515.122 | 385 |
| T10I4D100K | 0,001 | 8,6 | 0,4 | 8,0 | 49,6 | 68,8 | 7,0 | 142,4 | 711.002 | 27.532 |
| retail | 0,01 | 9,9 | 0,4 | 3,3 | 2,4 | 0,8 | 0,4 | 17,2 | 31.035 | 159 |
| retail | 0,001 | 9,5 | 0,4 | 6,8 | 23,8 | 31,6 | 1,7 | 73,7 | 433.381 | 7.589 |
| kosarak | 0,01 | 155,5 | 4,1 | 35,4 | 33,4 | 18,7 | 0,2 | 247,2 | 294.539 | 383 |
| kosarak | 0,001 | 152,9 | 4,2 | 65,4 | 300,6 | 1.114,4 | 446,6 | 2.084,1 | 2.898.483 | 759.400 |

Onde está o tempo: nos densos (chess, mushroom) a mineração e a escrita
(formatar e ordenar milhões de linhas) dominam; a construção é desprezível.
Nos esparsos e grandes (kosarak, T10I4D100K, retail, accidents) a leitura, o
pré-processamento e a construção somam metade ou mais do tempo em suportes
altos, e a mineração passa a dominar só em suportes baixos.

Em aberto: os suportes sugeridos para a Fase 6 deixam o sequencial abaixo de 1 s
em quase todos os casos; será preciso descer os suportes (ver Fase 6).

## Fase 2 — concluída

Feito: `src/gpu/preprocess.cu` com transferência H2D (2.1), contagem v1 com
`atomicAdd` global (2.2), contagem v2 com histograma por bloco em memória
compartilhada (2.3), tabela de ranks com `thrust::sort` e o mesmo desempate
da CPU (2.4), kernel de filtragem/remapeamento (2.5), compactação com
`exclusive_scan` + `cub::DeviceSegmentedReduce::Sum` + `copy_if` dos tamanhos
não nulos (2.6), `cub::DeviceSegmentedSort::SortKeys` por transação (2.7) e
modo `--debug` que compara com o sequencial (2.8).

Decisões:
- v2 usa histogramas de 12 K contadores (48 KB de shared). Quando os ids não
  cabem, `gridDim.y` particiona os ids em faixas e cada bloco só conta a sua
  faixa (retail usa 2 faixas, kosarak 4). Cada faixa relê a base inteira, o que
  ainda é muito mais barato que a contenção da v1.
- v2 lança no máximo 4 blocos por SM: cada bloco varre muitos itens e amortiza
  zerar/descarregar o histograma.
- O contexto CUDA é inicializado (`cudaFree(0)`) antes de qualquer medição.

Validação: suportes, tabela de ranks e CSR pré-processado idênticos ao
sequencial nas duas versões de contagem, nos 6 datasets (chess 0,5; mushroom
0,05; retail 0,001 e 0,00001 — todos os 16.470 itens frequentes; T10I4D100K
0,001; kosarak 0,001 e 0,0005; accidents 0,3) e nos 5 datasets minúsculos.

Contagem v1 × v2 (2.9), média de 50 execuções, ms, incluindo alocação e zeragem
do vetor de suporte:

| Dataset | v1 | v2 | v1/v2 |
| --- | ---: | ---: | ---: |
| chess | 0,027 | 0,013 | 2,1× |
| mushroom | 0,045 | 0,013 | 3,4× |
| retail | 0,094 | 0,024 | 3,9× |
| T10I4D100K | 0,181 | 0,017 | 10,9× |
| kosarak | 1,155 | 0,183 | 6,3× |
| accidents | 1,906 | 0,036 | 53× |

A contenção da v1 cresce com a concentração de ocorrências em poucos ids:
accidents (34 itens por transação em 468 ids, alguns em quase todas as
transações) é o pior caso. chess tem a mesma característica, mas é pequeno
demais (118 k ocorrências) para saturar. A v2 é o padrão (`--count=v2`).

Tempos da GPU (ms): H2D 1–3,3; contagem 0,02–0,2; pré-processamento 0,7–2,9
(kosarak). No sequencial o pré-processamento custava 1–75 ms.

Em aberto: nada.

## Fase 3 — concluída

Feito: `src/gpu/build_tree.cu` + `src/gpu/tree_core.cuh`. Ordenação lexicográfica
com `thrust::sort` e comparador sobre segmentos do CSR, reescrita do CSR (3.1);
LCP (3.2); `exclusive_scan` dos nós novos (3.3); item/profundidade/caminho
criador (3.4); sparse table de mínimos em log n passos + busca binária para
pais (previous smaller value, 3.5) e contadores (next smaller or equal, 3.6,
generalizado para pesos com W = scan dos pesos, já cobrindo a 4.1);
verificação cruzada com `sort_by_key` + `reduce_by_key` (3.7); cabeçalho com
`stable_sort_by_key` + `lower_bound` + `reduce_by_key` (3.8); validação no
`--debug` e no alvo `tests` (3.9); medição (3.10, `scripts/bench_build.py`).

Decisões:
- As funções de dispositivo recebem `(tid, nthreads)` para servirem tanto a uma
  grade inteira quanto a um único bloco (Fase 4).
- Os contadores usam `node_tx[v]` (caminho que criou o nó): um kernel por nó em
  vez de um por transação, o que equilibra melhor a carga em kosarak
  (transações de até 2.497 itens).
- A sparse table virou uma subetapa própria (`construcao_sparse`) para que o
  custo de pais e contadores apareça separado do custo da tabela.
- O pico de memória é estimado amostrando `cudaMemGetInfo` ao fim de cada
  subetapa; não captura temporários internos do Thrust e tem granularidade de
  2 MB (por isso aparece 0 MB nos datasets pequenos).
- A versão LSD da ordenação (opcional em 3.1) não foi feita: o comparador não
  ficou lento demais (≤ 8,7 ms) e a LSD exigiria 2.497 passes em kosarak.
- Os benchmarks rodam dentro de `systemd-run --user --scope -p MemoryMax=20G`:
  numa primeira tentativa o sequencial minerando kosarak 0,0001 esgotou a RAM e
  foi morto. Com o cgroup, um estouro mata só o nosso processo e não aciona o
  OOM killer global contra processos de outros usuários.
- `--no-mine` em ambos os binários para medir só até a construção.

Validação: árvore idêntica à sequencial (formato textual, número de nós,
contadores 3.6 = 3.7, suporte e offsets do cabeçalho) em 19 configurações —
chess 0,8/0,6/0,5/0,3; mushroom 0,2/0,05/0,01; accidents 0,6/0,3/0,1;
T10I4D100K 0,01/0,001/0,0001; retail 0,01/0,001/0,00001; kosarak
0,01/0,001/0,0001. O alvo `tests` (339 verificações, 0 falhas) cobre os casos de
borda pedidos (duplicadas, prefixo da seguinte, tamanho 1, todas iguais, uma
transação, transações vazias, muitos irmãos na raiz), 30 bases aleatórias e 20
árvores ponderadas.

Tempos (mediana de 5, ms) — `results/build.csv`:

| Dataset | minsup | nós | seq | GPU | speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | mem. GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 15.653 | 1,05 | 2,74 | 0,4× | 2,20 | 0,03 | 0,03 | 0,06 | 0,04 | 0,02 | 0,02 | 0,33 | <2 MB |
| mushroom | 0,05 | 22.292 | 2,27 | 3,73 | 0,6× | 3,23 | 0,03 | 0,03 | 0,06 | 0,05 | 0,02 | 0,02 | 0,33 | <2 MB |
| accidents | 0,1 | 2.869.852 | 394,5 | 11,13 | 35,4× | 8,69 | 0,22 | 0,03 | 0,51 | 0,16 | 0,07 | 0,06 | 1,40 | 126 MB |
| T10I4D100K | 0,0001 | 714.718 | 50,5 | 3,34 | 15,1× | 1,99 | 0,04 | 0,03 | 0,34 | 0,11 | 0,03 | 0,03 | 0,77 | 40 MB |
| retail | 0,0001 | 653.217 | 45,7 | 2,56 | 17,8× | 1,24 | 0,04 | 0,03 | 0,33 | 0,11 | 0,03 | 0,03 | 0,75 | 38 MB |
| kosarak | 0,0001 | 4.581.576 | 549,3 | 10,17 | 54,0× | 6,38 | 0,18 | 0,04 | 1,05 | 0,26 | 0,17 | 0,19 | 1,90 | 228 MB |

A ordenação lexicográfica domina em todos os casos (60–90 % da construção),
como previsto; o segundo maior custo é o cabeçalho (outra ordenação). Pais e
contadores via sparse table custam < 0,2 ms mesmo com 4,6 M nós. Nos datasets
minúsculos a GPU perde porque o custo fixo (~2,5 ms, dominado pelas alocações
e lançamentos do merge sort do Thrust) supera a construção sequencial inteira.

Em aberto: um alocador com cache para os temporários do Thrust reduziria o custo
fixo nos datasets pequenos (não feito).

## Fase 4 — concluída

Feito: `src/gpu/mine.cu`, kernel `mine_static_kernel` (um bloco de 256 threads
por item frequente da árvore raiz). Extração da base por bloco com scan das
profundidades (4.2); histograma ponderado, filtro e compactação (4.3);
construção condicional em nível de bloco reaproveitando `tree_core.cuh` com
`(threadIdx, blockDim)` (4.4); atalho de caminho único (4.5); laço com pilha
explícita (4.6); saída em duas passadas (4.7); lista de estouro (4.8);
instrumentação por bloco com `clock64` (4.9, `--block-stats`); validação (4.10).

Decisões:
- **Pais e contadores na árvore condicional** usam a mesma sparse table da
  Fase 3, construída em nível de bloco (log n passos com `__syncthreads`), em
  vez da varredura com pilha por uma thread. Ficou paralelo e reaproveita código
  já validado; não vira gargalo.
- **Ordenação lexicográfica em bloco**: merge sort de índices em que cada
  elemento acha sua posição na intercalação por busca binária na outra metade
  (estável). Evita `cub::BlockMergeSort`, que exige tamanho fixo por bloco.
- **Arena com duas pontas** por bloco: por baixo a pilha de quadros, o sufixo e
  as árvores condicionais (LIFO, liberadas ao desempilhar); por cima os
  temporários da construção (liberados ao fim de cada construção). Todas as
  threads mantêm cópias idênticas dos ponteiros da arena, já que fazem a mesma
  sequência de alocações.
- **Ocupação limitada a 2 blocos/SM** (256 blocos residentes) com 40 KB de
  memória compartilhada dinâmica por bloco. Ela guarda o histograma condicional
  (até 10.240 itens; acima disso vai para a arena) e garante arenas grandes:
  até 35 % da memória livre (máx. 6 GB) / 256 ≈ 24 MB por bloco. Um bloco pega
  uma arena livre por `atomicCAS` num vetor de travas; como no máximo 256 blocos
  ficam residentes, sempre há uma livre.
- **Estouro (4.8)**: o bloco registra o sufixo X = S ∪ {y} e segue. O host
  projeta a base `{t ∩ [0, min X) : t ⊇ X}` direto na GPU (as transações estão
  em ranks crescentes, então os itens < min X são um prefixo de cada uma), monta
  a árvore com `build_tree` da Fase 3 e relança a mineração com prefixo X. Não
  foi preciso cair no sequencial.
- **Saída**: `out_items`, `out_start` (int64), `out_len`, `out_sup`; a passada 1
  conta por raiz (64 bits), o que permite fazer a passada 2 em lotes de raízes
  cuja saída cabe em 256 M itens (plano B da tabela de contingências). Combinações
  de caminho único são contadas analiticamente: 2^L − 1 conjuntos e
  (2^L − 1)·|S| + L·2^(L−1) itens; na escrita, cada thread acha sua posição
  pela contagem de bits 1 dos inteiros menores que sua máscara.

Validação: idêntica ao sequencial em chess 0,8/0,7/0,6; mushroom 0,2/0,1;
retail 0,01/0,002; T10I4D100K 0,01/0,002; kosarak 0,01/0,002; accidents
0,6/0,4 (`scripts/validate_gpu.sh`). Com arenas reduzidas (`--arena-kb 512` e
`64`) para forçar o caminho de estouro, a saída continua idêntica (kosarak
0,002: 470 tarefas estouradas; T10I4D100K 0,002: 697; retail 0,002: 475).
`tests`: 535 verificações, 0 falhas.

Primeiras medidas (ms, uma execução, mineração = passada 1 + passada 2):

| Dataset | minsup | seq | GPU estática | passada 1 | máx/média por bloco |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,6 | 57 | 246 | 119 | 6,0 |
| chess | 0,5 | 228 | 876 | 409 | 5,4 |
| mushroom | 0,05 | 248 | 237 | 109 | 10,7 |
| accidents | 0,3 | 144 | 183 | 87 | 3,4 |
| T10I4D100K | 0,001 | 68 | 4,0 | 1,9 | 7,4 |
| retail | 0,001 | 32 | 1,2 | 0,6 | 6,0 |
| kosarak | 0,001 | 1.119 | 1.008 | 486 | 131,9 |

Leitura: nos esparsos com muitos itens (T10I4D100K, retail) a estática já é
17–27× mais rápida que o sequencial. Nos densos ela perde: chess tem só 37
itens frequentes, ou seja, 37 blocos numa GPU com 128 SMs, e cada bloco
processa milhares de árvores condicionais em série. Em kosarak um único bloco
(~550 ms) define o tempo do kernel: máx/média = 132. A saída em duas passadas
dobra o custo da mineração por construção. Histograma em
`results/blocks_static_kosarak.png`.

Em aberto: a estática é limitada pela posse fixa item → bloco (esperado; é o
que a Fase 5 ataca).

## Fase 5 — concluída

Feito (no mesmo `src/gpu/mine.cu`, kernel `mine_dynamic_kernel`): fila global
circular de descritores com `head`/`tail` atômicos e capacidade configurável
(`--queue`, 5.1); blocos persistentes em número igual ao máximo residente
(`cudaOccupancyMaxActiveBlocksPerMultiprocessor` × SMs = 2 × 128, 5.2); árvores
condicionais viram tarefas (5.3); limiar `--grain` sobre o número de itens da
base condicional filtrada (5.4); contador global de pendentes com
`__threadfence` antes de publicar (5.5); fila cheia ou pool esgotado →
processamento local em profundidade (5.6); duas passadas, estouro e
instrumentação reaproveitados (5.7); validação (5.8).

Decisões:
- **Fila MPMC sem travas**: além de `head`/`tail`, cada posição tem um número
  de sequência (posição + 1 quando publicada, 0 quando livre). O produtor
  reserva a posição com `atomicCAS` em `tail`, espera a posição ser liberada
  pelo consumidor anterior, escreve, faz `__threadfence` e publica; o consumidor
  reserva com `atomicCAS` em `head` e espera a publicação. As esperas são
  limitadas porque todos os blocos estão residentes (kernel persistente).
- **Terminação**: `pending` é incrementado antes de publicar uma tarefa e
  decrementado quando a tarefa e toda a sua subárvore local terminam; um bloco
  só sai com a fila vazia e `pending == 0`.
- **Pool global** por bump atômico (até 15 % da memória livre, máx. 3 GB) para
  as árvores enfileiradas; nunca é liberado durante um kernel. Se acabar, os
  filhos são processados localmente.
- As tarefas iniciais (uma por item raiz) são escritas na fila pelo host.
- Como o destino de cada filho (fila ou pilha local) depende do estado da fila,
  os estouros de arena podem variar entre as passadas; a passada 2 tem 12,5 % de
  folga no buffer e repete com o dobro se encher.
- **grain padrão = 64** (o plano sugeria 256): foi o melhor ou próximo do melhor
  em todos os datasets (tabela abaixo).

Validação: saída idêntica ao sequencial em 7 configurações × grain
0/256/4096 (21 casos); com fila de 4 posições (o host sobe para 2 × nº de
raízes), pool de 1 MB e arena de 512 KB (estouros); `tests` inclui grain
0/64/∞. **Estresse: 420 execuções (7 configurações × 3 grains × 20), nenhum
deadlock nem diferença** (`results/stress_dynamic.txt`).

Mineração (ms, uma execução) e razão máx/média do tempo ocupado por bloco:

| Dataset | minsup | estática | din. g=0 | din. g=64 | din. g=256 | din. g=1024 | din. g=4096 | máx/média est. | máx/média din. g=64 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 884,5 | 51,1 | **27,8** | 75,7 | 589,3 | 902,6 | 5,4 | 1,09 |
| mushroom | 0,05 | 236,9 | **8,1** | 19,8 | 69,9 | 99,1 | 184,5 | 10,7 | 2,90 |
| accidents | 0,3 | 182,6 | 81,8 | **80,8** | 82,1 | 84,4 | 91,4 | 3,4 | 9,94 |
| T10I4D100K | 0,001 | 4,0 | 2,9 | **2,6** | 4,8 | 4,7 | 4,1 | 7,6 | 1,43 |
| retail | 0,001 | **1,2** | 1,4 | 1,5 | 1,4 | 1,3 | 1,2 | 6,2 | 1,64 |
| kosarak | 0,001 | 990,7 | 48,0 | **40,4** | 43,0 | 373,0 | 1.007,5 | 131,6 | 1,01 |

Leitura: a dinâmica resolve o desbalanceamento (kosarak: máx/média 132 → 1,01,
mineração 25× mais rápida; chess 32×). Grains grandes reduzem o número de
tarefas na fila e devolvem o comportamento da estática. Em accidents a razão
continua ~10 porque as primeiras árvores condicionais têm bases enormes (340 k
transações): a construção de uma árvore é indivisível entre blocos, e um bloco
sozinho leva ~80 ms nela. Em retail não há o que ganhar: a mineração já leva 1 ms.

Em aberto: dividir a construção das árvores condicionais muito grandes entre
vários blocos (ou mandá-las para a rotina de grade inteira da Fase 3) atacaria
o caso accidents.

## Fase 6 — concluída

Feito: `scripts/bench.py` (main/grain/blocks; 6.1, 6.2, 6.4, 6.5), `scripts/plots.py`
(5 gráficos + `results/tables.md`, 6.8), `results/RESULTS.md` (6.9) e
`scripts/run_all.sh`. 360 medidas (6 datasets × 4 suportes × 3 implementações
× 5) mais 180 do experimento de grain, **todas válidas** (hash da saída igual
ao do sequencial).

Decisões:
- Suportes finais: chess 0,5–0,35; mushroom 0,05–0,01; accidents 0,3–0,1;
  T10I4D100K e retail 0,0002–0,00003; kosarak 0,002–0,00085. O sequencial vai de
  0,17 s a 80 s. Abaixo disso (ex.: kosarak 0,0006) a saída não cabe nos 20 GB
  de RAM por processo que adotamos na máquina compartilhada.
- **Correção (registrada depois):** uma versão anterior desta nota dizia que a
  escrita canônica passou a usar um buffer único + offsets (`write_canonical`).
  Essa mudança foi desenhada mas **nunca aplicada**: o comando que a continha
  foi bloqueado por uma checagem de segurança e só o build foi reexecutado.
  Todos os benchmarks usaram a escrita original (`to_canonical_lines` +
  `write_lines`), que coube no limite de 20 GB (pico de 13,8 GB em mushroom
  0,01, 90,7 M itemsets). O buffer único fica como melhoria futura.
- Saídas temporárias em `results/tmp/` (disco), não em `/tmp`, que é tmpfs e
  consumiria RAM compartilhada.
- O benchmark escolhe uma GPU com < 10 % de uso e < 2 GB ocupados; se as duas
  estiverem ocupadas por outros, espera 60 s e tenta de novo. Isso aconteceu
  durante a execução e o script esperou, sem interferir.
- A etapa `transferencia_d2h` inclui a montagem do CSR de itemsets no host
  (registrado nas tabelas).

Resultados principais (detalhes em `results/RESULTS.md`):
- Construção: 11–37× sobre o sequencial nas árvores grandes; 34–170× sem a
  ordenação lexicográfica, que ocupa 43–86 % do tempo. Perde (0,4–0,9×) nas
  árvores de ~20 k nós (chess, mushroom).
- Mineração: dinâmica 1,8–43× sobre o sequencial e 1,1–32× sobre a estática;
  a estática perde do sequencial em 13 das 24 configurações.
- Balanceamento: máx/média 3,4–1.644 na estática contra 1,0–2,3 na dinâmica em
  19/24 configurações.
- grain ótimo entre 16 e 64; ≥ 1024 devolve o comportamento da estática.
- Ponta a ponta: núcleo 3,4–39× mais rápido; o total é dominado pela escrita
  canônica (CPU) quando há dezenas de milhões de itemsets.

Limitações conhecidas: escrita canônica sequencial; reserva fixa e grande de
arenas (pico de 6–13,5 GB na GPU durante a mineração); construção de árvores
condicionais gigantes num único bloco (accidents); custo fixo do Thrust nas
árvores pequenas.

## Checklist de entrega

- [x] `fpg_seq` e `fpg_gpu` compilam a partir de um clone limpo com os comandos do README, sem warnings.
- [x] `tests` passa (535 verificações), incluindo os casos de borda da Fase 3.
      No teste do clone limpo apareceu um bug: o `.gitignore` (`data/`) também
      ignorava `tests/data/`. Corrigido para `/data/`.
- [x] `scripts/run_all.sh` reproduz todos os resultados.
- [x] `results/RESULTS.md` contém gráficos e interpretação.
- [x] `NOTES.md` registra o hardware, as decisões e as limitações conhecidas.

## Depois da Fase 6 — suportes padrão, correção da mineração e organização

Em ordem cronológica:

1. **Contadores de hardware indisponíveis.** O Nsight Compute não pôde ser usado (contadores exigem administrador) e o
   Nsight Systems da máquina está sem o importador; os limites de hardware
   vieram de um microbenchmark próprio (`tests/microbench.cu`).
2. **GPU fixa.** As duas RTX 4090 estão em links PCIe x16 e x4, e a escolha
   automática da GPU livre fazia as transferências variarem. Todas as medições
   passaram a usar a placa `00000000:01:00.0` (x16), via `FPG_GPU_BUS`. A
   espera por GPU livre passou a olhar processos de outros usuários, e não a
   utilização média (que mostrava a nossa própria execução anterior).
3. **Suportes padrão como conjunto principal.** Os suportes mais usados na
   literatura FIMI (a tabela do plano) estão em `results/`; os reduzidos ficam
   como experimento complementar (`FPG_SET=low`, `results/low_support/`).
   Com os suportes padrão a maior parte das configurações é pequena, e custos
   fixos da GPU passam a importar.
4. **Correção: preparação da mineração fora do cronômetro.** As arenas (até
   6 GB) e o pool (até 3 GB) eram reservados com `device_vector::resize`, que
   zera a memória, num trecho que nenhuma etapa media: 18–34 ms por execução
   da dinâmica que não apareciam no CSV. Agora a memória é reservada com
   `cudaMalloc` sem inicialização (é sempre escrita antes de ser lida), e a
   preparação aparece como `mineracao_preparacao` (7–14 ms, só alocação).
   Medições anteriores ficaram em `results/pre_fix/`.
5. **Relatório por fase gerado por script** (`scripts/relatorio_fases.py`),
   com antes/depois da correção: `reports/relatorio_fases_suporte_padrao.md`.
6. **Baselines em GPU:** Apriori (estilo GPApriori) validado; Eclat (estilo
   Frontier Expansion) com bug conhecido. Os testes do Eclat só rodam com
   `./build/tests --with-eclat`.
7. **Organização para publicação:** `results/RESULTS.md` foi substituído por
   `results/tables.md` e pelos relatórios gerados; `run_all.sh` ganhou etapas
   (`STEPS`) e conjuntos (`FPG_SET`); `TODO.md`, `TUTORIAL.md`,
   `requirements.txt` e `docs/plano_original.md` foram criados. A rodada do
   conjunto reduzido com a correção foi interrompida e seus resultados
   apagados; refazer é o TODO 1.1.

Pendências: [TODO.md](TODO.md).

## Comparação com Apriori/Eclat e otimizações de custo fixo

1. **Eclat em GPU corrigido.** O índice do parceiro (`next_j`) não era
   reiniciado ao passar ao próximo membro da classe, então só o primeiro membro
   gerava candidatos. Acrescentado o modo `--dfs` (profundidade pura), que tem
   limite de memória garantido (n(n+1)/2 + n + 2 posições); o limite que eu
   tinha anotado antes só vale nesse modo, não no lote do Frontier Expansion.
2. **Baselines no benchmark** (`gpu_apriori`, `gpu_eclat`), com timeout por
   execução (`FPG_TIMEOUT`, aplicado com `timeout --signal=KILL` dentro do
   cgroup) e coluna `status` em `runs.csv`.
3. **Custos fixos da GPU**, que faziam o FP-Growth perder nas configurações
   pequenas dos suportes padrão:
   - arenas e pool dimensionados pela necessidade estimada (soma das
     profundidades dos nós de cada item raiz), em vez de 6–9 GB fixos;
   - passada única otimista na mineração (os contadores continuam somando
     depois que o buffer enche, então uma tentativa que estoura dá o tamanho
     exato para a retentativa);
   - memory pool do CUDA (`cudaMallocAsync`, limiar de liberação máximo) para
     todos os vetores (`dvec`) e temporários do Thrust (`exec()`);
   - ordenação lexicográfica de bloco para até 16 K transações;
   - `CUDA_MODULE_LOADING=EAGER` e a etapa `inicializacao_gpu` (contexto +
     kernels + pool, ~150–180 ms, medida e fora do total). O carregamento
     preguiçoso punha ~3 ms instáveis dentro das etapas.
4. **Saída:** `write_canonical` (buffer único, sem snprintf, chave de 8 bytes;
   saída idêntica, 1,5–2× mais rápida) nos três binários; a saída da GPU é
   compactada no dispositivo e copiada direto para o `ItemsetList`.
5. **Resultado negativo:** mandar as raízes gigantes de accidents para a
   rotina de grade inteira (`--split-min`) ficou 1,5–2× mais lento, porque
   essas construções já rodam em paralelo, uma por bloco. Desligado por padrão.
6. **Estresse** refeito com a versão atual: 420/420. Rodou na GPU x4, que só
   é usada para corretude; tempos são sempre medidos na x16.
7. **Lição de processo:** recompilar `build/` com um benchmark rodando troca o
   binário no meio da medição. Mudanças de código vão para `build-dev/` e só
   são instaladas em `build/` entre benchmarks.

Resultado (suportes padrão, versão atual): núcleo 8,6× e ponta a ponta 2,1× em
média geométrica sobre o sequencial; o FP-Growth dinâmico é o mais rápido no
núcleo em 22 de 24 configurações (contra sequencial, Apriori e Eclat em GPU).
Detalhes em `reports/relatorio_fases_suporte_padrao.md`.

## 2026-10-28 — Regressão de arena no retail (TODO 1.5)

- **Motivação:** a rodada do conjunto reduzido (TODO 1.1) mostrou a mineração
  da GPU até 30× mais lenta que a do sequencial no retail (0,0002 a 0,00003),
  com 5–13 mil estouros de arena por execução. Antes do dimensionamento das
  arenas pela necessidade (`results/pre_fix/raw_low.csv`), retail 0,0002
  minerava em 5,6 ms; agora, em 2.958 ms.
- **Diagnóstico:** com `--arena-kb`, 512 KB dava os mesmos 5.159 estouros,
  768 KB dava 1.730 e 1 MB, zero (5,1 ms). A pilha de quadros e o sufixo, no
  fundo da arena, eram reservados para `n_items + 1` níveis: com 6.686 itens
  frequentes e ~90 bytes por quadro, ~600 KB. A arena era
  `max(min(limite, 2·necessidade), pilha + 16 KB)`, ou seja, a pilha mais 16 KB
  de área de trabalho. Nos outros datasets `n_items` é pequeno (≤ ~2 mil no
  kosarak) e o problema não aparecia.
- **Hipótese:** um sufixo nunca é mais longo que o caminho mais longo da
  árvore, então a pilha cabe em dezenas de quadros; com a pilha somada (e não
  comparada) à área de trabalho, os estouros somem e retail volta a ~5 ms.
- **O que foi feito (`mine.cu`):** `max_path_` = maior profundidade da árvore
  global + 1 (`thrust::reduce` sobre `depth`); `cx.max_depth =
  min(prefix_len + n_items, max_path_) + 1`; arena = `min(limite, pilha +
  2·necessidade)`. Vale também para as projeções de tarefas que estouram:
  prefixo + caminho projetado cabem numa transação original.
- **Corretude:** suíte 596/596, com um teste novo (seção 5: bases sintéticas com
  ~12 mil itens frequentes; com o código antigo, 8,5–12 mil estouros e 6 falhas);
  `validate_gpu.sh` estático e dinâmico em 8
  configurações (inclusive retail 0,0002 e 0,00005); caminho de estouro
  forçado (`--arena-kb 512`, 467 estouros em kosarak 0,002) correto; estresse
  em `results/stress_dynamic.txt`.
- **Efeito medido** (`compare_runs.py`, antes em `results/pre_arena/`): no
  conjunto padrão, neutro (razões 0,99–1,01×, sem estouros antes nem depois).
  No reduzido, mineração dinâmica somada de 24,3 s para 3,0 s; retail 0,0002
  599× mais rápido (2.958 → 4,9 ms), 0,00003 20× (8.805 → 439 ms); total do
  retail 0,0002 de 4.788 para 23 ms. A mineração dinâmica passou a ganhar da
  CPU nas 24 configurações do reduzido (antes perdia nas 4 do retail).
- **Deriva entre rodadas:** fora do retail, o "depois" saiu ~5–10% mais rápido
  também na escrita, que é código de CPU e não mudou. Repetindo o sequencial
  (também sem mudança), kosarak 0,00085 minerou 16% mais devagar que na rodada
  guardada e accidents 0,1 igual. A máquina é compartilhada e a rodada
  anterior coincidiu com compilações e testes meus. Conclusão: diferenças de
  até ~15% entre rodadas diferentes não são efeito; ver o protocolo revisto
  em `docs/plano_proximos_passos.md` (0.1).
- **Lição:** a estimativa de memória precisa considerar tudo o que fica na
  arena ao mesmo tempo. O teste de estouro forçado (arena pequena) verificava a
  corretude do caminho de estouro, mas não que a arena automática bastasse;
  falta um teste que falhe quando a arena automática estoura numa base conhecida.

## 2026-10-28 — Etapa 1: Borgelt e OpenMP (resultado preliminar)

Rodada única com `cpu_borgelt`, `cpu_omp`, `gpu_static` e `gpu_dynamic` (o
sequencial e os baselines de GPU são de rodadas anteriores; a rodada
consolidada, com tudo junto, fica para depois da etapa 2.1).

- **OpenMP** (24 threads): núcleo 1,5× (padrão) e 3,4× (reduzido) mais rápido
  que o sequencial em média geométrica. Escala até ~12 threads (núcleos
  físicos) e cai com 24 (SMT) na maioria dos datasets: chess 0,45 3,7× com 12
  e 3,4× com 24; accidents 0,2 7,5× e 7,8×. A GPU dinâmica fica 5,6× (padrão)
  e 4,8× (reduzido) à frente do OpenMP no núcleo.
- **Borgelt**: no tempo total, a GPU dinâmica é 1,5× mais rápida no padrão, mas
  0,7× (mais lenta) no reduzido, perdendo em 13 de 24 configurações e por até
  16× (mushroom 0,01: Borgelt 1,8 s; GPU 29 s, dos quais 25,6 s de escrita).
- **Por quê:** a escrita. A nossa escrita produz a forma canônica (itens por
  id, linhas ordenadas por bytes) e ordena dezenas de milhões de linhas; o
  Borgelt escreve na ordem da busca, reaproveitando o texto do prefixo, sem
  ordenar. Na mineração a GPU ganha do Borgelt mesmo com a escrita dele
  incluída (mushroom 0,01: 231 ms de mineração contra 1.805 ms de mineração e
  escrita; chess 0,4: 134 contra 182 ms).
- **Consequências:** (1) a comparação justa do núcleo com o Borgelt é sem
  saída (etapa 2.1, `--no-output`); (2) a forma canônica é um requisito nosso
  de validação, não do problema: a etapa 3.2 deve escrever numa ordem qualquer
  (como o Borgelt) e deixar a forma canônica e o hash para a validação.

## 2026-10-28 — Etapa 2.1: modo só-mineração e o Borgelt

- **Resumo da saída** (`src/common/summary.hpp`): contagem, soma dos suportes e
  soma de um hash de 64 bits por itemset (ids originais combinados por soma,
  tamanho e suporte). Não depende da ordem dos itemsets nem dos itens, então
  cada thread/bloco acumula o seu e as somas se juntam no fim. Validado em 48
  configurações reais (sequencial, OpenMP, GPU estática e dinâmica idênticos ao
  resumo da saída canônica do sequencial) e na suíte (seção 6, 675 verificações).
- **Armadilha 1, Borgelt sem arquivo de saída:** não enumera os itemsets. Com a
  poda de extensões perfeitas, soma 2^k subconjuntos de uma vez (mushroom 0,01,
  90 M itemsets, em 13 ms). Não se compara com o nosso `--no-output`, que
  calcula o hash de cada itemset. O equivalente justo é escrever em
  `/dev/null` (`fpg_borgelt --no-output`): formata cada itemset, sem disco. O
  modo sem arquivo ficou como `--count-only` (`cpu_borgelt_contagem`).
- **Armadilha 2, conjunto vazio:** com arquivo de saída o Borgelt às vezes
  escreve o conjunto vazio (mushroom sim, kosarak não; `-m1` não muda). A
  contagem do modo `/dev/null` vem agora de uma execução sem arquivo, fora do
  tempo medido, com a diferença verificada (0 ou 1).
- **Referência quando o sequencial não termina:** a referência passa a ser o
  OpenMP (saída idêntica); o sequencial fica registrado como timeout, sem
  repetir. Em kosarak 0,0007 nem o OpenMP termina em 10 min.
- **kosarak 0,0007:** 6,7 bilhões de itemsets. A GPU dinâmica minera em 499 s
  (sem estouros); o sequencial levaria ~1,5 h por execução (extrapolado de
  0,0008). Fica fora do benchmark; 0,00075 (596 M itemsets) entra no lugar.
- **Achado: com saídas enormes, a mineração do Borgelt é mais rápida que a da
  GPU.** kosarak 0,00075: Borgelt em `/dev/null` 12,9 s, GPU dinâmica 48,8 s
  (~12 M itemsets/s). Quase todos os itemsets saem de caminhos únicos: a GPU
  gera cada combinação de um caminho de L itens refazendo O(L) trabalho por
  itemset (máscara de bits), enquanto o Borgelt percorre os subconjuntos em
  profundidade e reaproveita o prefixo, O(1) amortizado por itemset. Abre o
  TODO 2.12 (enumeração de caminhos únicos em O(1) amortizado).
- **Resultado final (rodada `no_output`, 8 configurações × 5 implementações, 5
  repetições, todas válidas; `reports/relatorio_so_mineracao.md`).** Núcleo da
  GPU dinâmica, média geométrica: 16× sobre o sequencial (8,2–46×), 3,0× sobre
  o OpenMP (1,8–8,0×, nunca mais lenta) e 3,0× sobre o Borgelt (0,3–13×, mais
  lenta só em kosarak 0,00075: 49,1 s contra 12,7 s). A GPU estática chega a
  579 s nessa configuração (um bloco carrega o item mais pesado). Sem a saída,
  a mineração da GPU cai pela metade ou mais em relação à mineração com saída
  (mushroom 0,01: 68 contra 230 ms), e D2H + escrita custavam 4–37 s.

## 2026-10-28 — Etapa 2.2: bases grandes

- **Bases:** webdocs (FIMI, 1,69 M transações, 5,3 M ids, 1,4 GB; só existe o
  `.gz` no espelho), T10I4D10M e T40I10D1M do gerador IBM Quest (versão de M.
  Zaki, commit fixo, baixado e compilado por `scripts/build_ibmgen.sh`; sem
  licença e com rotinas do Numerical Recipes, por isso fora do git; semente
  fixa, bytes idênticos a cada geração, tamanho médio 10,13 contra 10,10 do
  T10I4D100K do FIMI) e kosarak ×2, ×4 e ×8 (`scripts/replicate.py`).
- **Corretude:** `--debug` OK em todas as etapas nas bases novas; kosarak_x4 dá
  os mesmos 39.464 itemsets do kosarak com suportes ×4; 147 de 147
  combinações (implementação, configuração) válidas no benchmark.
- **Bug de desempenho achado: contagem v2 com muitos ids.** O histograma em
  memória compartilhada divide os ids em faixas de 12 k e cada faixa relê a
  base inteira: no webdocs são 432 releituras, 623 ms contra 12 ms do v1 (e
  195 ms do sequencial). Novo `--count=auto` (padrão): v2 com até 8 faixas, v1
  acima. Efeito medido (antes em `results/pre_count_auto/`): contagem 50× mais
  rápida no webdocs, núcleo da dinâmica 2,9× (0,2), 1,16× (0,1) e 1,07×
  (0,08); nenhuma outra base muda (todas têm menos de 98 k ids). Teste novo na
  seção 7 da suíte (687 verificações).
- **A hipótese do plano não se confirmou: o speedup não cresce com o tamanho.**
  No kosarak ×k cada etapa da GPU cresce ~linearmente, como no sequencial
  (pré-processamento ~30×, construção de 49–76× para 32–53×, núcleo ~30× em 0,002,
  quase plano de ×1 a ×8). A GPU já está em regime de banda no ×1; o custo
  fixo que sobra é pequeno. O total cai de 4,2× para 2,5× (0,002) porque a
  leitura (CPU, uma thread) cresce 8× e chega a 88–94 % do total da GPU.
  Detalhe importante: as réplicas têm a **mesma FP-tree** (contadores ×k), então
  a mineração e a escrita não mudam com k; a curva mede só leitura → construção.
  Consequência: a leitura (etapa 3.1) é o gargalo ponta a ponta nas bases grandes.
- **Speedups nas bases grandes (núcleo, GPU dinâmica):** 30× sobre o
  sequencial (9,4–123×, T10I4D10M 0,001 é o máximo), 9,6× sobre o OpenMP
  (nunca mais lenta), 6,2× sobre o Apriori em GPU e 9,4× sobre o Eclat em GPU.
- **Achado: no webdocs (e no T40I10D1M 0,005) o Apriori em GPU minera mais
  rápido.** webdocs 0,08: Apriori 3,1 s, FP-Growth dinâmica 11,5 s no núcleo,
  com 757 estouros de arena e desbalanceamento 17. Transações longas (média
  177) dão árvores condicionais grandes que estouram a arena e caem na
  projeção + construção de grade; o Apriori com bitsets verticais sobre ~100
  itens frequentes não sofre com isso. Abre o TODO 2.13.
- **Ferramentas:** `FPG_DATASETS` e `FPG_RESULTS_DIR` no `bench.py`/`gpuutil.py`
  para medir só o que uma mudança afeta; `scripts/relatorio_bases_grandes.py`
  gera `reports/relatorio_fases_bases_grandes.md` e
  `results/large/fig_escala_kosarak.png`.

## 2026-10-29 — Etapa 3.1: leitura paralela

- **Hipótese (antes de medir o ponta a ponta).** A leitura é 83–93 % do total
  da GPU dinâmica em kosarak 0,002–0,01, accidents 0,6–0,8, kosarak ×k 0,002 e
  webdocs 0,2. A leitura paralela vale para todas as nossas implementações
  (sequencial incluído), mas não para o Borgelt, que lê com o próprio código.
  Com a leitura 4–7,5× mais rápida nas bases grandes, o total da GPU nessas
  configurações deve cair várias vezes (kosarak ×8 0,002: 1,3 s → ~0,25 s), e
  a razão sequencial/GPU deve subir (2,5× → ~8× nesse caso), porque a leitura
  era o termo comum que achatava a razão. Teto de Amdahl (total do sequencial
  / (leitura + escrita)) antes da mudança: 1,3–12× no common e 2,6–102× no
  large; a GPU já passava do teto em chess 0,5, kosarak 0,001 e kosarak ×k
  0,00085, porque a escrita dela (ordenação na GPU) é mais rápida que a do
  sequencial.
- **Implementação** (`src/common/fimi.cpp`): `mmap` do arquivo; pedaços de
  pelo menos 1 MB, um por thread (24 por padrão, `FPG_READ_THREADS`); cada
  thread interpreta as linhas que *começam* no seu pedaço (uma linha maior que
  o pedaço fica inteira com a thread em que começa); junção em paralelo com
  prefix sum dos tamanhos. A versão anterior fica como `read_fimi_seq`
  (oráculo dos testes). `FPG_READ_PROFILE=1` imprime as fases.
- **O que limitava o ganho (perfil no webdocs, 24 threads):** com `pread` para
  um `std::vector<char>`, a interpretação caiu de 2.334 para 270 ms (8,7×), mas
  o buffer zerado (509 ms) e o `resize` do vetor final de 300 M itens (441 ms)
  eram seriais: zerar 1,2–1,4 GB e as faltas de página numa thread só. Três
  mudanças: `mmap` em vez de buffer (sem cópia e sem zerar); `Csr::items` com
  um alocador que não zera em `resize` (`ItemVec`, a primeira escrita é a da
  junção, em paralelo); e páginas enormes (`madvise(MADV_HUGEPAGE)`, THP em modo
  madvise na máquina) para vetores de 32 MB ou mais, o que cortou a junção de
  136 para 73 ms. Pedaço mínimo de 1 MB em vez de 4 MB: kosarak 33 → 18 ms
  (24 threads em vez de 7).
- **Leitura isolada** (`fpg_read --bench 5`, `results/micro/leitura_threads.csv`,
  sequencial antigo → 24 threads): webdocs 2.594 → 347 ms (7,5×), kosarak 133
  → 17,6 ms (7,6×), T40I10D1M 5,0×, accidents 4,5×, T10I4D10M 4,0×; as bases
  pequenas (< 8 MB) ganham 1,1–1,9×. Com 1 thread a versão nova já é 1,1–1,4×
  mais rápida que a antiga (sem zerar, sem cópia). Escala até ~8–12 threads; de
  12 para 24 (SMT) ainda ganha 10–30 % nas bases grandes.
- **Testes:** seção 8 da suíte (943 verificações): arquivo vazio, só linhas
  vazias, sem `\n` final, `\r\n`, espaços e tabs repetidos, item no limite de
  int32, duplicatas, linha de 5.000 itens maior que o pedaço, caractere
  inválido (no meio e no fim do arquivo) e item fora de int32 (mesmo erro),
  com 1, 2, 3, 7 e 24 threads e pedaços de 1 byte, 7 bytes e 4 MB; e
  `fpg_read --check` (CSR idêntico com 1, 2, 4, 12 e 24 threads) nas 12 bases.
- **Ponta a ponta (rodada nova dos conjuntos common e large, todas as
  implementações, 1575 execuções válidas; antes em `results/pre_read/`,
  comparação por `compare_runs.py` em `results/comparacao_leitura/`).**
  Leitura da GPU dinâmica: 6,4× mais rápida no large (média geométrica,
  4,2–7,6×, as 21 configurações acima do ruído) e 2,1× no common (1,1–7,3×;
  3 de 24 dentro do ruído, as das bases pequenas). Núcleo: 1,00× em todas as
  implementações (só ruído), como esperado. O Borgelt, que lê com o próprio
  código, ficou em 1,00× na leitura e no total: serve de controle da deriva
  entre as rodadas.
- **Efeito no total, contra a hipótese.** Confirmada: kosarak ×8 0,002 caiu de
  1.297 para 250 ms na GPU (previsto ~250) e a razão sequencial/GPU subiu de
  2,5× para 8,3× (previsto ~8×). Outros: webdocs 0,2 3.263 → 814 ms (2,6× →
  7,1× sobre o sequencial), kosarak 0,002 183 → 52 ms (4,2× → 12,1×),
  accidents 0,8 96 → 29 ms (1,4× → 2,3×). Total da GPU dinâmica, média
  geométrica: 1,91× mais rápido no large e 1,49× no common. As demais
  implementações também ganharam (sequencial 1,13× e 1,20×, OpenMP 1,25× e
  1,37×), porque a leitura é a mesma.
- **O que sobra.** Teto de Amdahl (total do sequencial / (leitura + escrita))
  passou de 1,3–12× para 1,3–24× no common e de 2,6–102× para 3,0–593× no
  large. A leitura ainda é 40–65 % do total da GPU onde a mineração é curta
  (kosarak ×k 0,002, webdocs 0,2, accidents 0,6–0,8, kosarak 0,005–0,01) e
  ~40–55 % em retail e T10I4D100K, onde quase não ganhou (4 MB: poucos
  pedaços e custo fixo de criar 24 threads; T10I4D100K 8,4 → 7,5 ms). Onde a
  saída é grande (chess, mushroom, kosarak ×k 0,00085) quem manda é a escrita:
  próximo passo, etapa 3.2. As rodadas de `results/low_support/` e
  `results/no_output/` não foram refeitas e continuam com a leitura antiga.

## 2026-10-29 — Etapa 3.2, passo 0: saída em qualquer ordem

- **O que é.** `--out-order any` (em `fpg_seq`, `fpg_omp`, `fpg_gpu` e nos
  baselines Apriori/Eclat; padrão continua `canonical`): as linhas saem na
  ordem da mineração, com os itens na ordem da busca, como o Borgelt escreve.
  No host, `write_any` formata e grava em blocos de 4 MB, sem ordenar. Na GPU
  (`MineOptions::out_text`), a chave de ordenação e o radix sort saem do
  caminho; a GPU formata as linhas (tamanho por itemset, scan, escrita: uma
  thread por itemset) e copia só o texto pronto, que o host grava com um
  `fwrite`. A formatação na GPU entra em `transferencia_d2h` (onde já ficavam a
  chave e a ordenação) e aparece também na subetapa
  `transferencia_d2h_formatacao`. Validação: `fpg_canon` converte para a forma
  canônica (byte a byte igual à do sequencial em 25 combinações de base e
  implementação) e o benchmark compara o resumo do arquivo
  (`fpg_canon --summary`, fora do tempo medido; `FPG_OUT_ORDER=any`).
- **Bug achado nos testes:** sem nenhum item frequente, `rank_to_id` fica vazio
  e `gpu::mine` recusava `no_output` (e agora `out_text`), embora não houvesse
  nada a traduzir: `fpg_gpu --no-output` abortava numa base sem itens
  frequentes. A verificação passou a exigir a tabela só quando há itens.
- **Armadilha de medição:** gravar por cima de um arquivo existente custa ~1 s
  a mais no `fclose` (ext4 com `auto_da_alloc` força a escrita dos dados quando
  um arquivo truncado é regravado): mushroom 0,05 com `--out-order any` deu
  1.170 ms de escrita sobre um arquivo antigo e 123–151 ms num arquivo novo. O
  `bench.py` apaga a saída depois de cada execução, então as rodadas não são
  afetadas, mas medições à mão precisam apagar o arquivo antes.
- **Hipótese (antes de medir).** Sequencial, só CPU, à mão: escrita de mushroom
  0,05 1.050 → ~130 ms (a ordenação era 680 ms), kosarak 0,001 281 → 32 ms,
  chess 0,5 343 → 155 ms. Na GPU dinâmica, a escrita é 85–89 % do total em
  chess 0,5 e mushroom 0,05 (243 de 286 ms; 771 de 864 ms); sem ordenar e sem
  formatar no host, sobra gravar o texto (~120 MB em mushroom 0,05, algumas
  dezenas de ms no cache de páginas). Esperado: escrita da GPU 5–15× mais
  rápida nessas configurações e o total da GPU perto do Borgelt (hoje a GPU
  perde ponta a ponta nas 8 configurações de chess e mushroom do conjunto
  padrão: 286 contra 45 ms em chess 0,5, 864 contra 83 ms em mushroom 0,05).
  Nas configurações pequenas (chess 0,8, mushroom 0,3: 7 ms contra 3–5 ms) a
  diferença é custo fixo e não deve mudar. No conjunto reduzido, mushroom 0,01
  (90 M itemsets) deve ir de ~26 s de escrita canônica para alguns segundos,
  agora limitado pela gravação de ~3 GB.
- **Resultado (rodadas com `FPG_OUT_ORDER=any` dos conjuntos common, low e
  large, mais uma rodada canônica do low com a leitura paralela para servir de
  "antes"; 2.310 execuções, todas válidas pelo resumo do arquivo;
  `results/any_order/`, `reports/relatorio_saida_qualquer_ordem.md`).**
  Escrita, média geométrica antes/depois: GPU dinâmica 21× (common), 42× (low)
  e 33× (large); sequencial e OpenMP 7–8×. Soma da escrita da GPU no low:
  56,3 → 1,1 s. A hipótese subestimou o ganho da GPU (previsto 5–15×): sem a
  ordenação, a escrita na GPU é só o `fwrite` do texto. Total da GPU dinâmica:
  5,6× no low, 1,8× no common, 1,75× no large; mushroom 0,01 30,2 → 1,2 s;
  chess 0,5 286 → 30 ms.
- **Contra o Borgelt (ponta a ponta):** a GPU perdia em 13 de 24
  configurações do low e agora não perde em nenhuma (razão Borgelt/GPU, média
  geométrica, 0,74× → 4,1×); no common, 8 → 6 de 24 (2,3× → 4,0×), e as 6 são
  chess 0,6–0,8 e mushroom 0,1–0,3, com 3–18 ms no Borgelt (custos fixos; chess
  0,6 é empate: 12,78 contra 12,76 ms); no large, 2 → 0 de 21 (9,2× → 16×).
  Como previsto, o Borgelt ficou em 1,00× nas três rodadas (controle).
- **Regressões aparentes** no total do sequencial e do OpenMP em retail e
  T10I4D100K (0,82–0,96×): a escrita melhorou nelas também; o que piorou foi a
  leitura (retail 3,9 → 8,3 ms no sequencial) e, no OpenMP, construção e
  mineração, que a mudança não toca. É deriva entre rodadas mais a leitura
  paralela instável nas bases de poucos MB (TODO 2.10).
- **O que sobra na saída da GPU:** a formatação na GPU é pequena (66 ms para
  90 M itemsets); o resto é a cópia para memória paginável (425 ms em
  mushroom 0,01, ~8 GB/s) e o `fwrite` para o cache de páginas (473 ms). A
  cópia é irregular abaixo de 32 MB: o buffer de texto não usa páginas enormes
  e o `cudaMemcpy` paga as faltas de página (kosarak 0,001, ~29 MB: 12 ms;
  kosarak 0,0009, maior: 5 ms). Alvo da etapa 3.3 (memória *pinned*, TODO 2.11).
- Rodada canônica nova do low: leitura da GPU dinâmica 2,2× mais rápida
  (antes em `results/pre_read/low_support/`, comparação em
  `results/comparacao_leitura/low_*.md`); `relatorio_fases_suporte_reduzido.md`
  regenerado.

## 2026-10-29 — Etapa 3.2, passos 1 e 2: ordem canônica na GPU e escrita paralela no host

- **Passo 1 (GPU).** Na saída canônica (`--out`, que passa `rank_to_id`), cada
  passada de escrita formata as linhas canônicas na GPU (ids em ordem
  crescente; mesmo tamanho de linha da saída em qualquer ordem) e guarda o
  pedaço na GPU. No fim da mineração, depois de liberar as arenas,
  `canonical_finish` junta os pedaços e ordena todas as linhas pela ordem de
  bytes: radix sort pelos 16 primeiros bytes e, para as linhas que ainda
  empatam com uma vizinha, rodadas com os 16 bytes seguintes, ordenando por
  (grupo de empate, chave); cada grupo ocupa posições contíguas, então o
  resultado volta às mesmas posições. Depois, junta as linhas em ordem e copia
  o texto pronto; o host só grava (intercalando com itemsets emitidos no host
  pelo `split_min`, se houver). Substitui a chave de 16 bytes + radix sort de
  antes, que só deixava a saída "quase em ordem" e ainda exigia a ordenação no
  host. Subetapa nova `transferencia_d2h_ordenacao` (dentro de
  `transferencia_d2h`). Sem `rank_to_id` (testes, ou sem `--out`), a saída
  continua em ranks e sem ordem.
- **Passo 2 (host, vale para sequencial, OpenMP, Apriori e Eclat).**
  `write_canonical` formata em T faixas (uma thread cada; `FPG_WRITE_THREADS`,
  padrão 24, no máximo uma por 16 k itemsets), ordena cada faixa e funde as
  faixas duas a duas em paralelo; `write_any` formata em paralelo em blocos de
  256 k itemsets por thread e grava em ordem.
- **Testes:** saída idêntica com 1, 2, 7 e 24 threads (`cmp`) em 5 bases;
  GPU canônica idêntica ao sequencial em 24 combinações (estática, dinâmica,
  arena de 32 KB com até 4.206 estouros, `split_min`); mushroom 0,01
  (90 M linhas, 3,2 GB, pico de 7 GB na GPU), webdocs 0,1 e T40I10D1M 0,0025
  ordenados (`LC_ALL=C sort -c`) e com o mesmo resumo do sequencial; suíte com
  1462 verificações (seção 9: canônica na GPU com e sem `split_min`, escrita
  paralela com 1, 3, 7 e 24 threads em 300 k itemsets).
- **Hipótese (antes de medir; tempos à mão indicativos, GPU x4 e CPU).** GPU,
  mushroom 0,05: escrita 771 ms → ~20 ms, mais ~28 ms de ordenação na GPU; a
  GPU canônica deve ficar perto da saída em qualquer ordem (diferença = a
  ordenação na GPU, ~0,8 s em mushroom 0,01 contra ~29 s de antes). Host, com
  24 threads: escrita 2,5–3× mais rápida (mushroom 0,05 1.037 → 389 ms, chess
  0,5 346 → 133 ms, kosarak 0,001 272 → 98 ms); a formatação escala pouco
  (260 → 146 ms com 24 threads), provavelmente pelas faltas de página dos
  buffers.
- **Resultado (rodadas canônicas novas dos três conjuntos, todas as
  implementações; 2.415 execuções, todas válidas por sha256 contra o
  sequencial; antes em `results/pre_write/`, comparação em
  `results/comparacao_escrita/`, `reports/relatorio_escrita_canonica.md`).**
  Custo da saída (escrita + D2H), soma: GPU dinâmica 62,0 → 2,5 s no low
  (13×, média geométrica), 13,9 → 0,85 s no large (5,9×), 1,54 → 0,15 s no
  common (2,0×). Total da GPU dinâmica 5,0× no low (65,4 → 5,9 s), 1,7× no
  large, 1,5× no common. Host (24 threads): escrita 2,1× no low (sequencial
  73,9 → 30,5 s; OpenMP 73,3 → 29,9 s), 1,6–1,7× no large; nas saídas grandes
  do common, 2,4–2,7× (mushroom 0,05 994 → 387 ms), dentro da hipótese.
  Borgelt 1,00–1,01× (controle).
- **Hipótese conferida.** A GPU canônica ficou perto da saída em qualquer
  ordem: mushroom 0,01 1,30 s contra 1,20 s (a ordenação + cópia final leva
  521 ms; ~29 s antes). Contra o Borgelt (ponta a ponta), a GPU perde em 2 de
  24 configurações do low (antes 13): chess 0,4 (201 contra 186 ms) e 0,35
  (453 contra 413 ms), em que a diferença é a própria ordenação canônica, que
  o Borgelt não faz (em qualquer ordem a GPU empata); no common, 6 de 24 (as
  pequenas de chess e mushroom, custo fixo); no large, nenhuma.
- **Custos fixos novos nas saídas pequenas** (aparecem como "pior" por
  configuração, somam pouco): a ordenação na GPU acrescenta 0,2–0,8 ms à D2H
  (rodadas de kernels e alocações; para saídas pequenas, valeria ordenar no
  host), e a escrita em várias threads custa 0,1–0,5 ms a mais no host
  (criação das threads; sequencial 0,90–0,96× nas saídas minúsculas).
- **Achado: piso de ~1,7 ms na escrita canônica**, mesmo com texto minúsculo
  (chess 0,8: 1,72 ms, contra 0,21 ms em qualquer ordem): o buffer de E/S de
  4 MB de `write_canonical` é um `std::vector<char>`, que zera os 4 MB (e
  paga as faltas de página) a cada chamada. Corrigir junto com a etapa 3.3,
  para medir na mesma rodada.

## 2026-10-29 — Etapa 3.3 (parte 1): saída da GPU em pedaços, maior id na GPU, buffer de E/S

- **Revisão do plano pelos dados.** A etapa 3.3 previa memória *pinned* na
  H2D (~1–3 ms). Na x16, porém, a H2D paginável já chega a 24,2 GB/s contra
  26,6 GB/s com *pinned* (`results/micro/pcie.csv`), e a H2D é 0,1–15 ms. O
  custo grande de transferência hoje é a D2H do texto das saídas grandes
  (597 de 1.296 ms em mushroom 0,01). Micro (x16, D2H de 3,2 GB): buffer
  paginável novo do tamanho da saída 1.227 ms (2,7 GB/s, faltas de página);
  o mesmo já tocado 187 ms; buffer paginável de 8 MB reaproveitado 198 ms
  (17 GB/s); dois buffers *pinned* de 8 MB 133 ms (25 GB/s) + 9 ms para
  reservar e liberar (e cresce com o tamanho: 2 × 128 MB, 130 ms).
- **O que mudou.** (1) O texto da saída da GPU (canônica e qualquer ordem)
  fica na GPU até a escrita (`ItemsetList::device_text`, `GpuText`); a
  escrita copia em pedaços de 8 MB e grava cada um: até 128 MB, num buffer
  paginável reaproveitado; acima, em dois buffers *pinned*, com a cópia do
  pedaço seguinte (assíncrona) sobreposta ao `fwrite` do atual. A cópia sai
  da etapa `transferencia_d2h` e passa para `escrita` (sobreposta à
  gravação); `transferencia_d2h` fica com formatação, ordenação e junção
  (subetapa nova `transferencia_d2h_juncao` na saída em qualquer ordem). (2)
  O maior id da base, que `fpg_gpu` calculava com um laço numa thread sobre
  todos os itens dentro da `leitura` (~66 ms no webdocs pela diferença entre
  a leitura isolada e a de ponta a ponta), passou a ser uma redução na GPU,
  contada na `contagem`. (3) O buffer de E/S de `write_canonical` é alocado
  sem zerar (piso de ~1,7 ms).
- **Testes:** suíte (1462 verificações; a seção 9 passa pelo caminho
  paginável, pela intercalação com o CSR do `split_min` e pelo `fetch`);
  canônica idêntica ao sequencial (`cmp`) e qualquer ordem convertida
  idêntica, em chess 0,5, mushroom 0,05, kosarak 0,001 e accidents 0,3, com
  estática, dinâmica e `split_min`; caminho *pinned*: mushroom 0,01 (3,2 GB) e
  retail 0,00003 (822 MB), nos dois modos, com o resumo do sequencial e (na
  canônica) ordenados.
- **Hipótese.** Escrita + D2H da GPU em mushroom 0,01: ~1.065 ms → ~500 ms
  (a gravação, ~470 ms, passa a esconder a cópia); nas saídas médias
  (10–100 MB), a cópia passa de ~7 para ~17 GB/s. Leitura da GPU no large:
  webdocs −60 ms, kosarak ×8 −30 ms (o laço do maior id). Escrita canônica de
  todas as implementações: −1,5 ms nas saídas pequenas.
- **Resultado da rodada focada** (common com todas as implementações, low
  com sequencial, Borgelt e GPUs, large só GPUs; 1.530 execuções válidas;
  `results/comparacao_pinned/`, contra as rodadas canônicas atuais; o Borgelt
  ficou 0,97–0,99×, então a máquina estava ~3 % mais lenta nesta rodada).
  Confirmado: o piso da escrita canônica sumiu (1,7 → 0,2 ms em todas as
  saídas pequenas; chess 0,8 7,1 → 5,6 ms no total da GPU, mushroom 0,3
  7,5 → 6,0 ms; escrita 2,1–3,8× mais rápida em média geométrica no common,
  em todas as implementações). Leitura da GPU no large 1,06× (webdocs
  395 → 363 ms, kosarak ×8 165 → 155 ms): metade do previsto.
  **Hipótese errada** em mushroom 0,01: escrita + D2H 1.065 → 935 ms, não
  ~500: a cópia saiu da D2H (−227 ms), mas a ordenação na GPU continua lá
  (~300 ms; a hipótese não separou ordenação de cópia) e a escrita subiu
  97 ms. **Piorou** nas saídas médias abaixo do limiar de 128 MB do caminho
  *pinned* (mushroom 0,05, ~120 MB: total 67,3 → 71,1 ms): pedaços de 8 MB
  copiados e gravados alternadamente, sem sobreposição, são mais lentos que
  uma cópia só.
- **Correção:** sem *pinned*. Dois buffers pagináveis de 8 MB reaproveitados e
  uma thread auxiliar que copia o pedaço i + 1 enquanto a principal grava o
  pedaço i, em qualquer tamanho acima de 8 MB (a cópia a ~17 GB/s fica
  escondida atrás do `fwrite`, sem os ~9 ms de reserva *pinned*).

## 2026-10-29 — Etapa 3.3 (parte 2): leitura direto para a GPU

- **O que mudou.** `read_fimi_parts` separa a leitura paralela da junção e
  aceita um gancho por parte; `gpu::read_upload` copia cada parte para a GPU
  na própria thread que a interpretou (as cópias se sobrepõem à interpretação
  das outras partes) e monta a base na GPU (cópias D2D + scan dos tamanhos),
  sem juntar as partes no host. `fpg_gpu` usa `read_upload`, a não ser com
  `--debug` (que precisa da base no host). `leitura` passa a incluir as
  cópias das partes; `transferencia_h2d` fica com a montagem na GPU.
- **Testes:** seção 8 da suíte compara `read_upload` com a leitura sequencial
  nos arquivos de borda, com 1, 2, 3, 7 e 24 threads e pedaços de 1 byte,
  7 bytes e 4 MB, inclusive os erros (1702 verificações); `fpg_gpu` sem
  `--debug` dá saída idêntica ao sequencial em 6 bases (estática e dinâmica,
  canônica e qualquer ordem), e mushroom 0,01 e webdocs 0,1 conferem pelo
  resumo e pela ordem.
- **Hipótese.** Junção no host (webdocs ~73 ms, kosarak ~2 ms) e a H2D
  (webdocs ~50 ms, kosarak ×8 ~15 ms) saem quase inteiras do caminho: leitura
  + H2D da GPU no webdocs ~400 → ~300 ms, kosarak ×8 ~180 → ~150 ms, kosarak
  ~23 → ~20 ms.
- **Medição:** rodada consolidada da etapa 3 (três conjuntos, todas as
  implementações, 27.080 linhas, todas válidas; `results/comparacao_etapa3/`),
  contra as rodadas canônicas da etapa 3.2 (agora em `results/pre_e3/`). As
  etapas mudaram de conteúdo, então comparo grupos: entrada = leitura + H2D +
  contagem (o maior id foi para a contagem: +0,03–0,5 ms), saída = D2H +
  escrita (a cópia em pedaços foi para a escrita).
- **Resultado da parte 2: confirmada, acima do previsto.** Leitura + H2D da
  dinâmica: webdocs 456 → 334 ms (previsto ~300), kosarak ×8 176 → 129 ms
  (~150), kosarak 23,7 → 17,0 ms (~20), T10I4D10M 222 → 147 ms. A H2D virou
  só a montagem (webdocs 61 → 5 ms). Entrada 1,37× no large, 1,06–1,17× no
  common e low. (Os números incluem a parte 1: o laço do maior id saiu da
  leitura.)
- **Regressão achada na rodada:** saídas médias (10–40 MB) ficaram ~5 ms mais
  lentas (low: chess 0,5 saída 14,2 → 19,7 ms, T10I4D100K 0,00005
  14,4 → 20,0 ms). Causa, medida com um microbenchmark de cópia D2H em
  buffers novos: as faltas de página dos dois buffers de 8 MB, alocados a
  cada escrita (39 MB em pedaços de 8 MB: 8,0 ms com páginas de 4 KB, 2,4 ms
  com páginas grandes; em 3,2 GB, 179 → 167 ms). Correção: os buffers de
  `GpuText` usam `huge_alloc` (`MADV_HUGEPAGE`); saída de um pedaço só usa um
  buffer do tamanho exato. chess 0,5: escrita 17 → 10 ms isolado.
- **Rodada focada da correção** (GPU estática e dinâmica nos três conjuntos,
  Borgelt como controle no common e low: 1,02× e 1,00×; 16.310 linhas, todas
  válidas): saída 1,10–1,19× mais rápida que na rodada consolidada nos três
  conjuntos, sem nenhuma configuração pior. Instalada no lugar das linhas da
  GPU da rodada consolidada.
- **Etapa 3 inteira** (contra a etapa 3.2, que já tinha a escrita da 3.2;
  `relatorio_fases` seção 14.3 nova com a fração do teto de Amdahl):

  | Conjunto | Total dinâmica | Total estática | Entrada | Saída |
  | --- | ---: | ---: | ---: | ---: |
  | common | 1,18× | 1,18× | 1,10–1,17× | 2,30× |
  | low | 1,08× | 1,03× | 1,13–1,16× | 1,22× |
  | large | 1,13× | 1,07× | 1,41× | 1,29–1,32× |

  Fração do teto de Amdahl (com a E/S do sequencial) alcançada pela dinâmica:
  mediana 74 % no common (7 de 24 acima de 100 %: a GPU já lê e escreve mais
  rápido que o sequencial) e 344 % no low (20 de 24 acima). Com a E/S da
  própria GPU como teto, mediana 56 % (common) e 43 % (low): o resto do tempo
  da GPU é núcleo. Pioras restantes: leitura das bases de ~4 MB (T10I4D100K,
  retail) 1–2 ms mais lenta em várias implementações, inclusive o sequencial,
  que não mudou: 3–4 threads para ~3 ms de trabalho sofrem com a carga da
  máquina (o mesmo binário leu retail em 4,4–8,8 ms em execuções seguidas).
  O OpenMP teve picos de ~10 ms na contagem pelo mesmo motivo (código igual).

## 2026-10-29 — Etapa 4.1: ordenação das transações por radix na construção

- **O que mudou.** A ordenação por rodadas da saída canônica
  (`refine_sort`) saiu de `mine.cu` para `gpu/segment_sort.cuh`, genérica na
  chave (`TextKey` na saída, `RankKey` na construção). `RankKey` empacota
  `64 / bits` ranks por chave de 64 bits (`bits` = menor com
  `2^bits > n_itens`, cada posição guarda rank + 1, 0 depois do fim); a
  primeira rodada é um radix sort de todas as transações, e as seguintes só
  das que ainda empatam. `--build-sort=auto|merge|radix` (`BuildOptions::sort`);
  `auto` ainda é merge até a medição.
- **Bug achado na validação:** `--debug` com radix falhava em retail e kosarak
  (número de nós). Uma transação que é prefixo exato de outra e termina no
  fim de uma janela empata com ela na janela, sai do conjunto ativo na ordem
  em que estava e nunca vai para antes da mais longa. A saída canônica não tem
  o problema porque toda linha termina em `'\n'`; os ranks não têm
  terminador. Correção: `RankKey` diz que a transação continua enquanto
  `b + per <= e`; a rodada seguinte dá chave 0 e a põe antes. O contrato ficou
  escrito em `segment_sort.cuh`. Teste novo na seção 2 (40 itens frequentes,
  janelas de 10, prefixos de 10 e 20 itens depois das mais longas): sem a
  correção, as 4 verificações da árvore com radix falham; com ela, 1948
  verificações, 0 falhas, e `validate_gpu.sh` com merge e radix, estática e
  dinâmica, em 8 configurações (inclusive retail 0,00003 e kosarak 0,00085).
- **Hipótese** (antes de medir). O merge sort do Thrust compara caminhos
  inteiros (O(n log n) comparações de comprimento médio L); o radix faz uma
  passada de 64 bits por rodada, e a maioria das transações sai do conjunto
  ativo nas primeiras rodadas. Nas bases grandes e esparsas (muitas
  transações, L pequeno, poucos ranks por chave) a ordenação deve cair
  2–4×: T10I4D10M ~70 → ~25 ms, kosarak ×8 ~35 → ~12 ms, webdocs ~25 →
  ~12 ms; isso é 2–5 % do total da GPU nessas bases. Nas bases pequenas
  (≤ 16.384 transações, chess e mushroom) o merge num bloco só (um
  lançamento) deve continuar melhor: o radix lança ~10 kernels por rodada, e
  com dezenas de µs cada perde para os ~0,3 ms do bloco. Nas densas grandes
  (accidents, L ~ 34, ~10 ranks por chave) devem ser ~4 rodadas com muitos
  empates: ganho menor, ~1,5×. Regra esperada para o auto: radix acima de
  algumas dezenas de milhares de transações.
- **Primeira medição** (`scripts/bench_build_sort.py`, `--no-mine`, merge e
  radix alternados na mesma configuração, 1 aquecimento + 5 medidas, três
  conjuntos; `results/build_sort/primeira/`). **Hipótese em parte errada.**
  Certa nas grandes e esparsas, e conservadora: ordenação T10I4D10M
  69,6 → 17,5 ms (4,0×; previsto ~25), webdocs 22–32 → 4,3–20 ms (1,6–5,1×),
  T40I10D1M 2,0×. **Errada nas pequenas:** mushroom (8.124 transações)
  ficou 1,8–2,3× mais rápido com radix (eu previa que o merge de bloco
  ganharia), e chess empatou. Nas densas, accidents 2,5–4,9× (previsto
  ~1,5×). **Muito pior no kosarak replicado:** kosarak ×2 0,00085
  8,1 → 50,3 ms (0,16×), ×4 0,35×, e o kosarak original 0,85×. Causa: cada
  transação tem uma cópia idêntica, e as transações de milhares de itens
  (máx. ~2.500, 5 ranks por chave com 1.461 itens) ficam empatadas com a
  cópia por ~500 rodadas, cada uma com ~0,1 ms de lançamentos para poucos
  elementos.
- **Correção: cauda por comparação** em `refine_sort`. A partir da rodada
  `kTailRound`, se sobram até `kTail` elementos ativos, eles terminam num
  merge sort do Thrust por (grupo, sequência a partir da janela atual),
  comparando janela a janela com a própria chave (`TailLess`, genérico: vale
  também para a saída canônica). Exploração dos dois parâmetros
  (ordenação, mediana de 3): a cauda logo na rodada 1 custa ~0,3–0,6 ms
  fixos onde restam poucas rodadas (chess 1,09 → 1,68 ms com limite 4 k);
  começando na rodada 4 isso some (chess 1,10). Limite 2^18 (kosarak ×2
  50 → 7,6 ms; com 2^20, accidents piora 2,1 → 2,9). Fixado
  `kTailRound = 4`, `kTail = 2^18`.
- **Modo auto:** radix até 16.384 transações (onde antes era o merge de
  bloco) e acima de 2^18; merge do Thrust entre os dois. Nessa faixa só há
  T10I4D100K e retail (80–100 mil transações curtas e esparsas), onde o
  merge custa ~0,7 ms e o radix ~0,9 ms (4 rodadas de ~0,2 ms fixos).
- **Testes:** suíte com a cauda ligada e desligada (1948 verificações, 0
  falhas em cada), `validate_gpu.sh` com auto, radix e merge em 6
  configurações e com radix em kosarak ×2 0,002 e webdocs 0,2 (a cauda só
  entra nas grandes).
- **Resultado** (segunda medição, com merge, radix e auto;
  `results/build_sort/{common,low,large}.csv`). Construção inteira:

  | Conjunto | merge → auto (soma) | Média geométrica | Pior configuração |
  | --- | ---: | ---: | --- |
  | common | 53,5 → 34,0 ms | 1,41× | chess 0,6 0,97× (+0,04 ms) |
  | low | 64,1 → 43,1 ms | 1,32× | chess 0,5 0,98× |
  | large | 700 → 414 ms | 1,50× | kosarak ×2 0,00085 1,05× |

  Destaques: T10I4D10M 90 → 38 ms (2,38×), webdocs 0,2 26 → 8,7 ms,
  accidents 2,1–3,5×, mushroom 1,7×, kosarak ×8 1,4–1,8×. O auto nunca fica
  mais de 5 % atrás do melhor dos dois, exceto retail com poucos itens
  (common 0,01–0,002: radix 0,84–0,96 ms, auto escolhe merge 1,02–1,09 ms).
  Critério da etapa 4 ("construção sem perda em árvores pequenas")
  cumprido: chess empata e mushroom ganha. Efeito no total: 0,1–1 ms nas
  bases comuns (accidents ~3,5 ms de ~25–150 ms), 52 ms no T10I4D10M.

## 2026-10-29 — Etapa 4.2: árvores condicionais gigantes (pré-construção)

- **Diagnóstico** (`--task-log`, novo: uma linha por árvore condicional
  construída, com início e fim em ns, bloco, profundidade, base e nós).
  accidents 0,6, dinâmica: o kernel termina em 2,69 ms, mas depois de ~0,5 ms
  só 1–3 construções estão rodando; a raiz 0 (base de 52 mil itens, 11 nós)
  leva 2,63 ms num bloco só. accidents 0,3: 11 raízes com bases de 185–820
  mil itens levam 11–38 ms cada, num bloco cada; o kernel leva 40 ms para
  885 ms de construções somadas (~3,5 ms em 256 blocos; média de 22 blocos
  ocupados). Além disso, a arena de **todos** os blocos é dimensionada pela
  maior construção de primeiro nível: 4–7 GB reservados, e reservar custa
  ~5 ms (`mineracao_preparacao` 5,3 ms em accidents 0,6, mais que o kernel).
  Com `--arena-kb 4096` (sem estouros) a mineração de accidents 0,6 cai de
  7,7 para 3,95 ms: a estimativa da arena é ~4× conservadora.
- **Desvio do plano.** O plano pedia dividir uma construção entre vários
  blocos dentro do kernel persistente, com sincronização entre blocos. Fiz
  outra coisa, mais simples e que ataca os dois custos: as árvores de
  primeiro nível das raízes gigantes são construídas **antes** do kernel,
  **todas juntas** numa única construção de grade inteira (`Miner::prebuild`:
  extração das bases na GPU com histograma por (raiz, item), filtro, um
  marcador por raiz como primeiro item de cada caminho, `build_tree`
  ponderado, e a árvore conjunta separada em uma `TreeView` por raiz; os ids
  dos nós de cada subárvore são contíguos porque a ordenação põe o marcador
  primeiro). Elas entram na fila do mesmo lançamento como tarefas prontas
  (`kPrebuilt`). O `--split-min` descartado antes fazia uma construção e um
  lançamento por raiz, em série; aqui tudo vai numa construção e num
  lançamento. A arena passa a ser dimensionada pelas outras raízes e pela
  maior construção dentro das árvores prontas (calculada por (raiz, item)).
- **Segundo nível.** Com só a pré-construção, accidents 0,3 caiu de 48 para
  27 ms, e o log mostrou o novo caminho crítico: o bloco que pega uma árvore
  pronta constrói os filhos dela em série (bloco 10: itens 20, 19, 18 e 17
  da raiz 10, 3–5 ms cada). Correção: uma tarefa por filho de cada árvore
  pronta (as de base maior primeiro) e uma que emite {y}. accidents 0,3:
  27 → 16 ms, desbalanceamento 9,1 → 1,6.
- **Escolha das raízes.** Varredura de `--prebuild-min` (0, 5 mil, 20 mil,
  100 mil) em 43 configurações dos três conjuntos (só a mineração, mediana
  de 3; `results/tmp/sweep_pre.csv`): ganhos grandes em accidents (2,2–3,5×),
  webdocs 0,2 (3,3×), T40I10D1M (2,0–2,9×) e T10I4D10M 0,0001 (5,3×); perdas
  no kosarak (até 0,44×: 542–1.348 raízes pré-construídas, 17–53 ms, sem
  caminho crítico para tirar, porque as bases são uniformes), nas pequenas
  com limiar baixo (chess, mushroom, T10I4D100K: ~1–3 ms fixos) e em
  T10I4D10M 0,001 (0,83×). Regra final: base >= `prebuild_min` (60 mil) **e**
  (base >= `prebuild_rel` (1) × soma das bases / blocos — a raiz sozinha
  num bloco seria o caminho crítico — **ou** construção estimada maior que a
  maior arena possível, que estouraria e seria refeita no host). O fator
  relativo zera o kosarak (0 raízes; 0,5 ainda pegava 265 no 0,002). O piso
  de 60 mil tira o chess (com 20 mil, 6–11 raízes e +0,7–1,9 ms; uma raiz só
  já custa ~1 ms). O critério da arena acerta onde há estouros de verdade
  (T10I4D10M 0,0001: 273 estouros sem a pré-construção, 2.390 → 445 ms;
  T40I10D1M 0,01: 115, 582 → 309 ms), mas a estimativa não separa
  T10I4D10M 0,001 (mesma estimativa, nenhum estouro de verdade): lá a
  pré-construção de 429 raízes custa 140 ms e a mineração piora 123 → 162 ms.
  Com margem 2× no critério, o 0,0001 volta a 2,4 s; aceitei a perda no
  0,001.
- **Testes:** suíte com a pré-construção de todas as raízes
  (`prebuild_rel` 0) em cinco variantes por base (padrão, arena de 32 KB,
  2 blocos — `--blocks`, novo, pedido no plano —, duas passadas, só o
  resumo), conferindo também quantas raízes foram pré-construídas: 2458
  verificações, 0 falhas. `validate_gpu.sh` com o padrão em 11 configurações
  dos três conjuntos, com `--blocks 4`, e com todas as raízes e arena de
  256 KB (estouros dentro das árvores prontas).
- **Hipótese da rodada final** (GPU dinâmica nos três conjuntos, contra as
  rodadas atuais; a estática não muda): mineração de accidents 2–3× mais
  rápida (0,6: 6,9 → ~4 ms; 0,3: 47 → ~17; 0,1: 540 → ~245), total de
  accidents 1,3–2×; webdocs 0,2 ~3× na mineração; T40I10D1M ~2–2,9×;
  T10I4D10M 0,0001 ~5×, 0,001 ~0,75×; chess, mushroom, retail, kosarak e
  T10I4D100K sem mudança (nenhuma raiz escolhida). Desbalanceamento de
  accidents: 0,6 de ~39 para ~12, 0,3 de ~10 para ~2.
- **Regressão achada na primeira rodada final** (descartada, em
  `results/tmp/e4_spill/`): a mineração dinâmica ficou 8–11 % mais lenta em
  todas as configurações sem raiz pré-construída (chess, mushroom, retail,
  T10I4D100K, kosarak). `cuobjdump --dump-resource-usage`: o kernel
  dinâmico passou de 113 registradores sem pilha para 128 com 48 bytes de
  pilha (derramamento). Causa: `start_prebuilt` tinha uma segunda chamada de
  `expand` e de `emit_single_path`, ambas expandidas inline, mais o código do
  `--task-log`. Correção: a tarefa de um filho vira um quadro com limite
  (`Frame::stop`), e `run_stack` faz a expansão, sem outra chamada de
  `expand`. Tentei pôr `emit_single_path` e o log fora de linha
  (`__noinline__`): pior, 536–776 bytes de pilha (a chamada salva os
  registradores vivos). Ficou tudo inline: 120 registradores, sem pilha
  (117 sem o log). Contra o binário de antes da 4.2, 9 execuções
  intercaladas: chess 0,5 18,26 → 18,21 ms, retail 0,0001 10,01 → 9,99,
  mushroom 0,05 12,40 → 12,30 (iguais). Lição: conferir registradores e
  pilha dos kernels persistentes a cada mudança neles.
- **Resultado** (rodada final refeita com a correção dos registradores: GPU
  estática e dinâmica nos três conjuntos, Borgelt como controle no common e
  low, 1,02× e 1,00×; 16.400 linhas, todas válidas;
  `results/comparacao_etapa4/`, contra as rodadas da etapa 3, agora em
  `results/pre_e4/`). Inclui a etapa 4.1 (construção 1,39× common, 1,30×
  low, 1,50× large, nas duas versões). Mineração da dinâmica: 1,11× common
  (207 → 160 ms somados), 1,17× low (3.013 → 2.348 ms), 1,33× large
  (26,6 → 19,8 s). Total da dinâmica: 1,06×, 1,11× e 1,28× em média
  geométrica (large: 31,1 → 23,8 s somados).
  **Hipótese confirmada** em accidents: mineração 0,6 6,9 → 4,2 ms (previsto
  ~4), 0,4 25,5 → 9,9, 0,3 47,5 → 16,0 (~17), 0,2 144 → 57, 0,1
  839 → 437 ms (previsto ~245: a medição da varredura era com
  `--no-output`; com a escrita, a passada de saída pesa); total de accidents
  0,3 1,9×, 0,1 2,1×. webdocs 0,2 251 → 90 ms (2,8×), T40I10D1M 1,9–2,8×,
  T10I4D10M 0,0001 5,4×, 0,0002 3,1×. **Perdas:** T10I4D10M 0,001 0,80×
  (prevista: 429 raízes pela estimativa de arena, sem estouro real) e
  **kosarak 0,005** 6,2 → 8,4 ms (0,74×, não prevista): 115 raízes
  escolhidas pelo critério relativo, porque com menos itens (156) que
  blocos (256) a parte por bloco (soma / blocos) fica abaixo da base média.
  Testei soma / min(blocos, itens) (com fator 1 e 2): resolve o kosarak
  (0 raízes, 6,4 ms), mas accidents 0,4 piora 9,8 → 17,6–20,2 ms e 0,3
  17 → 25–38 ms (menos raízes). Mantive a regra medida; fica no TODO. O
  resto do kosarak, chess, mushroom, retail e T10I4D100K: igual (0,98–1,01×).
  Critério da etapa 4 ("desbalanceamento menor em accidents"): 0,6 de ~39
  para ~12, 0,3 de ~10 para ~1,6 (`runs.csv`).

## 2026-10-30 — Etapa 4.3: `grain` automático (TODO 2.4)

- **Interação com a 4.2.** O `grain` só decide, em `expand`, se uma árvore
  condicional recém-construída vira tarefa da fila (`publish_subtree`) ou
  quadro da pilha local. As tarefas `kPrebuilt` (um filho de uma árvore
  pronta) expandem pelo mesmo `run_stack`, então as árvores de segundo nível
  das raízes gigantes passam pelo mesmo limiar. Nada a mudar ali.
- **Dados antigos** (`results/grain.csv` e `results/low_support/grain.csv`,
  anteriores às etapas 3 e 4, 12 configurações, grains 0–4096): o 16 fica a
  até 5 % do melhor nas 12; o 64 (padrão) chega a 3,69× pior (mushroom 0,1)
  e 1,49× (mushroom 0,03); 256 e acima pioram muito nas densas pequenas
  (chess 0,6: 5,3× com 256, 25× com 1024) e nas esparsas com poucos itens
  por base (T10I4D100K 0,002: 1,84×); 0 perde 1,5–3× no chess e 1,2–1,4×
  no kosarak 0,001 e retail 0,0001 (sobrecarga da fila).
- **Hipótese** (antes da varredura, `scripts/bench_grain.py`, grains 0, 8,
  16, 32, 64, 128, 256 e 1024, `--no-output`, 1 aquecimento + 3 medidas,
  55 configurações dos três conjuntos): com o código atual o 16 continua a
  até 5 % do melhor em pelo menos 90 % das configurações; o 64 fica 1,5–4×
  pior nas de mushroom com suporte ≤ 0,1 e no chess baixo, e empata (±5 %)
  em accidents, retail, kosarak e nas bases grandes (onde o tempo é das
  construções gigantes, não da fila). O 0 e o 8 perdem 1,1–1,5× onde há
  muitas árvores pequenas (kosarak, retail baixo, webdocs). Se isso valer, a
  regra pode ser quase constante (16), com um ajuste só se as bases grandes
  preferirem grains maiores; espero no máximo um caso fora dos 10 % com 16
  fixo.
- **Primeira varredura** (código do HEAD d623304, 55 configurações, 21 min,
  todas válidas; `results/grain_auto/antes_reciclagem/varredura.csv`).
  **Hipótese errada.** O 16 fica fora dos 10 % em 12 configurações (pior:
  chess 0,35 1,77×, kosarak 0,00085 1,75×, T10I4D100K 3e-5 1,37×,
  mushroom 0,01 1,24×), e nenhum grain fixo serve: o melhor fixo (32) também
  erra 12 e chega a 2,75× (mushroom 0,1). As pesadas (chess ≤ 0,35, kosarak
  0,00085, mushroom 0,01, T10I4D100K 3e-5, retail 1e-4) pedem ≥ 32–64; as
  leves (chess 0,7–0,8, mushroom 0,2–0,3, accidents 0,8) pedem ≤ 8–16. As
  bases grandes são indiferentes (±2 %: o tempo é das construções gigantes).
- **Por que nenhuma regra pela árvore funciona.** mushroom 0,05 e 0,01 têm
  árvores quase iguais (305 e 277 nós por item frequente, 8.124 transações)
  e precisam de grains opostos (≤ 16 contra 32–64); o que muda é o volume de
  mineração, que não se conhece antes de minerar.
- **Mecanismo.** Com grain pequeno, `enfileiradas` cai em vez de subir
  (kosarak 0,00085: 124 mil com 0 contra 269 mil com 64) e o
  desbalanceamento sobe (chess 0,35: 16 com 0). O pool da fila era só
  incrementado, nunca devolvido: as árvores pequenas do começo o esgotavam, e
  daí em diante nenhuma árvore era publicada, nem as grandes do fim, que
  ficavam num bloco só. No kosarak a fila (65.536 posições) enchia antes, e
  cada publicação recusada pela fila perdia o espaço já reservado no pool.
  Com `--pool-mb 2048` e grain 16: chess 0,35 262 → 162 ms (desbalanceamento
  1,77 → 1,00), mushroom 0,01 84 → 76; kosarak não muda (é a fila).
- **O que mudou.** (1) Pool reciclável: blocos de 2^c bytes por classe, com
  uma lista livre sem trava por classe (cabeça com marca contra ABA); a
  tarefa `kSubtree` devolve o seu bloco ao terminar, e uma publicação
  recusada pela fila devolve o que reservou. (2) `--grain auto` (padrão):
  `grain_min` 16 e publicação sob demanda, só quando a fila tem menos de
  `fila_demanda` (2) × blocos tarefas esperando; com a fila abastecida
  ninguém espera a árvore, e publicar só custaria a cópia. O grain fixo
  continua disponível e sem o limite de demanda. Desvio do plano: a regra
  não usa só grandezas anteriores à mineração (impossível, acima), mas o
  estado da fila durante a mineração. Tentativa descartada: subir o grain
  4× a cada quarto do pool consumido (sem reciclagem): chess 0,45 piorou
  34,6 → 37 ms, e mushroom 0,01 oscilava 81–116 ms conforme o momento em
  que o pool esgotava. Kernel dinâmico: 120 → 122 registradores, sem pilha.
- **Testes:** suíte com `dynamic/auto` (e o grain usado) e seis variantes do
  auto sob pressão (pool de 64 KB, fila de 16, 2 blocos com demanda 1, duas
  passadas, grain 0 com pool de 64 KB, sem demanda): 3019 verificações, 0
  falhas. `validate_gpu.sh` com o padrão, com `--grain 0 --pool-mb 1`
  (reciclagem intensa), `--queue 64 --blocks 4` e `--two-pass --arena-kb 256`
  em 8 configurações (inclusive chess 0,35 e mushroom 0,01, este com
  `FPG_MEM_LIMIT=auto`: com 20 GB o `--debug` estoura a RAM), e o padrão em
  webdocs 0,2, T40I10D1M 0,01, T10I4D10M 0,001, kosarak ×8 0,002 e
  accidents 0,1: tudo OK.
- **Hipótese da segunda varredura** (mesmas 55 configurações, grains fixos
  e as variantes do auto, com o código novo): o auto fica a até 10 % do
  melhor grain fixo em todas as configurações acima de ~2 ms de mineração;
  nas de menos de 1 ms (retail common, accidents 0,8, mushroom 0,3) as
  diferenças entre grains são de 0,1–0,2 ms e ruído. No teste rápido (13
  configurações, melhor de 3): chess 0,35 155 contra 152 ms (64 fixo),
  kosarak 0,00085 167 contra 164, mushroom 0,01 71 contra 68, chess 0,45
  35,8 contra 33,2 (1,08×, o mais apertado), retail 3e-5 104 (melhor que
  todo fixo: 113 com 16, 239 com 64). Os grains fixos pequenos também
  melhoram com a reciclagem (chess 0,35 com 16: 262 → 167 ms).
- **Resultado da segunda varredura** (34 min, todas válidas;
  `results/grain_auto/varredura.csv`; razão sobre o melhor grain fixo,
  mediana de 3). **Hipótese confirmada.** O auto (16/2) fica a até 10 % do
  melhor fixo em todas as configurações com mais de 2 ms de mineração (pior:
  kosarak 0,00085 1,09×, T10I4D100K 1e-4 1,09×), média geométrica 1,018
  (fixos: 16 1,072, 32 1,093, 64 1,156, 0 1,43). Ganha de todo fixo em retail
  baixo (0,92–0,96×), mushroom 0,03 (0,89×) e chess 0,5–0,6 (0,94×). Fora dos
  10 % só três de menos de 1 ms: accidents 0,8 (1,13×), mushroom 0,3 (1,21×) e
  retail 0,01 (1,16×). Com 15 repetições intercaladas: accidents 0,8 0,631
  contra 0,614 ms (1,03×), mushroom 0,3 0,862 contra 0,800 (1,08×), retail
  0,01 0,81 contra 0,71 (IQR ~0,14 ms: ruído). Variantes: demanda 1 e 4
  equivalem (geo 1,017–1,018, uma ou duas configurações acima de 2 ms fora);
  `grain_min` 8 erra 7 (kosarak 0,00085 1,14×, mushroom 0,05 1,15×) e 32 erra
  4 (mushroom 0,1 2,6×: com pouca mineração o grain mínimo volta a mandar).
  Com a reciclagem os grains fixos pequenos também melhoraram (chess 0,35 com
  16: 1,77× → 1,10× do melhor; accidents 0,1 com 0 piorou, 1,29× → 4,4×: com
  pool sempre disponível tudo é publicado, e a cópia domina — por isso o auto
  tem o limite de demanda).
- **Hipótese da rodada principal** (GPU dinâmica nos três conjuntos, Borgelt
  como controle no common e low, contra as rodadas da etapa 4.2, que usavam
  grain 64): pela varredura, a mineração da dinâmica (com saída) melhora onde
  o 64 era ruim: mushroom 0,1 ~3,5× (8,4 → ~2,4 ms), 0,2 ~3×, 0,05 ~2×; chess
  0,8 ~1,8×, 0,7 ~1,5×; retail 3e-5 ~2,2× (240 → ~105 ms), 5e-5 ~1,3×;
  T10I4D100K 0,001–0,002 ~1,15×, 2e-4 ~1,2×; o resto (accidents, kosarak,
  bases grandes, chess ≤ 0,5) igual (±5 %). Mineração somada: common ~1,05×,
  low ~1,1×, large 1,00×. No total, só mushroom e retail baixo mudam além do
  ruído (mushroom 0,1 total ~−6 ms).
- **Resultado da rodada principal** (GPU dinâmica nos três conjuntos, Borgelt
  como controle no common e low: total 1,03× e 1,03×, a máquina um pouco mais
  rápida; 585 execuções, todas válidas; `results/comparacao_etapa43/`, contra
  as rodadas da 4.2, agora em `results/pre_e43/`). Mineração da dinâmica:
  common 1,20× em média geométrica (160 → 139 ms somados; previsto ~1,05×:
  errei para menos, porque os ganhos grandes caem nas configurações
  pequenas, que pesam pouco na soma mas muito na média geométrica), low 1,09×
  (2.348 → 2.118 ms), large 0,98× (19,8 → 19,7 s). Total: 1,06×, 1,02× e
  0,99×. **Confirmado** onde o 64 era ruim: mushroom 0,1 8,05 → 2,34 ms
  (3,44×; previsto ~3,5×), 0,2 3,26× (~3×), 0,05 2,09× (~2×); chess 0,8 1,74×
  (~1,8×), 0,7 1,45× (~1,5×); retail 3e-5 420 → 192 ms (2,19×; previsto
  ~2,2×), 5e-5 1,28× (~1,3×); T10I4D100K 2e-4 1,17× (~1,2×). Total de mushroom
  0,1 19,6 → 13,5 ms (1,46×), retail 3e-5 685 → 459 ms (1,49×). **Errado no
  kosarak** de suporte baixo (previsto igual): mineração 0,93–0,95× em
  0,00085–0,001, em todas as réplicas (kosarak 0,00085 290 → 308–313 ms; a
  varredura sem saída já mostrava o auto a 1,03–1,09× do melhor contra
  1,00–1,06× do 64). Teste com saída, mediana de 3: 64 fixo 303 ms, auto com
  demanda 2, 1, 0,5 e 0,25: 310–316 ms; nenhum fator recupera. O kosarak
  prefere grain 128–256 (árvores condicionais largas, cópia cara para pouco
  trabalho por item), e o grain mínimo 16 publica árvores que o 64 deixava
  locais quando a fila esvazia no fim. Fica dentro do critério (10 %); não
  achei regra que separe o kosarak sem perder nas leves.
  Critério da etapa 4.3 cumprido: auto a até 10 % do melhor grain fixo em
  todas as configurações (as três de menos de 1 ms fora estão no ruído).
- **Estresse** (`stress_dynamic.sh`, agora com `--grain auto`): 7
  configurações × grains 0, 256, 4096 e auto × 20 repetições, 560 execuções,
  0 problemas (`results/stress_dynamic.txt`).

## 2026-10-30 — TODO 2.12: caminhos únicos por código de Gray

- **Diagnóstico atualizado.** O TODO partiu do kosarak 0,00075 sem saída
  (48,8 s, 2026-10-28). Com as etapas 3 e 4 ele leva 14,3 s (Borgelt 12,9 s),
  balanceado (desbalanceamento 1,02), e são 459 M árvores condicionais
  construídas para 596 M itemsets (~1,3 por construção): ali quase nada sai
  de caminhos únicos longos. Onde eles pesam é nas densas (mushroom 0,01: 91 M
  itemsets de 2,4 M construções, ~37 por construção).
- **O que mudou** (`emit_single_path`). Modo resumo: cada thread percorre um
  trecho contíguo dos índices 1..2^L−1 em código de Gray (g = i ^ (i >> 1));
  de um índice ao seguinte muda só o bit ctz(i), e a soma dos `item_mix` muda
  de um item: um `mix64` do item mais os dois do `set_hash` por itemset, em
  vez de ~L/2 + 2. Modo com saída: os itens vêm do laço sobre os bits ligados
  (`__ffsll`, em vez de testar os L bits), e `popcount_prefix` (posição de
  cada itemset na saída) usa deslocamentos no lugar de divisão e resto de 64
  bits por potências de 2 (emulados, dezenas de instruções por bit). A ordem
  das máscaras na escrita não muda (coalescida entre threads). Kernel
  dinâmico 122 → 119 registradores, sem pilha.
- **Testes:** bases sintéticas cujas árvores condicionais são caminhos únicos
  de 9, 13 e 20 itens (suportes distintos por nível), no resumo (estática e
  dinâmica, com arena de 32 KB) e com saída (todas as variantes de
  `check_gpu`): 3142 verificações, 0 falhas. Teste do teste: com o sinal da
  atualização de Gray trocado, 13 falhas (antes desses casos só uma base
  aleatória pegava). `validate_gpu.sh` com `--no-output` (dinâmica em 6
  configurações, estática em 2) e com saída (3): OK.
- **Hipótese** (antes de medir; GPU dinâmica, antes = etapa 4.3). Sem saída
  (conjunto `no_output`): mushroom 0,01 mineração 1,5–2× (68 → ~40 ms), chess
  0,35 ~1,1× (~2 itemsets por construção), accidents 0,1 ~1,1×, kosarak
  0,00075–0,00085, retail e T10I4D100K ~1,0× (±3 %). Com saída (common e
  low): a passada de escrita fica mais barata onde há caminhos longos:
  mushroom 0,01 mineração 195 → ~150 ms (1,3×), mushroom 0,02–0,05 e chess
  0,35–0,5 1,05–1,2×; o resto igual.
- **Resultado** (`results/comparacao_212/`; GPU dinâmica, Borgelt como
  controle: 1,00–1,01× em todos os conjuntos; 9 + 4 rodadas, todas válidas).
  **Hipótese errada: neutro em tudo.** Sem saída (antes medido no mesmo dia
  com o binário da 4.3): mineração 1,00× em média geométrica, mushroom 0,01
  73 → 76 ms (ruído), chess 0,35 155,2 → 154,7, kosarak 0,00075 14,39 →
  14,42 s. Com saída: common 1,01×, low 1,00×, large 1,00× (mineração).
  Por quê (inferência pela média, não medida por caminho): mesmo no mushroom
  0,01 são ~37 itemsets por árvore condicional, isto é, caminhos únicos de
  ~5 itens (31 máscaras). Com 256 threads por bloco, cada thread faz no
  máximo uma máscara, então não há trecho para o código de Gray economizar;
  o custo por máscara já era pequeno perto da construção da árvore. A
  enumeração só pesaria com caminhos de 12+ itens (milhares de máscaras por
  bloco), que nessas bases são raros. Mantive a mudança: é neutra, tira as
  divisões de 64 bits emuladas de `popcount_prefix`, o kernel tem 3
  registradores a menos, e os testes de caminhos longos ficaram. O que
  sobra do kosarak 0,00075 sem saída (GPU 14,4 s contra Borgelt 12,9 s) é o
  custo das 459 M construções condicionais pequenas (~1,3 itemset cada).

## 2026-10-30 — TODO 2.13: por que o Apriori minera mais rápido no webdocs

- **Situação com a etapa 4.3** (`results/large/`): no T40I10D1M o FP-Growth
  em GPU já minera mais rápido que o Apriori em GPU em 0,0025 (2,0 contra
  3,7 s) e 0,005 (0,67 contra 0,82 s); só perde em 0,01 (303 contra 56 ms),
  onde a pré-construção (219 ms) é quase todo o custo, e em 0,0025 a passada
  única estoura a capacidade da saída e é refeita inteira (retentativa de
  757 ms). No webdocs a diferença é grande: 0,08 11,0 contra 1,0 s, 0,1 3,3
  contra 0,13 s.
- **Diagnóstico** (`--task-log` e `--block-stats`, webdocs 0,08 sem saída,
  10,97 s de mineração). São 679 lançamentos: o principal leva 140 ms; os
  678 estouros viram, em série, uma projeção sobre a base inteira (1,66 M
  transações), uma construção de grade, e um lançamento próprio com
  preparação: soma dos lançamentos dos estouros 7,0 s (mediana 0,14 ms,
  média 10 ms, máx. 202 ms) e ~3,6 s de projeção, construção e preparação
  no host. **O custo está nos estouros**, não em árvores largas no kernel
  principal. Ainda no principal, as cinco construções mais longas (91–139
  ms, raízes 339–343) são construções de profundidade 1 que *falham* por
  falta de arena (34 MB por bloco): o tempo é gasto e descartado.
- **Desperdício nos estouros.** As 678 construções que falharam somavam
  29,9 s de tempo de bloco (mediana 61 ms nas de profundidade 2, as raízes
  dos lançamentos de estouro), e em 39 lançamentos a construção mais longa
  era uma falha (5,0 s de caminho crítico). A ocupação dos lançamentos de
  estouro era 3,8 % (68 s de construções em 7,0 s × 256 blocos).
- **Correção 1: falha antecipada** em `build_conditional`. A falha só
  aparecia na reserva da árvore ou da sparse table, depois da ordenação dos
  caminhos (a parte cara). Logo depois de P2 e n2, o que ainda falta
  reservar contando a árvore com N = 0 (buffers da ordenação, sparse table
  n2 × níveis, cabeçalho, cursor) é um limite inferior exato: se não cabe, a
  construção certamente falharia, então falhar ali dá o mesmo resultado.
  webdocs 0,08: mineração 10,97 → 8,95 s; falhas 29,9 → 5,0 s de bloco;
  lançamento principal 140 → 50 ms.
- **Correção 2: pré-construção nas árvores dos estouros.** A árvore projetada
  de cada estouro tem raízes gigantes como a global (construções de 60–200
  ms num bloco só, que estouravam de novo: 413 dos 678 estouros vinham de
  dentro de lançamentos de estouro). A escolha da 4.2 virou `pick_prebuild`
  e vale também para cada job de estouro (`estimate_needs` + `prebuild` na
  árvore projetada; tempo em `mineracao_preconstrucao` e `mineracao`;
  `pre_construidas_estouros` no stderr). webdocs 0,08: 8,95 → 3,52 s, 265
  estouros (os do lançamento principal), 1.878 raízes pré-construídas nos
  jobs, mesmo hash. Ainda sobra custo fixo por estouro (~10 ms: projeção
  sobre a base inteira, pré-construção e lançamento próprios; os kernels dos
  266 lançamentos somam 733 ms para 52 ms de trabalho por bloco): o próximo
  passo seria tratar os estouros de um lançamento em lote, num job só.
  Kernels: dinâmico 119 → 120 registradores, estático 113 → 120, sem pilha.
- **Testes:** suíte 3143 verificações, 0 falhas (nova: a pré-construção nos
  estouros é exercitada na variante de arena de 32 KB; `n_prebuilt` continua
  contando só as raízes da árvore global). `validate_gpu.sh` com estouros
  reais (webdocs 0,08 e 0,1, T10I4D10M 0,0001, T40I10D1M 0,01, kosarak ×8
  0,00085) e com arena de 256 KB e 1 MB nas comuns (dinâmica, estática, duas
  passadas com 8 blocos, sem saída).
- **Hipótese da medição** (GPU estática e dinâmica nos três conjuntos, contra
  a rodada da 2.12): só mudam as configurações com estouros. Mineração
  dinâmica: webdocs 0,08 ~3× (11,0 → ~3,6 s), 0,1 ~2× (3,3 → ~1,5 s),
  T10I4D10M 0,0001 e T40I10D1M (poucos estouros) ±5 %; common e low sem
  estouros nas arenas automáticas: iguais (±3 %), estática igual apesar dos
  7 registradores a mais (a ocupação já é limitada pela memória
  compartilhada a 2 blocos por SM). Com isso o FP-Growth em GPU segue mais
  lento que o Apriori no webdocs 0,08 (1,0 s), mas a diferença cai de 11×
  para ~3,5×.
- **Resultado da medição das correções 1 e 2** (GPU estática e dinâmica nos
  três conjuntos, Borgelt de controle 1,00–1,01×; todas válidas; contra a
  rodada da 2.12). **Confirmado:** mineração dinâmica webdocs 0,08 10,98 →
  3,52 s (3,12×; previsto ~3×), 0,1 3,33 → 1,55 s (2,15×; ~2×), soma do large
  19,7 → 10,4 s; T40I10D1M, T10I4D10M, common e low iguais (±2 %). Estática:
  ~1 % mais lenta de modo uniforme no low (0,98–0,99×, 14 configurações
  acima do ruído); provável efeito dos 7 registradores a mais ou da conta
  da falha antecipada em cada construção; aceito. Agora o FP-Growth em GPU
  minera o webdocs 0,08 em 3,5 s contra 1,0 s do Apriori (era 11×, ficou
  3,5×). (Nota de processo: um `git checkout` do mine.cu, que era para
  desfazer só uma linha de teste, apagou as correções 1 e 2; reapliquei-as
  pelo texto das edições, e o binário recompilado difere do medido só nos
  17 bytes de nomes internos do fatbin.)
- **Correção 3: passada única abortável.** As retentativas da passada única
  apareciam em muitas configurações e custavam uma mineração inteira cada
  (chess 0,35 144 de 296 ms, retail 3e-5 98 ms, accidents 0,1 201 ms,
  kosarak 0,00085 153 ms, T40I10D1M 0,0025 748 ms; ~900 ms dos 2.130 ms de
  mineração do low), porque a tentativa que estoura a capacidade (4 M
  itemsets / 24 M itens) minerava até o fim só para contar o tamanho exato.
  Começar com a capacidade do orçamento (64 M / 256 M) resolve a mineração,
  mas reservar ~2 GB custa ~3,4 ms a mais no total de toda base pequena
  (chess 0,8: total 5,4 → 8,9 ms), fora das etapas cronometradas; nenhuma
  grandeza da árvore separa as saídas grandes (chess 0,35 tem 26 mil nós).
  Agora a tentativa que estoura é abortada (`MineCtx::abort_ovf`: os blocos
  param de pegar tarefas e, no `run_stack`, de expandir quadros) e repetida
  com 8× a capacidade, até o orçamento; acima dele, duas passadas como
  antes. Primeira versão sem a parada dentro da tarefa: muito pior (chess
  0,35 3,1 s): cada bloco terminava sozinho a subárvore que tinha, com os
  outros já parados. `MineOptions::out_cap_sets` (só testes) força
  capacidade inicial pequena. Kernels: 120 registradores, sem pilha.
- **Testes:** suíte com capacidade inicial de 16 itemsets (estática e
  dinâmica, com e sem arena de 32 KB): 3359 verificações, 0 falhas;
  `validate_gpu.sh` nas configurações com retentativa (chess 0,35, retail
  3e-5, accidents 0,1, kosarak 0,00085, mushroom 0,05, T10I4D100K 3e-5),
  estática e arena de 256 KB: OK.
- **Hipótese da medição** (binário com as correções 1 a 3, contra a rodada
  das correções 1 e 2): mineração dinâmica chess 0,35 ~1,6× (292 → ~180 ms),
  retail 3e-5 ~1,7×, accidents 0,1 ~1,3×, kosarak 0,00085 ~1,4× (também nas
  réplicas), T10I4D100K 3e-5 ~1,2×, mushroom 0,01 ~1,3× (duas passadas, com
  menos desperdício), T40I10D1M 0,0025 ~1,2×; low ~1,15× na soma da
  mineração; configurações sem retentativa iguais. Estática: só as com
  retentativa melhoram (mesma lógica).
- **Resultado da correção 3** (contra as correções 1 e 2; Borgelt 1,00×;
  todas válidas; `results/tmp/g213b_*`). **Confirmado** na dinâmica: low
  mineração 2.130 → 1.642 ms (1,13× em média geométrica; previsto ~1,15× na
  soma, foi 1,30×): chess 0,35 1,61× (previsto ~1,6×), retail 3e-5 1,73×
  (~1,7×), accidents 0,1 1,35× (~1,3×), kosarak 0,00085 1,36× (~1,4×, igual
  nas réplicas), mushroom 0,01 1,24× (~1,3×), 0,03 1,55× (não previsto: a
  retentativa dela não estava na minha lista), T10I4D100K 3e-5 1,20× (~1,2×),
  T40I10D1M 0,0025 1,19× (~1,2×); large 10,4 → 9,8 s; common igual.
  Estática: ganhos grandes onde havia retentativa (chess 0,35 6,19 → 3,52 s,
  kosarak 0,00085 9,5 → 5,5 s, retail 3e-5 1,86×; low 47,0 → 31,0 s), mas
  **2–3 % pior** nas demais (chess 0,5 465 → 477 ms, kosarak 0,001 527 →
  538). Causa: a leitura volátil do sinalizador em memória global a cada
  quadro do `run_stack` põe a latência de um acesso global em cada iteração
  da busca estática (muitos quadros pequenos). Ajuste: ler a cada 8 quadros
  (contador uniforme no bloco). Teste rápido da estática, mediana de 5:
  chess 0,5 477 → 470 ms (antes da correção 3: 465), kosarak 0,001 539 →
  530 (527), accidents 0,3 100,9 → 99,3 (98,5). Kernel dinâmico 118
  registradores, estático 120, sem pilha. Rodada final refeita com isso.
- **Resultado final da 2.13** (correções 1 a 3 com o ajuste; GPU estática e
  dinâmica nos três conjuntos, Borgelt de controle 1,00×; todas válidas;
  `results/comparacao_213/`, contra a rodada da 2.12, agora em
  `results/pre_213/`; as comparações de cada passo estão em
  `results/comparacao_213/intermediarias/`). Mineração da dinâmica: common
  igual (1,01×), low 1,13× em média geométrica (2.126 → 1.656 ms), large
  1,18× (19,7 → 9,8 s; webdocs 0,08 11,0 → 3,5 s, 0,1 3,3 → 1,5 s, kosarak
  0,00085 e réplicas 1,35×, T40I10D1M 0,0025 1,19×). Total da dinâmica:
  1,01×, 1,05× e 1,13×. Única piora na dinâmica: mushroom 0,02 0,95× (+2 ms;
  a saída passa do primeiro múltiplo de 8 e faz três tentativas, onde antes
  fazia uma retentativa no tamanho exato). Estática: low 1,20× (46,4 →
  30,6 s), large 1,12×, com resíduo de 2 % nas configurações sem retentativa
  (0,96–0,99×). Contra o Apriori em GPU no núcleo: webdocs 0,08 GPU
  FP-Growth 3,6 s contra Apriori 3,0 s (0,8×; era 0,3×), 0,1 1,6 contra 1,8 s
  (1,1×); no T40I10D1M o FP-Growth ganha nos três suportes (1,8–2,5×). Resta no webdocs o
  custo fixo por estouro (TODO 2.13).

## 2026-10-30 — TODO 2.3 (a, b): escolha das raízes pela base filtrada (descartada)

- **Diagnóstico** (`--task-log` sem pré-construção, construções de primeiro
  nível): a regra da 4.2 usa a base sem filtro (soma das profundidades).
  No kosarak ela é grande, mas a base filtrada (P2, só os itens frequentes
  na condicional) de todas as raízes fica abaixo de 60 mil, e a maior
  construção leva 2,5 ms (0,005) e 2,1 ms (0,01): não há caminho crítico,
  e a pré-construção de 115 e 27 raízes só custa (mineração sem saída 9,0
  contra 6,3 ms e 5,3 contra 4,9 sem pré-construção). No accidents as duas
  bases coincidem (0,3: 14 raízes com base filtrada ≥ 60 mil, construções de
  33–40 ms; sem pré-construção 47,7 ms, com 15,8).
- **Tentativa:** recalcular, para as raízes candidatas, a base filtrada
  (histograma ponderado por raiz e item, e a soma dos itens frequentes por
  caminho, em dois kernels) e reaplicar a regra com ela (também na
  estimativa de arena). **Hipótese** (escrita no teste rápido, não numa
  rodada): kosarak 0,005 → ~6,3 ms, 0,01 → ~4,9, T10I4D10M 0,001 → ~124,
  accidents e webdocs iguais. **Errada:** o cálculo da base filtrada custa
  ~2–2,5 ms (percorre os caminhos inteiros sem filtro, com atômicos):
  kosarak 0,005 8,7 → 8,1 ms (0 raízes), accidents 0,3 15,7 → 18,2 (as
  mesmas 14 raízes); e raízes com base filtrada menor eram úteis:
  webdocs 0,2 90 → 163 ms (35 em vez de 40 raízes, 4 estouros novos),
  T40I10D1M 0,01 302 → 366 (155 em vez de 601), T10I4D10M 0,0001 449 → 495,
  0,001 156 → 174 (9 raízes; pior mesmo assim). Descartada
  (`results/tmp/tentativa_base_filtrada.diff`, não versionado). O que separa
  o kosarak parece ser o tempo da construção, não a base: uma estimativa de
  custo mais fiel (ou medir as primeiras construções e decidir depois) fica
  para o TODO 2.3.

## 2026-10-30 — TODO 2.13 (continuação): estouros em lote

- **O que mudou.** Antes, cada conjunto estourado X virava, em série, uma
  projeção sobre a base inteira, uma construção de grade e um lançamento
  próprio, com pré-construção própria (~10 ms fixos cada; 265 no webdocs
  0,08). Agora (`--estouros lote`, padrão; `serie` mantém o caminho antigo, e
  a estática sempre usa ele): as árvores de todos os X de um lote são
  construídas juntas por `prebuild_core` com conjuntos, e mineradas num só
  lançamento, com uma tarefa `kFrame` (novo tipo: expande um filho de uma
  árvore pronta com o sufixo da própria tarefa) por (X, filho), as de base
  maior primeiro; o que estoura nele forma o lote seguinte. A árvore de X é
  extraída da árvore global (`set_base_kernel`: dos nós do maior item de X,
  sobe conferindo os outros itens e corta acima do menor; o mesmo multiconjunto
  de caminhos ponderados da projeção sobre a base) ou, quando o maior item y
  de X é uma raiz pré-construída, da árvore pronta de y (C_y, já comprimida),
  com o conjunto X∖{y}. `prebuild` virou `prebuild_core(SrcTree, …, PreOut&)`:
  aceita qualquer árvore como fonte e devolve as árvores numa estrutura
  própria, para não sobrescrever as da 4.2 (que viram fontes).
- **Medições no caminho** (webdocs 0,08 sem saída, mineração; mesmo hash em
  todas): série 3,54 s → lote só com a árvore global como fonte 2,78 s (680
  estouros em 15 lotes de 36–67 conjuntos; cada lote 90–220 ms de
  pré-construção, quase toda na extração: P ≈ 534 M itens brutos por lote,
  com o histograma por `atomicAdd` num vetor K × Y pequeno e disputado) →
  histograma por bloco em memória compartilhada na extração (`pre_extract_kernel`
  percorre trechos contíguos de nós, com poucas raízes) 1,95 s → pedaços de
  até 2^30 itens extraídos em vez de 2^29 (menos lançamentos) 1,69 s. A
  fonte C_y quase não entra no webdocs 0,08: os estouros que restam vêm de
  raízes que a 4.2 não pré-construiu (teto de 2^30 na soma das bases), então
  a fonte é a árvore global. O histograma em memória compartilhada também
  barateia a pré-construção da 4.2: webdocs 0,08 ~220 → ~120 ms, T40I10D1M
  0,01 218 → 193 ms, accidents 0,3 4,9 → 3,1 ms.
- **Testes.** Nas bases da suíte as árvores dos filhos comprimem bem e cabem
  na arena de 32 KB, então os estouros de conjuntos com vários itens não
  apareciam (uma mutação que aceita caminhos sem X dava só 2 falhas, mesmo
  com bases densas). Gancho de teste `MineOptions::force_ovf_depth`: toda
  construção com sufixo desse tamanho estoura (a árvore construída é
  descartada; escrito assim o kernel dinâmico ficou com 118 registradores,
  contra 126 com o teste antes da construção). Variantes em lote e em série,
  com arena de 32 KB, sem pré-construção (fonte global), com todas as raízes
  pré-construídas (fonte C_y), duas passadas, resumo, 2 blocos, capacidade
  16 e estouro forçado nos sufixos 2 e 3: 4506 verificações, 0 falhas. Teste
  do teste, três mutações em `set_base_kernel`: aceitar caminhos sem X (30
  falhas), começar a extração no nó do menor item (3), cortar um item a
  menos (170).
- **Hipótese da medição** (GPU estática e dinâmica nos três conjuntos, contra
  a rodada final da 2.13): mineração dinâmica webdocs 0,08 3,5 → ~1,8 s
  (com a saída, ~0,1 s a mais que sem), 0,1 1,55 → ~0,9 s; T40I10D1M 0,01
  ~1,08× (pré-construção 218 → 193 ms), 0,0025–0,005 ~1,02×; accidents 0,3–0,4
  ~1,1× (pré-construção −1,8 ms em ~16 ms); o resto igual (±2 %). Estática
  igual (o caminho dela não muda; 120 → 122 registradores).
- **Resultado** (GPU estática e dinâmica nos três conjuntos, Borgelt de
  controle 0,99–1,01×; todas válidas; `results/comparacao_lote/`, contra a
  rodada final da 2.13, agora em `results/pre_lote/`). **Confirmado, com
  folga no webdocs:** mineração dinâmica webdocs 0,08 3,51 → 1,67 s (2,11×;
  previsto ~1,8 s), 0,1 1,54 → 0,70 s (2,19×; previsto ~0,9 s), 0,2 90 → 44 ms
  (2,04×; não previsto: a pré-construção da 4.2 ficou mais barata com o
  histograma em memória compartilhada e o único estouro vai em lote);
  T40I10D1M 0,01 1,09× (previsto 1,08×), 0,005 1,04×, 0,0025 1,02×;
  T10I4D10M 1,03–1,08×; accidents 0,2–0,4 1,13–1,17× (previsto ~1,1×); soma do
  large 9,8 → 6,9 s; common e low iguais (1,01×). Estática ~1 % mais lenta
  (0,99×, 16 configurações do low acima do ruído; previsto igual: os 2
  registradores a mais). webdocs 0,08 com `--debug` estoura o limite de RAM
  (rc 137, em série e em lote: a comparação textual da árvore global de 64 M
  nós); validado por `cmp` com o sequencial (1.484.485 linhas idênticas).
  **No núcleo, o FP-Growth em GPU agora ganha do Apriori em GPU em todas as
  bases grandes:** webdocs 0,08 1,76 contra 2,97 s (1,7×; era 0,8×), 0,1 2,3×,
  0,2 10×; T40I10D1M 1,9–2,5×. O TODO 2.13 está resolvido.
- **Bug achado depois do commit dos estouros em lote** (ao testar a regra
  de pré-construção sem o critério de arena): T40I10D1M 0,0025 com muitos
  estouros (pré-construção desligada, ou arena de 2 MB) abortava com
  `cudaErrorMemoryAllocation`. Os pedaços de até 2^30 itens extraídos não
  cabiam ao lado das arenas (~6 GB) e do pool da fila (~3 GB): no T40I10D1M a
  base filtrada é densa e a construção conjunta é grande. Nenhuma
  configuração do benchmark passava por isso com os parâmetros padrão (todas
  as execuções da rodada foram válidas), mas é real. O `CUDA_CHECK` encerra o
  processo, então não dá para capturar e dividir. Pico medido da construção
  conjunta (contador `UsedMemHigh` do memory pool): 8–10 bytes por item da
  base filtrada no webdocs e no accidents (a árvore comprime bem), 31–33 no
  T10I4D10M e no T40I10D1M (quase um nó por item).
- **Correção:** (1) o pedaço é dimensionado pela extração (~8 bytes por item
  sem filtro, ~128 por nó de origem) em 70 % da memória disponível (livre no
  dispositivo mais a reservada e não usada pelo memory pool); (2)
  `prebuild_core` confere, com o P exato antes de reservar a extração e com
  a base filtrada antes da construção (34 bytes por item), se cabe em 80 %;
  se não, o lote é dividido ao meio, e um conjunto que não cabe sozinho volta
  ao caminho em série (`lotes_estouro` e `estouros_em_serie` no stderr); (3)
  as arenas e o pool da fila, ociosos entre lançamentos, voltam ao memory
  pool durante a construção do lote e são realocados antes do lançamento (sem
  reserva nova). Primeira versão com 48 bytes por item e sem liberar as
  arenas: webdocs 0,08 1,65 → 2,49 s (pedaços demais); com 34 bytes e as
  arenas liberadas: 1,79 s (0,1: 0,72 → 0,71 s; T40I10D1M igual). T40I10D1M
  0,0025 sem pré-construção: 431 estouros em 2 lotes, mesmo hash. Ganchos de
  teste `batch_mem` (teto da memória disponível para os lotes): com 64 KB os
  lotes se dividem, com 1 KB os conjuntos voltam em série; 4736 verificações,
  0 falhas.
- **Hipótese da medição da correção** (GPU dinâmica no large, contra a
  rodada dos estouros em lote): webdocs 0,08 ~0,93× (1,67 → ~1,79 s), o resto
  igual (sem estouros com os parâmetros padrão).
- **Resultado** (GPU dinâmica no large; `results/comparacao_lote/correcao_memoria_large_gpu_dynamic.md`,
  contra a rodada dos estouros em lote, agora em `results/pre_lote2/large/`).
  **Confirmado:** webdocs 0,08 1,67 → 1,78 s (0,93×; previsto 0,93×), o resto
  igual (1,00×). No núcleo, o FP-Growth em GPU segue à frente do Apriori em GPU
  no webdocs 0,08 (1,6×).

## 2026-10-30 — Pré-construção mais barata (item 3 do plano)

- **Fases medidas** (marcos temporários na pré-construção, sem saída):
  kosarak 0,005 (115 raízes, 3,9 ms): cópia dos nós de origem 1,1 ms,
  extração 0,6, filtro 0,5, construção conjunta 1,4; T10I4D10M 0,001 (429
  raízes, 100 ms): cópia 4,9, extração 28, filtro 16, construção 46;
  T40I10D1M 0,01 (601 raízes, 193 ms): cópia 6,1, extração 58, filtro 22,
  construção 75, kernel dos nós 20. O histograma da extração em memória
  compartilhada já tinha entrado com os estouros em lote.
- **Cópia dos nós num kernel só** (`gather_roots_kernel`, busca binária da
  raiz por posição), no lugar de um `copy` + `fill` por raiz (~10 µs cada):
  pré-construção kosarak 0,005 3,8 → 2,8 ms (mineração 8,2 → 7,1),
  T10I4D10M 0,001 100 → 96, T40I10D1M 0,01 193 → 188, mesmo hash.
- **Descartado:** histograma em memória compartilhada também no
  `pre_nodes_kernel` (trechos contíguos por bloco). Pior no T40I10D1M
  (0,0025: 453 → 558 ms com a grade de até 65 mil blocos; 476 com 1.024
  blocos): com Y = 738 só cabem ~4 árvores por trecho, e zerar e descarregar
  o histograma em cada bloco custa mais que os atômicos que poupa.
- **Testado e descartado: tirar o critério de arena da escolha das raízes**
  (com os estouros baratos em lote, uma raiz que estoura de verdade seria
  tratada no lote): T10I4D10M 0,001 144 → 122 ms, mas 0,0001 436 → 499,
  0,0002 311 → 316, T40I10D1M 0,01 276 → 284, webdocs 0,2 44 → 57. Foi esse
  teste que expôs o bug de memória dos lotes (acima).
- **Hipótese da medição** (GPU dinâmica nos três conjuntos, Borgelt de
  controle, contra a rodada atual): só mudam as configurações com raízes
  pré-construídas: kosarak 0,005 ~1,15× (8,4 → ~7,2 ms), 0,01 ~1,05×,
  T10I4D10M 0,001 ~1,03×, T40I10D1M 0,01 ~1,02×; o resto igual (±2 %).
- **Resultado** (GPU dinâmica nos três conjuntos, Borgelt 1,00×; todas
  válidas; `results/comparacao_pre/`, anteriores em `results/pre_pre/`).
  **Confirmado em linhas gerais:** kosarak 0,005 8,1 → 7,3 ms (1,12×;
  previsto ~1,15×), T40I10D1M 0,01 1,02× (~1,02×), T10I4D10M 0,0002 1,01×,
  0,001 1,01× (ruído; previsto ~1,03×), webdocs 0,2 1,02×; o resto igual. O
  kosarak 0,005 continua mais lento que sem pré-construção (7,3 contra ~6,4
  ms) e o T10I4D10M 0,001 também (142 contra ~123): o TODO 2.3 (a, b) segue
  aberto, agora com o custo fixo menor.

## 2026-11-07 — TODO 2.3 (a, b): escolha das raízes pelo tempo e pela base filtrada amostrada

- **Coleta** (`--task-log` agora grava também `<arquivo>.raizes.csv`: nós, base,
  necessidade estimada, suporte e escolha de cada raiz da árvore global; 29
  configurações dos três conjuntos, construções de primeiro nível sem
  pré-construção, mineração sem saída com e sem pré-construção, mediana de 5;
  `results/tmp/coleta/`, não versionado). Os dois casos ruins vêm de critérios
  diferentes: no kosarak 0,005 as 115 raízes são escolhidas só pela parte por
  bloco (soma / blocos = 42 mil), no T10I4D10M 0,001 as 429 só pelo critério de
  arena (nenhuma pela parte por bloco); accidents e webdocs passam pelos dois.
  kosarak 0,005 sem pré-construção: kernel inteiro de 2,6 ms, a maior raiz leva
  2,5 ms num bloco (é o caminho crítico), mas a pré-construção das 115 custa
  2,8 ms e só tira 1,2 ms do kernel e 0,9 ms da reserva das arenas. A maior raiz
  do accidents 0,6 leva quase o mesmo (2,4 ms), mas são 3 raízes (ΣP = 0,38 M,
  1,4 ms de pré-construção) contra 115 (ΣP = 9,8 M): o que decide é o custo do
  conjunto, não o tempo de cada raiz.
- **Modelo do tempo de cada raiz pelo cabeçalho (descartado).** Regressão de
  log t contra log base, log nós e log rank nas raízes com t > 50 µs: erro rms
  1,06 em log (~3×); dentro de cada configuração o espalhamento é ~0,3, mas a
  escala muda com a base: 12 ns por item da base (chess 0,6) a 107 ns
  (T10I4D10M), porque o tempo depende da parte filtrada e da ordenação, não só
  da base. Também descartada a estimativa da fração filtrada por independência
  (s_x · s_y / N ≥ minsup): acerta no accidents, erra onde os itens são
  correlacionados (webdocs: prevê 0,06, as raízes estouram com ~1; T10I4D10M
  0,001: prevê 0, real 0,28).
- **Regra nova** (`pick_prebuild`, candidatas com base ≥ 60 mil como antes):
  1. *Tempo* (`time_pick`): das candidatas em ordem de base, o prefixo que
     minimiza pré-construção (1,3 ms + 0,2 ns por item da base) + caminho
     crítico (a maior base que fica num bloco × 20 ns, ou a parte por bloco do
     que fica no kernel) + reserva das arenas (1 ms por GB, só sem raízes
     forçadas). As constantes vêm da coleta; 20 ns é o lado baixo das raízes
     grandes. Simulado offline: as escolhas do kosarak e do accidents não
     mudam de 13 a 40 ns nem com a reserva de 0 a 1 ms/GB.
  2. *Arena*: das candidatas que estourariam pela estimativa antiga
     (`build_need`, que supõe P2 = P) e que o tempo não escolheu, a base
     filtrada P2 é estimada por **amostragem** (~16 mil itens da base por
     raiz, sistemática no cabeçalho; histograma ponderado e estimadores de
     razão; `sample_p2`, dois kernels; erro mediano 3–6 % contra a P2 real). São
     escolhidas as de caminho filtrado médio longo (P2 / nós ≥ `prebuild_lmin`
     = 4) e as que estourariam mesmo com a árvore quase vazia
     (`short_need`: P + 2 P2 + (12 + lv) m + 4 y inteiros, o mesmo limite da
     falha antecipada). As outras voltam ao modelo de tempo.
- **Por que o comprimento do caminho filtrado.** Primeira versão (B, sem ele;
  só a necessidade com P2 amostrada e 9 P2): kosarak 0,005 7,5 → 6,4 ms,
  T10I4D10M 0,001 141 → 130, webdocs 0,2 44 → 29, mas T40I10D1M 0,0025
  1.203 → 1.258 ms (484 raízes em vez de 601) e T10I4D10M 0,0002 306 → 319. As
  117 raízes do T40I10D1M 0,0025 que B deixou de fora cabem na arena, mas têm
  árvore condicional densa (N/P2 ~0,71) e subárvores de até 1,09 s de
  construções: a regra antiga acertava ali pelo motivo errado. As candidatas
  que cabem e não ganham têm árvores quase vazias (N/P2 ~0,004 no T10I4D10M
  0,001 e T40I10D1M 0,01). Tentei P2 / P ≥ fmin: nenhum limiar serve (o
  T10I4D10M 0,001 pede fmin ≥ 0,4, o T40I10D1M 0,005 ≤ 0,2). O comprimento médio
  do caminho filtrado separa: L2 = P2 / nós de 1,5–3,4 (p10–p90) no T10I4D10M
  0,001 e mediana 2,4 no T40I10D1M 0,01, contra 3,6–5,8 no T10I4D10M 0,0002,
  4,4–10,8 no T40I10D1M 0,005, 6,3–8,4 no T10I4D10M 0,0001 e 11,5–17,2 no
  T40I10D1M 0,0025 (caminhos curtos se repetem e a árvore condicional fica
  pequena). Varredura de lmin 3/4/5: 4 é o meio da faixa plana.
- **Dois ajustes medidos no caminho.** (1) O termo da reserva das arenas
  acrescentava 3 raízes pequenas no accidents 0,1 (235 → 252 ms): com raízes
  forçadas a arena é dimensionada pelas construções dentro das árvores prontas,
  e a economia não existe; o termo só conta sem raízes forçadas. (2) A
  amostragem custa ~0,3 ms fixos (accidents 0,3: 13,9 → 14,3 ms com as mesmas
  14 raízes); o modelo de tempo roda antes com todas as candidatas, e só as
  candidatas pela arena que ele não escolheu são amostradas (no accidents,
  nenhuma).
- **Primeira rodada oficial e amostra em itens.** A primeira rodada (amostra de
  ~1024 caminhos por raiz; `results/tmp/g23_v1024/`, não versionada) confirmou
  os ganhos (webdocs 0,2 1,50×, kosarak 0,005 1,15×, T10I4D10M 0,001 1,12× na
  mineração), mas acusou duas perdas acima de 2× o IQR: T40I10D1M 0,005 0,99×
  (+4,8 ms) e T10I4D10M 0,0002 0,99× (+4,1 ms). Medido com um marcador
  temporário: a amostragem custava 1,6 ms no T40I10D1M (601 raízes × 1024
  caminhos de ~35 itens) e 0,8 ms no T10I4D10M. E 1024 caminhos de ~5 itens
  (T10I4D10M) são poucos para os itens perto do limiar: a raiz 90 do 0,0002
  teve P2 estimada em 175 mil contra 512 mil reais (L2 1,7 contra 5,0), e
  ficava de fora. Erro mediano por tamanho da amostra (contra a P2 real, 8
  configurações): 4 mil itens 1–13 %, 16 mil 0,3–6 %, 64 mil 0,1–4 % (mas ~3 ms
  no T40I10D1M). Ficou 16 mil itens por raiz (`kAmostraItens`): a raiz 90 sai
  exata, a amostragem do T40I10D1M custa ~0,8 ms, e o T40I10D1M 0,005 volta a
  empatar com a regra antiga (635,5 contra 638,9 ms, dentro do ruído).
- **Resíduo conhecido: T10I4D10M 0,0002 0,98×** contra a regra antiga
  (306 → 313 ms; sem pré-construção, 314–316). Ficam de fora 3 raízes com L2
  real 2,9–3,7 (a estimativa acerta) e subárvores de ~35 ms num bloco, que
  viram o caminho crítico quando as outras 426 são pré-construídas. O modelo de
  tempo não as separa: há outras 334 raízes que cabem na arena com bases do
  mesmo tamanho (~530 mil itens) e árvores quase vazias, e pré-construir as
  337 (ΣP ~99 M, ~20 ms) não compensa. O que as distingue é o tamanho da
  árvore condicional (N/P2 ~0,18 contra ~0,004), que não se estima antes da
  construção. lmin 3 pegaria 2 das 3, mas nas varreduras o ganho ficou no
  ruído e custou raízes no T10I4D10M 0,001 (136 em vez de 12).
- **Testes.** Suíte: (a) com passo 1 a amostragem é exata: P2 amostrada ==
  P2 calculada no host pela árvore baixada, em todas as raízes candidatas
  (arena de 32 KB, `prebuild_rel` ínfimo para o modelo de tempo não escolher
  nenhuma); (b) a saída não depende da escolha: lmin 0, lmin enorme, passo 7,
  2 blocos, duas passadas, resumo; com lmin 0 toda raiz amostrada é
  escolhida. 5308 verificações, 0 falhas. Teste do teste: `>` no lugar de
  `>=` no filtro da amostragem (4 falhas), histograma sem peso (5), critério
  do caminho longo invertido (8).
- **Hipótese da medição** (GPU dinâmica nos três conjuntos, Borgelt de
  controle, contra a rodada atual; a estática não muda): pelas varreduras
  intercaladas (`results/tmp/varre_v3.csv`), mineração da dinâmica kosarak
  0,005 ~1,11× (7,1 → ~6,4 ms), T10I4D10M 0,001 ~1,11× (141 → ~127), webdocs
  0,2 ~1,5× (44 → ~29), T40I10D1M 0,01 ~1,02×; T10I4D10M 0,0001–0,0002,
  T40I10D1M 0,0025–0,005, webdocs 0,08–0,1, accidents e kosarak 0,01 iguais
  (±3 %); chess, mushroom, retail, T10I4D100K e o resto do kosarak iguais
  (nenhuma candidata ≥ 60 mil, ou nenhuma escolhida antes e depois). Critério
  de aceite: nenhuma configuração mais lenta que sem pré-construção (nas
  varreduras: kosarak 0,005 6,43 contra 6,25 ms e T10I4D10M 0,001 127 contra
  125, abaixo de 2× o IQR) e accidents, webdocs e T40I10D1M sem perda.
- **Resultado** (GPU dinâmica nos três conjuntos, Borgelt de controle 0,99× no
  common e no low; 585 execuções, todas válidas; `results/comparacao_23/`,
  anteriores em `results/pre_23/`). **Confirmado:** mineração webdocs 0,2
  43,8 → 29,1 ms (1,50×; previsto ~1,5×; núcleo 1,21×), kosarak 0,005
  7,28 → 6,37 ms (1,14×; previsto ~1,11×; 0 raízes em vez de 115), T10I4D10M
  0,001 142,1 → 129,0 ms (1,10×; previsto ~1,11×; 16 raízes em vez de 429),
  T40I10D1M 0,01 271,4 → 263,0 ms (1,03×; previsto ~1,02×); common e low
  1,00–1,01× na mineração, nenhuma perda. Abaixo da hipótese: T10I4D10M 0,0002
  0,98× (307,4 → 313,5 ms; o resíduo descrito acima; sem pré-construção
  314–316) e T40I10D1M 0,005 0,99× (633,8 → 638,1 ms; na verificação
  intercalada com o binário antigo, 635,5 contra 638,9, dentro do ruído; o
  Borgelt mostra ~1 % de deriva entre as rodadas). kosarak_x2 0,002 0,94× na
  mineração (0,9 ms) sem raiz escolhida antes ou depois: deriva. Critério de
  aceite: nenhuma configuração mais lenta que sem pré-construção (kosarak
  0,005 6,4 contra 6,3–6,4; T10I4D10M 0,001 127–129 contra 124–125, dentro de
  2× o IQR nas varreduras intercaladas) e accidents, webdocs e T40I10D1M sem
  perda além do ruído. O TODO 2.3 (a, b) está resolvido; resta o (c).

## 2026-11-07 — TODO 2.3 (c): arena pelo limite de nós da árvore condicional

- **Diagnóstico** (varredura de `--arena-kb`, mineração sem saída, mediana de
  5; `results/tmp/varre_arena.csv`). A arena automática do accidents 0,3 é de
  ~22 MB por bloco (5,7 GB; a preparação leva 9 de 14 ms, a reserva custa
  ~1 ms por GB), mas 4 MB bastam sem nenhum estouro (14,3 → 10,4 ms); 0,4: 2 MB
  (8,3 → 7,2), 0,6: 1 MB (3,9 → 3,0), 0,2: 8 MB com 1 estouro (50,6 → 39,8). A
  estimativa é ~4× conservadora porque `build_need` supõe N ≤ P2 ≤ P (árvore
  condicional com um nó por item da base), e no accidents N / P2 fica em
  ~0,001–0,01. Encolher por um fator fixo não serve: no T10I4D10M 0,0001 (N /
  P2 ~0,5) a estimativa é quase justa, e com 4 MB vêm 200 estouros (435 → 639
  ms).
- **Limite novo** (`bounded_need`): pela contagem das reservas de
  `build_conditional`, a memória é P + 2 P2 + 3 m + (9 + lv) n2 + 6 N + 4 y
  inteiros; com P2 ≤ P, n2 ≤ m e **N ≤ min(P, N_b)**, onde N_b é o número de nós
  da árvore de origem com item menor que y (cada nó da árvore condicional
  filtrada vem de um ancestral distinto de um nó de y, e os ancestrais têm
  itens menores). É um limite superior: não cria estouros. N_b sai de graça:
  nas árvores pré-construídas, da soma prefixada do histograma de nós por item
  que a pré-construção já calcula; na árvore global, do próprio cabeçalho
  (`header_offsets[y]`, agrupado por item crescente). A escolha das raízes
  (critério de arena da etapa anterior) continua com a estimativa antiga; só
  o dimensionamento da arena usa o limite novo (`root_need_arena_`), na
  dinâmica e na estática.
- **Medido no caminho** (intercalado contra o commit anterior, mediana de 5;
  `results/tmp/varre_c2_*.csv`). Dinâmica: accidents 0,3 13,9 → 11,5 ms
  (1,20×; 5,7 → 3,3 GB), 0,4 1,14× (2,2 → 1,4 GB), 0,6 1,14× (1,2 → 0,7 GB),
  mushroom 0,1 1,05×, webdocs 0,2 1,04×, chess 1,01–1,03×; accidents 0,1–0,2,
  kosarak, retail, T10I4D100K, T10I4D10M e T40I10D1M iguais (a arena ali é o
  teto, ou N_b ~ P). Estática: accidents 0,4 1,07×, 0,3 1,01×, o resto igual.
  Nenhum estouro novo. O accidents 0,2 continua com 8,7 GB: as construções
  dentro das árvores prontas dele têm N_b grande.
- **Testes.** Novo: arena automática, estática e dinâmica, sem e com todas as
  raízes pré-construídas: saída igual e **nenhum estouro** (uma subestimação
  só aparece como estouro, porque a saída continua certa). Gancho de teste
  `MineOptions::need_floor` (piso de 64 KB da necessidade; 0 nos testes): sem
  ele, nas bases pequenas da suíte o piso escondia as necessidades dentro das
  árvores prontas. 5764 verificações, 0 falhas. Teste do teste: limite
  contado em bytes em vez de inteiros (15 falhas: estouros na estática, na
  dinâmica e nas bases de muitos itens); N_b = 0 e necessidade / 4 só nas
  árvores prontas (1 falha, na variante com todas pré-construídas).
- **Hipótese da medição** (GPU estática e dinâmica nos três conjuntos, Borgelt
  de controle, contra a rodada da etapa anterior): mineração da dinâmica
  accidents 0,3 ~1,2×, 0,4 e 0,6 ~1,1×, mushroom e chess ~1,0–1,05×, webdocs
  0,2 ~1,04×; estática accidents 0,4 ~1,07×; o resto igual (±2 %). No total, o
  ganho é a mesma diferença absoluta (2,3 ms no accidents 0,3, ~0,5 ms no 0,6).
- **Resultado** (GPU estática e dinâmica nos três conjuntos, Borgelt de
  controle 1,00× no common e no low; 930 execuções, todas válidas;
  `results/comparacao_23c/`, anteriores em `results/pre_23c/`). **Confirmado:**
  mineração da dinâmica accidents 0,3 1,12× no common (13,98 → 12,49 ms;
  previsto ~1,2×) e 1,15× no low, 0,4 1,12×, 0,6 1,16× (previsto ~1,1×),
  mushroom 0,1 1,10×, chess 0,6 1,08×, webdocs 0,2 1,04× (previsto ~1,04×);
  média geométrica 1,03× no common, 1,01× no low e no large. Estática:
  accidents 0,4 1,04× (previsto ~1,07×), 0,6 1,05×, 0,3 1,01×; o resto 1,00×.
  Piores acima de 2× o IQR, todos sem mudança de arena (deriva): dinâmica
  kosarak 0,01 0,97× (0,13 ms), estática T40I10D1M 0,01 e kosarak_x8 0,00085
  0,99× (a "antes" da estática é a rodada dos estouros em lote, de dias atrás).
  Resta no TODO 2.3 (c): accidents 0,1–0,2 com 8,7–9,2 GB (construções dentro
  das árvores prontas com N_b grande; a varredura mostrou 8–16 MB por bloco
  como o melhor ali, contra o teto de ~23 MB).

## 2026-11-07 — Retentativa da passada única dimensionada pela tentativa abortada

- **Diagnóstico.** mushroom 0,02 (dinâmica, low) em 0,95× desde o TODO 2.13: a
  passada única começa com 4 M itemsets / 24 M itens e cresce 8× a cada
  tentativa abortada. Com 22,6 M itemsets de ~10 itens (~225 M itens), a
  segunda tentativa (32 M / 192 M) estoura pelos **itens**, já perto do fim, e
  só a terceira (orçamento de 256 M itens) passa: `mineracao_passada_retentativa`
  39 ms para duas tentativas, contra ~21 ms de uma mineração inteira.
- **Mudança.** Os contadores da tentativa abortada continuam somando depois de o
  buffer encher, então ni / ns é o comprimento médio dos itemsets; a capacidade
  de itens da tentativa seguinte passa a ser max(8× a anterior, 1,25 × ns_cap ×
  ni / ns), sem passar do orçamento.
- **Hipótese** (intercalada, com saída, A = commit anterior): mushroom 0,02
  mineração ~41,6 → ~23 ms (~1,8×; uma tentativa a menos, a que abortava perto
  do fim); mushroom 0,03 e 0,05, chess e o resto iguais (a segunda tentativa já
  passava, ou a saída passa do orçamento e vai para duas passadas, como mushroom
  0,01).
- **Medido** (intercalado, com saída, mediana de 7; `results/tmp/varre_saida.csv`):
  **confirmado**, mushroom 0,02 mineração 45,1 → 24,6 ms (1,83×; previsto
  ~1,8×), uma tentativa a menos; mushroom 0,01–0,05, chess 0,35–0,45,
  accidents 0,1, retail e T10I4D100K 0,00003 iguais; as 70 saídas idênticas
  por `cmp` à do binário anterior.

## 2026-11-07 — Estática ~2 % mais lenta desde a 2.13: checagens no caminho quente

- **Diagnóstico.** A causa provável anotada era o número de registradores (113 →
  122), mas com 256 threads e 2 blocos por SM (limite pela memória
  compartilhada de 40 KB) 122 registradores ainda cabem: a ocupação não muda.
  Binários descartáveis (estática, sem saída, mediana de 5; `results/tmp/varre_hack*.csv`):
  sem a checagem de aborto da saída (a cada 8 quadros) e sem o gancho de teste
  `force_ovf` em `expand`, a estática fica 1,9–2,7 % mais rápida (chess 0,5–0,6,
  kosarak 0,002, mushroom 0,05 acima de 2× o IQR); cada um dos dois responde
  por ~1–1,5 %.
- **Mudança.** (1) `expand`, `run_stack` e os dois kernels viram templates em
  `kHooks`; a instância com os ganchos de teste só é lançada com
  `force_ovf_depth` ligado. (2) A checagem de aborto passa a cada 64 quadros
  (só importa numa tentativa que estoura; 64 quadros ainda são microssegundos).
  Registradores dos kernels de produção: estática 122 → 120, dinâmica 118 →
  120 (com ganchos: 122 e 118), sem pilha.
- **Medido** (intercalado, sem saída, mediana de 5; `results/tmp/varre_m2_*.csv`):
  estática 1,2–2,3 % mais rápida (chess 0,5–0,6 e mushroom 0,05 acima de 2× o
  IQR; ~2/3 do ganho do binário sem nenhuma checagem); dinâmica neutra
  (0,96–1,03×, nada acima do ruído; os 2 registradores a mais não pesam).
- **Testes.** A mutação "nunca lançar a instância com ganchos" passava na
  suíte: os testes de `force_ovf_depth` só conferiam a saída (que continua
  certa sem os estouros forçados) e os contadores globais também recebiam
  estouros naturais da arena de 32 KB. Novo: com a arena automática (sem
  estouros naturais) e `force_ovf_depth = 2`, saída igual e estouros > 0, na
  estática e na dinâmica. 5880 verificações, 0 falhas; a mutação agora dá 2
  falhas.
- **Hipótese da rodada** (itens 3a e 3b juntos; GPU estática e dinâmica nos três
  conjuntos, Borgelt de controle, contra a rodada da etapa 2.3 c): mineração da
  dinâmica mushroom 0,02 ~1,8× (low), o resto igual (±2 %); estática ~1,01–1,02×
  em média geométrica, com chess, mushroom e kosarak 1,01–1,03×.
- **Resultado da rodada** (itens 3a e 3b; GPU estática e dinâmica nos três
  conjuntos, Borgelt 1,01× no common e 0,99× no low; 930 execuções, todas
  válidas; `results/comparacao_m3/`, anteriores em `results/pre_m3/`).
  **Confirmado:** mushroom 0,02 mineração da dinâmica 41,6 → 23,4 ms (1,78×;
  previsto ~1,8×) e, não previsto, da estática 789 → 522 ms (1,51×: a estática
  também usa a passada única, e a terceira tentativa dela era uma mineração
  inteira); estática 1,01–1,02× em 33 configurações dos três conjuntos (média
  geométrica da mineração 1,00× common, 1,03× low, 1,01× large; previsto
  ~1,01–1,02×). Piores acima de 2× o IQR, pequenos: dinâmica mushroom 0,03
  0,95× (0,66 ms; igual na intercalada), 0,01 0,98×, chess 0,6 0,98× (0,09
  ms), T10I4D10M 0,0001 0,99×; estática retail 0,005 0,81× (0,16 ms numa
  mineração de 0,7 ms).

## 2026-11-07 — Item 4: pré-construção do T40I10D1M 0,01 mais barata

- **Fases medidas** (marcos temporários com sincronização em `prebuild_core`,
  sem saída; 315 raízes com a regra da 2.3): cópia dos nós 2,0 ms, extração
  33,0, filtro 8,9, escrita dos caminhos 8,2, construção conjunta 67,6 (22 M
  caminhos, 191 M itens, 70 M nós), marcadores e cópias 2,3, `pre_nodes_kernel`
  25,1, separação no host 2,0, `pre_header_kernel` 6,4; total 153 ms.
- **Mudanças.** (1) `pre_nodes_kernel`: a profundidade máxima de cada árvore
  era um `atomicMax` por nó no mesmo endereço (os ~200 mil nós de cada árvore);
  como os nós de uma árvore são contíguos, quase todo warp é de uma árvore só e
  faz uma redução no warp e um atômico (25 → 8 ms); o histograma por (árvore,
  item) é agregado no warp entre as threads de mesma chave (`__match_any_sync`
  + `__reduce_add_sync`; 8 → 4,5 ms). (2) `pre_header_kernel`: um atômico por
  chave distinta no warp, e cada thread fica com a posição base mais o seu posto
  entre as de mesma chave (6,4 → 3,6 ms). (3) `BuildOptions::header`: a
  construção conjunta não monta o cabeçalho nem o suporte por item da árvore G
  (não usados: os cabeçalhos são montados por árvore separada); o
  `stable_sort_by_key` de 70 M nós custava ~12 ms (67,6 → 55 ms). Total da
  pré-construção 153 → ~120 ms, mesmo resumo da saída.
- **Testes.** Suíte 5880 verificações, 0 falhas (a pré-construção de todas as
  raízes e os estouros em lote passam pelos dois kernels). Teste do teste:
  histograma agregado somando 1 em vez do número de threads da chave → 438
  falhas.
- **Hipótese da medição** (GPU dinâmica nos três conjuntos, Borgelt de
  controle, contra a rodada dos itens 3): mineração T40I10D1M 0,01 ~1,13×
  (263 → ~232 ms), 0,005 e 0,0025 ~1,04–1,06× (pré-construção de 317 e 448 ms,
  com mais raízes e árvores maiores), T10I4D10M 0,0001–0,0002 ~1,05×, webdocs
  0,08–0,1 ~1,02–1,04× (as árvores dos estouros em lote passam pelo mesmo
  caminho), accidents ~1,0–1,05× (pré-construção de 1,4–17 ms); o resto igual.
- **Resultado** (GPU dinâmica nos três conjuntos, Borgelt 1,00× no common e
  1,01× no low; 585 execuções, todas válidas; `results/comparacao_i4/`,
  anteriores em `results/pre_i4/`). **Confirmado, com folga fora do T40I10D1M
  0,01:** mineração T40I10D1M 0,01 263 → 234 ms (1,12×; previsto ~1,13×),
  0,005 1,15× e 0,0025 1,09× (previsto ~1,04–1,06×), T10I4D10M 0,0001 1,14× e
  0,0002 1,13× (previsto ~1,05×), webdocs 0,08 1,77 → 1,58 s (1,12×) e 0,1
  1,08× (previsto ~1,02–1,04×), accidents 0,1 1,08×, 0,4–0,6 1,02×; soma da
  mineração no large 6,97 → 6,38 s. A previsão subestimou porque escalei os
  ganhos medidos no T40I10D1M 0,01 pela pré-construção, mas os dois kernels e
  o cabeçalho evitado crescem com os nós da árvore conjunta, que é
  proporcionalmente maior nas bases com mais raízes e nos lotes de estouros.
  Nenhuma perda na mineração. No total do common, retail 0,01 0,79× e
  accidents 0,6 0,97× vêm da leitura (retail 5,1 → 7,5 ms; a oscilação da
  leitura com a carga está no TODO 2.10), não da mineração.

## 2026-11-07 — TODO 2.9: ordenação canônica das saídas pequenas num bloco só

- **Diagnóstico** (rodadas instaladas): `transferencia_d2h_ordenacao` custa
  ~0,3 ms fixos até ~2 mil linhas, 0,55–0,75 ms até ~13 mil e ~1 ms a 30–50
  mil. A ordenação no host, sugerida no TODO, não compensa: um `std::sort` por
  comparação de linhas já levaria ~0,3 ms com 2 mil linhas (~22 mil
  comparações). O custo fixo vem das ~15 chamadas do Thrust/CUB do caminho geral
  (sequência, rodadas do radix por chave de 16 bytes, scan, gather).
- **Mudança.** Até 4.096 linhas (`MineOptions::small_sort_lines`, que nos
  testes força também o caminho geral), um kernel de um bloco de 1.024
  threads ordena os índices (bitônica em memória compartilhada, comparando as
  linhas byte a byte com zeros depois do fim, a mesma ordem de `TextKey`),
  calcula as posições e copia as linhas: um lançamento.
- **Testes.** "canônica na GPU" com o kernel pequeno e com o caminho geral
  (arquivo idêntico ao sequencial): 6168 verificações, 0 falhas. Teste do
  teste: comparação invertida no kernel pequeno → 70 falhas.
- **Medido no caminho** (intercalado, com saída, mediana de 7;
  `results/tmp/varre_ord.csv`): ordenação 0,30 → 0,06–0,09 ms até ~600
  linhas, 0,56 → 0,14 com ~1 mil, 0,56–0,64 → 0,38–0,47 com 2–3 mil; acima de
  4.096 linhas igual; 91 saídas idênticas por `cmp`.
- **Hipótese da rodada** (common e low, Borgelt, dinâmica e estática, contra a
  rodada instalada): `transferencia_d2h_ordenacao` 2–5× menor nas 11
  configurações com até 4.096 linhas, total 0,1–0,4 ms menor nelas (dentro do
  ruído da leitura na maioria); o resto igual.
- **Resultado** (common e low, Borgelt, dinâmica e estática; Borgelt 1,00× nos
  dois; 720 execuções, todas válidas; `results/comparacao_o29/`, anteriores em
  `results/pre_o29/`). **Confirmado:** `transferencia_d2h_ordenacao` 1,51× na
  dinâmica e 1,50× na estática em média geométrica no common (até 4,8×; 10–11
  configurações melhores, nenhuma pior); no low (saídas grandes) igual; total da
  dinâmica 1,02× no common. Piores no total, sem relação com a mudança: estática
  low accidents 0,1 e chess 0,35–0,5 (0,2–0,5 % em execuções de 0,5–5,8 s, com
  saídas acima de 4.096 linhas; deriva contra a rodada de horas antes).

## 2026-11-07 — Estresse final e capacidade inicial da passada única

- **Estresse da dinâmica** (`scripts/stress_dynamic.sh` na GPU x4, binário do
  commit da83194, depois de todas as mudanças de `mine.cu` desta sessão): 7
  configurações × 4 grains × 20 repetições, **560/560** saídas idênticas ao
  sequencial, nenhum timeout (`results/stress_dynamic.txt`).
- **Diagnóstico** (rodadas instaladas): em todas as configurações com saída de
  3,7 a 10 M itemsets, a primeira tentativa da passada única (4 M itemsets / 24
  M itens) abortava com ~2/3 do trabalho feito e era jogada fora: 28–38 % da
  mineração (T40I10D1M 0,0025 434 de 1.497 ms, accidents 0,1 85 ms, kosarak
  0,00085 e réplicas 66 ms, T10I4D100K 0,00003 42 ms, chess 0,4 27 ms; mushroom
  0,05 3,6 de 9,3 ms, este pelos itens: 3,75 M itemsets de ~10 itens contra 24 M).
- **Varreduras** (binário descartável com a capacidade por variável de ambiente,
  com saída, mediana de 5; `results/tmp/varre_cap*.csv`). O custo da reserva
  maior, que a TODO 2.13 media em ~3,4 ms para o orçamento inteiro, não se
  repetiu: 16 M/160 M e 32 M/256 M custam 0,0–0,4 ms nas saídas pequenas, abaixo de
  2× o IQR. 8 M/80 M e 16 M/160 M só mudam o problema de lugar (accidents 0,1
  com 10,7 M e mushroom 0,03 pioram com 8 M; mushroom 0,02 0,70× e retail
  0,00003 0,63× com 16 M, que abortam com ~75 % feito). 32 M/256 M (o orçamento
  de itens) cobre todas as saídas dos conjuntos, menos mushroom 0,01 (90 M, duas
  passadas de qualquer jeito): T40I10D1M 0,0025 1,41×, accidents 0,1 1,36×,
  chess 0,35 1,15×, mushroom 0,02 1,10×, retail 0,00003 1,09×, mushroom 0,01
  1,01×; pequenas 0,94–1,02× (no ruído).
- **Mudança.** Capacidade inicial 32 M itemsets / 256 M itens (~1,5 GB, dentro do
  que as retentativas já reservavam).
- **Hipótese da rodada** (GPU estática e dinâmica nos três conjuntos, Borgelt de
  controle, contra a rodada instalada): mineração da dinâmica T40I10D1M 0,0025
  ~1,4×, kosarak 0,00085 e réplicas ~1,4×, accidents 0,1 ~1,35×, chess 0,4
  ~1,35×, T10I4D100K 0,00003 ~1,5×, mushroom 0,05 ~1,6×, chess 0,35 ~1,15×,
  mushroom 0,02–0,03 ~1,1–1,2×, retail 0,00003 ~1,1×; na estática, ganhos da
  mesma ordem nessas configurações (o caminho da saída é o mesmo); o resto igual
  (±0,4 ms).
- **Resultado: hipótese refutada no que importa, mudança descartada** (GPU
  estática e dinâmica nos três conjuntos; 930 execuções, todas válidas;
  Borgelt 0,98–0,99×; comparação em `results/tmp/descartados/comparacao_cap/`,
  não versionada; o fonte voltou ao do commit da83194). Os ganhos na
  mineração se confirmaram (dinâmica T40I10D1M 0,0025 1,41×, kosarak 0,00085 e
  réplicas 1,39–1,42×, accidents 0,1 1,38×, chess 0,4 1,41×, T10I4D100K 0,00003
  1,63×, mushroom 0,05 1,57–1,62×; estática 1,05–1,28×), mas: (1) **o total**
  da dinâmica no common caiu para 0,81× em média geométrica (20 configurações
  piores): +2,8–2,9 ms em toda execução, fora de qualquer subetapa (retail
  0,01: 9,8 → 12,6 ms; chess 0,8: 4,8 → 7,7). A reserva de ~1,5 GB acontece
  antes do lançamento e não entra em `mineracao`, e as varreduras só olharam a
  mineração: o erro foi meu, devia ter comparado o total (~2 ms por GB, como a
  TODO 2.13 tinha medido). (2) webdocs 0,08 e 0,1 0,91× e 0,87× na mineração:
  com 1,5 GB a menos livres, os lotes de estouros (limitados pela memória
  disponível) se dividem mais (passada única do 0,1 216 → 298 ms). Não há
  previsor barato do tamanho da saída antes da mineração (nós da árvore,
  pré-construção e tempo das etapas anteriores não separam chess 0,4, com 20
  mil nós e 6,4 M itemsets, de chess 0,8). Fica no TODO 2.14 (ganho marginal
  no conjunto: grande em ~12 configurações médias, nulo nas outras): buffers de
  saída que crescem sem reservar tudo de antemão (memória virtual mapeada sob
  demanda) ou tentativa abortada que se possa retomar.

## 2026-11-22 — Rascunho antigo do artigo descartado

O rascunho do artigo (`paper/`, fora do controle de versão) e os scripts que
geravam seus números e figuras (`scripts/paper_data.py`,
`scripts/paper_figs.py`) foram apagados: o texto era fraco e não deve servir
de referência; o novo artigo será escrito do zero. A checagem de que todas as
execuções da GPU rodaram no mesmo barramento, que só existia no
`paper_data.py`, passou para `scripts/relatorio_fases.py`.

## 2026-11-22 — Experimentos para o artigo no código final

Varreduras auxiliares que eram de 28–30/10 (antes das etapas 4.1–4.3 e do
TODO 2.13) refeitas, e dois experimentos novos, todos no `build/` do commit
`2f98333`, GPU x16, nenhuma execução inválida:

- **Ablação** (`bench.py ablacao`, `results/{,low_support/,large/}ablacao.csv`):
  a dinâmica final contra uma otimização desligada de cada vez. Média
  geométrica do núcleo (padrão / reduzido / grandes): estática 2,43× /
  8,90× / 5,42× (até 29×); passada dupla 1,23× / 1,48× / 1,36× (piora em
  quase todas as configurações); grain 64 fixo 1,14× / 1,10× / 1,02× (até
  2,7× em mushroom 0,1); sem pré-construção 1,11× / 1,18× / 1,05× (até 3,6×
  em accidents 0,3); construção por merge 1,11× / 1,02× / 1,08× (construção
  até 3,5×); contagem v1 1,07× / 1,01× / 1,04× (contagem 3,6–5,2×, até 20×
  no accidents); estouros em série 0,99× / 1,00× / 1,06×, mas 1,98× em
  webdocs 0,1 e 1,70× em 0,08 — só importa onde há estouros. O ganho do lote
  no webdocs 0,08 é menor que os 6× do TODO 2.13 porque aquele número somava a
  falha antecipada e a pré-construção nos estouros, que continuam ligadas na
  variante em série.
- **Memória de pico** (`bench.py memoria`): o RSS do host do `fpg_gpu` fica em
  0,2–2,7 GB (a base lida e a saída), contra até 4,9 GB do sequencial, 9,0 GB do
  OpenMP e 16,0 GB do Borgelt (T40I10D1M 0,0025) nas bases grandes. A VRAM
  vai a 19,9 GB no T40I10D1M 0,0025 (crescimento do pool, não a necessidade
  mínima).
- **Grain:** `auto` a 0,93–1,01× do melhor grain fixo no suporte
  intermediário; na varredura de 55 configurações, 1,021× em média
  geométrica, nenhuma configuração acima de 2 ms fora de 10 % (o 64 fixo:
  1,15×, até 4,0×).
- **Só-mineração:** kosarak 0,00075 (596 M itemsets) GPU dinâmica 14,4 s,
  sequencial 401 s (28×), Borgelt 12,9 s (0,9×); 0,0008 2,2× sobre o Borgelt.

`results/tests.txt` guarda a última linha da suíte (6.168 verificações), lida
pelo relatório no lugar do número fixo antigo. Os relatórios
`reports/relatorio_fases*.md` deixaram de ser versionados.
