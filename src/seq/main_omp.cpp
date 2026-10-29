// fpg_omp: FP-Growth multi-thread na CPU (OpenMP), baseline justa para a GPU.
// uso: fpg_omp <arquivo.dat> --minsup <fração> [--out saida.txt] [--threads N] [--name dataset] [--no-output]
//              [--out-order canonical|any]
//
// Mesmas etapas e mesma saída do fpg_seq:
//   contagem          histogramas por thread, somados no fim
//   preprocessamento  ranks (sequencial, pequeno) + filtragem e ordenação das
//                     transações em paralelo (duas passadas: tamanhos, depois escrita)
//   construcao        sequencial (como no fpg_seq)
//   mineracao         um item do cabeçalho por vez para cada thread
//                     (schedule dynamic), em ordem de custo estimado
//                     decrescente; cada item grava numa lista própria e as
//                     listas são concatenadas em paralelo na ordem do sequencial
// Leitura e escrita são as mesmas do fpg_seq (uma thread).

#include <omp.h>

#include <algorithm>
#include <cstdio>
#include <exception>
#include <numeric>

#include "common/args.hpp"
#include "common/fimi.hpp"
#include "common/timer.hpp"
#include "seq/fpgrowth_seq.hpp"

using namespace fpg;

namespace {

std::vector<int32_t> count_support_omp(const Csr& db) {
    int32_t max_id = -1;
#pragma omp parallel for reduction(max : max_id)
    for (size_t i = 0; i < db.items.size(); ++i) max_id = std::max(max_id, db.items[i]);
    const size_t n = size_t(max_id + 1);
    std::vector<int32_t> sup(n, 0);
#pragma omp parallel
    {
        std::vector<int32_t> local(n, 0);
#pragma omp for nowait
        for (size_t i = 0; i < db.items.size(); ++i) ++local[db.items[i]];
#pragma omp critical
        for (size_t k = 0; k < n; ++k) sup[k] += local[k];
    }
    return sup;
}

// Mesmo resultado de fpg::preprocess.
Csr preprocess_omp(const Csr& db, const RankTable& ranks) {
    const int32_t n = db.n_transactions();
    const int32_t n_ids = static_cast<int32_t>(ranks.id_to_rank.size());
    auto rank_of = [&](int32_t id) { return id < n_ids ? ranks.id_to_rank[id] : -1; };
    std::vector<int32_t> len(static_cast<size_t>(n));
#pragma omp parallel for schedule(static)
    for (int32_t t = 0; t < n; ++t) {
        int32_t c = 0;
        for (int32_t p = db.offsets[t]; p < db.offsets[t + 1]; ++p) c += rank_of(db.items[p]) >= 0;
        len[t] = c;
    }
    // Posição de cada transação não vazia na saída.
    std::vector<int32_t> start(static_cast<size_t>(n));
    Csr out;
    out.offsets.reserve(size_t(n) + 1);
    int32_t pos = 0;
    for (int32_t t = 0; t < n; ++t) {
        start[t] = pos;
        if (len[t] == 0) continue;
        pos += len[t];
        out.offsets.push_back(pos);
    }
    out.items.resize(size_t(pos));
#pragma omp parallel for schedule(static)
    for (int32_t t = 0; t < n; ++t) {
        if (len[t] == 0) continue;
        int32_t* dst = out.items.data() + start[t];
        int32_t k = 0;
        for (int32_t p = db.offsets[t]; p < db.offsets[t + 1]; ++p) {
            int32_t r = rank_of(db.items[p]);
            if (r >= 0) dst[k++] = r;
        }
        std::sort(dst, dst + k);
    }
    return out;
}

// Itens do cabeçalho em ordem de custo estimado decrescente: soma das
// profundidades dos seus nós, ou seja, o tamanho da base condicional percorrida
// para construir a árvore condicional. Os pais vêm antes dos filhos no vetor de nós.
std::vector<int32_t> cost_order(const FPTree& tree) {
    const int32_t n = tree.n_items();
    std::vector<int32_t> depth(tree.item_.size(), 0);
    std::vector<int64_t> cost(size_t(n), 0);
    for (size_t v = 1; v < tree.item_.size(); ++v) {
        depth[v] = depth[size_t(tree.parent_[v])] + 1;
        cost[size_t(tree.item_[v])] += depth[v];
    }
    std::vector<int32_t> order(static_cast<size_t>(n));
    std::iota(order.begin(), order.end(), 0);
    std::stable_sort(order.begin(), order.end(), [&](int32_t a, int32_t b) { return cost[a] > cost[b]; });
    return order;
}

// Modo resumo (--no-output): cada item acumula num resumo próprio e os resumos
// são somados no fim; nada é guardado.
OutputSummary summarize_omp(const FPTree& tree, int32_t minsup, const int32_t* ids) {
    OutputSummary total;
    ItemsetList one;
    one.summary = &total;
    one.summary_ids = ids;
    if (tree.n_nodes() == 0 || tree.single_path()) {
        mine(tree, minsup, one);
        return total;
    }
    const int32_t n = tree.n_items();
    const std::vector<int32_t> order = cost_order(tree);
    std::vector<OutputSummary> part(static_cast<size_t>(n));
#pragma omp parallel for schedule(dynamic, 1)
    for (int32_t k = 0; k < n; ++k) {
        ItemsetList l;
        l.summary = &part[size_t(k)];
        l.summary_ids = ids;
        mine_item(tree, order[k], minsup, l);
    }
    for (const auto& p : part) total.merge(p);
    return total;
}

// Mesmo resultado (inclusive a ordem dos itemsets) de fpg::mine.
ItemsetList mine_omp(const FPTree& tree, int32_t minsup) {
    if (tree.n_nodes() == 0 || tree.single_path()) return mine(tree, minsup);
    const int32_t n = tree.n_items();
    const std::vector<int32_t> order = cost_order(tree);

    std::vector<ItemsetList> part(static_cast<size_t>(n));
#pragma omp parallel for schedule(dynamic, 1)
    for (int32_t k = 0; k < n; ++k) mine_item(tree, order[k], minsup, part[order[k]]);

    // Concatenação na ordem do sequencial (y de n - 1 até 0).
    std::vector<int64_t> set_base(size_t(n) + 1, 0), item_base(size_t(n) + 1, 0);
    for (int32_t j = 0; j < n; ++j) {
        const ItemsetList& p = part[size_t(n - 1 - j)];
        set_base[j + 1] = set_base[j] + int64_t(p.size());
        item_base[j + 1] = item_base[j] + int64_t(p.items.size());
    }
    ItemsetList out;
    out.items.resize(size_t(item_base[n]));
    out.offsets.resize(size_t(set_base[n]) + 1);
    out.support.resize(size_t(set_base[n]));
    out.offsets[0] = 0;
#pragma omp parallel for schedule(dynamic, 1)
    for (int32_t j = 0; j < n; ++j) {
        ItemsetList& p = part[size_t(n - 1 - j)];
        std::copy(p.items.begin(), p.items.end(), out.items.begin() + item_base[j]);
        std::copy(p.support.begin(), p.support.end(), out.support.begin() + set_base[j]);
        for (size_t i = 1; i < p.offsets.size(); ++i) out.offsets[size_t(set_base[j]) + i] = item_base[j] + p.offsets[i];
        p = ItemsetList();  // libera a parte já copiada
    }
    return out;
}

}  // namespace

int main(int argc, char** argv) try {
    auto args = parse_args(argc, argv, {"no-output"});
    if (args.positional.empty()) {
        std::fprintf(stderr, "uso: fpg_omp <arquivo.dat> --minsup <fração> [--out f] [--threads N]\n");
        return 1;
    }
    const std::string path = args.positional[0];
    const std::string name = args.get("name", dataset_name(path));
    if (args.has("threads")) omp_set_num_threads(static_cast<int>(args.get_long("threads", 1)));
    const int threads = omp_get_max_threads();
    const OutOrder out_order = parse_out_order(args.get("out-order", "canonical"));

    CpuTimer total, t;
    auto db = read_fimi(path);
    const double minsup = args.get_double("minsup", 0.01);
    const int32_t minsup_abs = minsup_count(minsup, db.n_transactions());
    StageTimes times("cpu_omp", name, minsup);
    times.add("leitura", t.ms());

    t.reset();
    auto support = count_support_omp(db);
    times.add("contagem", t.ms());

    t.reset();
    auto ranks = build_ranks(support, minsup_abs);
    auto pre = preprocess_omp(db, ranks);
    times.add("preprocessamento", t.ms());

    t.reset();
    auto tree = build_tree(pre, ranks.n_frequent());
    times.add("construcao", t.ms());

    const bool no_output = args.has("no-output");
    t.reset();
    ItemsetList sets;
    OutputSummary summary;
    if (no_output) summary = summarize_omp(tree, minsup_abs, ranks.rank_to_id.data());
    else sets = mine_omp(tree, minsup_abs);
    times.add("mineracao", t.ms());

    if (!no_output) {
        t.reset();
        if (args.has("out")) write_output(args.get("out"), sets, ranks.rank_to_id, out_order);
        times.add("escrita", t.ms());
    }
    times.add("total", total.ms());

    std::fprintf(stderr, "[omp] %s minsup=%g (%d) threads=%d itens_freq=%d transacoes=%d nos=%d itemsets=%zu",
                 name.c_str(), minsup, minsup_abs, threads, ranks.n_frequent(), pre.n_transactions(), tree.n_nodes(),
                 no_output ? size_t(summary.n) : sets.size());
    if (no_output) summary.print(stderr);
    std::fprintf(stderr, "\n");
    times.print_csv();
    return 0;
} catch (const std::exception& e) {
    std::fprintf(stderr, "erro: %s\n", e.what());
    return 1;
}
