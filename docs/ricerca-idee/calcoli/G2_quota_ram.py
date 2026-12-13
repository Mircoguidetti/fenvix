#!/usr/bin/env python3
"""G2: quanta parte del costo di calcolo di una sandbox di agente e' RAM.

Cosa si conta: per una sandbox con c vCPU e m GiB, la quota del conto che viene
dalla RAM, con i prezzi di listino letti sulle pagine (fonti G2xxx), in due casi:
 (A) CPU fatturata/riservata per tutto il tempo (come la RAM);
 (B) CPU fatturata solo quando lavora, con utilizzo u (Vercel, Cloudflare, AgentCore).
Poi: quante sandbox entrano in un nodo 8 vCPU / 32 GiB se la CPU e' sovrascritta k volte
e la RAM no (come dice la guida Nitro: "memory is never overcommitted", fonte G2033).
"""
PREZZI = {  # (USD per vCPU-ora, USD per GiB-ora)
    "Fargate x86 (G2055)": (0.000011244 * 3600, 0.000001235 * 3600),
    "Daytona (G2022)": (0.0504, 0.0162),
    "GitHub cloud sandbox (G2042)": (0.000024 * 3600, 0.000003 * 3600),
    "AgentCore v2 arm (G2030)": (0.1276, 0.0169),
}
FORME = [(1, 1), (1, 2), (2, 4), (1, 4)]
UTIL = [1.0, 0.10, 0.02]  # 10%: esempio Vercel; 2%: idle tipico (Ambar 0,9-4,6%)

def quota_ram(pc, pm, c, m, u):
    cpu = pc * c * u
    ram = pm * m
    return ram / (cpu + ram)

if __name__ == "__main__":
    for nome, (pc, pm) in PREZZI.items():
        print(f"{nome}: vCPU-h={pc:.4f} GiB-h={pm:.4f} rapporto={pc/pm:.1f}")
        for c, m in FORME:
            riga = "  ".join(f"u={u:.0%}:{quota_ram(pc, pm, c, m, u):.0%}" for u in UTIL)
            print(f"   {c} vCPU/{m} GiB -> quota RAM  {riga}")
    print("Nodo 8 vCPU / 32 GiB, sandbox 2 vCPU / 4 GiB:")
    for k in [1, 2, 5]:
        per_cpu = 8 * k // 2
        per_ram = 32 // 4
        lim = "RAM" if per_ram < per_cpu else ("CPU" if per_cpu < per_ram else "pari")
        print(f"   sovrascrittura CPU {k}x: CPU permette {per_cpu}, RAM permette {per_ram} -> limite {lim}, {min(per_cpu, per_ram)} sandbox")

def forchetta_ram_ferma():
    """Ordine di grandezza (deduzione, ipotesi dichiarate) della RAM ferma pagata dalle
    tre piattaforme pure con ricavi pubblici (Modal sandbox 300 + E2B 100-120 + Daytona 100, G2022/G2005).
    costo server = ricavo * (1 - margine) ; margine 30-60% [stima di terzi citata in G2022]
    quota del costo server che dipende dalla RAM: 25-60% (vedi tabella sopra, u=100% e u=10%)
    quota della RAM che e' ferma in attesa: 60-90% (Ambar G2054: memoria resta occupata, CPU <5%)."""
    ricavo = (500, 520)
    out = []
    for r in ricavo:
        lo = r * (1 - 0.60) * 0.25 * 0.60
        hi = r * (1 - 0.30) * 0.60 * 0.90
        out.append((lo, hi))
    return min(o[0] for o in out), max(o[1] for o in out)

if __name__ == "__main__":
    lo, hi = forchetta_ram_ferma()
    print(f"RAM ferma pagata dalle 3 piattaforme pure: {lo:.0f}-{hi:.0f} M$/anno (deduzione)")
