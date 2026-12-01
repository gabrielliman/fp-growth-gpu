#!/usr/bin/env python3
"""Resumo dos relatórios do Nsight Compute gerados por scripts/perfil_root.sh.

uso: analise_perfil.py results/perfil/<data>   (grava <dir>/analise.md e imprime)

Lê os CSVs brutos (*.raw.csv, uma linha por lançamento de kernel) e tira as
métricas-chave: tempo (no clock base do ncu), uso de SM e de memória, acertos
no L1 e no L2, ocupação e o que a limita, IPC, divergência e as razões de espera
dos warps (ciclos por instrução emitida, que somam a latência média por instrução).
"""
import csv
import glob
import os
import re
import sys
from collections import defaultdict

STALLS = ["barrier", "long_scoreboard", "wait", "short_scoreboard", "math_pipe_throttle", "branch_resolving",
          "no_instruction", "not_selected", "lg_throttle", "mio_throttle", "membar", "sleeping", "dispatch_stall"]


def load(path):
    """Lista de dicts métrica->valor (float quando possível), uma por lançamento."""
    rows = list(csv.reader(open(path, errors="replace")))
    if len(rows) < 3:
        return []
    h, un = rows[0], rows[1]
    escala = {"nsecond": 1e-6, "usecond": 1e-3, "msecond": 1.0, "second": 1e3,  # tempos -> ms
              "byte": 1.0, "Kbyte": 1e3, "Mbyte": 1e6, "Gbyte": 1e9, "Kibyte": 1024.0, "Mibyte": 2.0**20}
    out = []
    for r in rows[2:]:
        d = {}
        for k, u, v in zip(h, un, r):
            v2 = v.replace(",", "")
            try:
                d[k] = float(v2) * escala.get(u, 1.0)
            except ValueError:
                d[k] = v
        out.append(d)
    return out


def g(d, *names, default=float("nan")):
    for n in names:
        if n in d and isinstance(d[n], float):
            return d[n]
    return default


def dur_ms(d):
    return g(d, "gpu__time_duration.sum")  # já convertido para ms em load()


def kname(d):
    """Nome do kernel sem tipo de retorno, namespaces e argumentos de template."""
    k = str(d.get("Kernel Name", d.get("kernel_name", "?")))
    k = re.sub(r"^void ", "", k)
    k = k.replace("<unnamed>", "anon").replace("(anonymous namespace)", "anon")
    nivel, fim = 0, len(k)
    for i, c in enumerate(k):  # corta no primeiro '<' ou '(' fora de template
        if c in "<(" and nivel == 0:
            fim = i
            break
    nome = k[:fim].split("::")[-1]
    if nome in ("static_kernel", "_kernel_agent"):  # kernels genéricos do Thrust (transform, for_each, ...)
        nome = "thrust::" + nome
    return nome


def stall_mix(d):
    v = {s: g(d, f"smsp__average_warps_issue_stalled_{s}_per_issue_active.ratio", default=0.0) for s in STALLS}
    return v, g(d, "smsp__average_warp_latency_per_inst_issued.ratio")


def resumo_kernel(d):
    st, lat = stall_mix(d)
    top = sorted(st.items(), key=lambda kv: -kv[1])[:3]
    return {
        "ms": dur_ms(d),
        "sm%": g(d, "sm__throughput.avg.pct_of_peak_sustained_elapsed"),
        "mem%": g(d, "gpu__compute_memory_throughput.avg.pct_of_peak_sustained_elapsed"),
        "dram%": g(d, "dram__throughput.avg.pct_of_peak_sustained_elapsed",
                   "gpu__dram_throughput.avg.pct_of_peak_sustained_elapsed"),
        "l1%": g(d, "l1tex__t_sector_hit_rate.pct"),
        "l2%": g(d, "lts__t_sector_hit_rate.pct"),
        "ipc": g(d, "sm__inst_executed.avg.per_cycle_active"),
        "occ_t": g(d, "sm__maximum_warps_per_active_cycle_pct"),
        "occ_a": g(d, "sm__warps_active.avg.pct_of_peak_sustained_active"),
        "regs": g(d, "launch__registers_per_thread"),
        "smemcfg": g(d, "launch__shared_mem_config_size") / 1024,  # bytes -> KiB
        "lim_reg": g(d, "launch__occupancy_limit_registers"),
        "lim_smem": g(d, "launch__occupancy_limit_shared_mem"),
        "thr_warp": g(d, "smsp__thread_inst_executed_per_inst_executed.ratio"),
        "br_unif": g(d, "smsp__sass_average_branch_targets_threads_uniform.pct"),
        "local_ld": g(d, "l1tex__t_sectors_pipe_lsu_mem_local_op_ld.sum", default=0.0),
        "lat": lat,
        "stalls": st,
        "top": ", ".join(f"{s} {v:.1f}" for s, v in top),
    }


def f(x, nd=1):
    return "—" if x != x else f"{x:.{nd}f}"


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else sorted(glob.glob("results/perfil/*/"))[-1]
    L = [f"# Perfil (Nsight Compute) — {os.path.basename(os.path.normpath(d))}", "",
         "Tempos no clock base do ncu (não comparáveis aos do benchmark). Latência = ciclos de warp por instrução "
         "emitida; as razões de espera somam essa latência.", ""]

    # 1. mineração
    L += ["## Kernel de mineração dinâmica (padrão do código)", "",
          "| config | ms | SM % | mem % | L1 hit % | L2 hit % | IPC | ocup. teór./atingida % | regs | thr/warp | "
          "latência | barreira | long_sb | wait | top 3 esperas |",
          "|" + "---|" * 15]
    for p in sorted(glob.glob(os.path.join(d, "ncu_mine_*.raw.csv"))):
        rs = load(p)
        if not rs:
            continue
        k = resumo_kernel(rs[0])
        cfg = os.path.basename(p)[len("ncu_mine_"):-len(".raw.csv")]
        L.append(f"| {cfg} | {f(k['ms'])} | {f(k['sm%'])} | {f(k['mem%'])} | {f(k['l1%'])} | {f(k['l2%'])} | "
                 f"{f(k['ipc'], 2)} | {f(k['occ_t'], 0)}/{f(k['occ_a'], 0)} | {f(k['regs'], 0)} | {f(k['thr_warp'])} | "
                 f"{f(k['lat'])} | {f(k['stalls']['barrier'])} | {f(k['stalls']['long_scoreboard'])} | "
                 f"{f(k['stalls']['wait'])} | {k['top']} |")

    # 2. ocupação
    L += ["", "## Variantes de ocupação (kernel de mineração)", "",
          "| config | variante | ms | rel. t256_s40 | ocup. teór./atingida % | regs | carveout smem KB | L1 hit % | "
          "IPC | local ld (setores) | latência | barreira | long_sb |",
          "|" + "---|" * 13]
    oc = defaultdict(dict)
    for p in glob.glob(os.path.join(d, "ncu_ocup_*.raw.csv")):
        m = re.match(r"ncu_ocup_(t\w+?_s\d+)_(.+)\.raw\.csv", os.path.basename(p))
        rs = load(p)
        if m and rs:
            oc[m.group(2)][m.group(1)] = resumo_kernel(rs[0])
    ordem = ["t512_s40", "t256_s40", "t256_s22", "t256m3_s30", "t256m4_s22", "t128_s22", "t128m8_s10"]
    for cfg in sorted(oc):
        base = oc[cfg].get("t256_s40", {}).get("ms", float("nan"))
        for v in ordem:
            k = oc[cfg].get(v)
            if not k:
                continue
            L.append(f"| {cfg} | {v} | {f(k['ms'])} | {f(k['ms'] / base, 2)} | {f(k['occ_t'], 0)}/{f(k['occ_a'], 0)} | "
                     f"{f(k['regs'], 0)} | {f(k['smemcfg'], 0)} | {f(k['l1%'])} | {f(k['ipc'], 2)} | "
                     f"{f(k['local_ld'], 0)} | {f(k['lat'])} | {f(k['stalls']['barrier'])} | "
                     f"{f(k['stalls']['long_scoreboard'])} |")

    # 3. construção e saída: agregado por nome de kernel
    for pref, tit in [("ncu_build_", "Contagem, pré-processamento e construção"), ("ncu_saida_", "Saída")]:
        L += ["", f"## {tit}: kernels por tempo total", ""]
        for p in sorted(glob.glob(os.path.join(d, pref + "*.raw.csv"))):
            rs = load(p)
            if not rs:
                continue
            cfg = os.path.basename(p)[len(pref):-len(".raw.csv")]
            agg = defaultdict(list)
            for r in rs:
                agg[kname(r)].append(resumo_kernel(r))
            tot = sum(k["ms"] for ks in agg.values() for k in ks)
            L += [f"**{cfg}** ({len(rs)} lançamentos, {f(tot, 2)} ms no clock base)", "",
                  "| kernel | lanç. | ms | % | SM % | mem % | L1 hit % | IPC | ocup. atingida % | latência | top 3 esperas |",
                  "|" + "---|" * 11]
            for name, ks in sorted(agg.items(), key=lambda kv: -sum(k["ms"] for k in kv[1]))[:8]:
                ms = sum(k["ms"] for k in ks)
                w = lambda key: sum(k[key] * k["ms"] for k in ks if k[key] == k[key]) / ms if ms else float("nan")  # noqa
                big = max(ks, key=lambda k: k["ms"])
                L.append(f"| {name} | {len(ks)} | {f(ms, 2)} | {f(100 * ms / tot, 0)} | {f(w('sm%'))} | {f(w('mem%'))} | "
                         f"{f(w('l1%'))} | {f(w('ipc'), 2)} | {f(w('occ_a'), 0)} | {f(w('lat'))} | {big['top']} |")
            L.append("")

    # 4. GFPG-LLMA x nosso em chess 0,45
    L += ["", "## GFPG-LLMA × nosso, chess 0,45 (mineração)", ""]
    rs = load(os.path.join(d, "ncu_gfpg_chess_0.45.raw.csv"))
    nos = load(os.path.join(d, "ncu_mine_chess_0.45.raw.csv"))
    L += ["| kernel | lanç. | ms | SM % | mem % | L1 hit % | IPC | ocup. atingida % | thr/warp | latência | top 3 esperas |",
          "|" + "---|" * 11]
    if rs:
        ks = [resumo_kernel(r) for r in rs]
        ms = sum(k["ms"] for k in ks)
        w = lambda key: sum(k[key] * k["ms"] for k in ks if k[key] == k[key]) / ms  # noqa: E731
        big = max(ks, key=lambda k: k["ms"])
        L.append(f"| GFPG kernel_fpg_iter_gtree (níveis 1–{len(ks)}) | {len(ks)} | {f(ms, 2)} | {f(w('sm%'))} | "
                 f"{f(w('mem%'))} | {f(w('l1%'))} | {f(w('ipc'), 2)} | {f(w('occ_a'), 0)} | {f(w('thr_warp'))} | "
                 f"{f(w('lat'))} | {big['top']} |")
    if nos:
        k = resumo_kernel(nos[0])
        L.append(f"| nosso mine_dynamic_kernel | 1 | {f(k['ms'], 2)} | {f(k['sm%'])} | {f(k['mem%'])} | {f(k['l1%'])} | "
                 f"{f(k['ipc'], 2)} | {f(k['occ_a'], 0)} | {f(k['thr_warp'])} | {f(k['lat'])} | {k['top']} |")
    out = os.path.join(d, "analise.md")
    open(out, "w").write("\n".join(L) + "\n")
    print("\n".join(L))


if __name__ == "__main__":
    main()
