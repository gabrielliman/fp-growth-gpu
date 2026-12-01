# GFPG-LLMA (Wu et al., IEEE BigData 2019)

Protótipo dos autores de *Fast Frequent Pattern Mining without Candidate
Generations on GPU by Low Latency Memory Allocation*
(<https://github.com/cofiiwu/GFPG-LLMA>, commit `629d738`, licença MIT). É o
fpgrowth 6.14 de Christian Borgelt com a mineração na GPU: leitura, contagem,
pré-processamento e construção da FP-tree ficam na CPU (código de Borgelt), e a
GPU minera nível a nível (BFS sobre tabelas de cabeçalho em hash). Os itemsets
ficam na memória da GPU; o programa só traz a contagem de volta.

Usado como baseline `gpu_gfpg` (e `gpu_gfpg_orig`) nos benchmarks.
Compilação: `./scripts/build_gfpg.sh` gera `build/gfpg/gfpg_lf{1.0,1.3}[_fix]`
e o wrapper `build/fpg_gfpg` (`scripts/gfpg_run.py`).

## Fontes

- `util/`, `apriori/`, `fpgrowth/`: repositório dos autores.
- `tract/`, `math/`: não estão no repositório. A 6.14 não está mais no site de
  Borgelt; o build usa a 6.17 (2017.05.30), cópia do Internet Archive de
  2017-09-13 (`web.archive.org/web/20170913022136id_/http://borgelt.net/src/fpgrowth.tar.gz`).
  `util/` dos autores é idêntico ao da 6.10 e da 6.17.

## Alterações (`gfpg.patch`)

Portabilidade (sem mudar o algoritmo):

- Tudo compilado como C++ com `g++-13` (os autores compilavam `fpgrowth.c`,
  `util/` e `apriori/` com `g++`; `tract/` e `math/` como C ficariam com
  símbolos sem mangling). `-fpermissive`, como nos makefiles dos autores.
- `nvcc`: `-arch=sm_89` (era `sm_61`), `-std=c++17` (o CUB do CUDA 12 exige),
  sem `-rdc=true -dlink -c` (o objeto não carregava: `invalid device symbol`;
  o código não usa paralelismo dinâmico), sem caminhos locais dos autores.
- `#include <cub/cub.cuh>` antes de `fpgrowth.h`: o `tract.h` de Borgelt
  define a macro `ITEM`, que o CUB usa como nome de variável.
- `return NULL` no fim de `cst_to_gputree` e `block_init_array` como `void`:
  funções não-`void` sem `return` são comportamento indefinido em C++, e o
  g++-13 com `-O3` fazia o fluxo cair no tratamento de erro (`exit(1)`).
- `MAX_DEPTH` 300 → 2048: só dimensiona tabelas `__constant__` não usadas e um
  `assert`; kosarak 0,2% tem árvore mais funda que 300 e abortava.

Configuração e medição:

- `GFPG_BLOCK` (ambiente): bloco do `kernel_fpg_iter_gtree` (fixo em 512 no
  original; o README dos autores usa 32 a 1024 por base).
  `-DHASH_LOAD_FACTOR`: fator de carga (1.0 ou 1.3 no README).
- `GFPG_PAT_MB`/`GFPG_FREQ_MB` (ambiente): capacidade dos buffers de saída
  (original 200 e 100 MB). O original escreve além do buffer sem checar; agora
  um estouro sai com código 3 e `GFPG_OVERFLOW` no stderr, e o wrapper repete
  com o tamanho exato. Buffers grandes custam tempo dentro da mineração medida
  (~135 ms para 6 GB), por isso o padrão continua o original.
- `GFPG_CAP` (ambiente): multiplica as capacidades fixas por nível da BFS
  (`MAX_REMAP` = 1 M tabelas, offsets de 50 MB); padrão 1 = original. Os
  autores ajustavam esses limites por base (há um comentário no código com
  `MAX_REMAP` = 5 M para chess 30%). O wrapper tenta 1, 4 e 16 quando o limite
  estoura. O limite do contador vira `c_max_remap` (memória constante) para o
  `assert` do device, e há um `assert` novo sobre o índice `remap[tid]`, que vai
  até o total de tabelas do nível: além do fim do pool o original escreveria
  fora em silêncio (até lá ele usa a região `ro`, que não é usada, e isso é
  inofensivo).
- `GFPG_T <etapa>_us`: relógio de parede em µs para leitura, pré-processamento,
  árvore, contexto CUDA e mineração na GPU (o original imprime ms inteiros e
  conta o contexto dentro da árvore).
- `GFPG_SKIP_CPU`: pula a mineração completa que o protótipo também faz na CPU
  (`rec_cmplx`), fora do trecho medido da GPU.
- `GFPG_DUMP=<arquivo>`: depois da medição, copia os padrões da GPU e os escreve
  na forma `i1 i2 ... (sup)` com os ids originais, para a comparação byte a
  byte com a nossa saída.

Correção de corretude (`-DGFPG_FIX_RACE`, variantes `_fix`):

- Em `hash_qprob_insert`, a thread que ocupa um slot faz `atomicCAS(EMPTY→nó)`
  e depois `atomicExch(contador, val)`; uma thread que encontra o slot já
  ocupado faz `atomicAdd(contador, val)`. Se esse `atomicAdd` acontece entre o
  `CAS` e o `Exch`, o `Exch` o sobrescreve e a contagem do nó se perde; o
  suporte dos níveis seguintes fica subestimado e faltam itemsets. A correção
  zera os contadores na criação da tabela (a linha já existia comentada) e
  usa `atomicAdd` também no primeiro acesso.
- Sem a correção, na RTX 4090, a contagem sai errada e muda de uma execução
  para outra mesmo com o bloco e o fator do README (chess 60%: 220 480 de
  254 944; kosarak 1%: 382 ou 383 de 383; kosarak 0,5%: 1612 a 1615 de 1618;
  accidents 40%: 32 483 de 32 528; retail 0,1%: 7584 de 7589). Com ela, a
  saída é idêntica byte a byte à do nosso sequencial nas configurações
  testadas.

## Uso no benchmark (`build/fpg_gfpg`)

- `-x` (opção do próprio programa): desliga a poda por extensões perfeitas. Com
  ela, o código de Borgelt tira da árvore os itens presentes em todas as
  transações e os reporta pela CPU; a GPU nunca os vê e perde todos os
  conjuntos que os contêm (mushroom 0,1: 287 215 de 574 431).
- Bloco e fator de carga por base, como no README dos autores: accidents 512 /
  1,3; retail 32 / 1,0; kosarak (e réplicas) 1024 / 1,0; webdocs 512 / 1,0;
  demais 512 / 1,0.
- `CUDA_MODULE_LOADING=EAGER`, como nos nossos binários: o carregamento dos
  módulos vai para a criação do contexto, fora do total (com carregamento
  preguiçoso a mineração de accidents 40% passava de 16 para 21–28 ms).

## Limites observados (falhas registradas no benchmark)

- Itens frequentes: no máximo `MAX_FI` = 2200 (tabela em memória constante) e
  o id do item cabe em `GPUTREE_ITEM_BITS` bits no nó da árvore (retail
  0,0001, 8919 itens frequentes, aborta em `cst_to_gputree`).
- Largura da BFS: um nível com dezenas de milhões de tabelas estoura a memória
  da GPU (T10I4D100K 0,0001: `cudaMalloc` da tabela do próximo nível) ou o pool
  de offsets mesmo com `GFPG_CAP=16` (mushroom 0,01, 90 M itemsets).
- Fator de carga 1,3 (o do README dos autores para accidents) **perde
  itemsets sem aviso** nos suportes reduzidos: accidents 0,2 dá 889 287 de
  889 883, 0,15 dá 2 671 429 de 2 676 381 (determinístico), e 0,1 aborta com a
  tabela hash cheia. Com 1,0 as quatro configurações saem idênticas. No
  benchmark, accidents usa 1,3 no conjunto principal (saída correta) e 1,0 no
  reduzido (`GFPG_LF=1.0`).
