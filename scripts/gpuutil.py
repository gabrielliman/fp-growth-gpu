"""Utilitários compartilhados pelos scripts de benchmark."""
import os
import subprocess
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# Todas as medições usam uma única GPU fixa: a placa no slot PCIe x16. As duas
# RTX 4090 da máquina estão em links diferentes (x16 e x4), o que muda os tempos
# de transferência. A placa é identificada pelo barramento PCI (estável) e passada
# ao CUDA pelo UUID, que não depende da ordem de enumeração.
GPU_BUS = os.environ.get("FPG_GPU_BUS", "00000000:01:00.0")


def gpu_status():
    """(uuid, memória usada em MiB, utilização %, largura do link) da GPU fixa."""
    out = subprocess.run(
        ["nvidia-smi", "--query-gpu=pci.bus_id,uuid,memory.used,utilization.gpu,pcie.link.width.current",
         "--format=csv,noheader,nounits"], capture_output=True, text=True, check=True).stdout
    for line in out.strip().splitlines():
        bus, uuid, mem, util, width = [x.strip() for x in line.split(",")]
        if bus.lower() == GPU_BUS.lower():
            return uuid, int(mem), int(util), int(width)
    raise RuntimeError(f"GPU {GPU_BUS} não encontrada")


def other_compute_apps():
    """Processos de computação na GPU fixa que não são deste usuário."""
    uuid = gpu_status()[0]
    out = subprocess.run(["nvidia-smi", "--query-compute-apps=gpu_uuid,pid", "--format=csv,noheader"],
                         capture_output=True, text=True, check=True).stdout
    me = os.getuid()
    pids = []
    for line in out.strip().splitlines():
        g, pid = [x.strip() for x in line.split(",")]
        if g != uuid:
            continue
        try:
            if os.stat(f"/proc/{pid}").st_uid == me:
                continue
        except OSError:
            pass
        pids.append(pid)
    return pids


def wait_gpu():
    """Espera a GPU fixa ficar livre (máquina compartilhada: nunca interrompe
    processos de outros usuários) e devolve o UUID para CUDA_VISIBLE_DEVICES.

    A utilização reportada pelo nvidia-smi é a média do último intervalo de
    amostragem, então logo após uma execução nossa ela ainda aparece alta. Por
    isso o critério é haver processo de outro usuário na GPU ou memória ocupada
    por terceiros, e não a utilização.
    """
    while True:
        uuid, mem, util, _ = gpu_status()
        others = other_compute_apps()
        if not others and mem < 2000:
            return uuid
        print(f"  [espera] GPU {GPU_BUS} em uso por outros (pids {others}, {mem} MiB); "
              "nova verificação em 60 s", flush=True)
        time.sleep(60)


def gpu_env():
    env = dict(os.environ)
    env["CUDA_VISIBLE_DEVICES"] = wait_gpu()
    return env


def parse_csv(stdout):
    """Linhas impl,dataset,minsup,etapa,tempo_ms -> dict etapa -> ms."""
    times = {}
    for line in stdout.splitlines():
        parts = line.split(",")
        if len(parts) == 5:
            try:
                times[parts[3]] = float(parts[4])
            except ValueError:
                pass
    return times


def parse_kv(stderr):
    """Extrai pares chave=valor das linhas [seq]/[gpu]/[borgelt]/[omp] do stderr."""
    kv = {}
    for line in stderr.splitlines():
        if line.startswith(("[seq]", "[gpu]", "[borgelt]", "[omp]")):
            for tok in line.split():
                if "=" in tok:
                    k, v = tok.split("=", 1)
                    kv[k] = v
    return kv


MEM_LIMIT = os.environ.get("FPG_MEM_LIMIT", "20G")
# Com FPG_MEM_LIMIT=auto o limite é a RAM disponível no momento menos esta folga.
MEM_MARGIN_GB = float(os.environ.get("FPG_MEM_MARGIN_GB", "8"))


def mem_limit():
    """Limite de memória para a próxima execução (string aceita pelo systemd)."""
    if MEM_LIMIT != "auto":
        return MEM_LIMIT
    with open("/proc/meminfo") as f:
        avail_kb = next(int(line.split()[1]) for line in f if line.startswith("MemAvailable:"))
    gb = avail_kb / 1024 ** 2 - MEM_MARGIN_GB
    if gb < 2:
        raise RuntimeError(f"pouca memória disponível ({avail_kb / 1024 ** 2:.1f} GB); não rodo")
    return f"{int(gb)}G"


def limited(cmd):
    """Roda o comando num cgroup com limite de memória. Se a execução estourar,
    só o nosso processo é morto, e o OOM killer do sistema não chega a escolher
    processos de outros usuários. FPG_MEM_LIMIT=auto usa a RAM disponível menos
    FPG_MEM_MARGIN_GB (padrão 8)."""
    return ["systemd-run", "--user", "--scope", "-q", "-p", f"MemoryMax={mem_limit()}",
            "-p", "MemorySwapMax=0"] + list(cmd)


THRESHOLD_SET_ENV = os.environ.get("FPG_SET", "common")

# Conjuntos de thresholds. "common" são os suportes mais usados com estes
# datasets na literatura FIMI (os da tabela do plano original) e formam o
# conjunto principal; "low" são suportes reduzidos para que o sequencial leve
# de 0,17 s a 80 s, mantidos como experimento complementar.
THRESHOLD_SETS = {
    "common": {
        "chess": [0.8, 0.7, 0.6, 0.5],
        "mushroom": [0.3, 0.2, 0.1, 0.05],
        "accidents": [0.8, 0.6, 0.4, 0.3],
        "T10I4D100K": [0.01, 0.005, 0.002, 0.001],
        "retail": [0.01, 0.005, 0.002, 0.001],
        "kosarak": [0.01, 0.005, 0.002, 0.001],
    },
    "low": {
        "chess": [0.5, 0.45, 0.4, 0.35],
        "mushroom": [0.05, 0.03, 0.02, 0.01],
        "accidents": [0.3, 0.2, 0.15, 0.1],
        "T10I4D100K": [0.0002, 0.0001, 0.00005, 0.00003],
        "retail": [0.0002, 0.0001, 0.00005, 0.00003],
        "kosarak": [0.002, 0.001, 0.0009, 0.00085],
    },
    # kosarak abaixo de 0,00085, sem o limite fixo de 20 GB (use FPG_MEM_LIMIT=auto):
    # mede até onde cada implementação consegue ir (TODO 1.3).
    "kosarak_ext": {
        "kosarak": [0.0008, 0.00075, 0.0007, 0.00065, 0.0006],
    },
    # Modo só-mineração (--no-output, etapa 2.1): as configurações mais pesadas
    # do conjunto reduzido (comparáveis com as rodadas com saída) e kosarak
    # 0,00075 (596 M itemsets), onde a saída não cabe na RAM do host. Em 0,0007
    # (6,7 bilhões de itemsets) a GPU leva ~8 min e o sequencial ~1,5 h por
    # execução: fica fora do benchmark.
    "no_output": {
        "chess": [0.35],
        "mushroom": [0.01],
        "accidents": [0.1],
        "T10I4D100K": [0.00003],
        "retail": [0.00003],
        "kosarak": [0.00085, 0.0008, 0.00075],
    },
    # Bases grandes (etapa 2.2): webdocs (FIMI), sintéticas do gerador IBM Quest
    # (scripts/build_ibmgen.sh) e kosarak replicado k vezes (scripts/replicate.py),
    # com os mesmos suportes em todas as réplicas para a curva de escalabilidade.
    # Suportes calibrados para o sequencial levar de ~3 s (kosarak ×1) a ~2 min.
    "large": {
        "webdocs": [0.2, 0.1, 0.08],
        "T10I4D10M": [0.001, 0.0002, 0.0001],
        "T40I10D1M": [0.01, 0.005, 0.0025],
        "kosarak": [0.002, 0.001, 0.00085],
        "kosarak_x2": [0.002, 0.001, 0.00085],
        "kosarak_x4": [0.002, 0.001, 0.00085],
        "kosarak_x8": [0.002, 0.001, 0.00085],
    },
}
# Suporte intermediário (o segundo menor) usado nos experimentos de grain e de
# balanceamento por bloco.
MID_SETS = {
    "common": {"chess": 0.6, "mushroom": 0.1, "accidents": 0.4, "T10I4D100K": 0.002, "retail": 0.002,
               "kosarak": 0.002},
    "low": {"chess": 0.45, "mushroom": 0.03, "accidents": 0.2, "T10I4D100K": 0.0001, "retail": 0.0001,
            "kosarak": 0.001},
    "kosarak_ext": {"kosarak": 0.0008},
    "no_output": {"kosarak": 0.0008},
    "large": {"webdocs": 0.1, "T10I4D10M": 0.0002, "T40I10D1M": 0.005, "kosarak_x8": 0.001},
}
# Modo só-mineração: as implementações rodam com --no-output e a validade vem do
# resumo da saída (contagem, soma dos suportes e hash), não do arquivo.
NO_OUTPUT = os.environ.get("FPG_NO_OUTPUT") == "1" or THRESHOLD_SET_ENV == "no_output"
# Saída em qualquer ordem (etapa 3.2, passo 0): FPG_OUT_ORDER=any passa
# --out-order any às nossas implementações, e a validade vem do resumo do
# arquivo (fpg_canon --summary, fora do tempo medido), que não depende da ordem.
OUT_ANY = os.environ.get("FPG_OUT_ORDER", "canonical") == "any"
THRESHOLD_SET = THRESHOLD_SET_ENV
CONFIGS = THRESHOLD_SETS[THRESHOLD_SET]
MID = MID_SETS[THRESHOLD_SET]
# FPG_DATASETS=webdocs,kosarak restringe o conjunto a esses datasets (para medir
# só o que uma mudança afeta, protocolo 0.1 do plano).
if os.environ.get("FPG_DATASETS"):
    _keep = os.environ["FPG_DATASETS"].split(",")
    CONFIGS = {d: v for d, v in CONFIGS.items() if d in _keep}
    MID = {d: v for d, v in MID.items() if d in _keep}
# FPG_RESULTS_DIR grava a rodada noutro diretório (o "depois" de uma mudança).
RESULTS_DIR = os.environ.get("FPG_RESULTS_DIR") or {
    "common": os.path.join(ROOT, "results"),
    "low": os.path.join(ROOT, "results", "low_support")}.get(
    THRESHOLD_SET, os.path.join(ROOT, "results", THRESHOLD_SET))
