// fpg_read: confere e mede a leitura paralela (etapa 3.1 do plano).
// uso: fpg_read <arquivo.dat> [--check] [--bench N]
//
//   --check    compara read_fimi (1, 2, 4, 12 e 24 threads) com read_fimi_seq;
//              imprime OK ou DIFERENTE e termina com código 1 se houver diferença
//   --bench N  tempo médio de N leituras com 1, 2, 4, 8, 12 e 24 threads e da
//              versão sequencial; uma linha CSV por caso:
//              leitura,<dataset>,<threads ou seq>,<ms>

#include <cstdio>
#include <exception>

#include "common/args.hpp"
#include "common/fimi.hpp"
#include "common/timer.hpp"

using namespace fpg;

int main(int argc, char** argv) try {
    auto args = parse_args(argc, argv, {"check"});
    if (args.positional.empty()) {
        std::fprintf(stderr, "uso: fpg_read <arquivo.dat> [--check] [--bench N]\n");
        return 1;
    }
    const std::string path = args.positional[0];
    const std::string name = dataset_name(path);
    int status = 0;
    if (args.has("check")) {
        const Csr want = read_fimi_seq(path);
        for (int t : {1, 2, 4, 12, 24}) {
            const Csr got = read_fimi(path, t);
            const bool ok = got.items == want.items && got.offsets == want.offsets;
            std::printf("[read] %s threads=%d %s\n", name.c_str(), t, ok ? "OK" : "DIFERENTE");
            if (!ok) status = 1;
        }
    }
    if (args.has("bench")) {
        const int reps = static_cast<int>(args.get_long("bench", 3));
        read_fimi(path);  // aquecimento (cache de páginas)
        CpuTimer t;
        for (int r = 0; r < reps; ++r) read_fimi_seq(path);
        std::printf("leitura,%s,seq,%.3f\n", name.c_str(), t.ms() / reps);
        for (int th : {1, 2, 4, 8, 12, 24}) {
            t.reset();
            for (int r = 0; r < reps; ++r) read_fimi(path, th);
            std::printf("leitura,%s,%d,%.3f\n", name.c_str(), th, t.ms() / reps);
            std::fflush(stdout);
        }
    }
    return status;
} catch (const std::exception& e) {
    std::fprintf(stderr, "erro: %s\n", e.what());
    return 1;
}
