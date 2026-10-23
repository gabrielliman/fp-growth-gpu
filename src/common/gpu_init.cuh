#pragma once
// Inicialização da GPU, medida à parte: etapa "inicializacao_gpu" do CSV, fora
// do "total" (custo único de processo, que um serviço de mineração pagaria uma
// vez só). Inclui a criação do contexto e o carregamento dos módulos (kernels).
//
// Com o carregamento preguiçoso do CUDA 12, cada kernel é carregado no seu
// primeiro lançamento, e esse custo (~3 ms no total, espalhado pelas etapas e
// variando entre execuções) caía dentro das medições. CUDA_MODULE_LOADING=EAGER
// carrega tudo na criação do contexto; quem quiser o comportamento antigo pode
// exportar CUDA_MODULE_LOADING=LAZY (a variável do usuário tem precedência).

#include <cstdlib>

#include "common/cuda_check.cuh"
#include "common/timer.hpp"

namespace fpg {

// Deve ser chamada antes de qualquer outra chamada CUDA. Devolve o tempo em ms.
inline double init_gpu(int device) {
    setenv("CUDA_MODULE_LOADING", "EAGER", /*overwrite=*/0);
    CpuTimer t;
    CUDA_CHECK(cudaSetDevice(device));
    CUDA_CHECK(cudaFree(nullptr));
    return t.ms();
}

}  // namespace fpg
