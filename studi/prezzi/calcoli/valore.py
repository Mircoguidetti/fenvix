#!/usr/bin/env python3
"""Valore di un'ora di Fenvix per il cliente, tre prezzi e incasso annuo (metodo 1: conto per ora, formule chiuse).

Cosa vendiamo e a chi: un servizio a ore che fa girare la simulazione RTL di un chip grande molto piu'
veloce di Verilator, su f2.48xlarge nel conto AWS del cliente, venduto con offerta privata sul
Marketplace; cliente: startup di chip che usano Verilator/cocotb (Olix, Fractile).

Cosa conta:
- S = velocita' di Fenvix diviso il miglior Verilator multithread sullo stesso chip (lr10, 9,27 kHz).
- Un'ora di Fenvix fa i cicli di S ore di Verilator multithread su una c7i.16xlarge (32 core, piu' dei
  28 thread del miglior Verilator di Parendi): risparmio di calcolo = S x prezzo CPU.
- In quell'ora il test finisce (S - 1) ore prima. Solo una parte w di quel tempo e' lavoro perso
  dell'ingegnere che aspetta (w non e' misurato: scenari 0; 0,1; 0,25; 0,5).
- Valore lordo V = S x CPU + (S - 1) x w x costo orario ingegnere.
- Il cliente paga anche la f2.48xlarge ad AWS: prezzo massimo di Fenvix = V - F2 (sopra, il cliente perde).
- Tre prezzi = 25%, 50%, 75% del valore netto (V - F2) nel caso di riferimento (s_rif, w_rif di
  ingressi.csv); arrotondati al dollaro sotto. E' la "percentuale del risparmio" di CLAUDE.md scritta
  come prezzo orario.
- In regressione (tanti test in parallelo) la CPU fa girare Verilator a 1 thread su ogni core: un'ora
  di Fenvix vale S x (multithread / (core x 1 thread)) ore di CPU. Si confrontano tre macchine
  (c7i.16xlarge Intel, c7a.16xlarge e hpc7a.96xlarge AMD) e vale quella con piu' kHz per dollaro.
- S con il banco del cliente: scenari di docs/rtl-fpga/testbench-clienti/STIMA.md (righe s_banco_* di ingressi.csv).
- Incasso nostro = prezzo x (1 - commissione 3%) x ore per macchina x macchine.
Tutti i numeri d'ingresso, compresi S, w e ore, sono in dati/ingressi.csv.
Uso: python3 -I valore.py ../dati/ingressi.csv
"""
import math
import sys

W = (0.0, 0.1, 0.25, 0.5)
SS = (1.5, 1.9, 3.0, 3.5, 5.0, 10.0, 30.0)
QUOTE = (("basso", 0.25), ("medio", 0.50), ("alto", 0.75))


def leggi(percorso):
    d = {}
    for riga in open(percorso):
        if riga.startswith("#") or not riga.strip():
            continue
        nome, valore = riga.split(",")[:2]
        d[nome] = float(valore)
    return d


def costo_ing(d, stipendio):
    gbp_usd = d["usd_per_eur"] / d["gbp_per_eur"]
    annuo = stipendio + d["ni_aliquota"] * (stipendio - d["ni_soglia_gbp"]) + d["pensione_aliquota"] * stipendio
    return annuo, annuo * gbp_usd / d["ore_anno"]


def main():
    d = leggi(sys.argv[1])
    F2, CPU = d["f2_usd_h"], d["cpu_usd_h"]
    gbp_usd = d["usd_per_eur"] / d["gbp_per_eur"]
    annuo, ING = costo_ing(d, d["stipendio_gbp"])
    print(f"cambio GBP->USD {gbp_usd:.4f}")
    print(f"costo annuo ingegnere (Olix Bristol, minimo dell'annuncio) {annuo:,.0f} GBP = {annuo*gbp_usd:,.0f} USD")
    print(f"costo orario ingegnere ING {ING:.2f} USD/h")

    # velocita' di oggi dalla stima di fase 2 (STIMATO, non approvata)
    def khz(vcpl, mhz):
        return 1e3 / (vcpl / mhz + d["t_x_us"])
    fv = d["verilator_mt_khz"]
    for nome in ("vcpl_lr10_alto", "vcpl_lr10_320_oggi", "vcpl_lr10_corretta_266", "vcpl_lr10_basso"):
        k = khz(d[nome], d["clock_mhz"])
        print(f"stima fase 2 {nome}: {k:.1f} kHz, S = {k/fv:.2f}")
    scala = d["vcpl_64core_nuovo"] / d["vcpl_64core_vecchio"]
    for nome in ("vcpl_lr10_alto", "vcpl_lr10_320_oggi"):
        k = khz(d[nome] * scala, d["clock_mhz"])
        print(f"{nome} riscalato con il 64 core di oggi (x {scala:.4f}, proporzione mia): "
              f"VCPL {d[nome]*scala:.0f}, {k:.1f} kHz, S = {k/fv:.2f}")
    for nome in ("vcpl_lr10_corretta_266", "vcpl_lr10_basso"):
        k = khz(d[nome], d["clock_alto_mhz"])
        print(f"stima a 375 MHz, FPGA lenta corretta, {nome}: {k:.1f} kHz, S = {k/fv:.2f}")

    def V(S, w, ing=ING):
        return S * CPU + (S - 1) * w * ing

    print("\nprezzo massimo di Fenvix (USD per ora di f2.48xlarge) = V - F2; negativo = il cliente perde anche a prezzo 0")
    print("S      " + "  ".join(f"w={w:<5}" for w in W))
    for S in SS:
        print(f"{S:<6} " + "  ".join(f"{V(S, w) - F2:8.2f}" for w in W))

    farm_i = d["core_cpu"] * d["verilator_1t_khz"]
    farm_a = d["core_reg"] * d["verilator_1t_amd_khz"]
    farm_h = d["core_hpc"] * d["verilator_1t_amd_khz"]
    print(f"\nregressione: c7i.16xlarge {farm_i:.2f} kHz in tutto ({farm_i/CPU:.2f} kHz per $/h); "
          f"c7a.16xlarge {farm_a:.2f} kHz ({farm_a/d['cpu_reg_usd_h']:.2f} kHz per $/h); "
          f"hpc7a.96xlarge {farm_h:.2f} kHz ({farm_h/d['cpu_hpc_usd_h']:.2f} kHz per $/h)")
    # costo CPU per kHz-ora in regressione: si prende la macchina piu' conveniente
    usd_per_khz = min(CPU / farm_i, d["cpu_reg_usd_h"] / farm_a, d["cpu_hpc_usd_h"] / farm_h)
    # un'ora di Fenvix fa S x fv kHz-ore: vale S x fv x usd_per_khz
    print(f"costo di regressione {usd_per_khz:.4f} USD per kHz-ora (macchina piu' conveniente)")
    print(f"S di pareggio a prezzo 0, w=0: {F2/CPU:.2f}; in regressione: {F2/(fv*usd_per_khz):.2f} "
          f"(con la c7i: {F2/(fv*CPU/farm_i):.2f})")
    print(f"S di pareggio a prezzo 0, w=0, con Savings Plan 3 anni su tutte e due: {d['f2_sp3_usd_h']/d['cpu_sp3_usd_h']:.2f}")

    Sr, wr = d["s_rif"], d["w_rif"]
    netto = V(Sr, wr) - F2
    print(f"\ncaso di riferimento S={Sr}, w={wr}: V = {V(Sr, wr):.2f}, netto V-F2 = {netto:.2f} USD/h")
    prezzi = {}
    for nome, quota in QUOTE:
        p = math.floor(quota * netto)
        prezzi[nome] = p
        print(f"prezzo {nome}: {quota:.0%} del netto -> {p} USD/h = {p/60:.3f} USD/min")

    print("\nS minimo perche' il cliente non perda, per prezzo e w: da V(S,w) = F2 + p, S = (F2 + p + w*ING) / (CPU + w*ING)")
    print("prezzo  " + "  ".join(f"w={w:<5}" for w in W) + "  regressione(w=0)  regressione solo c7i")
    for nome, p in prezzi.items():
        riga = [(F2 + p + w * ING) / (CPU + w * ING) for w in W]
        print(f"{nome:<7} " + "  ".join(f"{s:7.2f}" for s in riga) +
              f"  {(F2 + p)/(fv*usd_per_khz):7.2f}  {(F2 + p)/(fv*CPU/farm_i):7.2f}")

    print("\nincasso nostro all'anno per cliente (USD), dopo la commissione privata")
    comm = 1 - d["commissione_privata"]
    for ore_nome in ("ore_macchina_anno", "ore_macchina_anno_max"):
        ore = d[ore_nome]
        print(f"ore per macchina {ore:.0f}")
        for nome, p in prezzi.items():
            print(f"  {nome:<6} " + "  ".join(f"{m} macch. {p*comm*ore*m:>12,.0f}" for m in (1, 3, 5)))

    ore = d["ore_macchina_anno"]
    print(f"\nlato cliente, caso di riferimento, {ore:.0f} ore per macchina: spesa totale (AWS + Fenvix) e guadagno netto per macchina")
    for nome, p in prezzi.items():
        print(f"  {nome:<6} spesa {(F2 + p) * ore:>10,.0f}  guadagno netto {(V(Sr, wr) - F2 - p) * ore:>10,.0f}"
              f"  (quota nostra del netto {p/netto:.0%})")

    print(f"\nS con il banco del cliente (STIMA.md), prezzo massimo con w={wr} e se reggono i tre prezzi")
    for nome in ("s_banco_cocotb_200us", "s_banco_cocotb_114us", "s_banco_cocotb_20us", "s_banco_cocotb_10cicli",
                 "s_banco_runtime_c", "s_banco_cocotb_100cicli"):
        S = d[nome]
        pm = V(S, wr) - F2
        print(f"  {nome:<26} S {S:.2f}: prezzo massimo {pm:7.2f}  " +
              "  ".join(f"{n} {'regge' if pm >= p else 'no'}" for n, p in prezzi.items()))

    _, ING_p = costo_ing(d, d["stipendio_payscale_gbp"])
    netto_p = V(Sr, wr, ING_p) - F2
    print(f"\nsensibilita': stipendio medio Payscale UK -> ING {ING_p:.2f} USD/h, netto di riferimento {netto_p:.2f} USD/h, "
          f"prezzi 25/50/75% = {math.floor(0.25*netto_p)}, {math.floor(0.5*netto_p)}, {math.floor(0.75*netto_p)} USD/h")
    vt = Sr * d["cpu_tokyo_usd_h"] + (Sr - 1) * wr * ING
    print(f"\nTokyo (regione piu' cara, F2 e CPU di Tokyo): prezzo massimo nel caso di riferimento {vt - d['f2_tokyo_usd_h']:.2f}")
    print("DRAGEN su F2: software / hardware = {:.2f} (f2.6xlarge), {:.2f} (f2.12xlarge)".format(
        d["dragen_f2_6xl_usd_h"] / d["f2_6xl_usd_h"], d["dragen_f2_12xl_usd_h"] / d["f2_12xl_usd_h"]))
    for nome, p in prezzi.items():
        print(f"  Fenvix {nome}: software / hardware = {p/F2:.2f}")


if __name__ == "__main__":
    main()
