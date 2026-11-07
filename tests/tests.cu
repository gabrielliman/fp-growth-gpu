// Suíte de testes: compara cada etapa da GPU com o sequencial e o sequencial
// com as saídas calculadas à mão.

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <fstream>
#include <iterator>
#include <random>
#include <sstream>
#include <string>
#include <vector>

#include "common/fimi.hpp"
#include "common/output.hpp"
#include "baselines/vertical.cuh"
#include "gpu/gpu.cuh"
#include "seq/fpgrowth_seq.hpp"

using namespace fpg;

namespace {

int g_failures = 0, g_checks = 0;
// Os testes do Eclat em GPU são lentos; só rodam com --with-eclat.
bool g_with_eclat = false;

void expect(bool ok, const std::string& what) {
    ++g_checks;
    if (!ok) {
        ++g_failures;
        std::printf("  FALHOU: %s\n", what.c_str());
    }
}

Csr make_csr(const std::vector<std::vector<int32_t>>& txs) {
    Csr c;
    for (auto t : txs) {
        std::sort(t.begin(), t.end());
        t.erase(std::unique(t.begin(), t.end()), t.end());
        c.items.insert(c.items.end(), t.begin(), t.end());
        c.offsets.push_back(int32_t(c.items.size()));
    }
    return c;
}

std::vector<std::string> read_lines(const std::string& path) {
    std::ifstream f(path);
    std::vector<std::string> v;
    for (std::string l; std::getline(f, l);) v.push_back(l);
    return v;
}

struct SeqResult {
    RankTable ranks;
    Csr pre;
    std::vector<std::string> tree, sets;
};

SeqResult run_seq(const Csr& db, int32_t minsup) {
    SeqResult r;
    r.ranks = build_ranks(count_support(db), minsup);
    r.pre = preprocess(db, r.ranks);
    FPTree t = build_tree(r.pre, r.ranks.n_frequent());
    r.tree = dump_tree(t);
    r.sets = to_canonical_lines(mine(t, minsup), r.ranks.rank_to_id);
    return r;
}

OutputSummary summary_of_lines(const std::vector<std::string>& lines);

// Compara pré-processamento, árvore e (opcionalmente) mineração da GPU com o sequencial.
// TODO 2.13: raízes pré-construídas nas árvores projetadas dos estouros, somadas
// sobre as bases (variante de arena de 32 KB com todas as raízes pré-construídas).
int64_t g_prebuilt_jobs = 0;
int64_t g_forced_ovf = 0, g_forced_ovf_static = 0;  // estouros do gancho force_ovf_depth (arena automática)
int64_t g_p2_sampled = 0;  // raízes com a base filtrada amostrada (TODO 2.3), somadas sobre as bases
int64_t g_p2_long = 0;     // execuções com raízes escolhidas pelo caminho filtrado longo (lmin 0)
int64_t g_batch_sets = 0;  // conjuntos estourados tratados em lote, somados sobre as bases
int64_t g_batch_split = 0;  // lançamentos em lote com memória de 64 KB além dos de 1 KB (divisões)
int64_t g_batch_serial = 0;  // conjuntos de volta em série (memória de 1 KB)

void check_gpu(const std::string& label, const Csr& db, int32_t minsup, bool with_mining) {
    SeqResult s = run_seq(db, minsup);
    int32_t max_id = -1;
    for (int32_t x : db.items) max_id = std::max(max_id, x);
    StageTimes times("test", label, 0);
    gpu::DeviceCsr d = gpu::upload(db, times);
    for (auto k : {gpu::CountKernel::V1, gpu::CountKernel::V2}) {
        gpu::Preprocessed pre = gpu::preprocess(d, max_id, minsup, k, times);
        expect(pre.rank_to_id == s.ranks.rank_to_id, label + ": ranks");
        expect(csr_equal(gpu::download(pre.db), s.pre), label + ": CSR pre-processado");
        if (k == gpu::CountKernel::V1) continue;

        // Etapa 4.1: a mesma árvore com as duas ordenações das transações.
        for (auto how : {gpu::BuildSort::Merge, gpu::BuildSort::Radix}) {
            gpu::DeviceCsr copy;
            copy.items = pre.db.items;
            copy.offsets = pre.db.offsets;
            gpu::BuildOptions o;
            o.sort = how;
            o.cross_check = true;
            gpu::BuildStats st2;
            gpu::DeviceTree t2 = gpu::build_tree(copy, {}, pre.n_frequent, o, times, &st2);
            std::vector<int32_t> it2, c2, p2;
            gpu::download_tree(t2, it2, c2, p2);
            const std::string tag = how == gpu::BuildSort::Merge ? " (merge)" : " (radix)";
            expect(dump_linear_tree(it2, c2, p2) == s.tree, label + ": FP-tree" + tag);
            expect(st2.counts_match, label + ": contadores 3.6 == 3.7" + tag);
        }
        gpu::BuildOptions opt;
        opt.cross_check = true;
        gpu::BuildStats st;
        gpu::DeviceTree tree = gpu::build_tree(pre.db, {}, pre.n_frequent, opt, times, &st);
        std::vector<int32_t> item, count, parent;
        gpu::download_tree(tree, item, count, parent);
        expect(dump_linear_tree(item, count, parent) == s.tree, label + ": FP-tree");
        expect(st.counts_match, label + ": contadores 3.6 == 3.7");

        if (with_mining) {
            // Baselines Apriori e Eclat em GPU.
            baselines::VerticalStats vs;
            Csr pre_host = gpu::download(pre.db);
            std::vector<int32_t> rsup(pre.n_frequent);
            thrust::copy(pre.rank_support.begin(), pre.rank_support.end(), rsup.begin());
            expect(to_canonical_lines(baselines::mine_apriori_gpu(pre_host, pre.n_frequent, rsup, minsup, times, vs),
                                      pre.rank_to_id) == s.sets, label + ": apriori gpu");
            if (g_with_eclat) {
                expect(to_canonical_lines(baselines::mine_eclat_gpu(pre_host, pre.n_frequent, rsup, minsup, times, vs),
                                          pre.rank_to_id) == s.sets, label + ": eclat gpu");
                // Busca em profundidade pura com o pool no limite do pior caso:
                // força lotes pequenos e expansão parcial.
                const int64_t nf = pre.n_frequent;
                expect(to_canonical_lines(baselines::mine_eclat_gpu(pre_host, pre.n_frequent, rsup, minsup, times, vs,
                                                                    nf * (nf + 1) / 2 + nf + 2, true),
                                          pre.rank_to_id) == s.sets, label + ": eclat gpu (pool minimo)");
            }
            for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic}) {
                for (int grain : {0, 64, 1 << 30, gpu::MineOptions::kGrainAuto}) {
                    if (mode == gpu::MineMode::Static && grain != 0) continue;
                    gpu::MineOptions mo;
                    mo.mode = mode;
                    mo.grain = grain;
                    gpu::MineStats ms;
                    ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                    std::string tag = mode == gpu::MineMode::Static ? "static"
                                      : grain < 0                   ? "dynamic/auto"
                                                                    : "dynamic/" + std::to_string(grain);
                    expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, label + ": mineracao " + tag);
                    // Etapa 4.3: o grain usado é o pedido, ou um valor escolhido >= 0.
                    if (mode == gpu::MineMode::Dynamic)
                        expect(grain < 0 ? ms.grain >= 0 : ms.grain == grain, label + ": grain usado " + tag);
                }
            }
            // Etapa 4.3: reciclagem do pool e publicação sob demanda sob pressão:
            // pool de 64 KB (blocos reaproveitados e publicações recusadas), fila
            // de 16 posições, 2 blocos, duas passadas, e grain 0 sem demanda.
            for (int variant = 0; variant < 6; ++variant) {
                static const char* names[] = {" (pool 64 KB)", " (fila 16)", " (2 blocos, demanda 1)",
                                              " (duas passadas)", " (grain 0, pool 64 KB)", " (grain_min 0, sem demanda)"};
                gpu::MineOptions mo;
                mo.mode = gpu::MineMode::Dynamic;
                if (variant == 0 || variant == 4) mo.pool_bytes = size_t(64) << 10;
                if (variant == 1) mo.queue_capacity = 16;
                if (variant == 2) {
                    mo.max_blocks = 2;
                    mo.fila_demanda = 1;
                }
                if (variant == 3) mo.two_pass = true;
                if (variant == 4) mo.grain = 0;
                if (variant == 5) {
                    mo.grain_min = 0;
                    mo.fila_demanda = 0;
                }
                gpu::MineStats ms;
                ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, label + ": grain auto" + names[variant]);
            }
            // TODO 2.13: estouros em lote (árvores dos conjuntos estourados
            // construídas juntas, a partir da árvore global ou da árvore
            // pré-construída da raiz, e mineradas num lançamento só) e em série,
            // com arena de 32 KB (estouros em vários níveis), sem pré-construção
            // (fonte = árvore global) e com todas as raízes pré-construídas
            // (fonte = árvore da raiz), em vários modos de saída.
            for (int lote = 0; lote < 2; ++lote)
                for (int variant = 0; variant < 11; ++variant) {
                    static const char* names[] = {"sem pre-construcao", "todas pre-construidas", "duas passadas",
                                                  "resumo", "2 blocos", "capacidade 16",
                                                  "estouro forcado no sufixo 2", "estouro forcado no sufixo 3",
                                                  "estouro forcado no sufixo 2, sem pre-construcao",
                                                  "memoria de 64 KB (lotes divididos)",
                                                  "memoria de 1 KB (de volta em serie)"};
                    gpu::MineOptions mo;
                    mo.mode = gpu::MineMode::Dynamic;
                    mo.ovf_batch = lote;
                    mo.arena_bytes = size_t(32) << 10;
                    mo.prebuild_min = variant == 0 ? 0 : 1;
                    mo.prebuild_rel = 0;
                    if (variant == 2) mo.two_pass = true;
                    if (variant == 3) {
                        mo.no_output = true;
                        mo.rank_to_id = pre.rank_to_id;
                    }
                    if (variant == 4) mo.max_blocks = 2;
                    if (variant == 5) mo.out_cap_sets = 16;
                    if (variant == 6 || variant == 8) mo.force_ovf_depth = 2;
                    if (variant == 7) mo.force_ovf_depth = 3;
                    if (variant == 8) mo.prebuild_min = 0;
                    if (variant == 9 || variant == 10) mo.force_ovf_depth = 2;
                    if (variant == 9) mo.batch_mem = size_t(64) << 10;
                    if (variant == 10) mo.batch_mem = 1024;
                    gpu::MineStats ms;
                    ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                    const std::string tag =
                        label + ": estouros " + (lote ? "em lote" : "em serie") + " (" + names[variant] + ")";
                    if (variant == 3) expect(ms.summary == summary_of_lines(s.sets), tag);
                    else expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, tag);
                    if (lote) g_batch_sets += ms.n_prebuilt_jobs;
                    if (lote && variant == 9) g_batch_split += ms.n_ovf_batches;
                    if (lote && variant == 10) g_batch_serial += ms.n_ovf_serial;
                }
            // TODO 2.13: passada única com capacidade inicial de 16 itemsets: as
            // tentativas que estouram são abortadas e repetidas com 8x a
            // capacidade (estática e dinâmica, também com arena de 32 KB).
            for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic})
                for (size_t arena : {size_t(0), size_t(32) << 10}) {
                    gpu::MineOptions mo;
                    mo.mode = mode;
                    mo.out_cap_sets = 16;
                    mo.arena_bytes = arena;
                    gpu::MineStats ms;
                    ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                    expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets,
                           label + ": capacidade inicial 16" + (mode == gpu::MineMode::Static ? " static" : " dynamic") +
                               (arena ? " (arena 32 KB)" : ""));
                }
            // Etapa 4.2: todas as raízes pré-construídas (prebuild_min 1), também
            // com arena pequena (estouros dentro das árvores prontas), dois blocos
            // (espera na fila), duas passadas (lotes de raízes) e só o resumo.
            // Raízes com base > 0: itens com algum nó abaixo de outro.
            int64_t with_base = 0;
            {
                std::vector<int32_t> it, ct, pa;
                gpu::download_tree(tree, it, ct, pa);
                std::vector<char> has(pre.n_frequent, 0);
                for (size_t v = 0; v < it.size(); ++v)
                    if (pa[v] != -1) has[it[v]] = 1;
                for (char h : has) with_base += h;
            }
            for (int variant = 0; variant < 5; ++variant) {
                static const char* names[] = {"", " (arena 32 KB)", " (2 blocos)", " (duas passadas)", " (resumo)"};
                gpu::MineOptions mo;
                mo.mode = gpu::MineMode::Dynamic;
                mo.prebuild_min = 1;
                mo.prebuild_rel = 0;
                if (variant == 1) mo.arena_bytes = size_t(32) << 10;
                if (variant == 2) mo.max_blocks = 2;
                if (variant == 3) mo.two_pass = true;
                if (variant == 4) {
                    mo.no_output = true;
                    mo.rank_to_id = pre.rank_to_id;
                }
                gpu::MineStats ms;
                ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                const std::string tag = label + ": pre-construcao" + names[variant];
                expect(ms.n_prebuilt == with_base, tag + " (raizes)");
                if (variant == 1) g_prebuilt_jobs += ms.n_prebuilt_jobs;
                if (variant == 4) {
                    expect(ms.summary == summary_of_lines(s.sets), tag);
                } else {
                    expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, tag);
                }
            }
            // TODO 2.3 (c): a arena automática é dimensionada por um limite
            // superior da memória das construções (bounded_need, com o número de
            // nós limitado pelos nós de itens menores); nas bases da suíte ela
            // nunca chega ao teto, então nenhuma construção pode estourar.
            for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic})
                for (int pre_all = 0; pre_all < 2; ++pre_all) {
                    gpu::MineOptions mo;
                    mo.mode = mode;
                    mo.need_floor = 0;  // arena no limite calculado
                    if (pre_all) {  // todas as raízes pré-construídas (necessidades dentro das árvores prontas)
                        mo.prebuild_min = 1;
                        mo.prebuild_rel = 0;
                    }
                    gpu::MineStats ms;
                    ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                    const std::string tag = label + ": arena automatica" +
                                            (mode == gpu::MineMode::Static ? " static" : " dynamic") +
                                            (pre_all ? " (todas pre-construidas)" : "");
                    expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, tag);
                    expect(ms.n_overflow_tasks == 0, tag + " (sem estouros)");
                }
            // O gancho force_ovf_depth funciona (os kernels com ganchos de teste são
            // outra instância do template, lançada só com ele ligado): com a arena
            // automática não há estouros naturais (acima), então os estouros vêm do
            // gancho. Só nas bases com algum sufixo de 2 itens com árvore não vazia.
            for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic}) {
                gpu::MineOptions mo;
                mo.mode = mode;
                mo.need_floor = 0;
                mo.force_ovf_depth = 2;
                gpu::MineStats ms;
                ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                const std::string tag = label + ": estouro forcado na arena automatica" +
                                        (mode == gpu::MineMode::Static ? " static" : " dynamic");
                expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, tag);
                if (mode == gpu::MineMode::Dynamic) g_forced_ovf += ms.n_overflow_tasks;
                else g_forced_ovf_static += ms.n_overflow_tasks;
            }
            // TODO 2.3: escolha das raízes pelo modelo de tempo e pela base
            // filtrada amostrada. (a) Com passo 1 a amostragem é exata: P2 de
            // cada raiz candidata pela arena == a calculada no host pela árvore
            // (prebuild_rel ínfimo: o modelo de tempo não escolhe nenhuma, todas
            // as candidatas são amostradas). (b) A saída não depende da escolha:
            // arena de 32 KB (todas candidatas pela arena), com lmin 0 (todas as
            // amostradas escolhidas), lmin enorme (só as que estourariam),
            // amostragem com passo 7, 2 blocos, duas passadas e resumo.
            {
                std::vector<int32_t> it, ct, pa;
                gpu::download_tree(tree, it, ct, pa);
                const int32_t Y = pre.n_frequent;
                std::vector<int64_t> exact(Y, 0);
                std::vector<int64_t> c(Y);
                for (int32_t y = 0; y < Y; ++y) {
                    std::fill(c.begin(), c.end(), 0);
                    for (size_t v = 0; v < it.size(); ++v)
                        if (it[v] == y)
                            for (int32_t u = pa[v]; u != -1; u = pa[u]) c[it[u]] += ct[v];
                    for (size_t v = 0; v < it.size(); ++v)
                        if (it[v] == y)
                            for (int32_t u = pa[v]; u != -1; u = pa[u]) exact[y] += c[it[u]] >= minsup;
                }
                for (int variant = 0; variant < 8; ++variant) {
                    static const char* names[] = {"amostra exata",   "lmin 0",          "lmin enorme",
                                                  "amostra passo 7", "padrao, 2 blocos", "duas passadas",
                                                  "resumo",          "amostra exata, lmin 0"};
                    gpu::MineOptions mo;
                    mo.mode = gpu::MineMode::Dynamic;
                    mo.arena_bytes = size_t(32) << 10;
                    mo.prebuild_min = 1;
                    if (variant == 0 || variant == 7) {
                        mo.prebuild_amostra = 1;
                        mo.prebuild_rel = 1e-9;
                    }
                    if (variant == 1 || variant == 7) mo.prebuild_lmin = 0;
                    if (variant == 2) mo.prebuild_lmin = 1e9;
                    if (variant == 3) mo.prebuild_amostra = 7;
                    if (variant == 4) mo.max_blocks = 2;
                    if (variant == 5) mo.two_pass = true;
                    if (variant == 6) {
                        mo.no_output = true;
                        mo.rank_to_id = pre.rank_to_id;
                    }
                    gpu::MineStats ms;
                    ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                    const std::string tag = label + ": escolha das raizes (" + names[variant] + ")";
                    if (variant == 6) expect(ms.summary == summary_of_lines(s.sets), tag);
                    else expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, tag);
                    int64_t sampled = 0;
                    for (int64_t v : ms.p2_amostra) sampled += v >= 0;
                    if (variant == 0) {
                        g_p2_sampled += sampled;
                        bool same = true;
                        for (int32_t y = 0; y < int32_t(ms.p2_amostra.size()); ++y)
                            if (ms.p2_amostra[y] >= 0 && ms.p2_amostra[y] != exact[y]) same = false;
                        expect(same, tag + " (P2 amostrada == exata)");
                    }
                    // lmin 0: toda raiz amostrada é escolhida.
                    if (variant == 7) {
                        expect(ms.n_prebuilt >= sampled, tag + " (amostradas escolhidas)");
                        if (sampled) ++g_p2_long;
                    }
                }
            }
        }
    }
}

// 4.1: árvore com pesos == árvore das transações repetidas.
void check_weighted(const std::string& label, const Csr& pre, const std::vector<int32_t>& w, int32_t n_items) {
    Csr expanded;
    for (int32_t t = 0; t < pre.n_transactions(); ++t)
        for (int32_t r = 0; r < w[t]; ++r) {
            expanded.items.insert(expanded.items.end(), pre.items.begin() + pre.offsets[t],
                                  pre.items.begin() + pre.offsets[t + 1]);
            expanded.offsets.push_back(int32_t(expanded.items.size()));
        }
    auto expected = dump_tree(build_tree(expanded, n_items));
    StageTimes times("test", label, 0);
    gpu::DeviceCsr d = gpu::upload(pre, times);
    gpu::dvec<int32_t> dw(w.begin(), w.end());
    gpu::BuildOptions opt;
    opt.cross_check = true;
    gpu::BuildStats st;
    gpu::DeviceTree tree = gpu::build_tree(d, dw, n_items, opt, times, &st);
    std::vector<int32_t> item, count, parent;
    gpu::download_tree(tree, item, count, parent);
    expect(dump_linear_tree(item, count, parent) == expected, label + ": arvore ponderada");
    expect(st.counts_match, label + ": contadores ponderados 3.6 == 3.7");
}

// Resumo (summary.hpp) de linhas canônicas "i1 i2 ... (sup)".
OutputSummary summary_of_lines(const std::vector<std::string>& lines) {
    OutputSummary r;
    std::vector<int32_t> ids;
    for (const auto& l : lines) {
        ids.clear();
        std::istringstream in(l.substr(0, l.rfind('(')));
        for (int32_t x; in >> x;) ids.push_back(x);
        r.add(ids.data(), int32_t(ids.size()), std::stoi(l.substr(l.rfind('(') + 1)));
    }
    return r;
}

// Etapa 2.1: o resumo do --no-output (sequencial e GPU) é igual ao resumo
// calculado a partir da saída canônica.
void check_summary(const std::string& label, const Csr& db, int32_t minsup) {
    SeqResult s = run_seq(db, minsup);
    const OutputSummary expected = summary_of_lines(s.sets);
    {
        FPTree t = build_tree(s.pre, s.ranks.n_frequent());
        OutputSummary got;
        ItemsetList acc;
        acc.summary = &got;
        acc.summary_ids = s.ranks.rank_to_id.data();
        mine(t, minsup, acc);
        expect(got == expected && acc.size() == 0, label + ": resumo sequencial");
    }
    int32_t max_id = -1;
    for (int32_t x : db.items) max_id = std::max(max_id, x);
    StageTimes times("test", label, 0);
    gpu::DeviceCsr d = gpu::upload(db, times);
    gpu::Preprocessed pre = gpu::preprocess(d, max_id, minsup, gpu::CountKernel::V2, times);
    gpu::DeviceTree tree = gpu::build_tree(pre.db, {}, pre.n_frequent, gpu::BuildOptions{}, times);
    for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic}) {
        for (size_t arena : {size_t(0), size_t(32) << 10}) {  // 32 KB força estouros (projeção)
            gpu::MineOptions mo;
            mo.mode = mode;
            mo.no_output = true;
            mo.rank_to_id = pre.rank_to_id;
            mo.arena_bytes = arena;
            gpu::MineStats ms;
            ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
            expect(ms.summary == expected && sets.size() == 0,
                   label + (mode == gpu::MineMode::Static ? ": resumo static" : ": resumo dynamic") +
                       (arena ? " (arena 32 KB)" : ""));
        }
    }
}

// Lê um arquivo de saída em qualquer ordem e devolve as linhas canônicas.
std::vector<std::string> canonical_of_file(const std::string& path) {
    std::ifstream f(path, std::ios::binary);
    const std::string text((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
    ItemsetList sets;
    ItemsetTextParser parser;
    parser.feed(text.data(), text.size(), [&](const int32_t* it, int n, int32_t sup) { sets.add(it, n, sup); });
    parser.finish();
    return to_canonical_lines(sets, {});
}

// Etapa 3.2: a saída em qualquer ordem (passo 0; sequencial e GPU, com o texto
// formatado na GPU) tem as mesmas linhas que a canônica, e a saída canônica
// ordenada na GPU (passo 1) é a canônica, byte a byte, também intercalada com
// itemsets emitidos no host (split_min).
void check_any_order(const std::string& label, const Csr& db, int32_t minsup) {
    SeqResult s = run_seq(db, minsup);
    const std::string path = std::string(TESTS_TMP_DIR) + "/qualquer_ordem.txt";
    {
        FPTree t = build_tree(s.pre, s.ranks.n_frequent());
        write_any(path, mine(t, minsup), s.ranks.rank_to_id);
        expect(canonical_of_file(path) == s.sets, label + ": qualquer ordem sequencial");
    }
    int32_t max_id = -1;
    for (int32_t x : db.items) max_id = std::max(max_id, x);
    StageTimes times("test", label, 0);
    gpu::DeviceCsr d = gpu::upload(db, times);
    gpu::Preprocessed pre = gpu::preprocess(d, max_id, minsup, gpu::CountKernel::V2, times);
    gpu::DeviceTree tree = gpu::build_tree(pre.db, {}, pre.n_frequent, gpu::BuildOptions{}, times);
    for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic}) {
        for (size_t arena : {size_t(0), size_t(32) << 10}) {  // 32 KB força estouros (projeção)
            for (int64_t split : {int64_t(0), int64_t(1)}) {  // split_min 1: raízes emitidas no host (CSR)
              for (int variant = 0; variant < 3; ++variant) {  // qualquer ordem; canônica (kernel pequeno; caminho geral)
                const bool any = variant == 0;
                if (split && mode == gpu::MineMode::Static) continue;
                gpu::MineOptions mo;
                mo.mode = mode;
                mo.out_text = any;
                if (variant == 2) mo.small_sort_lines = 0;  // TODO 2.9: força o caminho geral da ordenação
                mo.rank_to_id = pre.rank_to_id;
                mo.arena_bytes = arena;
                mo.split_min = split;
                gpu::MineStats ms;
                ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                const std::string tag = label + (any ? ": qualquer ordem" : variant == 1 ? ": canonica na GPU" : ": canonica na GPU (caminho geral)") +
                                        (mode == gpu::MineMode::Static ? " static" : " dynamic") +
                                        (arena ? " (arena 32 KB)" : "") + (split ? " (split_min 1)" : "");
                expect(sets.n_all() == s.sets.size() && to_canonical_lines_all(sets, pre.rank_to_id) == s.sets, tag);
                if (any) {
                    write_any(path, sets, pre.rank_to_id);
                    expect(canonical_of_file(path) == s.sets, tag + " (arquivo)");
                } else {
                    expect(sets.text_sorted || s.sets.empty(), tag + " (texto ordenado)");
                    write_canonical(path, sets, pre.rank_to_id);
                    expect(read_lines(path) == s.sets, tag + " (arquivo identico)");
                }
              }
            }
        }
    }
}

Csr random_db(std::mt19937& rng, int n_tx, int n_items, int max_len, double skew) {
    std::vector<std::vector<int32_t>> txs(n_tx);
    std::uniform_int_distribution<int> len(0, max_len);
    std::uniform_real_distribution<double> u(0, 1);
    for (auto& t : txs) {
        int l = len(rng);
        for (int i = 0; i < l; ++i) t.push_back(int32_t(std::pow(u(rng), skew) * n_items));
    }
    return make_csr(txs);
}

}  // namespace

int main(int argc, char** argv) {
    bool with_mining = true;
    for (int i = 1; i < argc; ++i) {
        std::string a = argv[i];
        if (a == "--no-mining") with_mining = false;
        if (a == "--with-eclat") g_with_eclat = true;
    }
    CUDA_CHECK(cudaFree(nullptr));
    const std::string dir = TESTS_DATA_DIR;

    std::printf("[1] sequencial x saida calculada a mao\n");
    struct Hand { const char* name; double minsup; };
    for (Hand h : {Hand{"han", 0.6}, Hand{"small", 0.4}, Hand{"edges", 0.25}, Hand{"identical", 0.5},
                   Hand{"singletons", 0.4}}) {
        Csr db = read_fimi(dir + "/" + h.name + ".dat");
        std::ostringstream exp;
        exp << dir << "/" << h.name << "_" << h.minsup << ".expected";
        SeqResult s = run_seq(db, minsup_count(h.minsup, db.n_transactions()));
        expect(s.sets == read_lines(exp.str()), std::string(h.name) + ": saida a mao");
    }

    std::printf("[2] casos de borda da Fase 3 (GPU x sequencial)\n");
    const std::vector<std::pair<std::string, std::vector<std::vector<int32_t>>>> edge_cases = {
        {"duplicadas", {{1, 2, 3}, {1, 2, 3}, {1, 2}, {1, 2}, {4}, {4}}},
        {"prefixo da seguinte", {{1}, {1, 2}, {1, 2, 3}, {1, 2, 3, 4}, {2, 3}}},
        {"tamanho 1", {{1}, {2}, {3}, {1}, {2}, {1}}},
        {"todas iguais", {{5, 6, 7, 8}, {5, 6, 7, 8}, {5, 6, 7, 8}, {5, 6, 7, 8}}},
        {"uma transacao", {{3, 1, 2}}},
        {"com vazias", {{}, {1, 2}, {}, {1}, {2}, {}}},
        {"irmaos na raiz", {{1, 9}, {2, 9}, {3, 9}, {4, 9}, {5, 9}}},
    };
    {
        // Radix da construção (etapa 4.1): 40 itens frequentes dão janelas de
        // 10 ranks; uma transação que é prefixo exato (10 ou 20 ranks) de uma
        // mais longa e vem depois dela na entrada precisa ir para antes dela.
        // Os itens 12..40 só aparecem sozinhos (mineração pequena); a base com
        // prefixo de 20 itens só confere a árvore (2^21 itemsets).
        auto range = [](int32_t a, int32_t b) {
            std::vector<int32_t> v;
            for (int32_t x = a; x <= b; ++x) v.push_back(x);
            return v;
        };
        for (int32_t len : {10, 20}) {
            std::vector<std::vector<int32_t>> txs = {range(1, len + 1), range(1, len), range(1, len + 1),
                                                     range(1, len)};
            for (int32_t x = len + 2; x <= 40; ++x) txs.insert(txs.end(), 2, {x});
            Csr db = make_csr(txs);
            for (int32_t minsup : {1, 2})
                check_gpu("prefixo de " + std::to_string(len) + " minsup=" + std::to_string(minsup), db, minsup,
                          with_mining && len == 10);
        }
    }
    for (auto& [name, txs] : edge_cases) {
        Csr db = make_csr(txs);
        for (int32_t minsup : {1, 2})
            check_gpu(name + " minsup=" + std::to_string(minsup), db, minsup, with_mining);
    }
    for (Hand h : {Hand{"han", 0.6}, Hand{"small", 0.4}, Hand{"edges", 0.25}, Hand{"identical", 0.5},
                   Hand{"singletons", 0.4}}) {
        Csr db = read_fimi(dir + "/" + h.name + ".dat");
        check_gpu(h.name, db, minsup_count(h.minsup, db.n_transactions()), with_mining);
    }

    std::printf("[3] bases aleatorias (GPU x sequencial)\n");
    std::mt19937 rng(12345);
    for (int it = 0; it < 30; ++it) {
        int n_tx = 1 + int(rng() % 2000), n_items = 2 + int(rng() % 60), max_len = 1 + int(rng() % 20);
        double skew = 1.0 + (rng() % 4);
        Csr db = random_db(rng, n_tx, n_items, max_len, skew);
        int32_t minsup = 1 + int32_t(rng() % std::max(1, n_tx / 10));
        check_gpu("aleatoria " + std::to_string(it), db, minsup, with_mining);
    }

    std::printf("[4] arvore com pesos (4.1)\n");
    for (int it = 0; it < 10; ++it) {
        Csr db = random_db(rng, 1 + int(rng() % 500), 30, 12, 2.0);
        auto ranks = build_ranks(count_support(db), 1);
        Csr pre = preprocess(db, ranks);
        std::vector<int32_t> w(pre.n_transactions());
        for (auto& x : w) x = 1 + int32_t(rng() % 5);
        check_weighted("pesos " + std::to_string(it), pre, w, ranks.n_frequent());
        std::vector<int32_t> ones(pre.n_transactions(), 1);
        check_weighted("pesos=1 " + std::to_string(it), pre, ones, ranks.n_frequent());
    }

    if (with_mining) {
        // Com milhares de itens frequentes e transações curtas (como o retail), a
        // arena automática tem de bastar: pilha de quadros pelo caminho mais longo
        // da árvore, não pelo número de itens (TODO 1.5). Um estouro aqui não dá
        // saída errada, mas cai na projeção, centenas de vezes mais lenta.
        std::printf("[5] arena automatica sem estouros com muitos itens frequentes\n");
        for (int it = 0; it < 3; ++it) {
            Csr db = random_db(rng, 60000, 12000, 16, 2.0 + it);
            const int32_t minsup = 3;
            SeqResult s = run_seq(db, minsup);
            int32_t max_id = -1;
            for (int32_t x : db.items) max_id = std::max(max_id, x);
            StageTimes times("test", "arena", 0);
            gpu::DeviceCsr d = gpu::upload(db, times);
            gpu::Preprocessed pre = gpu::preprocess(d, max_id, minsup, gpu::CountKernel::V2, times);
            gpu::DeviceTree tree = gpu::build_tree(pre.db, {}, pre.n_frequent, gpu::BuildOptions{}, times);
            const std::string label = "muitos itens " + std::to_string(it) + " (" +
                                      std::to_string(pre.n_frequent) + " frequentes)";
            for (auto mode : {gpu::MineMode::Static, gpu::MineMode::Dynamic}) {
                gpu::MineOptions mo;
                mo.mode = mode;
                gpu::MineStats ms;
                ItemsetList sets = gpu::mine(tree, minsup, mo, pre.db, times, ms);
                const std::string tag = label + (mode == gpu::MineMode::Static ? " static" : " dynamic");
                expect(to_canonical_lines(sets, pre.rank_to_id) == s.sets, tag + ": itemsets");
                expect(ms.n_overflow_tasks == 0, tag + ": sem estouros (" + std::to_string(ms.n_overflow_tasks) + ")");
            }
        }
    }

    if (with_mining) {
        std::printf("[6] modo --no-output: resumo da saida (etapa 2.1)\n");
        for (Hand h : {Hand{"han", 0.6}, Hand{"small", 0.4}, Hand{"edges", 0.25}, Hand{"identical", 0.5},
                       Hand{"singletons", 0.4}}) {
            Csr db = read_fimi(dir + "/" + h.name + ".dat");
            check_summary(std::string(h.name) + " resumo", db, minsup_count(h.minsup, db.n_transactions()));
        }
        for (int it = 0; it < 10; ++it) {
            int n_tx = 1 + int(rng() % 3000), n_items = 2 + int(rng() % 80), max_len = 1 + int(rng() % 20);
            Csr db = random_db(rng, n_tx, n_items, max_len, 1.0 + (rng() % 4));
            check_summary("aleatoria resumo " + std::to_string(it), db, 1 + int32_t(rng() % std::max(1, n_tx / 20)));
        }
        // TODO 2.12: caminhos únicos longos (L = 9 a 20: cada thread do bloco
        // percorre um trecho de várias máscaras em código de Gray no resumo, e
        // a escrita usa o laço sobre os bits ligados). Transações = prefixos
        // da cadeia 0..L-1, o prefixo k repetido k + 1 vezes (suportes
        // distintos por nível), mais ruído fora da cadeia.
        for (int L : {9, 13, 20}) {
            std::vector<std::vector<int32_t>> txs;
            for (int k = 1; k <= L; ++k)
                for (int r = 0; r <= k; ++r) {
                    std::vector<int32_t> t;
                    for (int i = 0; i < k; ++i) t.push_back(i);
                    if (r == 0) t.push_back(100 + k);  // itens raros, abaixo do suporte
                    txs.push_back(t);
                }
            Csr db = make_csr(txs);
            check_summary("caminho unico L=" + std::to_string(L) + " resumo", db, 2);
            check_gpu("caminho unico L=" + std::to_string(L), db, 2, true);
        }
        // TODO 2.13: bases densas, com estouros em vários níveis na arena de
        // 32 KB (conjuntos estourados de vários itens, das duas fontes do lote).
        for (int it = 0; it < 3; ++it) {
            Csr db = random_db(rng, 1500 + 500 * it, 28, 24, 1.0);
            check_gpu("densa " + std::to_string(it), db, minsup_count(0.12, db.n_transactions()), true);
        }
        // Sensibilidade: um suporte a mais, um item trocado ou um itemset a menos
        // mudam o resumo; a ordem das linhas e dos itens não muda.
        const std::vector<std::string> base = {"1 2 (5)", "1 (7)", "2 3 4 (3)"};
        const OutputSummary b = summary_of_lines(base);
        expect(!(summary_of_lines({"1 2 (6)", "1 (7)", "2 3 4 (3)"}) == b), "resumo: suporte alterado");
        expect(!(summary_of_lines({"1 2 (5)", "1 (7)", "2 3 5 (3)"}) == b), "resumo: item trocado");
        expect(!(summary_of_lines({"1 2 (5)", "1 (7)"}) == b), "resumo: itemset a menos");
        expect(summary_of_lines({"4 3 2 (3)", "1 (7)", "2 1 (5)"}) == b, "resumo: ordem nao importa");
    }

    std::printf("[7] contagem v1, v2 e auto com muitos ids (varias faixas do histograma)\n");
    for (int n_items : {1000, 12 * 1024 * 8, 12 * 1024 * 8 + 1, 300000}) {
        Csr db = random_db(rng, 20000, n_items, 30, 2.0);
        db.items.push_back(n_items);  // garante o maior id (e o número de faixas) pedido
        db.offsets.push_back(int32_t(db.items.size()));
        std::vector<int32_t> want = count_support(db);
        StageTimes times("test", "contagem", 0);
        gpu::DeviceCsr d = gpu::upload(db, times);
        for (auto k : {gpu::CountKernel::V1, gpu::CountKernel::V2, gpu::CountKernel::Auto}) {
            gpu::dvec<int32_t> got = gpu::count_support(d, n_items, k);
            std::vector<int32_t> h(got.size());
            thrust::copy(got.begin(), got.end(), h.begin());
            expect(h == want, "contagem " + std::to_string(n_items) + " ids, kernel " + std::to_string(int(k)));
        }
    }

    std::printf("[8] leitura paralela x sequencial (etapa 3.1)\n");
    {
        const std::string tmp = TESTS_TMP_DIR;
        std::string long_line;
        for (int i = 0; i < 5000; ++i) long_line += std::to_string(i % 977) + " ";
        const std::vector<std::pair<std::string, std::string>> files = {
            {"vazio", ""},
            {"so_linhas_vazias", "\n\n\n"},
            {"sem_quebra_final", "1 2 3\n4 5"},
            {"crlf", "1 2\r\n3 4\r\n\r\n5\r\n"},
            {"espacos_duplos", "  1   2\t\t3  \n\n 4 4 4 \n   "},
            {"limite_int32", "2147483647 0\n2147483647\n"},
            {"linha_longa", "1 2\n" + long_line + "\n3\n" + long_line},
            {"duplicatas", "5 3 5 1 3\n2 2 2\n"},
            {"invalido", "1 2\n3 x 4\n5\n"},
            {"fora_int32", "1\n2147483648\n"},
            {"invalido_tarde", "1 2\n3 4\n5 6\n7 8\n9 -1\n"},
        };
        auto read_or_error = [](auto&& fn) -> std::pair<Csr, std::string> {
            try {
                return {fn(), ""};
            } catch (const std::exception& e) {
                return {Csr(), e.what()};
            }
        };
        std::vector<std::string> paths;
        for (auto& [name, text] : files) {
            const std::string path = tmp + "/" + name + ".dat";
            std::ofstream(path, std::ios::binary) << text;
            paths.push_back(path);
        }
        for (Hand h : {Hand{"han", 0}, Hand{"small", 0}, Hand{"edges", 0}, Hand{"identical", 0}, Hand{"singletons", 0}})
            paths.push_back(dir + "/" + h.name + ".dat");
        for (const auto& path : paths) {
            auto want = read_or_error([&] { return read_fimi_seq(path); });
            const bool bad = path.find("invalido") != std::string::npos || path.find("fora_int32") != std::string::npos;
            expect(bad == !want.second.empty(), path + ": erro esperado na leitura sequencial");
            for (int threads : {1, 2, 3, 7, 24}) {
                for (size_t chunk : {size_t(1), size_t(7), size_t(1) << 22}) {
                    auto got = read_or_error([&] { return read_fimi(path, threads, chunk); });
                    expect(got.second == want.second && got.first.items == want.first.items &&
                               got.first.offsets == want.first.offsets,
                           path + " threads=" + std::to_string(threads) + " pedaco=" + std::to_string(chunk) +
                               (want.second.empty() ? "" : " (erro: " + want.second + ")"));
                    // Etapa 3.3: leitura direto para a GPU, partes montadas na GPU.
                    auto dev = read_or_error([&] {
                        StageTimes st("test", "leitura", 0);
                        return gpu::download(gpu::read_upload(path, st, threads, chunk));
                    });
                    expect(dev.second == want.second && dev.first.items == want.first.items &&
                               dev.first.offsets == want.first.offsets,
                           path + " read_upload threads=" + std::to_string(threads) + " pedaco=" +
                               std::to_string(chunk));
                }
            }
        }
    }

    std::printf("[9] saida em qualquer ordem (etapa 3.2, passo 0)\n");
    {
        // Texto exato de write_any: itens na ordem em que estão (traduzidos), sem
        // ordenar as linhas, e depois o texto já formatado.
        ItemsetList sets;
        const int32_t a[] = {2, 0}, b[] = {1};
        sets.add(a, 2, 7);
        sets.add(b, 1, 10);
        const char pronto[] = "5 3 (4)\n";
        sets.text.assign(pronto, pronto + sizeof pronto - 1);
        sets.n_text = 1;
        const std::string path = std::string(TESTS_TMP_DIR) + "/qualquer_ordem.txt";
        write_any(path, sets, {100, 9, 42});
        std::ifstream f(path, std::ios::binary);
        expect(std::string((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>()) ==
                   "42 100 (7)\n9 (10)\n5 3 (4)\n",
               "write_any: texto exato");
        expect(to_canonical_lines_all(sets, {100, 9, 42}) ==
                   std::vector<std::string>{"3 5 (4)", "42 100 (7)", "9 (10)"},
               "to_canonical_lines_all: CSR + texto");
        bool threw = false;
        try {
            write_canonical(path, sets, {100, 9, 42});
        } catch (const std::logic_error&) {
            threw = true;
        }
        expect(threw, "write_canonical recusa saida ja formatada");

        // Leitor de texto: em pedaços, conjunto vazio descartado, erros de formato.
        auto parse = [](const std::vector<std::string>& pieces) {
            std::vector<std::string> got;
            ItemsetTextParser p;
            for (const auto& x : pieces)
                p.feed(x.data(), x.size(), [&](const int32_t* it, int n, int32_t sup) {
                    std::string l;
                    for (int k = 0; k < n; ++k) l += std::to_string(it[k]) + " ";
                    got.push_back(l + "(" + std::to_string(sup) + ")");
                });
            p.finish();
            return got;
        };
        expect(parse({"12 3", "4 (5", ")\n (9)\n7\t8  (1)\r\n"}) ==
                   std::vector<std::string>{"12 34 (5)", "7 8 (1)"},
               "leitor: pedacos, vazio descartado, espacos");
        for (const std::string bad : {"1 2 (3", "1 2", "1 x (2)\n", "1 ((2)\n", "1 ()\n",
                                      "4294967296 (1)\n"}) {
            bool err = false;
            try {
                parse({bad});
            } catch (const std::runtime_error&) {
                err = true;
            }
            expect(err, "leitor: erro em \"" + bad + "\"");
        }
    }
    {
        // Escrita paralela no host (passo 2): mesma saída com qualquer número de
        // threads; 300 k itemsets aleatórios (com repetições) para várias faixas.
        ItemsetList big;
        std::vector<int32_t> r2i(5000), it;
        for (int32_t k = 0; k < 5000; ++k) r2i[k] = int32_t(rng() % 100000);
        for (int s = 0; s < 300000; ++s) {
            it.resize(1 + rng() % 12);
            for (auto& x : it) x = int32_t(rng() % 5000);
            big.add(it.data(), int(it.size()), 1 + int32_t(rng() % 1000));
        }
        std::vector<std::string> want = to_canonical_lines(big, r2i);
        const std::string path = std::string(TESTS_TMP_DIR) + "/escrita_paralela.txt";
        for (const char* th : {"1", "3", "7", "24"}) {
            setenv("FPG_WRITE_THREADS", th, 1);
            write_canonical(path, big, r2i);
            expect(read_lines(path) == want, std::string("write_canonical com ") + th + " threads");
            write_any(path, big, r2i);
            expect(canonical_of_file(path) == want, std::string("write_any com ") + th + " threads");
        }
        unsetenv("FPG_WRITE_THREADS");
    }
    if (with_mining) {
        for (Hand h : {Hand{"han", 0.6}, Hand{"small", 0.4}, Hand{"edges", 0.25}, Hand{"identical", 0.5},
                       Hand{"singletons", 0.4}}) {
            Csr db = read_fimi(dir + "/" + h.name + ".dat");
            check_any_order(std::string(h.name) + " qualquer ordem", db, minsup_count(h.minsup, db.n_transactions()));
        }
        for (int it = 0; it < 10; ++it) {
            int n_tx = 1 + int(rng() % 3000), n_items = 2 + int(rng() % 80), max_len = 1 + int(rng() % 20);
            Csr db = random_db(rng, n_tx, n_items, max_len, 1.0 + (rng() % 4));
            check_any_order("aleatoria qualquer ordem " + std::to_string(it), db,
                            1 + int32_t(rng() % std::max(1, n_tx / 20)));
        }
        // Nenhum item frequente: rank_to_id vazio, saída vazia (antes, gpu::mine
        // recusava a opção nesse caso).
        Csr none = make_csr({{1, 2}, {3}, {4, 5}});
        check_any_order("sem itens frequentes", none, 2);
        check_summary("sem itens frequentes resumo", none, 2);
        expect(g_prebuilt_jobs > 0, "pre-construcao nas arvores dos estouros exercitada");
        expect(g_forced_ovf > 0, "gancho de estouro forcado exercitado (dinamica)");
        expect(g_forced_ovf_static > 0, "gancho de estouro forcado exercitado (estatica)");
        expect(g_p2_sampled > 0, "base filtrada amostrada exercitada");
        expect(g_p2_long > 0, "raizes escolhidas pelo caminho filtrado longo exercitadas");
        expect(g_batch_sets > 0, "estouros em lote exercitados");
        expect(g_batch_split > 0, "lotes divididos por memoria exercitados");
        expect(g_batch_serial > 0, "volta ao caminho em serie exercitada");
    }

    std::printf("%d verificacoes, %d falhas\n", g_checks, g_failures);
    return g_failures ? 1 : 0;
}
