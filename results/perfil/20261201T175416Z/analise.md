# Perfil (Nsight Compute) — 20261201T175416Z

Tempos no clock base do ncu (não comparáveis aos do benchmark). Latência = ciclos de warp por instrução emitida; as razões de espera somam essa latência.

## Kernel de mineração dinâmica (padrão do código)

| config | ms | SM % | mem % | L1 hit % | L2 hit % | IPC | ocup. teór./atingida % | regs | thr/warp | latência | barreira | long_sb | wait | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| accidents_0.2 | 22.1 | 22.7 | 19.7 | 93.1 | 97.7 | 0.90 | 33/33 | 120 | 27.2 | 17.2 | 10.1 | 1.8 | 2.0 | barrier 10.1, wait 2.0, long_scoreboard 1.8 |
| chess_0.45 | 39.4 | 24.1 | 19.6 | 95.2 | 100.4 | 0.96 | 33/33 | 120 | 27.6 | 16.7 | 10.6 | 0.9 | 1.8 | barrier 10.6, wait 1.8, long_scoreboard 0.9 |
| kosarak_0.001 | 24.5 | 17.7 | 34.1 | 79.7 | 95.2 | 0.71 | 33/33 | 120 | 25.3 | 22.8 | 11.8 | 5.3 | 2.4 | barrier 11.8, long_scoreboard 5.3, wait 2.4 |
| webdocs_0.1 | 57.1 | 13.4 | 14.1 | 68.4 | 81.7 | 0.24 | 33/33 | 120 | 29.1 | 61.2 | 26.0 | 4.1 | 2.9 | barrier 26.0, sleeping 19.3, long_scoreboard 4.1 |

## Variantes de ocupação (kernel de mineração)

| config | variante | ms | rel. t256_s40 | ocup. teór./atingida % | regs | carveout smem KB | L1 hit % | IPC | local ld (setores) | latência | barreira | long_sb |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| accidents_0.2 | t512_s40 | 45.2 | 1.55 | 33/33 | 128 | 64 | 93.8 | 1.03 | 0 | 15.5 | 8.2 | 0.9 |
| accidents_0.2 | t256_s40 | 29.3 | 1.00 | 33/33 | 120 | 100 | 76.5 | 0.74 | 0 | 20.7 | 11.2 | 2.5 |
| accidents_0.2 | t256_s22 | 21.8 | 0.74 | 33/33 | 120 | 64 | 93.2 | 0.92 | 0 | 17.3 | 10.1 | 1.8 |
| accidents_0.2 | t256m3_s30 | 39.9 | 1.36 | 50/50 | 80 | 100 | 58.1 | 0.75 | 0 | 34.1 | 19.0 | 4.9 |
| accidents_0.2 | t256m4_s22 | 44.2 | 1.51 | 67/67 | 64 | 100 | 41.9 | 0.67 | 0 | 43.0 | 23.0 | 6.0 |
| accidents_0.2 | t128_s22 | 49.2 | 1.68 | 33/33 | 120 | 100 | 67.5 | 0.38 | 0 | 38.4 | 19.5 | 6.1 |
| accidents_0.2 | t128m8_s10 | 54.5 | 1.86 | 67/67 | 64 | 100 | 46.2 | 0.39 | 0 | 80.9 | 50.8 | 14.9 |
| chess_0.45 | t512_s40 | 89.4 | 2.25 | 33/33 | 128 | 64 | 97.3 | 1.06 | 0 | 15.0 | 8.2 | 0.5 |
| chess_0.45 | t256_s40 | 39.7 | 1.00 | 33/33 | 120 | 100 | 93.7 | 0.95 | 0 | 16.7 | 10.6 | 0.9 |
| chess_0.45 | t256_s22 | 39.5 | 0.99 | 33/33 | 120 | 64 | 95.2 | 0.96 | 0 | 16.6 | 10.6 | 0.9 |
| chess_0.45 | t256m3_s30 | 36.2 | 0.91 | 50/50 | 80 | 100 | 58.8 | 1.11 | 0 | 21.3 | 13.3 | 2.5 |
| chess_0.45 | t256m4_s22 | 45.3 | 1.14 | 67/67 | 64 | 100 | 36.7 | 0.91 | 0 | 34.8 | 22.6 | 5.7 |
| chess_0.45 | t128_s22 | 25.7 | 0.65 | 33/33 | 120 | 100 | 81.7 | 0.86 | 0 | 18.0 | 11.0 | 2.0 |
| chess_0.45 | t128m8_s10 | 40.9 | 1.03 | 67/67 | 64 | 100 | 41.7 | 0.62 | 0 | 52.8 | 35.5 | 7.6 |
| kosarak_0.001 | t512_s40 | 40.2 | 1.47 | 33/33 | 128 | 64 | 79.5 | 0.87 | 0 | 18.2 | 9.5 | 2.3 |
| kosarak_0.001 | t256_s40 | 27.4 | 1.00 | 33/33 | 120 | 100 | 64.0 | 0.63 | 0 | 25.2 | 12.2 | 7.4 |
| kosarak_0.001 | t256_s22 | 24.5 | 0.89 | 33/33 | 120 | 64 | 79.6 | 0.71 | 0 | 22.7 | 11.8 | 5.2 |
| kosarak_0.001 | t256m3_s30 | 27.5 | 1.00 | 50/50 | 80 | 100 | 52.7 | 0.65 | 0 | 36.6 | 17.5 | 12.5 |
| kosarak_0.001 | t256m4_s22 | 31.6 | 1.15 | 67/67 | 64 | 100 | 39.3 | 0.61 | 0 | 51.9 | 25.6 | 16.3 |
| kosarak_0.001 | t128_s22 | 35.1 | 1.28 | 33/33 | 120 | 100 | 57.1 | 0.44 | 0 | 37.1 | 15.7 | 12.8 |
| kosarak_0.001 | t128m8_s10 | 43.8 | 1.60 | 67/67 | 64 | 100 | 41.6 | 0.39 | 0 | 77.3 | 40.2 | 23.7 |

## Contagem, pré-processamento e construção: kernels por tempo total

**accidents_0.2** (200 lançamentos, 2.31 ms no clock base)

| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| thrust::static_kernel | 108 | 0.49 | 21 | 10.3 | 50.7 | 16.4 | 0.53 | 51 | 97.1 | short_scoreboard 2.4, wait 2.3, branch_resolving 0.7 |
| DeviceSegmentedReduceKernel | 1 | 0.43 | 19 | 47.2 | 47.2 | 71.4 | 1.80 | 79 | 20.8 | long_scoreboard 8.0, barrier 4.5, wait 2.6 |
| DeviceRadixSortOnesweepKernel | 32 | 0.37 | 16 | 9.5 | 29.7 | 12.3 | 0.57 | 24 | 22.2 | long_scoreboard 3.0, barrier 2.2, wait 1.9 |
| scatter_flagged_kernel | 1 | 0.17 | 7 | 7.3 | 94.7 | 8.1 | 0.19 | 86 | 214.8 | long_scoreboard 207.6, wait 2.8, short_scoreboard 0.9 |
| DeviceSegmentedSortKernelSmall | 1 | 0.17 | 7 | 94.7 | 94.7 | 65.9 | 3.11 | 92 | 14.1 | not_selected 3.6, wait 2.2, math_pipe_throttle 2.1 |
| key_kernel | 3 | 0.15 | 7 | 3.7 | 49.0 | 56.8 | 0.14 | 85 | 303.5 | long_scoreboard 231.2, lg_throttle 85.1, mio_throttle 2.4 |
| filter_remap_kernel | 1 | 0.11 | 5 | 11.9 | 91.0 | 51.8 | 0.32 | 78 | 113.7 | long_scoreboard 106.3, wait 2.4, short_scoreboard 1.1 |
| DeviceScanKernel | 6 | 0.10 | 4 | 22.1 | 67.5 | 15.6 | 0.27 | 47 | 72.8 | barrier 42.0, long_scoreboard 24.4, mio_throttle 9.4 |

**chess_0.45** (200 lançamentos, 0.63 ms no clock base)

| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| thrust::static_kernel | 116 | 0.22 | 35 | 0.2 | 1.6 | 13.8 | 0.13 | 16 | 52.4 | long_scoreboard 79.0, wait 2.0, no_instruction 0.8 |
| DeviceRadixSortOnesweepKernel | 24 | 0.17 | 26 | 0.2 | 1.4 | 1.3 | 1.07 | 24 | 10.7 | barrier 2.0, wait 1.8, long_scoreboard 1.6 |
| DeviceRadixSortSingleTileKernel | 3 | 0.05 | 8 | 0.6 | 0.6 | 74.2 | 0.89 | 17 | 8.9 | mio_throttle 3.4, wait 1.8, short_scoreboard 1.2 |
| DeviceSelectSweepKernel | 8 | 0.03 | 4 | 0.1 | 2.6 | 81.9 | 0.23 | 7 | 14.3 | barrier 3.1, long_scoreboard 2.7, wait 1.9 |
| DeviceMergeSortBlockSortKernel | 1 | 0.02 | 4 | 0.1 | 0.7 | 98.5 | 0.44 | 16 | 17.8 | barrier 10.4, wait 2.1, branch_resolving 0.9 |
| DeviceScanKernel | 6 | 0.02 | 3 | 1.0 | 3.7 | 39.6 | 0.22 | 8 | 16.8 | barrier 9.0, long_scoreboard 7.0, wait 2.4 |
| key_kernel | 4 | 0.02 | 3 | 0.4 | 5.3 | 67.3 | 0.24 | 15 | 28.3 | long_scoreboard 23.5, wait 1.4, no_instruction 0.2 |
| DeviceCompactInitKernel | 8 | 0.01 | 2 | 0.0 | 0.6 | 0.0 | 0.07 | 7 | 38.1 | wait 1.5, short_scoreboard 1.0, no_instruction 0.8 |

**kosarak_0.001** (200 lançamentos, 3.23 ms no clock base)

| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| DeviceSegmentedReduceKernel | 1 | 1.24 | 38 | 47.7 | 47.7 | 83.0 | 1.82 | 79 | 20.5 | long_scoreboard 7.6, barrier 4.5, wait 2.6 |
| thrust::static_kernel | 107 | 0.50 | 16 | 9.0 | 52.1 | 14.3 | 0.44 | 51 | 158.0 | short_scoreboard 2.4, wait 2.3, branch_resolving 0.7 |
| DeviceRadixSortOnesweepKernel | 32 | 0.41 | 13 | 10.4 | 29.6 | 12.1 | 0.72 | 32 | 24.9 | long_scoreboard 9.8, barrier 6.0, short_scoreboard 4.0 |
| DeviceSegmentedSortKernelLarge | 1 | 0.27 | 9 | 71.9 | 71.9 | 45.3 | 0.98 | 17 | 8.0 | mio_throttle 2.6, wait 1.9, short_scoreboard 1.0 |
| count_v2_kernel | 1 | 0.14 | 4 | 16.2 | 25.3 | 0.0 | 0.68 | 33 | 23.2 | long_scoreboard 14.6, wait 3.7, short_scoreboard 1.7 |
| scatter_flagged_kernel | 1 | 0.11 | 3 | 7.8 | 94.0 | 8.8 | 0.21 | 83 | 191.0 | long_scoreboard 183.4, wait 2.8, short_scoreboard 1.0 |
| DeviceScanKernel | 6 | 0.08 | 3 | 21.7 | 55.7 | 17.2 | 0.29 | 46 | 72.1 | barrier 37.9, long_scoreboard 22.4, mio_throttle 11.3 |
| DeviceSegmentedSortKernelSmall | 1 | 0.07 | 2 | 86.9 | 86.9 | 71.5 | 2.70 | 86 | 15.3 | long_scoreboard 3.6, not_selected 2.7, wait 2.2 |

**webdocs_0.1** (200 lançamentos, 47.03 ms no clock base)

| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| DeviceSegmentedSortKernelLarge | 1 | 13.23 | 28 | 76.3 | 76.3 | 45.5 | 1.00 | 17 | 8.0 | mio_throttle 2.6, wait 1.9, short_scoreboard 1.0 |
| count_v1_kernel | 1 | 11.35 | 24 | 1.8 | 41.6 | 0.0 | 0.04 | 91 | 1158.2 | long_scoreboard 796.5, lg_throttle 285.6, mio_throttle 24.8 |
| thrust::static_kernel | 107 | 6.57 | 14 | 9.5 | 91.5 | 5.6 | 0.34 | 68 | 136.2 | short_scoreboard 33.4, mio_throttle 32.0, lg_throttle 13.9 |
| filter_remap_kernel | 1 | 4.11 | 9 | 8.0 | 90.3 | 49.0 | 0.21 | 73 | 168.0 | long_scoreboard 159.7, wait 2.4, short_scoreboard 1.2 |
| scatter_flagged_kernel | 1 | 2.96 | 6 | 8.8 | 94.6 | 7.7 | 0.25 | 77 | 146.3 | long_scoreboard 139.4, wait 3.0, short_scoreboard 1.1 |
| DeviceScanKernel | 6 | 2.63 | 6 | 18.8 | 92.4 | 0.6 | 0.22 | 73 | 154.6 | barrier 82.1, long_scoreboard 39.3, mio_throttle 13.7 |
| DeviceSegmentedReduceKernel | 1 | 2.32 | 5 | 42.7 | 53.4 | 44.8 | 1.64 | 81 | 23.3 | long_scoreboard 11.2, barrier 3.9, wait 2.7 |
| DeviceReduceKernel | 4 | 1.28 | 3 | 5.5 | 96.2 | 0.0 | 0.08 | 95 | 590.8 | long_scoreboard 364.3, lg_throttle 181.1, barrier 22.8 |


## Saída: kernels por tempo total

**chess_0.45** (3 lançamentos, 3.92 ms no clock base)

| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| gather_lines_kernel | 1 | 2.22 | 57 | 2.3 | 96.9 | 50.6 | 0.03 | 89 | 1279.4 | long_scoreboard 820.4, lg_throttle 418.8, mio_throttle 14.1 |
| canon_write_kernel | 1 | 1.53 | 39 | 19.5 | 94.4 | 94.1 | 0.70 | 88 | 60.3 | lg_throttle 40.2, long_scoreboard 12.4, wait 2.2 |
| text_len_kernel | 1 | 0.18 | 5 | 16.8 | 91.7 | 80.7 | 0.68 | 84 | 59.6 | long_scoreboard 53.4, wait 2.8, branch_resolving 0.9 |

**kosarak_0.001** (3 lançamentos, 1.44 ms no clock base)

| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| gather_lines_kernel | 1 | 0.85 | 59 | 2.0 | 95.5 | 31.9 | 0.03 | 90 | 1570.1 | long_scoreboard 971.9, lg_throttle 565.0, mio_throttle 11.5 |
| canon_write_kernel | 1 | 0.55 | 38 | 16.0 | 92.4 | 93.8 | 0.59 | 86 | 70.3 | lg_throttle 48.5, long_scoreboard 14.5, wait 2.1 |
| text_len_kernel | 1 | 0.05 | 3 | 22.0 | 81.7 | 83.2 | 0.92 | 87 | 44.6 | long_scoreboard 36.4, wait 2.9, not_selected 1.2 |


## GFPG-LLMA × nosso, chess 0,45 (mineração)

| kernel | lanç. | ms | SM % | mem % | L1 hit % | IPC | ocup. atingida % | thr/warp | latência | top 3 esperas |
|---|---|---|---|---|---|---|---|---|---|---|
| GFPG kernel_fpg_iter_gtree (níveis 1–12) | 12 | 23.12 | 21.4 | 21.6 | 90.5 | 0.69 | 49 | 28.8 | 33.7 | long_scoreboard 22.0, barrier 4.5, wait 2.7 |
| nosso mine_dynamic_kernel | 1 | 39.43 | 24.1 | 19.6 | 95.2 | 0.96 | 33 | 27.6 | 16.7 | barrier 10.6, wait 1.8, long_scoreboard 0.9 |
