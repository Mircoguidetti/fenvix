"""Capacità del motore nelle 8 FPGA di f2.48xlarge (CAPACITA.md). Legge solo dati.txt (risultati già salvati della
fase 2, del lavoro Gemmini e fonti pubbliche). Nessuna compilazione. Rifatto in modo indipendente in capacita.awk.

Cosa si conta:
  1. core per FPGA: limite di URAM (istruzioni + dati), di BRAM, LUT e DSP (risorse per core di Manticore);
  2. carico per core (operazioni FNX-IR per core) provato dal compilatore di oggi, e il tetto della memoria di programma;
  3. capacità = core per FPGA x carico (1 FPGA) e 8 x core x carico / costo delle 8 FPGA (8 FPGA), in operazioni,
     in porte (porte per operazione da Parendi) e in core Rocket;
  4. memoria di programma condivisibile fra copie uguali di un blocco;
  5. confronti con Gemmini 16x16, lr10, un SoC IA intero e uno ZeBu Server 5.
Uso: python3 -I capacita.py dati.txt
"""
import sys


def leggi(nome):
    v, corse = {}, {}
    for riga in open(nome):
        riga = riga.strip()
        if not riga or riga.startswith("#"):
            continue
        p = riga.split()
        if p[0] == "corsa":
            corse[p[1]] = dict(ops=int(p[2]), F=int(p[3]), k=int(p[4]), ok=p[5] == "si",
                               parole_max=int(p[6]), istruzioni=int(p[7]))
        else:
            v[p[0]] = float(p[1])
    return v, corse


def main():
    v, c = leggi(sys.argv[1])
    out = []
    w = out.append

    # 1. core per FPGA
    w("## 1. Core per FPGA (STIMATO dalle risorse)")
    tetti = {}
    for uram, nome_u in ((v["uram_prudenti"], "800 URAM (prudente)"), (v["uram_tutte"], "960 URAM (tetto)")):
        for dati in (1, 2):
            n = int(uram // (dati + 1))
            tetti[(int(uram), dati)] = n
            w(f"  {nome_u}, {dati} URAM di dati + 1 di istruzioni: {n} core")
    bram = int(v["bram36_tutte"] // v["manticore_bram"])
    bram_p = int(v["bram36_tutte"] * v["uram_prudenti"] / v["uram_tutte"] // v["manticore_bram"])
    w(f"  BRAM: {bram} core (tutte), {bram_p} core (stessa quota prudente delle URAM, 800/960)")
    w(f"  LUT: {int(v['lut_tutte'] // v['manticore_lut'])} core; DSP: {int(v['dsp_tutte'] // v['manticore_dsp'])} core")
    core_casi = [266, 320, 398]
    w(f"  casi usati: {core_casi} (266 e 320 con 2+1 URAM, 398 dei conti del piano)")

    # 2. carico per core
    w("")
    w("## 2. Carico per core (operazioni FNX-IR / core usati), MISURATO dalle corse salvate")
    carichi = {}
    for nome, x in c.items():
        car = x["ops"] / (x["F"] * x["k"])
        carichi[nome] = car
        extra = ""
        if x["istruzioni"]:
            ipo = x["istruzioni"] / x["ops"]
            sbil = x["parole_max"] / (x["istruzioni"] / x["k"])
            tetto = v["p_max"] / (ipo * sbil)
            x["tetto"] = tetto
            extra = (f"; istruzioni per operazione {ipo:.3f}, parole max / media {sbil:.3f}, "
                     f"tetto della memoria di programma {tetto:.0f} operazioni per core (STIMATO)")
        w(f"  {nome}: {x['ops']} operazioni, F {x['F']}, k {x['k']}, {'riesce' if x['ok'] else 'si ferma sui registri'}: "
          f"{car:.0f} operazioni per core{extra}")
    costo8 = v["r64_somma_fpga"] / v["r64_dopo_c0"]
    sbil8 = v["r64_fpga_max"] / (v["r64_somma_fpga"] / v["fpga"])
    f8 = costo8 * sbil8
    w(f"  costo delle 8 FPGA (64 core): operazioni messe / operazioni del chip {costo8:.4f}, "
      f"FPGA piu carica / media {sbil8:.4f}, insieme {f8:.4f} (MISURATO)")

    livelli = [
        ("A provato su 8 FPGA (64 core, k 256)", carichi["r64"]),
        ("B1 oggi, chip piu difficile (Gemmini 16x16, k 88)", carichi["gem_serie"]),
        ("B2 oggi, Gemmini 8x8 (k 44)", carichi["gem_piccolo"]),
        ("B3 oggi, Rocket grande bus 128 (k 12)", carichi["rocket128"]),
        ("C1 tetto programma, Gemmini 16x16", c["gem_serie"]["tetto"]),
        ("C2 tetto programma, Rocket bus 128", c["rocket128"]["tetto"]),
    ]

    # porte per operazione
    w("")
    w("## 3. Porte per operazione FNX-IR (STIMATO: porte di Parendi / operazioni stimate dalle istruzioni x86)")
    gpo = {}
    for nome_p, porte, x86 in (("lr10", v["lr10_porte"], v["lr10_x86"]), ("lr2", v["lr2_porte"], v["lr2_x86"])):
        for nome_r, r in (("64core", v["x86_per_op_64core"]), ("grande", v["x86_per_op_grande"])):
            ops = x86 / r
            gpo[(nome_p, nome_r)] = porte / ops
            w(f"  {nome_p} con {r} x86 per operazione ({nome_r}): {ops:,.0f} operazioni, {porte / ops:.2f} porte per operazione")
    g_min, g_max = min(gpo.values()), max(gpo.values())
    w(f"  intervallo usato: {g_min:.2f}-{g_max:.2f} porte per operazione")
    w(f"  conto ingenuo (lr2 = nostro Rocket grande, {v['lr2_porte']:.0f} / {v['r1_dopo_c0']:.0f}): "
      f"{v['lr2_porte'] / v['r1_dopo_c0']:.2f}; ma lr2 ha {v['lr2_x86'] / (v['r1_dopo_c0'] * v['x86_per_op_grande']):.2f} "
      f"volte le istruzioni x86 del nostro Rocket grande, quindi non e lo stesso chip")

    # core Rocket
    tile = (v["r64_dopo_c0"] - v["r1_dopo_c0"]) / 63
    tile_b = (v["r64_prima_c0"] - v["r1_prima_c0"]) / 63
    per_core_64 = v["r64_dopo_c0"] / 64
    lr10_ops = (v["lr10_x86"] / v["x86_per_op_64core"], v["lr10_x86"] / v["x86_per_op_grande"])
    lr10_per_core = (lr10_ops[1] / v["lr10_core"], lr10_ops[0] / v["lr10_core"])
    w("")
    w("## 4. Operazioni per core Rocket")
    w(f"  nostro 64 core: {per_core_64:,.0f} per core in media; core in piu (64 - 1)/63: {tile:,.0f} dopo C0, {tile_b:,.0f} prima di C0")
    w(f"  lr10 (con la rete a maglia): {lr10_ops[1]:,.0f}-{lr10_ops[0]:,.0f} operazioni, {lr10_per_core[0]:,.0f}-{lr10_per_core[1]:,.0f} per core")

    # 5. capacità
    w("")
    w("## 5. Capacita (STIMATO, salvo la riga A a 256 core che e MISURATA)")
    w("  livello | core/FPGA | carico | ops 1 FPGA | ops 8 FPGA | porte 8 FPGA (min-max) | core nostri | core lr10")
    tab = []
    for nome, car in livelli:
        for C in core_casi:
            o1 = C * car
            o8 = v["fpga"] * C * car / f8
            p8 = (o8 * g_min, o8 * g_max)
            cr = o8 / per_core_64
            cl = (o8 / lr10_per_core[1], o8 / lr10_per_core[0])
            tab.append((nome, C, car, o1, o8, p8, cr, cl))
            w(f"  {nome} | {C} | {car:.0f} | {o1:,.0f} | {o8:,.0f} | {p8[0] / 1e6:.1f}-{p8[1] / 1e6:.1f} M | {cr:.0f} | {cl[0]:.0f}-{cl[1]:.0f}")
    w(f"  riga A a 256 core per FPGA (misurata): {v['r64_dopo_c0']:,.0f} operazioni, 64 core Rocket, "
      f"{v['r64_dopo_c0'] * g_min / 1e6:.1f}-{v['r64_dopo_c0'] * g_max / 1e6:.1f} M porte")

    # 6. memoria di programma condivisibile
    w("")
    w("## 6. Memoria di programma condivisibile fra copie uguali (STIMATO)")
    kib_prog = v["p_max"] * v["bit_istruzione"] / 8 / 1024
    kib_reg = v["registri"] * 17 / 8 / 1024
    for dati in (1, 2):
        kib_dati = dati * v["kib_uram"]
        w(f"  core con {dati} URAM di dati: programma {kib_prog:.0f} KiB, dati {kib_dati:.0f} KiB, registri {kib_reg:.2f} KiB: "
          f"programma = {kib_prog / (kib_prog + kib_dati + kib_reg) * 100:.1f}% della memoria del core, "
          f"{1 / (dati + 1) * 100:.1f}% delle URAM")
    rip = 64 * tile / v["r64_dopo_c0"]
    rip_b = 64 * tile_b / v["r64_prima_c0"]
    w(f"  parte ripetuta del 64 core (64 copie del core): {rip * 100:.1f}% dopo C0, {rip_b * 100:.1f}% prima di C0")
    tot8 = {u: v["fpga"] * u * 32 / 1024 for u in (v["uram_prudenti"], v["uram_tutte"])}
    for C, uram in ((266, v["uram_prudenti"]), (320, v["uram_tutte"])):
        prog = v["fpga"] * C * kib_prog / 1024
        w(f"  {C} core per FPGA ({uram:.0f} URAM): programma in tutto {prog:.1f} MiB su {tot8[uram]:.1f} MiB di URAM nelle 8 FPGA")
    w("  copie G che condividono un programma, quota ripetuta s; URAM per core = dati + (1 - s) + s / G")
    for dati in (2, 1):
        for G in (1, 2, 4, 8, 64):
            upc = dati + (1 - rip) + rip / G
            n800 = v["uram_prudenti"] / upc
            n960 = v["uram_tutte"] / upc
            b800 = min(n800, bram_p)
            b960 = min(n960, bram)
            w(f"    dati {dati}, G {G}: {upc:.3f} URAM per core -> {int(n800)} core (800) / {int(n960)} (960); "
              f"con il tetto BRAM {int(b800)} / {int(b960)}")

    # 7. confronti
    w("")
    w("## 7. Confronti")
    gs = c["gem_serie"]
    w(f"  Gemmini 16x16 + Rocket: {gs['ops']:,} operazioni (Gemmini {v['gemmini_serie_ops_gemmini']:,.0f}), "
      f"riesce con k {gs['k']} su 1 FPGA: copie in una FPGA con 266 core {266 // gs['k']}, con 320 {320 // gs['k']}, "
      f"con 398 {398 // gs['k']}; in 8 FPGA {8 * (266 // gs['k'])}-{8 * (398 // gs['k'])} (ognuna dentro una FPGA)")
    w(f"  Gemmini 16x16 + Rocket in porte: {gs['ops'] * g_min / 1e6:.2f}-{gs['ops'] * g_max / 1e6:.2f} M; "
      f"solo Gemmini {v['gemmini_serie_ops_gemmini'] * g_min / 1e6:.2f}-{v['gemmini_serie_ops_gemmini'] * g_max / 1e6:.2f} M")
    # solo 266 e 320 core per FPGA (398 vale solo con 1 URAM di dati, CAPACITA.md §2)
    t2 = [t for t in tab if t[1] in (266, 320)]
    massimo = max(t[5][1] for t in t2)
    minimo_b = min(t[5][0] for t in t2 if t[0].startswith("B"))
    massimo_b = max(t[5][1] for t in t2 if t[0].startswith("B"))
    w(f"  capacita in porte (266-320 core per FPGA): livello B {minimo_b / 1e6:.1f}-{massimo_b / 1e6:.1f} M, "
      f"massimo con il tetto del programma {massimo / 1e6:.1f} M")
    w(f"  lr10: {v['lr10_porte'] / 1e6:.0f} M porte; carico per core per lr10 a 266 / 320 core: "
      f"{lr10_ops[1] / (8 * 266):.0f}-{lr10_ops[0] / (8 * 266):.0f} / {lr10_ops[1] / (8 * 320):.0f}-{lr10_ops[0] / (8 * 320):.0f} operazioni")
    for nome, p in (("SoC IA 1 miliardo", v["soc_ai_porte_min"]), ("SoC IA 2 miliardi", v["soc_ai_porte_max"]),
                    ("ZeBu Server 5 (un rack)", v["zebu5_porte"])):
        w(f"  {nome}: {p / massimo:.0f}-{p / minimo_b:.0f} volte la capacita (dal massimo al minimo del livello B)")
    print("\n".join(out))


if __name__ == "__main__":
    main()
