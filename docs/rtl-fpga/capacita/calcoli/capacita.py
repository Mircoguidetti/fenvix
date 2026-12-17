"""Capacità del motore nelle 8 FPGA di f2.48xlarge (CAPACITA.md). Legge solo dati.txt (risultati già salvati della
fase 2, del lavoro Gemmini e fonti pubbliche). Nessuna compilazione. Rifatto in modo indipendente in capacita.awk.
Ogni numero di CAPACITA.md esce da qui (e da capacita.awk).

Cosa si conta:
  1. core per FPGA: limite di URAM (programma + dati), di BRAM, LUT e DSP (risorse per core di Manticore);
  2. carico per core (operazioni FNX-IR per core) alla corsa più carica che riesce, e il tetto della memoria di
     programma; costo delle 8 FPGA misurato sul Rocket a 64 core;
  3. porte per operazione (porte di Parendi / operazioni stimate dalle istruzioni x86);
  4. operazioni per core Rocket (nostro 64 core e lr10);
  5. capacità = core per FPGA x carico (1 FPGA) e 8 x core x carico / costo (8 FPGA), in operazioni, porte, core Rocket;
  6. memoria di programma condivisibile fra copie uguali di un blocco;
  7. confronti con Gemmini 16x16, lr10, SoC grandi e uno ZeBu Server 5.
Uso: python3 -I capacita.py dati.txt
"""
import sys


def leggi(nome):
    v, corse, liste = {}, {}, {}
    for riga in open(nome):
        riga = riga.strip()
        if not riga or riga.startswith("#"):
            continue
        p = riga.split()
        if p[0] == "corsa":
            corse[p[1]] = dict(ops=int(p[2]), F=int(p[3]), k=int(p[4]), ok=p[5] == "si", esito=p[5],
                               parole_max=int(p[6]), istruzioni=int(p[7]))
        elif p[0] == "usata":
            liste.setdefault("usata", []).append([int(x) for x in p[1:6]])
        elif p[0].startswith("casi_"):
            liste[p[0]] = [int(x) for x in p[1:]]
        else:
            v[p[0]] = float(p[1])
    return v, corse, liste


def main():
    v, c, liste = leggi(sys.argv[1])
    core_casi, casi_g = liste["casi_core"], liste["casi_g"]
    C2 = sorted(x for x in core_casi if x != 398)    # 266 e 320: quelli validi con 2 URAM di dati
    out = []
    w = out.append

    # 1. core per FPGA
    w("## 1. Core per FPGA (STIMATO dalle risorse)")
    for uram, nome_u in ((v["uram_prudenti"], "800 URAM (prudente)"), (v["uram_tutte"], "960 URAM (tetto)")):
        for dati in (1, 2):
            w(f"  {nome_u}, {dati} URAM di dati + 1 di programma: {int(uram // (dati + 1))} core")
    bram = int(v["bram36_tutte"] // v["manticore_bram"])
    bram_p = int(v["bram36_tutte"] * v["uram_prudenti"] / v["uram_tutte"] // v["manticore_bram"])
    w(f"  BRAM: {bram} core (tutte), {bram_p} core (stessa quota prudente delle URAM, 800/960)")
    w(f"  LUT: {int(v['lut_tutte'] // v['manticore_lut'])} core; DSP: {int(v['dsp_tutte'] // v['manticore_dsp'])} core")
    w(f"  casi usati: {core_casi}")

    # 2. carico per core
    w("")
    w("## 2. Carico per core (operazioni FNX-IR / core usati), MISURATO dalle corse salvate")
    car = {}
    for nome, x in c.items():
        car[nome] = x["ops"] / (x["F"] * x["k"])
        extra = ""
        if x["istruzioni"]:
            ipo = x["istruzioni"] / x["ops"]
            sbil = x["parole_max"] / (x["istruzioni"] / x["k"])
            x["tetto"] = v["p_max"] / (ipo * sbil)
            extra = (f"; istruzioni per operazione {ipo:.3f}, parole max / media {sbil:.3f}, "
                     f"tetto della memoria di programma {x['tetto']:.0f} operazioni per core (STIMATO)")
        w(f"  {nome}: {x['ops']} operazioni, F {x['F']}, k {x['k']}, {dict(si='riesce', no='si ferma sui registri', mem='si ferma sulle memorie')[x['esito']]}: "
          f"{car[nome]:.0f} operazioni per core{extra}")
    costo8 = v["r64_somma_fpga"] / v["r64_dopo_c0"]
    sbil8 = v["r64_fpga_max"] / (v["r64_somma_fpga"] / v["fpga"])
    f8 = costo8 * sbil8
    w(f"  costo delle 8 FPGA (64 core): operazioni messe / operazioni del chip {costo8:.4f}, "
      f"FPGA piu carica / media {sbil8:.4f}, insieme {f8:.4f} (MISURATO); in piu del {(f8 - 1) * 100:.1f}%")

    # tetto del programma a 8 FPGA dal 64 core: parole del core piu pieno a 718 operazioni per core, scalate (lineare)
    tetto8 = v["p_max"] * car["r64"] / v["r64_parole_core_max"]
    w(f"  tetto della memoria di programma a 8 FPGA dal 64 core: {v['p_max']:.0f} x {car['r64']:.1f} / "
      f"{v['r64_parole_core_max']:.0f} = {tetto8:.0f} operazioni del chip per core (STIMATO, lineare)")
    tn = sorted(v["p_max"] * v["numeri_carico"] / v[x] for x in
                ("numeri_ist_min", "numeri_ist_max", "numeri_parole_min", "numeri_parole_max"))
    w(f"  tetto dalle stime dei revisori in NUMERI.md (4.096 x {v['numeri_carico']:.0f} / istruzioni o parole stimate): "
      f"{tn[0]:.0f}-{tn[-1]:.0f} operazioni per core (STIMATO)")
    # livelli: (nome, carico, base). base 8 = carico gia in operazioni del chip su 8 FPGA (costo dentro);
    # base 1 = carico misurato a 1 FPGA: su 8 FPGA si divide per il costo f8.
    livelli = [
        ("A provato su 8 FPGA (64 core, k 256)", car["r64"], 8),
        ("L limite di oggi a 8 FPGA (64 core k 80 si ferma)", car["r64_no"], 8),
        ("B1 dopo salvataggio registri, Gemmini 16x16 (k 80 a 1 FPGA)", car["gem_serie"], 1),
        ("B2 dopo salvataggio registri, Gemmini 8x8 (k 44 a 1 FPGA)", car["gem_piccolo"], 1),
        ("B3 dopo salvataggio registri, Rocket bus 128 (k 12 a 1 FPGA)", car["rocket128"], 1),
        ("C1 tetto programma, Gemmini 16x16 (da 1 FPGA)", c["gem_serie"]["tetto"], 1),
        ("C2 tetto programma, Rocket bus 128 (da 1 FPGA)", c["rocket128"]["tetto"], 1),
        ("C3 tetto programma, Rocket 64 core (da 8 FPGA)", tetto8, 8),
    ]

    # 3. porte per operazione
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
    w(f"  conto diretto (lr2 = nostro Rocket grande, {v['lr2_porte']:.0f} / {v['r1_dopo_c0']:.0f}): "
      f"{v['lr2_porte'] / v['r1_dopo_c0']:.2f}; ma lr2 ha {v['lr2_x86'] / (v['r1_dopo_c0'] * v['x86_per_op_grande']):.2f} "
      f"volte le istruzioni x86 del nostro Rocket grande (core piu grande o Verilator diverso: non si sa)")
    g_alt = v["lr2_porte"] / v["r1_dopo_c0"]
    w(f"  se la differenza fosse solo la versione di Verilator: {g_alt:.2f} porte per operazione, "
      f"{g_alt / g_max:.2f}-{g_alt / g_min:.2f} volte l'intervallo; lr10 sarebbe {v['lr10_porte'] / g_alt:,.0f} operazioni")

    # 4. core Rocket
    tile = (v["r64_dopo_c0"] - v["r1_dopo_c0"]) / 63
    tile_b = (v["r64_prima_c0"] - v["r1_prima_c0"]) / 63
    uncore = v["r1_dopo_c0"] - tile
    per_core_64 = v["r64_dopo_c0"] / 64
    lr10_ops = (v["lr10_x86"] / v["x86_per_op_grande"], v["lr10_x86"] / v["x86_per_op_64core"])   # (min, max)
    lr10_pc = (lr10_ops[0] / v["lr10_core"], lr10_ops[1] / v["lr10_core"])
    w("")
    w("## 4. Operazioni per core Rocket")
    w(f"  nostro 64 core: {per_core_64:,.0f} per core in media; core in piu (64 - 1)/63: {tile:,.0f} dopo C0, "
      f"{tile_b:,.0f} prima di C0; uncore {uncore:,.0f} dopo C0")
    w(f"  lr10: {lr10_ops[0]:,.0f}-{lr10_ops[1]:,.0f} operazioni, {lr10_pc[0]:,.0f}-{lr10_pc[1]:,.0f} per core "
      f"({lr10_pc[0] / per_core_64:.2f}-{lr10_pc[1] / per_core_64:.2f} volte i nostri)")

    # 5. capacità
    w("")
    w("## 5. Capacita (STIMATO; la riga A a 256 core e MISURATA)")
    w("  livello | core/FPGA | carico | ops 1 FPGA | porte 1 FPGA | core nostri 1 FPGA | ops 8 FPGA | porte 8 FPGA | core nostri 8 | core lr10 8")
    tab = []
    for nome, carico, base in livelli:
        for C in core_casi:
            o8 = v["fpga"] * C * carico / (f8 if base == 1 else 1)
            if base == 1:   # carico misurato a 1 FPGA: vale per 1 FPGA cosi com'e
                o1 = C * carico
                uno = f"{o1:,.0f} | {o1 * g_min / 1e6:.2f}-{o1 * g_max / 1e6:.2f} M | {o1 / per_core_64:.0f}"
            else:           # carico misurato a 8 FPGA: per 1 FPGA non si usa
                o1 = None
                uno = "- | - | -"
            tab.append((nome, C, o1, o8))
            w(f"  {nome} | {C} | {carico:.0f} | {uno} | "
              f"{o8:,.0f} | {o8 * g_min / 1e6:.1f}-{o8 * g_max / 1e6:.1f} M | {o8 / per_core_64:.0f} | "
              f"{o8 / lr10_pc[1]:.0f}-{o8 / lr10_pc[0]:.0f}")
    r64 = v["r64_dopo_c0"]
    w(f"  riga A a 256 core per FPGA (MISURATA): {r64:,.0f} operazioni, 64 core Rocket, "
      f"{r64 * g_min / 1e6:.1f}-{r64 * g_max / 1e6:.1f} M porte, {r64 / lr10_pc[1]:.0f}-{r64 / lr10_pc[0]:.0f} core lr10")
    t2 = [t for t in tab if t[1] in C2]
    lim = [t for t in t2 if t[0].startswith("L")]
    w(f"  limite di oggi a 8 FPGA a {C2} core: sotto {lim[0][3] / 1e6:.2f}-{lim[1][3] / 1e6:.2f} M operazioni, "
      f"sotto {lim[0][3] * g_min / 1e6:.1f}-{lim[1][3] * g_max / 1e6:.1f} M porte, sotto {lim[0][3] / per_core_64:.0f}-{lim[1][3] / per_core_64:.0f} core nostri")
    c3 = [t for t in t2 if t[0].startswith("C3")]
    w(f"  tetto programma a 8 FPGA (C3) a {C2} core: {c3[0][3] / 1e6:.2f}-{c3[1][3] / 1e6:.2f} M operazioni, "
      f"{c3[0][3] * g_min / 1e6:.1f}-{c3[1][3] * g_max / 1e6:.1f} M porte, {c3[0][3] / per_core_64:.0f}-{c3[1][3] / per_core_64:.0f} core nostri, "
      f"{c3[0][3] / lr10_pc[1]:.0f}-{c3[1][3] / lr10_pc[0]:.0f} core lr10")
    b = [t for t in t2 if t[0].startswith("B")]
    o1min, o1max = min(t[2] for t in b), max(t[2] for t in b)
    o8min, o8max = min(t[3] for t in b), max(t[3] for t in b)
    o8tet = max(t[3] for t in t2)
    w(f"  riassunto livello B a {C2} core: 1 FPGA {o1min / 1e6:.2f}-{o1max / 1e6:.2f} M operazioni, "
      f"{o1min * g_min / 1e6:.1f}-{o1max * g_max / 1e6:.1f} M porte, {o1min / per_core_64:.0f}-{o1max / per_core_64:.0f} core nostri; "
      f"8 FPGA {o8min / 1e6:.2f}-{o8max / 1e6:.2f} M operazioni, {o8min * g_min / 1e6:.1f}-{o8max * g_max / 1e6:.1f} M porte, "
      f"{o8min / per_core_64:.0f}-{o8max / per_core_64:.0f} core nostri, {o8min / lr10_pc[1]:.0f}-{o8max / lr10_pc[0]:.0f} core lr10")
    cu = [t for t in t2 if t[0].startswith("C") and t[2] is not None]
    u1min, u1max = min(t[2] for t in cu), max(t[2] for t in cu)
    w(f"  1 FPGA con il tetto del programma (C1, C2) a {C2} core: {u1min / 1e6:.2f}-{u1max / 1e6:.2f} M operazioni, "
      f"{u1min * g_min / 1e6:.1f}-{u1max * g_max / 1e6:.1f} M porte, {u1min / per_core_64:.0f}-{u1max / per_core_64:.0f} core nostri")
    gsp = c["gem_serie"]
    w(f"  provato su 1 FPGA, il chip piu grande: Gemmini 16x16 + Rocket, {gsp['ops']:,} operazioni su {gsp['k']} core")
    w(f"  massimo della tabella a {C2} core (tetto C2): {o8tet / 1e6:.2f} M operazioni, {o8tet * g_max / 1e6:.1f} M porte")

    # 5b. lr10 al bordo
    w("")
    w("## 5b. Carico per core che serve a lr10")
    for C in C2:
        s1 = (lr10_ops[0] / (v["fpga"] * C), lr10_ops[1] / (v["fpga"] * C))
        s8 = (s1[0] * f8, s1[1] * f8)
        w(f"  {C} core per FPGA: {s1[0]:.0f}-{s1[1]:.0f} operazioni del chip per core (da confrontare con i carichi a 8 FPGA: "
          f"{car['r64']:.0f} riesce, {car['r64_no']:.0f} si ferma, tetto C3 {tetto8:.0f}, tetti di NUMERI {tn[0]:.0f}-{tn[-1]:.0f}); "
          f"{s8[0]:.0f}-{s8[1]:.0f} con il costo {f8:.3f} "
          f"(da confrontare con i carichi a 1 FPGA)")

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
    s = 64 * tile / v["r64_dopo_c0"]
    s_b = 64 * tile_b / v["r64_prima_c0"]
    w(f"  parte ripetuta del 64 core (64 copie del core): {s * 100:.1f}% dopo C0, {s_b * 100:.1f}% prima di C0")
    for C, uram in ((C2[0], v["uram_prudenti"]), (C2[1], v["uram_tutte"])):
        prog = v["fpga"] * C * kib_prog / 1024
        tot = v["fpga"] * uram * v["kib_uram"] / 1024
        w(f"  {C} core per FPGA ({uram:.0f} URAM): programma in tutto {prog:.1f} MiB su {tot:.1f} MiB di URAM nelle 8 FPGA")
    us = liste["usata"]
    kc = v["r64_k"]
    bit_prog_all = kc * v["p_max"] * v["bit_istruzione"]
    bit_dati_uram = v["kib_uram"] * 1024 * 8      # 32 KiB di dati usabili per URAM (ISA)
    bit_dati_all = kc * 2 * bit_dati_uram
    w(f"  memoria usata dal 64 core a 8 FPGA ({kc:.0f} core per FPGA, MISURATO; registri al piu {kc:.0f} x max x 17 bit):")
    righe = []
    for f_, media, rmax, nmem, bitm in us:
        bp, br = media * kc * v["bit_istruzione"], kc * rmax * 17
        righe.append((bp / 1e6, bitm / 1e6, br / 1e6, bp / (bp + bitm + br), bp / bit_prog_all, bitm / bit_dati_all, nmem, bitm))
    mn = [min(r[i] for r in righe) for i in range(8)]
    mx = [max(r[i] for r in righe) for i in range(8)]
    w(f"    programma {mn[0]:.1f}-{mx[0]:.1f} Mbit, memorie del chip {mn[1]:.2f}-{mx[1]:.2f} Mbit, registri al piu {mn[2]:.1f}-{mx[2]:.1f} Mbit")
    w(f"    programma / memoria usata almeno {mn[3] * 100:.0f}-{mx[3] * 100:.0f}%; programma / URAM di programma {mn[4] * 100:.1f}-{mx[4] * 100:.1f}%; "
      f"dati usati / URAM di dati (2 per core) {mn[5] * 100:.2f}-{mx[5] * 100:.2f}%")
    # leva: memoria dati diversa per core (solo i core con memorie prendono URAM di dati)
    dati_min = -(-mx[7] // bit_dati_uram)          # se le memorie si potessero impacchettare tutte
    dati_max = mx[6] * 2                             # ogni memoria in un core suo da 2 URAM (caso peggiore)
    for uram, br_ in ((v["uram_prudenti"], bram_p), (v["uram_tutte"], bram)):
        lo = min(int(uram - dati_max), br_)
        hi = min(int(uram - dati_min), br_)
        w(f"    memoria dati diversa per core, {uram:.0f} URAM: URAM di dati {dati_min:.0f}-{dati_max:.0f} per FPGA -> "
          f"{lo}-{hi} core per FPGA con il tetto BRAM (oggi {int(uram // 3)}, guadagno {(lo / int(uram // 3) - 1) * 100:+.0f}%)")
    w("  URAM per core = dati + (1 - s) + s / G; vale solo per chip fatti di copie uguali (s del 64 core)")
    base = {}
    for dati in (2, 1):
        for G in casi_g:
            upc = dati + (1 - s) + s / G
            n800 = min(int(v["uram_prudenti"] / upc), bram_p)
            n960 = min(int(v["uram_tutte"] / upc), bram)
            if G == 1:
                base[dati] = (n800, n960)
            w(f"    dati {dati}, G {G}: {upc:.3f} URAM per core -> {n800} core (800) / {n960} (960) con il tetto BRAM; "
              f"guadagno {(n800 / base[dati][0] - 1) * 100:+.0f}% / {(n960 / base[dati][1] - 1) * 100:+.0f}%")

    # 7. confronti
    w("")
    w("## 7. Confronti")
    gs = c["gem_serie"]
    copie = {C: C // gs["k"] for C in core_casi}
    w(f"  Gemmini 16x16 + Rocket: {gs['ops']:,} operazioni (Gemmini {v['gemmini_serie_ops_gemmini']:,.0f}), "
      f"riesce con k {gs['k']} su 1 FPGA: copie per FPGA " + ", ".join(f"{C} core: {n}" for C, n in copie.items())
      + f"; nelle 8 FPGA {int(v['fpga']) * copie[C2[0]]}-{int(v['fpga']) * copie[C2[1]]} (a {C2})")
    w(f"  Gemmini 16x16 + Rocket in porte: {gs['ops'] * g_min / 1e6:.2f}-{gs['ops'] * g_max / 1e6:.2f} M; "
      f"solo Gemmini {v['gemmini_serie_ops_gemmini'] * g_min / 1e6:.2f}-{v['gemmini_serie_ops_gemmini'] * g_max / 1e6:.2f} M; "
      f"parte Gemmini / Rocket a 128 bit {v['gemmini_serie_ops_gemmini'] / c['rocket128']['ops']:.2f}")
    pmin, pmax = o8min * g_min, max(t[3] for t in c3) * g_max   # massimo: tetto C3 a 8 FPGA, il piu fondato per chip grandi
    w(f"  capacita in porte usata per i rapporti: {pmin / 1e6:.1f} M (minimo livello B) - {pmax / 1e6:.1f} M (tetto C3 a 8 FPGA)")
    for nome, p in (("SoC 1 miliardo (Samsung, non IA)", v["soc_porte_min"]), ("SoC 2 miliardi (Samsung, non IA)", v["soc_porte_max"]),
                    ("ZeBu Server 5 (un rack)", v["zebu5_porte"])):
        w(f"  {nome}: {p / pmax:.0f}-{p / pmin:.0f} volte la capacita")
    print("\n".join(out))


if __name__ == "__main__":
    main()
