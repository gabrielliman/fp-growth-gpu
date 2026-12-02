# Tutorial: como rodar tudo (e cada parte separadamente)

Este guia leva de um clone limpo até os benchmarks, gráficos e relatórios.
Cada seção pode ser seguida isoladamente, desde que o build (seção 3) e
os dados (seção 2) já existam.

Para a visão geral do projeto e dos resultados, veja o [README.md](README.md).

## Sumário

0. [Mapa do repositório](#0-mapa-do-repositório)
1. [Pré-requisitos e instalação](#1-pré-requisitos-e-instalação)
2. [Dados](#2-dados)
3. [Compilação](#3-compilação)
4. [Executar cada programa](#4-executar-cada-programa)
5. [Testes e validação](#5-testes-e-validação)
6. [Máquina compartilhada: GPU fixa e limite de memória](#6-máquina-compartilhada-gpu-fixa-e-limite-de-memória)
7. [Benchmarks](#7-benchmarks)
8. [Gráficos, tabelas e relatórios](#8-gráficos-tabelas-e-relatórios)
9. [Tudo de uma vez: `run_all.sh`](#9-tudo-de-uma-vez-run_allsh)
10. [Onde mexer no código](#10-onde-mexer-no-código)
11. [Problemas comuns](#11-problemas-comuns)

---

## 0. Mapa do repositório

```
CMakeLists.txt        alvos: fpg_seq, fpg_gpu, fpg_apriori_gpu, fpg_eclat_gpu, tests, microbench
src/common/           leitura FIMI → CSR, saída canônica, timers, argumentos, CUDA_CHECK
src/seq/              FP-Growth sequencial (baseline e oráculo de corretude)
src/gpu/              FP-Growth em GPU: preprocess.cu, build_tree.cu + tree_core.cuh, mine.cu, main_gpu.cu
src/baselines/        Apriori e Eclat em GPU com bitsets verticais (comparação)
tests/                tests.cu (suíte), microbench.cu (limites do hardware), data/ (bases minúsculas)
scripts/              download, validação, benchmarks, gráficos, relatório
results/              CSVs e gráficos das medições (ver seção 7)
third_party/borgelt/  fpgrowth de C. Borgelt (referência de corretude e baseline)
third_party/gfpg/     GFPG-LLMA (FP-Growth em GPU de Wu et al.): patch e notas; ver README_terceiros.md
```

`data/` (datasets), `build/` e `reports/` (relatórios gerados) não são versionados.

## 1. Pré-requisitos e instalação

### 1.1 Obrigatórios

| Item | Versão usada | Observação |
| --- | --- | --- |
| GPU NVIDIA | RTX 4090 (sm_89) | qualquer GPU com CUDA 12 serve; a arquitetura é detectada |
| CUDA Toolkit | 12.4 | traz Thrust e CUB; nenhuma outra biblioteca de GPU é usada |
| Compilador C++17 aceito pelo nvcc | g++ 13 | **nvcc 12.4 não aceita g++ ≥ 14**; o CMake escolhe `g++-13` sozinho se existir |
| CMake | ≥ 3.24 | se o sistema não tiver, instale no venv (abaixo) |
| Python 3 | 3.13 | com pandas, matplotlib e numpy |
| `systemd-run --user` | — | usado para limitar a memória de cada execução (seção 6) |

### 1.2 Ambiente Python (inclui o cmake)

Sem mexer no sistema:

```bash
python3 -m venv ../.venv
../.venv/bin/pip install -r requirements.txt
export PATH=$PWD/../.venv/bin:$PATH      # deixa o cmake do venv no PATH
```

Nos exemplos abaixo, `PY` é esse interpretador: `PY=$PWD/../.venv/bin/python3`.

### 1.3 Opcionais

- **Referência de Christian Borgelt** (valida o sequencial):
  ```bash
  mkdir -p ../ref && cd ../ref
  curl -sL https://borgelt.net/src/fpgrowth.tar.gz | tar xz
  make -C fpgrowth/src          # gera ../ref/fpgrowth/src/fpgrowth
  cd -
  ```

## 2. Dados

```bash
./scripts/download_data.sh
```

Baixa chess, mushroom, retail, T10I4D100K, kosarak e accidents para `data/`.
O site FIMI original está fora do ar; o script usa o espelho da Wayback
Machine (kosarak e accidents vêm como `.gz`, porque o `.dat` do espelho vem
truncado). Também baixa o webdocs (1,7 M transações, 1,4 GB descompactado),
usado só no conjunto `large`.

Bases grandes do conjunto `large` (não versionadas):

```bash
./scripts/build_ibmgen.sh            # gerador IBM Quest -> data/T10I4D10M.dat e data/T40I10D1M.dat
for k in 2 4 8; do $PY scripts/replicate.py data/kosarak.dat $k data/kosarak_x$k.dat; done
```

O gerador IBM Quest (versão de M. Zaki) não tem licença declarada, então o
script o baixa num commit fixo para `build/ibmgen_src` e compila lá. A semente
é fixa: rodar de novo gera bytes idênticos. As bases replicadas têm um teste
de corretude barato: no mesmo suporte relativo, os itemsets são os mesmos e os
suportes ficam multiplicados por k:

```bash
./build/fpg_seq data/kosarak.dat    --minsup 0.002 --out results/tmp/k1.txt
./build/fpg_seq data/kosarak_x4.dat --minsup 0.002 --out results/tmp/k4.txt
$PY scripts/check_replicated.py results/tmp/k1.txt results/tmp/k4.txt 4   # OK 39464 itemsets, suportes x4
```

Para conferir as estatísticas:

```bash
for f in data/*.dat; do ./build/fpg_seq $f --stats; done
# dataset,transações,itens distintos,tamanho médio,tamanho máximo,maior id
```

## 3. Compilação

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
./scripts/build_borgelt.sh build     # baseline de CPU de Borgelt (opcional)
./scripts/build_gfpg.sh build        # GFPG-LLMA, FP-Growth em GPU de terceiros (opcional)
./scripts/build_nusy.sh build        # fpgrowth-cuda, FP-Growth híbrido de terceiros (opcional)
```

Alvos gerados em `build/`:

| Binário | O que é |
| --- | --- |
| `fpg_seq` | FP-Growth sequencial em C++ |
| `fpg_omp` | FP-Growth multi-thread na CPU (OpenMP), baseline justa para a GPU |
| `fpg_gpu` | FP-Growth com contagem, pré-processamento, construção e mineração na GPU |
| `fpg_apriori_gpu` | Apriori em GPU (estilo GPApriori) |
| `fpg_eclat_gpu` | Eclat em GPU (estilo Frontier Expansion) |
| `fpg_jiang_gpu` | PFP-growth de Jiang e Meng (2017), reimplementado |
| `fpg_arour_gpu` | gpuFP-growth+ de Arour e Belkahla (2014), reimplementado em CUDA |
| `tests` | suíte de testes de corretude |
| `microbench` | banda D2D, banda H2D e radix sort de referência |
| `fpg_canon` | converte uma saída `itens (suporte)` em qualquer ordem para a forma canônica |
| `fpgrowth_borgelt`, `fpg_borgelt` | `build_borgelt.sh`: fpgrowth de Borgelt 6.21 e o wrapper com a nossa interface |
| `gfpg/gfpg_lf*`, `fpg_gfpg` | `build_gfpg.sh`: GFPG-LLMA (4 variantes) e o wrapper com a nossa interface |
| `nusy/fpgrowth_cuda`, `fpg_nusy` | `build_nusy.sh`: fpgrowth-cuda e o wrapper com a nossa interface |

Para outro compilador host: `-DCMAKE_CUDA_HOST_COMPILER=/caminho/g++`. O build
usa `-O3` e `-Wall -Wextra` e deve sair sem warnings.

## 4. Executar cada programa

Todos recebem um arquivo FIMI (uma transação por linha, itens inteiros) e o
suporte mínimo como **fração**; a contagem absoluta é `ceil(minsup · n)`.

### 4.1 Formato de saída e de tempos

- `--out arquivo`: saída **canônica**, uma linha por itemset, `i1 i2 … (suporte)`,
  itens em ordem crescente de id e linhas ordenadas byte a byte. Duas saídas
  se comparam com `cmp`. Com `--out-order any`, as mesmas linhas em qualquer
  ordem (seção 4.8).
- **stdout**: uma linha CSV por etapa, `impl,dataset,minsup,etapa,tempo_ms`. As
  etapas são `leitura`, `transferencia_h2d`, `contagem`, `preprocessamento`,
  `construcao` (e subetapas `construcao_sort`, `_lcp`, `_scan`, `_nos`,
  `_sparse`, `_pais`, `_contadores`, `_cabecalho`), `mineracao` (e
  `mineracao_preparacao`, `_passada1`, `_passada2`), `transferencia_d2h` (na GPU com
  `--out`, as subetapas `transferencia_d2h_formatacao` e, na saída canônica,
  `transferencia_d2h_ordenacao`),
  `escrita` e `total`.
- `inicializacao_gpu` (só nos binários de GPU): criação do contexto, carregamento
  dos kernels e do memory pool. É medida à parte e **não entra no `total`**. Os
  binários exportam `CUDA_MODULE_LOADING=EAGER` (a menos que você defina outro
  valor), para que os kernels sejam carregados aqui e não no primeiro
  lançamento, dentro das etapas.
- **stderr**: resumo `chave=valor` (itens frequentes, nós da árvore, itemsets,
  tarefas, estouros, desbalanceamento, memória, barramento PCI; `pre_construidas` e
  `pre_construidas_estouros` contam as raízes pré-construídas na árvore global e nas
  árvores projetadas dos estouros).

### 4.2 Sequencial

```bash
./build/fpg_seq data/chess.dat --minsup 0.6 --out seq.txt
./build/fpg_seq data/chess.dat --minsup 0.6 --dump-tree arvore.txt   # FP-tree em texto
./build/fpg_seq data/kosarak.dat --minsup 0.001 --no-mine            # só até a construção
```

### 4.3 GPU

```bash
./build/fpg_gpu data/chess.dat --minsup 0.6 --mine=dynamic --out gpu.txt
cmp seq.txt gpu.txt && echo idênticas
```

| Opção | Efeito |
| --- | --- |
| `--mine=static\|dynamic` | mineração estática (um bloco por item) ou dinâmica (fila global); padrão `static` |
| `--grain auto\|N` | na dinâmica, árvores condicionais com base ≥ N itens vão para a fila; `auto` (padrão) usa N = `--grain-min` (padrão 16) e só publica quando a fila tem menos de `--fila-demanda` × blocos tarefas esperando (padrão 2; 0 = sem limite). O pool da fila é reciclado (blocos por classe de tamanho, devolvidos ao fim de cada tarefa) |
| `--count=v1\|v2\|auto` | contagem com atômicos globais (v1), histograma em memória compartilhada (v2) ou automático (padrão: v2 se os ids cabem em até 8 faixas de 12 k, v1 acima disso; no webdocs, com 5,3 M ids, o v2 relê a base 432 vezes e leva 621 ms contra 12 ms do v1) |
| `--build-sort=auto\|merge\|radix` | ordenação das transações na construção: merge sort (de bloco até 16 k transações, do Thrust acima) ou radix por rodadas com vários ranks por chave de 64 bits e cauda por comparação; `auto` (padrão) usa radix até 16 k e acima de 256 k transações e merge entre os dois |
| `--debug` | compara suportes, CSR, árvore e itemsets com o sequencial e imprime OK/FALHOU |
| `--dump-tree f` | FP-tree global no mesmo formato do sequencial |
| `--no-mine` | para após a construção |
| `--block-stats f.csv` | tempo, tarefas e itemsets de cada bloco (instrumentação com `clock64`) |
| `--task-log f.csv` | uma linha por árvore condicional construída na mineração: início e fim (µs, `%globaltimer`), bloco, profundidade, base e nós (para achar o caminho crítico) |
| `--prebuild-min N`, `--prebuild-rel X`, `--prebuild-lmin L`, `--prebuild-amostra S` | dinâmica: raízes com base ≥ N (padrão 60000) podem ter a árvore de primeiro nível construída antes do kernel pela grade inteira, todas juntas, e entram na fila uma tarefa por filho. Escolhidas: o prefixo (em ordem de base) que minimiza o tempo estimado (pré-construção + caminho crítico + reserva das arenas; X multiplica o custo por item da construção num bloco, padrão 1; `--prebuild-rel 0` pega todas ≥ N) e, das que não caberiam na arena pela estimativa conservadora, as de caminho filtrado médio ≥ L itens (padrão 4) ou que estourariam mesmo com a árvore quase vazia, pela base filtrada estimada por amostragem (~16 mil itens por raiz; S fixa o passo da amostra, 1 = exata). `--prebuild-min 0` desliga. Com `--task-log X`, as grandezas de cada raiz vão para `X.raizes.csv` |
| `--blocks N` | limita os blocos (arenas) da mineração; o padrão é o máximo residente (testes de espera na fila) |
| `--smem-kb K` | memória compartilhada dinâmica por bloco da mineração (histograma condicional); padrão 22. Com 256 threads cabem 2 blocos por SM de qualquer forma (os registradores limitam); 22 KB deixa mais L1 que 40 KB (o valor dos resultados do artigo) e a mineração fica ~5% mais rápida (`bench.py ocupacao`) |
| `--estouros lote\|serie` | dinâmica: tarefas que estouram a arena são tratadas em lote (`lote`, padrão: as árvores de todos os conjuntos estourados de um lançamento são construídas juntas a partir da árvore global, ou da árvore pré-construída da raiz, e mineradas num lançamento só) ou uma a uma (`serie`: projeção sobre a base, construção e lançamento próprios para cada uma) |
| `--count-bench N` | mede os kernels de contagem v1 e v2 (média de N lançamentos) e sai |
| `--arena-kb K` | arena por bloco em KB; valores pequenos forçam o caminho de estouro |
| `--pool-mb M`, `--queue Q` | pool e capacidade da fila da dinâmica (testes de degradação) |
| `--device D` | índice CUDA (prefira fixar a GPU pela seção 6) |

Exemplo de verificação completa de uma configuração:

```bash
./build/fpg_gpu data/kosarak.dat --minsup 0.002 --mine=dynamic --debug
# [debug] suportes OK, tabela de ranks OK, CSR OK, nós OK, FP-tree OK, contadores OK,
#         cabeçalho OK (2x), itemsets idênticos ao sequencial OK
```

### 4.4 Apriori e Eclat em GPU

```bash
./build/fpg_apriori_gpu data/chess.dat --minsup 0.8 --out apriori.txt
./build/fpg_eclat_gpu   data/chess.dat --minsup 0.8 --out eclat.txt [--pool-slots N]
```

Mesmo formato de saída e de CSV; as saídas são idênticas à do sequencial.

### 4.5 Modo só-mineração (`--no-output`)

`fpg_seq`, `fpg_omp`, `fpg_gpu` e `fpg_borgelt` aceitam `--no-output`: os
itemsets não são guardados nem escritos (sem a etapa `escrita` e, na GPU, sem
D2H dos itemsets), e o stderr traz o resumo da saída:

```
itemsets=574431 soma_suportes=... hash_saida=3f2a...
```

O hash é a soma de um hash por itemset (ids originais, tamanho e suporte), então
não depende da ordem dos itemsets nem dos itens: duas implementações certas dão
o mesmo resumo. Para obter o resumo de um arquivo de saída qualquer:

```bash
./build/fpg_canon --summary saida.txt
```

O Borgelt sem saída só informa a contagem de itemsets. Serve para medir a
mineração sem o custo de guardar e escrever a saída e para rodar configurações
cuja saída não cabe na RAM (kosarak abaixo de 0,0008).

### 4.6 Baselines de CPU: OpenMP e Borgelt

```bash
./build/fpg_omp data/kosarak.dat --minsup 0.001 --threads 24 --out omp.txt
./build/fpg_borgelt data/kosarak.dat --minsup 0.001 --out borgelt.txt
```

- `fpg_omp`: mesmas etapas e mesma saída do `fpg_seq`, com contagem,
  pré-processamento e mineração em paralelo. Sem `--threads`, usa
  `OMP_NUM_THREADS` ou todas as threads.
- `fpg_borgelt`: roda `build/fpgrowth_borgelt` com o suporte absoluto da nossa
  regra e imprime as fases medidas pelo próprio Borgelt (`leitura`,
  `preprocessamento`, `mineracao_escrita`, `total`). A saída é convertida para a
  forma canônica com `fpg_canon` depois do tempo medido. O Borgelt original
  (`third_party/borgelt/`) recebe só um patch de medição em `build_borgelt.sh`
  (relógio de parede, resolução de 1 µs).

### 4.6.1 FP-Growth em GPU de terceiros: GFPG-LLMA, fpgrowth-cuda e reimplementações

```bash
./build/fpg_gfpg data/kosarak.dat --minsup 0.002 --out gfpg.txt [--variant orig]
./build/fpg_nusy data/kosarak.dat --minsup 0.002 --out nusy.txt
./build/fpg_jiang_gpu data/kosarak.dat --minsup 0.002 --out jiang.txt
./build/fpg_arour_gpu data/kosarak.dat --minsup 0.002 --out arour.txt
./scripts/valida_literatura.sh build "common low"   # as duas reimplementações contra o sequencial
PY=$PY ./scripts/bench_terceiros.sh            # common, low e large -> results/comparacao_gpu/
$PY scripts/relatorio_terceiros.py             # results/comparacao_gpu/relatorio.md
```

- `fpg_gfpg`: GFPG-LLMA (Wu et al., 2019) com a correção de uma corrida no
  hash (`--variant orig` roda a dos autores, cuja saída é errada e muda a cada
  execução). Etapas `leitura`, `preprocessamento`, `construcao` (CPU, código de
  Borgelt), `mineracao` (GPU) e `total`; os itemsets ficam na GPU e só são
  copiados e postos na forma canônica depois do tempo medido. Bloco e fator de
  carga por base como no README dos autores. Detalhes e limites em
  `third_party/gfpg/README.md`.
- `fpg_nusy`: fpgrowth-cuda (árvore e recursão na CPU com OpenMP, contagens na
  GPU), sem alterações; etapas `leitura`, `construcao`, `mineracao`, `escrita`
  e `total` do próprio binário.
- `fpg_jiang_gpu` e `fpg_arour_gpu`: reimplementações dos artigos de Jiang e
  Meng (PFP-growth, 2017) e Arour e Belkahla (gpuFP-growth+, 2014), que não têm
  código. Contagem, pré-processamento e `construcao` (FP-tree e FP-array) na
  CPU, como nos artigos; `mineracao` na GPU; `transferencia_d2h` traz os
  itemsets e monta a lista; `escrita` grava a saída canônica. O PFP-growth
  falha com "memória da GPU insuficiente" quando os candidatos de um nível não
  cabem. Desenho e escolhas em `src/baselines/literatura.cuh` e
  `third_party/README_terceiros.md`.
- O cuda-fp-growth (estilo Wang e Yuan) não roda: ver
  `third_party/README_terceiros.md`.

### 4.7 Leitura paralela

Todas as nossas implementações (`fpg_seq`, `fpg_omp`, `fpg_gpu`, Apriori e
Eclat) leem a base com `read_fimi`, que mapeia o arquivo (`mmap`) e o
interpreta em pedaços de pelo menos 1 MB, um por thread.
O Borgelt continua com a leitura dele.

`fpg_gpu` (sem `--debug`) usa `gpu::read_upload`: cada thread copia
a sua parte para a GPU assim que termina de interpretá-la, e a base é montada
na GPU, sem juntar as partes no host. Nesse caso, a etapa `leitura` inclui as
cópias das partes, e `transferencia_h2d` é só a montagem na GPU. O maior id da
base (tamanho do histograma) é calculado na GPU, dentro da `contagem`.

| Variável | Efeito |
| --- | --- |
| `FPG_READ_THREADS=N` | threads da leitura (padrão: todas as da máquina, 24) |
| `FPG_READ_PROFILE=1` | imprime no stderr o tempo de cada fase da leitura |

```bash
./build/fpg_read data/kosarak.dat --check      # CSR idêntico ao da leitura sequencial com 1, 2, 4, 12 e 24 threads
./build/fpg_read data/kosarak.dat --bench 5    # leitura,<dataset>,<threads|seq>,<ms>
```

### 4.8 Saída em qualquer ordem (`--out-order any`)

`fpg_seq`, `fpg_omp`, `fpg_gpu`, `fpg_apriori_gpu` e `fpg_eclat_gpu` aceitam
`--out-order canonical|any` (padrão `canonical`). Com `any`, a saída tem as
mesmas linhas `i1 i2 … (suporte)`, mas na ordem em que a mineração as produz e
com os itens na ordem da busca, sem ordenar (é como o Borgelt escreve). Na GPU, as linhas são formatadas na própria GPU e o host só
grava o texto.

A saída não se compara mais com `cmp`; para validar:

```bash
./build/fpg_gpu data/chess.dat --minsup 0.6 --mine=dynamic --out any.txt --out-order any
./build/fpg_canon any.txt canon.txt && cmp canon.txt ref.txt   # forma canônica, igual à do sequencial
./build/fpg_canon --summary any.txt                            # resumo independente da ordem
```

`--debug` também funciona com `--out-order any`. `FPG_WRITE_PROFILE=1` separa
as fases da escrita nos dois modos.

**Ao medir à mão, apague o arquivo de saída antes de cada execução:** gravar
por cima de um arquivo existente custa ~1 s a mais no fechamento (ext4 força a
escrita dos dados de um arquivo truncado e regravado). O `bench.py` já apaga a
saída depois de cada execução.

### 4.9 Escrita: ordem canônica na GPU e formatação paralela no host

Na GPU com `--out`, a saída canônica é formatada **e ordenada na GPU** (radix
sort das linhas por rodadas de 16 bytes) e o host só grava o texto pronto. Nas
implementações de CPU (sequencial, OpenMP, Apriori e Eclat), a escrita formata
e ordena em paralelo. A saída é a mesma, byte a byte.

O texto da saída da GPU (canônica ou em qualquer ordem) fica na GPU até a
escrita: a etapa `escrita` copia em pedaços de 8 MB e grava cada
um, com uma thread auxiliar copiando o pedaço seguinte durante a gravação
(dois buffers de 8 MB com páginas grandes; uma saída de até 8 MB é copiada de
uma vez).
Assim, na GPU, `transferencia_d2h` tem a formatação, a ordenação e a junção do
texto na GPU, e a cópia para o host entra na `escrita`.

| Variável | Efeito |
| --- | --- |
| `FPG_WRITE_THREADS=N` | threads da escrita no host (padrão: todas as da máquina, 24) |
| `FPG_WRITE_PROFILE=1` | imprime no stderr o tempo de formatação, ordenação e gravação |

## 5. Testes e validação

### 5.1 Suíte de testes

```bash
./build/tests                 # 4506 verificações: bases à mão, casos de borda (inclusive prefixos no fim da janela do radix), 30 aleatórias, árvores ponderadas, arena sem estouros, resumo da saída, caminhos únicos longos, contagem com muitos ids, leitura paralela, saída em qualquer ordem, ordem canônica na GPU, escrita paralela, leitura direto para a GPU, construção com merge e com radix, pré-construção das raízes gigantes (5 variantes, também nas árvores dos estouros), grain auto sob pressão (pool, fila, blocos), passada única com capacidade inicial pequena (tentativas abortadas), estouros em lote e em série (inclusive com estouro forçado em vários níveis)
./build/tests --no-mining     # só pré-processamento e árvore (mais rápido)
./build/tests --with-eclat    # inclui o Eclat em GPU
```

### 5.2 GPU × sequencial em datasets reais

```bash
./scripts/validate_gpu.sh "--mine=dynamic" chess:0.6 kosarak:0.002 accidents:0.4
./scripts/validate_gpu.sh "--mine=static --arena-kb 512" kosarak:0.002   # força estouros de arena
./scripts/validate_gpu.sh "--mine=dynamic --grain 0 --queue 4" chess:0.6 # fila cheia
```

Cada caso roda `fpg_gpu --debug` e imprime `OK`/`FAIL` com itemsets, tarefas,
tarefas enfileiradas e estouros. Para validar os binários de desenvolvimento,
use `FPG_BUILD_DIR=build-dev`.

### 5.3 Sequencial × Borgelt

```bash
./scripts/build_borgelt.sh build && ./scripts/check_reference.sh build/fpgrowth_borgelt
```

Compara 12 configurações (chess, mushroom, retail, T10I4D100K). Usa
`scripts/canon.py` para normalizar a saída do Borgelt.

### 5.4 Estresse da mineração dinâmica

```bash
./scripts/stress_dynamic.sh > results/stress_dynamic.txt   # 7 configs × 4 grains (0, 256, 4096, auto) × 20 repetições
REPS=3 ./scripts/stress_dynamic.sh                         # versão curta
```

Cada execução tem timeout (detecta deadlock) e a saída é comparada com a do
sequencial.

## 6. Máquina compartilhada: GPU fixa e limite de memória

A máquina original é compartilhada e tem duas RTX 4090 em links PCIe
diferentes (x16 e x4). Três regras valem para todos os scripts:

1. **Uma GPU só.** Todas as medições usam a placa do barramento
   `FPG_GPU_BUS` (padrão `00000000:01:00.0`, o slot x16). `scripts/gpu_env.sh`
   (shell) e `scripts/gpuutil.py` (Python) a passam ao CUDA pelo UUID. Em outra
   máquina, veja o barramento com
   `nvidia-smi --query-gpu=index,pci.bus_id,pcie.link.width.current --format=csv`
   e exporte `FPG_GPU_BUS`. Para rodar à mão na mesma GPU:
   `source scripts/gpu_env.sh` antes dos comandos.
2. **Esperar, nunca interromper.** Se houver processo de outro usuário na
   GPU fixa, os benchmarks esperam 60 s e tentam de novo. Nenhum script mata
   processos.
3. **Limite de memória por execução.** Cada processo pesado roda em
   `systemd-run --user --scope -p MemoryMax=20G` (ajustável por
   `FPG_MEM_LIMIT`). Se estourar, só o nosso processo morre; o OOM killer
   global não chega a escolher processos de outros usuários.

Saídas temporárias dos benchmarks ficam em `results/tmp/` (disco), não em
`/tmp`, que nesta máquina é tmpfs e consome RAM.

## 7. Benchmarks

### 7.1 Conjuntos de thresholds

Definidos em `scripts/gpuutil.py` e escolhidos por `FPG_SET`:

| `FPG_SET` | Suportes | Saídas em |
| --- | --- | --- |
| `common` (padrão) | os mais usados na literatura FIMI: chess 0,8–0,5; mushroom 0,3–0,05; accidents 0,8–0,3; T10I4D100K, retail, kosarak 0,01–0,001 | `results/` |
| `low` | reduzidos, para o sequencial levar de 0,16 s a ~50 s | `results/low_support/` |
| `no_output` | só mineração (`--no-output`): as configurações mais pesadas do `low` e kosarak 0,00085, 0,0008 e 0,00075 | `results/no_output/` |
| `large` | bases grandes: webdocs 0,2–0,08; T10I4D10M 0,001–0,0001; T40I10D1M 0,01–0,0025; kosarak ×1, ×2, ×4 e ×8 em 0,002, 0,001 e 0,00085 | `results/large/` |

`MID` (no mesmo arquivo) é o suporte intermediário usado nos experimentos de
grain e de blocos.

### 7.2 Cada experimento separadamente

Todos aceitam `FPG_SET` e `REPS` (medidas por configuração, padrão 5, mais 1
de aquecimento descartada). Toda execução tem o hash da saída comparado com o
do sequencial; uma diferença marca a medida como inválida (`valido=0`).

| Comando | O que mede | Gera |
| --- | --- | --- |
| `$PY scripts/bench_build.py` | construção da árvore GPU × sequencial, com subetapas (`--no-mine`) | `build.csv` |
| `$PY scripts/bench.py main` | todas as implementações (`seq`, `cpu_borgelt`, `cpu_omp`, `gpu_static`, `gpu_dynamic`, `gpu_apriori`, `gpu_eclat`, e as de terceiros `gpu_gfpg`, `gpu_gfpg_orig`, `gpu_nusy`, `gpu_jiang`, `gpu_arour`; `FPG_IMPLS` restringe as implementações e `FPG_DATASETS` os datasets; `FPG_RESULTS_DIR` grava noutro diretório) em todas as configurações | `raw.csv`, `runs.csv` |
| `$PY scripts/bench.py threads` | `fpg_omp` com 1, 2, 4, 8, 12 e 24 threads no suporte `MID`, com a carga da máquina | `threads.csv` |
| `$PY scripts/bench.py grain` | dinâmica com grain 0, 16, 64, 256, 1024, 4096 e `auto` no suporte `MID` | `grain.csv` |
| `$PY scripts/bench_grain.py` | dinâmica `--no-output` com vários grains (`GRAINS=0,8,…,auto,auto/G/K`; `auto/G/K` = `--grain-min G --fila-demanda K`) em todas as configurações dos três conjuntos, com itens frequentes, nós e transações | `results/grain_auto/varredura.csv` |
| `$PY scripts/bench.py blocks` | instrumentação por bloco, estática e dinâmica, no `MID` | `blocks/*.csv` |
| `$PY scripts/bench.py ablacao` | ablação: a dinâmica final contra variantes com uma otimização desligada (`estatica`, `grain_64`, `sem_preconstrucao`, `estouros_serie`, `duas_passadas`, `construcao_merge`, `contagem_v1`; lista em `VARIANTES`), em todas as configurações, saída validada | `ablacao.csv` |
| `$PY scripts/bench.py ocupacao` | estudo de ocupação no suporte `MID`: variantes de threads por bloco e de registradores (compiladas por `scripts/build_ocupacao.sh` em `build-ocup/`) e de `--smem-kb`; resumo com `scripts/relatorio_ocupacao.py` (`REPS_OCUPACAO`, padrão 3) | `ocupacao.csv` |
| `$PY scripts/bench.py escala` | dinâmica com 1, 2, 4, …, 256 blocos persistentes (`--blocks`) no suporte `MID`, com o tempo de cada subetapa da mineração (`REPS_ESCALA`, padrão 3) | `escala_blocos.csv` |
| `$PY scripts/bench.py memoria` | memória de pico: RSS do host (`/usr/bin/time`) de todas as implementações e VRAM do `fpg_gpu`, uma execução por configuração | `memoria.csv` |
| `./scripts/config_stats.sh` | itens frequentes, transações, itens pré-processados e nós por configuração | `results/micro/config_stats_<set>.csv` |
| `./build/microbench <n_tx> <n_itens>` | banda D2D, H2D (paginável e pinned) e radix sort de 32/64 bits | stdout (ver `run_all.sh`) |
| `./build/fpg_gpu data/X.dat --count-bench 50` | kernels de contagem v1 e v2 isolados | stdout |

Os quatro primeiros comandos juntos levaram 8 min com `FPG_SET=common` na RTX
4090. Com `FPG_SET=low`, a rodada anterior levou ~2 h (mushroom 0,01 escreve
90 M itemsets por execução).

Com `FPG_SET=no_output` (ou `FPG_NO_OUTPUT=1` com outro conjunto), `bench.py`
roda tudo com `--no-output` e a validade vem do resumo da saída comparado com o
do sequencial (o Borgelt, só pela contagem).

Com `FPG_OUT_ORDER=any`, as nossas implementações rodam com `--out-order any`
(o Borgelt não muda) e a validade vem do resumo do arquivo de saída
(`fpg_canon --summary`, depois do tempo medido), comparado com o do sequencial
no mesmo modo.

`bench.py main` é retomável: configurações (impl, dataset, suporte) já
presentes em `runs.csv` são puladas. Para refazer do zero, apague os CSVs.

### 7.3 Esquema dos CSVs

| Arquivo | Colunas |
| --- | --- |
| `raw.csv` | `impl,dataset,minsup,rep,etapa,tempo_ms,valido` (uma linha por etapa e execução) |
| `runs.csv` | `impl,dataset,minsup,rep,valido,wall_s,pci,itemsets,nos,estouros,enfileiradas,tarefas,desbalanceamento,mem_construcao_MB,mem_mineracao_MB,mem_gpu_pico_MB,blocos` |
| `grain.csv` | `dataset,minsup,grain,rep,valido,mineracao_ms,total_ms,enfileiradas,desbalanceamento` |
| `threads.csv` | `dataset,minsup,threads,rep,valido,contagem_ms,preprocessamento_ms,construcao_ms,mineracao_ms,total_ms,carga_1min` |
| `build.csv` | `dataset,minsup,rep,nos,mem_MB,seq_construcao_ms,` + subetapas da construção |
| `blocks/<impl>_<dataset>.csv` | `mode,launch,block,slot,tasks,itemsets,cycles,busy_cycles,ms,busy_ms` |

## 8. Gráficos, tabelas e relatórios

```bash
(cd scripts && FPG_SET=common $PY plots.py)
#   results/fig_a_construcao_speedup.png   speedup da construção
#   results/fig_b_total_vs_suporte.png     tempo total × suporte (+ fig_b2, só mineração)
#   results/fig_c_etapas.png               tempo por etapa
#   results/fig_d_blocos.png               tempo por bloco, estática × dinâmica
#   results/fig_e_grain.png                efeito do grain
#   results/tables.md                      todas as tabelas, mediana ± desvio

(cd scripts && FPG_SET=low $PY plots.py)     # o mesmo em results/low_support/
$PY scripts/relatorio_ablacao.py            # reports/relatorio_ablacao_memoria.md, fig_j e fig_k
```

`results/` já traz os CSVs, as figuras e as tabelas das medições usadas na
publicação; os comandos acima os refazem a partir dos CSVs. O relatório de
ablação e memória junta os três conjuntos (`common`, `low`, `large`) e é
gravado em `reports/`, que não é versionado.

## 9. Tudo de uma vez: `run_all.sh`

```bash
PY=$PY ./scripts/run_all.sh
```

Etapas, na ordem: `build data tests reference validate stress bench micro report`.
Para rodar só algumas:

```bash
STEPS="build tests validate" ./scripts/run_all.sh                 # só corretude
STEPS="bench micro report" PY=$PY ./scripts/run_all.sh           # benchmarks + relatório (common)
STEPS="bench report" FPG_SET=low PY=$PY ./scripts/run_all.sh     # conjunto reduzido
```

Com `FPG_SET=common`, a etapa `bench` leva ~8 min; o estresse (420 execuções) é
a etapa mais longa.

## 10. Onde mexer no código

| Quero mudar… | Arquivo |
| --- | --- |
| leitura do FIMI, formato CSR | `src/common/fimi.{hpp,cpp}` |
| formato da saída canônica | `src/common/output.{hpp,cpp}` |
| nomes/medição das etapas | `src/common/timer.hpp` e os `main_*` |
| algoritmo sequencial (oráculo) | `src/seq/fpgrowth_seq.cpp` |
| contagem e pré-processamento na GPU | `src/gpu/preprocess.cu` |
| construção da FP-tree (grade) | `src/gpu/build_tree.cu` |
| funções de construção compartilhadas por grade e bloco | `src/gpu/tree_core.cuh` |
| mineração estática e dinâmica, arena, fila, duas passadas, estouro | `src/gpu/mine.cu` |
| interfaces e opções da GPU | `src/gpu/gpu.cuh` |
| linha de comando do `fpg_gpu` | `src/gpu/main_gpu.cu` |
| Apriori/Eclat em GPU | `src/baselines/vertical.cu` |
| testes | `tests/tests.cu` |
| configurações dos benchmarks, GPU fixa, limite de memória | `scripts/gpuutil.py` |

Regra do projeto: toda saída da GPU tem que ser idêntica à do sequencial.
Uma diferença é sempre bug; não ajuste o teste para passar.

## 11. Problemas comuns

| Sintoma | Causa e solução |
| --- | --- |
| `nvcc` reclama da versão do g++ | nvcc 12.4 só aceita g++ ≤ 13; instale `g++-13` ou passe `-DCMAKE_CUDA_HOST_COMPILER` |
| `cmake: command not found` | instale no venv (`pip install cmake`) e ponha `../.venv/bin` no PATH |
| `GPU 00000000:01:00.0 não encontrada` | outra máquina: exporte `FPG_GPU_BUS` com o barramento da sua GPU |
| execução morta com código 137 | estourou o limite de memória do cgroup (saída grande demais); aumente `FPG_MEM_LIMIT` com cuidado numa máquina compartilhada |
| benchmark parado em `[espera] GPU … em uso por outros` | outro usuário está usando a GPU fixa; o script continua sozinho quando ela liberar |
| `ERR_NVGPUCTRPERM` no `ncu` | contadores de desempenho exigem permissão de administrador; não contorne |
