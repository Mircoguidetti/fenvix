# Secondo modo, indipendente dal conto per ora di valore.py: conto PER TEST, in secondi, con i prezzi
# trovati per BISEZIONE (mai con le formule chiuse di valore.py), e incassi e spese SOMMATI test per test.
# Un test di N cicli di lr10. Con Verilator multithread dura N/f_v secondi su una c7i.16xlarge;
# con Fenvix dura N/(S f_v) secondi su una f2.48xlarge. L'ingegnere perde w x durata in entrambi i casi.
# In regressione la CPU fa N cicli in N/(core x f_1thread) secondi (un test per core); si provano la
# c7i.16xlarge, la c7a.16xlarge e la hpc7a.96xlarge e si tiene il test meno caro.
# Cosa NON e' indipendente: il costo dell'ingegnere e' la stessa somma (stipendio + contributi + pensione),
# qui divisa per giorni lavorativi invece che per ore; e' aritmetica, controllata anche a mano in PREZZI.md.
# Tutti gli ingressi, compresi S, w e ore, da dati/ingressi.csv.
# Uso: awk -F, -f per_test.awk ../dati/ingressi.csv
!/^#/ && NF >= 2 { v[$1] = $2 + 0 }

# costo di un test (USD) con Verilator (reg = 1: regressione, 1 thread per core) e con Fenvix
function costo_ver(N, w, reg,    t, ci, ca, ch, m) {
  if (!reg) { t = N / fv; return t * CPU / 3600 + w * t * ING_s }
  ci = N / farm * CPU / 3600; ca = N / farm_a * v["cpu_reg_usd_h"] / 3600; ch = N / farm_h * v["cpu_hpc_usd_h"] / 3600
  if (reg == 2) return ci                     # solo c7i, per confronto
  m = ci; if (ca < m) m = ca; if (ch < m) m = ch
  return m
}
function costo_fen(N, S, w, p, f2,    t) { t = N / (S * fv); return t * (f2 + p) / 3600 + w * t * ING_s }
# prezzo massimo per bisezione su p
function pmax(S, w, f2, reg,    lo, hi, k, p) {
  lo = -1000; hi = 5000
  for (k = 0; k < 200; k++) { p = (lo + hi) / 2; if (costo_fen(N, S, w, p, f2) < costo_ver(N, w, reg)) lo = p; else hi = p }
  return p
}
# S minimo per bisezione su S
function smin(p, w, f2c, cpuc, reg,    lo, hi, k, S, cv, cf, tv, tf) {
  lo = 1; hi = 1000
  for (k = 0; k < 200; k++) {
    S = (lo + hi) / 2
    tf = N / (S * fv)
    if (reg) cv = costo_ver(N, 0, reg)
    else { tv = N / fv; cv = tv * cpuc / 3600 + w * tv * ING_s }
    cf = tf * (f2c + p) / 3600 + w * tf * ING_s
    if (cf > cv) lo = S; else hi = S
  }
  return S
}
END {
  F2 = v["f2_usd_h"]; CPU = v["cpu_usd_h"]; fv = v["verilator_mt_khz"] * 1000
  farm = v["core_cpu"] * v["verilator_1t_khz"] * 1000
  farm_a = v["core_reg"] * v["verilator_1t_amd_khz"] * 1000
  farm_h = v["core_hpc"] * v["verilator_1t_amd_khz"] * 1000
  cambio = v["usd_per_eur"] / v["gbp_per_eur"]
  giorni = v["ore_anno"] / 7.5
  sal = v["stipendio_gbp"]
  annuo = sal + v["ni_aliquota"] * (sal - v["ni_soglia_gbp"]) + v["pensione_aliquota"] * sal
  ing_giorno = annuo * cambio / giorni
  ING_s = ing_giorno / (7.5 * 3600)
  printf "costo ingegnere: %.2f USD al giorno, %.2f USD/h\n", ing_giorno, ING_s * 3600
  N = 1e9
  # S di oggi: cicli al secondo = clock / (VCPL + t_x x clock), diviso f_v
  split("vcpl_lr10_alto vcpl_lr10_320_oggi vcpl_lr10_basso vcpl_lr10_corretta_266", VN, " ")
  for (i = 1; i <= 4; i++) printf "S fase 2 %s: %.2f\n", VN[i], v["clock_mhz"] * 1e6 / (v[VN[i]] + v["t_x_us"] * v["clock_mhz"]) / fv
  for (i = 1; i <= 2; i++) printf "S %s riscalato: %.2f\n", VN[i], v["clock_mhz"] * 1e6 / (v[VN[i]] * v["vcpl_64core_nuovo"] / v["vcpl_64core_vecchio"] + v["t_x_us"] * v["clock_mhz"]) / fv
  split("vcpl_lr10_corretta_266 vcpl_lr10_basso", VN, " ")
  for (i = 1; i <= 2; i++) printf "S a 375 MHz %s: %.2f\n", VN[i], v["clock_alto_mhz"] * 1e6 / (v[VN[i]] + v["t_x_us"] * v["clock_alto_mhz"]) / fv
  split("1.5 1.9 3 3.5 5 10 30", SS, " "); split("0 0.1 0.25 0.5", WW, " ")
  print "prezzo massimo (USD/h) per S (righe) e w (colonne), per bisezione su un test di 1e9 cicli"
  for (i = 1; i <= 7; i++) {
    riga = sprintf("S=%-5s", SS[i])
    for (j = 1; j <= 4; j++) riga = riga sprintf("  %9.2f", pmax(SS[i], WW[j], F2, 0))
    print riga
  }
  Sr = v["s_rif"]; wr = v["w_rif"]
  netto = pmax(Sr, wr, F2, 0)
  printf "netto di riferimento (S=%s, w=%s): %.2f USD/h\n", Sr, wr, netto
  printf "S di pareggio a prezzo 0, w=0: %.2f; in regressione: %.2f (solo c7i %.2f); Savings Plan 3 anni: %.2f\n", \
    smin(0, 0, F2, CPU, 0), smin(0, 0, F2, CPU, 1), smin(0, 0, F2, CPU, 2), smin(0, 0, v["f2_sp3_usd_h"], v["cpu_sp3_usd_h"], 0)
  split("0.25 0.5 0.75", Q, " "); split("basso medio alto", NOMI, " ")
  comm = 1 - v["commissione_privata"]
  split("ore_macchina_anno ore_macchina_anno_max", ON, " ")
  for (q = 1; q <= 3; q++) {
    p = int(Q[q] * netto)
    riga = sprintf("%s %d USD/h, S minimo con w=0/0.1/0.25/0.5:", NOMI[q], p)
    for (j = 1; j <= 4; j++) riga = riga sprintf(" %.2f", smin(p, WW[j], F2, CPU, 0))
    print riga sprintf("; regressione %.2f (solo c7i %.2f)", smin(p, 0, F2, CPU, 1), smin(p, 0, F2, CPU, 2))
    # incasso: ore di Fenvix sommate una per una
    for (o = 1; o <= 2; o++) {
      inc = 0
      for (t = 0; t < v[ON[o]]; t++) inc += p * comm
      printf "  %d ore: 1 macchina %.0f, 3 macchine %.0f, 5 macchine %.0f USD/anno\n", v[ON[o]], inc, 3 * inc, 5 * inc
    }
    # lato cliente: test da 1 ora di Fenvix, sommati
    Nh = Sr * fv * 3600; spesa = 0; guad = 0
    for (t = 0; t < v["ore_macchina_anno"]; t++) {
      spesa += costo_fen(Nh, Sr, 0, p, F2)
      guad += costo_ver(Nh, wr, 0) - costo_fen(Nh, Sr, wr, p, F2)
    }
    printf "  cliente: spesa %.0f, guadagno netto %.0f USD/anno per macchina\n", spesa, guad
  }
  # S con il banco del cliente: prezzo massimo per bisezione e confronto con i tre prezzi
  split("s_banco_cocotb_200us s_banco_cocotb_114us s_banco_cocotb_20us s_banco_cocotb_10cicli s_banco_runtime_c s_banco_cocotb_100cicli", BN, " ")
  for (i = 1; i <= 6; i++) {
    pm = pmax(v[BN[i]], wr, F2, 0); riga = sprintf("banco %s S %.2f: prezzo massimo %.2f", BN[i], v[BN[i]], pm)
    for (q = 1; q <= 3; q++) riga = riga sprintf(" %s %s", NOMI[q], pm >= int(Q[q] * netto) ? "regge" : "no")
    print riga
  }
  # sensibilita': stipendio medio Payscale UK
  sp = v["stipendio_payscale_gbp"]; ING_vero = ING_s
  ING_s = (sp + v["ni_aliquota"] * (sp - v["ni_soglia_gbp"]) + v["pensione_aliquota"] * sp) * cambio / giorni / (7.5 * 3600)
  np = pmax(Sr, wr, F2, 0)
  printf "sensibilita' Payscale: netto %.2f USD/h, prezzi %d %d %d\n", np, int(0.25 * np), int(0.5 * np), int(0.75 * np)
  ING_s = ING_vero
  CPU = v["cpu_tokyo_usd_h"]
  printf "Tokyo (F2 e CPU di Tokyo): prezzo massimo di riferimento %.2f USD/h\n", pmax(Sr, wr, v["f2_tokyo_usd_h"], 0)
  CPU = v["cpu_usd_h"]
  printf "DRAGEN software/hardware: %.2f e %.2f\n", v["dragen_f2_6xl_usd_h"] / v["f2_6xl_usd_h"], v["dragen_f2_12xl_usd_h"] / v["f2_12xl_usd_h"]
}
