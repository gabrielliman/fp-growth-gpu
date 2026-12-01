# FP-Growth inteiramente em GPU

Implementação em CUDA do FP-Growth em que **todas as fases do núcleo rodam na
GPU**: contagem de suporte, pré-processamento, construção da FP-tree e mineração
recursiva, incluindo a geração da saída. A saída é idêntica, byte a byte, à de
um FP-Growth sequencial em C++, que por sua vez é idêntica à referência de
Christian Borgelt.

Autores: Gabriel Lima Nunes e Matheus Batista Pederzini de Oliveira.

## Ideias principais

- **Construção da FP-tree sem inserções.** Com as transações ordenadas
  lexicograficamente, os nós da árvore são exatamente os prefixos distintos.
  Identificadores, pais e contadores saem do vetor de maiores prefixos comuns
  (LCP), de uma soma de prefixos e de consultas de mínimo numa *sparse table*,
  sem atômicos. A mesma rotina constrói a árvore global (grade inteira) e cada
  árvore condicional (um bloco de threads).
- **Mineração com blocos persistentes.** Uma fila global de tarefas sem travas
  distribui os subproblemas; cada bloco guarda a pilha da recursão e as árvores
  condicionais numa arena de duas pontas; uma regra adaptativa decide quando
  uma subárvore vira tarefa nova. Árvores condicionais gigantes são
  pré-construídas pela grade inteira, e estouros de arena são refeitos em lote.
- **Saída na GPU.** Uma passada otimista única grava os conjuntos, que são
  formatados e ordenados na GPU numa forma canônica antes de voltar ao host.

## Resultados

RTX 4090, 69 configurações de 12 bases em três regimes (médias geométricas;
mediana de 5 execuções por configuração):

| | Suporte padrão (24) | Suporte baixo (24) | Bases grandes (21) |
| --- | ---: | ---: | ---: |
| Núcleo vs. sequencial | 12,5× | 25,8× | 55,9× |
| Ponta a ponta vs. melhor CPU (sequencial, Borgelt, OpenMP 24 threads) | 2,8× | 3,5× | 11,0× |
| Núcleo vs. melhor base em GPU (Apriori, Eclat) | 7,3× | 32,5× | 11,2× |

Todas as 2.415 execuções do benchmark principal produziram saída idêntica à do
sequencial. Os dados brutos estão em `results/` (seção [Resultados
incluídos](#resultados-incluídos)).

## Requisitos

- GPU NVIDIA e CUDA 12 (testado com 12.4; o nvcc 12.4 exige g++ ≤ 13 como
  compilador do host, que o CMake escolhe sozinho se `g++-13` existir);
- CMake ≥ 3.24;
- Python 3 com os pacotes de `requirements.txt` (pandas, matplotlib, cmake).

## Começando

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
export PATH=$PWD/.venv/bin:$PATH PY=$PWD/.venv/bin/python3
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j
./scripts/download_data.sh                 # bases do FIMI e webdocs em data/
./build/tests                              # suíte de testes (código != 0 em falha)
./build/fpg_seq data/chess.dat --minsup 0.6 --out seq.txt
./build/fpg_gpu data/chess.dat --minsup 0.6 --mine=dynamic --out gpu.txt
cmp seq.txt gpu.txt && echo "saídas idênticas"
```

## Reproduzindo os experimentos

```bash
# Bases grandes (geradas, não versionadas)
./scripts/build_ibmgen.sh                                  # T10I4D10M e T40I10D1M
for k in 2 4 8; do $PY scripts/replicate.py data/kosarak.dat $k data/kosarak_x$k.dat; done

# Corretude, validação contra Borgelt, benchmarks, figuras e tabelas
PY=$PY ./scripts/run_all.sh                                # suportes padrão  -> results/
STEPS="bench report" FPG_SET=low   PY=$PY ./scripts/run_all.sh   # suporte baixo -> results/low_support/
STEPS="bench"        FPG_SET=large PY=$PY ./scripts/run_all.sh   # bases grandes -> results/large/

# Experimentos complementares
for s in common low large; do FPG_SET=$s $PY scripts/bench.py escala; done   # número de blocos
FPG_SET=common $PY scripts/bench.py threads                # OpenMP com 1 a 24 threads
$PY scripts/bench_grain.py                                 # sensibilidade ao grain
FPG_SET=no_output $PY scripts/bench.py main                # só mineração, sem gravar a saída
```

Toda execução de benchmark compara o hash da sua saída com o do sequencial e é
marcada como inválida (`valido=0`) se houver diferença. As medições usam uma
única GPU, escolhida por `FPG_GPU_BUS`; o [TUTORIAL.md](TUTORIAL.md) descreve
cada programa, opção, experimento e o esquema dos CSVs.

## Resultados incluídos

| Caminho | Conteúdo |
| --- | --- |
| `results/raw.csv`, `runs.csv` | tempo por etapa e resumo de cada execução, suportes padrão |
| `results/low_support/`, `results/large/` | o mesmo para suporte baixo e bases grandes |
| `*/ablacao.csv` | ablação: cada otimização desligada no código final |
| `*/memoria.csv` | memória de pico no host e na GPU |
| `*/escala_blocos.csv` | escalabilidade com o número de blocos persistentes |
| `*/ocupacao.csv` | threads por bloco, blocos por SM e memória compartilhada da mineração (`ocupacao_relatorio.md`) |
| `results/grain.csv`, `results/grain_auto/` | sensibilidade ao *grain* |
| `results/threads.csv` | escalabilidade do OpenMP |
| `results/blocks/`, `results/low_support/blocks/` | tempo ocupado por bloco, mapeamentos estático e dinâmico |
| `results/no_output/` | modo só-mineração |
| `results/micro/` | limites de hardware e estatísticas das configurações |
| `results/tests.txt`, `stress_dynamic.txt` | resultado da suíte de testes e do teste de estresse |
| `results/fig_*.png`, `tables.md` | figuras e tabelas geradas por `scripts/plots.py` |

## Estrutura

```
src/common/     leitura FIMI → CSR, saída canônica, timers, argumentos
src/seq/        FP-Growth sequencial (oráculo de corretude) e versão OpenMP
src/gpu/        preprocess.cu, build_tree.cu + tree_core.cuh, mine.cu, main_gpu.cu
src/baselines/  Apriori e Eclat em GPU com bitsets verticais
src/tools/      ferramentas auxiliares (leitura paralela, canonização)
tests/          suíte de testes, microbenchmark e bases minúsculas com saída esperada
scripts/        dados, validação, benchmarks, figuras e relatório
results/        medições usadas na publicação
third_party/    fpgrowth de C. Borgelt (referência)
```
