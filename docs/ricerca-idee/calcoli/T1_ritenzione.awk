# T1-A - SECONDO MODO DAVVERO INDIPENDENTE (giro 2 della revisione, rilievo M4). Uso: awk -f T1_ritenzione.awk
# Perche' esiste: T1_indipendente.awk (parte A) non faceva pagare nulla alla KV tenuta in HBM durante la pausa
# dello strumento: dava un TETTO, non una stima. Qui il modello e' diverso: si conta il TEMPO-GPU, e la HBM
# occupata e' un costo.
#
# Cosa si conta: quota s del tempo-GPU di una sessione di agente che si toglie tenendo la KV in HBM durante le
# pause (solo quando conviene, come fa Continuum [T1031]), rispetto a non tenerla.
# Contabilita' del tempo-GPU (secondi di una GPU intera):
#   - prefill di n token: n / P                         (calcolo, occupa tutta la GPU)
#   - decode di un turno: KV(ctx) x (O / v) / HBM_KV     (quota di HBM occupata x tempo: il decode e' limitato
#                                                         dalla memoria [T2002, T2004])
#   - pausa con ritenzione: KV(ctx) x w / HBM_KV         (IL COSTO che mancava nel primo modo)
#   - pausa senza ritenzione, nessun offload: al turno dopo si rifa' il prefill di ctx: ctx / P
#   - pausa senza ritenzione, offload gia' configurato: ricarica KV(ctx) a velocita' BW;
#       caso "blocca": la GPU aspetta KV/BW secondi; caso "sovrapposta": costa solo la HBM durante la ricarica
#       (KV x (KV/BW) / HBM_KV / 2, riempimento lineare) - piu' favorevole all'offload.
#   - ritenzione "furba": a ogni pausa si sceglie il minimo tra tenere e non tenere.
# INGRESSI
#   KV per token Llama-3.1-8B: 125.000 byte [T1003 riga 432 + deduzione 16 token x 32 layer, come T1_valore.py]
#   HBM per la KV: 80 GB H100 [T1039] - 16 GB pesi 8B BF16 [deduzione] - 4 GB altro [IPOTESI] = 60 GB
#   prompt di sistema + strumenti ~32.000 token [R7001 riga 328]; turni 20 [R7001 riga 349, "20+ turns"]
#   pausa dello strumento w = 2-30 s [R7001 righe 309 e 326]
#   velocita' di ricarica BW: 4 GB/s (rete lenta 32 Gbps [T1003 par. 7.7]) e 35 GB/s (VAST verso una H100 [T1001 riga 40])
#   velocita' per utente v = 71-176 token/s [T4007 righe 51-53, livelli di interattivita'; altro modello: IPOTESI d'uso]
#   IPOTESI non lette in nessuna fonte: P = 5.000-20.000 token/s di prefill per un 8B su H100; D = 1.000-5.000 token
#   nuovi per turno; O = 300-1.000 token di uscita per turno.
BEGIN {
  KVT = 125000; HBM = 60e9; SYS = 32000; T = 20
  print "== Pausa di pareggio (oltre questa durata tenere la KV in HBM costa piu' che non tenerla) =="
  split("5000 20000", Pv, " "); split("4e9 35e9", Bv, " ")
  for (i = 1; i <= 2; i++) printf "  contro il ricalcolo, P=%5d token/s: pareggio a %5.1f s\n", Pv[i], HBM / (Pv[i] * KVT)
  for (i = 1; i <= 2; i++) printf "  contro la ricarica che blocca la GPU, BW=%2d GB/s: pareggio a %5.1f s\n", Bv[i]/1e9, HBM / Bv[i]
  for (i = 1; i <= 2; i++) printf "  contro la ricarica sovrapposta, BW=%2d GB/s, contesto 100.000 token: pareggio a %5.2f s\n", Bv[i]/1e9, 100000*KVT / (2*Bv[i])
  print "  (pause degli agenti: 2-30 s [R7001 righe 309, 326])"
  print ""
  print "== Quota s di tempo-GPU tolta dalla ritenzione furba (min e max su D, O, v, w per ogni caso) =="
  split("1000 5000", Dv, " "); split("300 1000", Ov, " "); split("71 176", Vv, " "); split("2 10 30", Wv, " ")
  nc = split("ricalcolo,ricalcolo,blocca,blocca,sovrapposta,sovrapposta", Cn, ",")
  split("5000 20000 0 0 0 0", Cp, " "); split("0 0 4e9 35e9 4e9 35e9", Cb, " ")
  for (c = 1; c <= nc; c++) {
    smin = 1; smax = -1
    for (a = 1; a <= 2; a++) for (b = 1; b <= 2; b++) for (e = 1; e <= 2; e++) for (f = 1; f <= 3; f++) {
      D = Dv[a]; O = Ov[b]; v = Vv[e]; w = Wv[f]
      Pn = (Cn[c] == "ricalcolo") ? Cp[c] : 10000      # prefill dei token nuovi; con offload P=10.000 (IPOTESI media)
      base = 0; furba = 0; ctx = SYS
      base += SYS / Pn; furba += SYS / Pn              # primo prefill del prompt di sistema (uguale nei due casi)
      for (t = 1; t <= T; t++) {
        pre = D / Pn                                     # prefill dei token nuovi (uguale nei due casi)
        ctx += D
        dec = ctx * KVT * (O / v) / HBM
        base += pre + dec; furba += pre + dec
        ctx += O
        if (t == T) break
        kv = ctx * KVT
        tieni = kv * w / HBM
        if (Cn[c] == "ricalcolo") alt = ctx / Cp[c]
        else if (Cn[c] == "blocca") alt = kv / Cb[c]
        else alt = kv * (kv / Cb[c]) / HBM / 2
        base += alt
        furba += (tieni < alt ? tieni : alt)
      }
      s = 1 - furba / base
      if (s < smin) smin = s; if (s > smax) smax = s
    }
    lab = (Cn[c] == "ricalcolo") ? sprintf("senza offload, P=%d", Cp[c]) : sprintf("offload gia' configurato (%s), BW=%d GB/s", Cn[c], Cb[c]/1e9)
    printf "  %-48s s = %5.1f%% - %5.1f%%\n", lab, 100*smin, 100*smax
    S[c, 1] = smin; S[c, 2] = smax
  }
  print ""
  print "== Valore per una H100 propria l'anno, con la regola delle GPU proprie (vedi T1_valore.py, sezione R) =="
  print "  caso offload configurato (il caso giusto per la regola severa): righe 3-6 sopra"
  lo = 1; hi = 0
  for (c = 3; c <= 6; c++) { if (S[c,1] < lo) lo = S[c,1]; if (S[c,2] > hi) hi = S[c,2] }
  printf "  s = %.1f%% - %.1f%%\n", 100*lo, 100*hi
  printf "  domanda ferma, solo energia (350-700 W [T5005 riga 376] x 9,52-14,27 c/kWh [T5006]): %4.0f - %4.0f $/anno, a noi %4.0f - %4.0f\n", lo*350*8.76*0.0952, hi*700*8.76*0.1427, lo*350*8.76*0.0952/4, hi*700*8.76*0.1427/4
  printf "  domanda che cresce, capacita' nuova al costo per token della B200 (H100 / 6,3 - H100 / 4,2 [T4007]): %4.0f - %4.0f $/anno, a noi %4.0f - %4.0f\n", lo*8760*1.17/6.3, hi*8760*1.17/4.2, lo*8760*1.17/6.3/4, hi*8760*1.17/4.2/4
  printf "  domanda che cresce e si ricomprano H100 (1,17 $/h [T2021]): %4.0f - %4.0f $/anno, a noi %4.0f - %4.0f\n", lo*8760*1.17, hi*8760*1.17, lo*8760*1.17/4, hi*8760*1.17/4
}
