// fpg_jiang_gpu / fpg_arour_gpu: reimplementações de FP-Growth em GPU da
// literatura sem código público (ver literatura.cuh). Leitura, contagem, ranks
// e pré-processamento usam o mesmo código do sequencial (os dois artigos fazem
// essas etapas na CPU); a saída é a mesma saída canônica.
// uso: fpg_{jiang,arour}_gpu <arquivo.dat> --minsup <fração> [--out f] [--device D]
//      [--out-order canonical|any]

#include <cstdio>
#include <exception>

#include "baselines/literatura.cuh"
#include "common/args.hpp"
#include "common/cuda_check.cuh"
#include "common/fimi.hpp"
#include "common/gpu_init.cuh"
#include "common/timer.hpp"
#include "seq/fpgrowth_seq.hpp"

#ifndef FPG_LIT_ALGO
#error "defina FPG_LIT_ALGO como 0 (jiang) ou 1 (arour)"
#endif

using namespace fpg;

int main(int argc, char** argv) try {
    constexpr bool arour = FPG_LIT_ALGO == 1;
    const char* impl = arour ? "gpu_arour" : "gpu_jiang";
    auto args = parse_args(argc, argv, {});
    if (args.positional.empty()) {
        std::fprintf(stderr, "uso: %s <arquivo.dat> --minsup <fração> [--out f]\n", argv[0]);
        return 1;
    }
    const std::string path = args.positional[0];
    const std::string name = args.get("name", dataset_name(path));
    const double minsup = args.get_double("minsup", 0.01);
    const OutOrder out_order = parse_out_order(args.get("out-order", "canonical"));
    const int device = static_cast<int>(args.get_long("device", 0));
    const double init_ms = init_gpu(device);  // contexto e módulos, fora do total
    char pci_bus[32] = {0};
    CUDA_CHECK(cudaDeviceGetPCIBusId(pci_bus, sizeof pci_bus, device));

    CpuTimer total, t;
    Csr db = read_fimi(path);
    const int32_t minsup_abs = minsup_count(minsup, db.n_transactions());
    StageTimes times(impl, name, minsup);
    times.add("leitura", t.ms());
    times.add("inicializacao_gpu", init_ms);

    t.reset();
    auto support = count_support(db);
    times.add("contagem", t.ms());
    t.reset();
    auto ranks = build_ranks(support, minsup_abs);
    Csr pre = preprocess(db, ranks);
    times.add("preprocessamento", t.ms());

    baselines::LitStats st;
    ItemsetList sets = arour ? baselines::mine_arour_gpu(pre, ranks, minsup_abs, times, st)
                             : baselines::mine_jiang_gpu(pre, ranks, minsup_abs, times, st);

    t.reset();
    if (args.has("out")) write_output(args.get("out"), sets, ranks.rank_to_id, out_order);
    times.add("escrita", t.ms());
    times.add("total", total.ms());

    std::fprintf(stderr,
                 "[gpu] %s %s minsup=%g (%d) itens_freq=%d transacoes=%d itemsets=%zu nos=%lld celulas=%lld "
                 "candidatos=%lld niveis=%d refeitas=%lld lancamentos=%d mem_gpu_pico_MB=%.0f pci=%s\n",
                 impl, name.c_str(), minsup, minsup_abs, ranks.n_frequent(), pre.n_transactions(), sets.size(),
                 (long long)st.tree_nodes, (long long)st.array_cells, (long long)st.candidates, st.levels,
                 (long long)st.reruns, st.launches, st.gpu_bytes_peak / 1048576.0, pci_bus);
    times.print_csv();
    return 0;
} catch (const std::exception& e) {
    std::fprintf(stderr, "erro: %s\n", e.what());
    return 1;
}
