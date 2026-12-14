# T1 - SECONDO METODO (awk, simulazione). Uso: awk -f T1_indipendente.awk
# (giro 2 della revisione, rilievo M4) Parte B: indipendente. Parte A: NON e' una stima indipendente ma un TETTO,
# perche' la KV tenuta in HBM durante la pausa non costa nulla qui. Il secondo modo indipendente per A e'
# T1_ritenzione.awk.
# Non riscrive le formule di T1_valore.py: ricava le grandezze chiave simulando.
# A) KV cache e agenti: invece di SUPPORRE la quota s di lavoro GPU tolta (10-50% in T1_valore.py),
#    la ricava simulando sessioni di agenti turno per turno.
#    Ogni turno aggiunge D token di ingresso e produce O token di uscita. Durante la pausa per lo
#    strumento il motore butta la KV con probabilita' e (senza ritenzione). Al turno dopo:
#    - senza ritenzione: con prob. e si rifa' il prefill di tutto il contesto (costo phi per token:
#      phi=1 ricalcolo, phi=0.2 ricarica dalla CPU se l'offload e' gia' configurato);
#    - con ritenzione (cuneo Continuum [T1031]): solo i D token nuovi.
#    Tempo GPU = token di prefill + R * token di uscita (un token di uscita costa R volte uno di prefill).
#    TUTTI i parametri sono IPOTESI dichiarate (nessuna fonte letta li da').
# B) GPU come cache dei modelli: invece di ceil(N*u/0.60) (formula), simula minuto per minuto N modelli
#    che si accendono a raffiche (catena di Markov con uso medio u e raffiche lunghe in media 10 minuti),
#    e conta le GPU che servono per coprire il 99% dei minuti (1 GPU per modello attivo).
function rnd() { seme = (seme * 16807) % 2147483647; return seme / 2147483647 }
BEGIN {
  seme = 42  # generatore proprio (Park-Miller): srand() di mawk non da risultati ripetibili
  H = 8760; RAMANNO = 160 * (3066.99/64) / 3     # RAM per 10 modelli 8B, 3 anni [T4001]
  print "== A (simulazione sessioni di agenti) =="
  print "  turni D(token) e  phi  R | s=quota tempo GPU tolta | valore $/GPU/anno a 1,17 e 3,90 $/h"
  split("10 30", Tv, " "); split("2000 5000", Dv, " "); split("0.3 0.8", Ev, " ")
  split("1 0.2", Pv, " "); split("10 30", Rv, " ")
  O = 300; NS = 2000
  for (a=1;a<=2;a++) for (b=1;b<=2;b++) for (c=1;c<=2;c++) for (d=1;d<=2;d++) for (f=1;f<=2;f++) {
    T=Tv[a]; D=Dv[b]; e=Ev[c]; phi=Pv[d]; R=Rv[f]; senza=0; con=0
    for (s=1;s<=NS;s++) {
      ctx = 0
      for (t=1;t<=T;t++) {
        if (t>1 && rnd()<e) senza += phi*ctx + D; else senza += D
        con += D
        senza += R*O; con += R*O
        ctx += D + O
      }
    }
    q = 1 - con/senza
    printf "  %3d %5d %.1f %.1f %2d | s=%5.1f%% | %7.0f - %7.0f\n", T, D, e, phi, R, 100*q, q*1.17*H, q*3.90*H
  }
  print "== B (simulazione minuto per minuto, 10 modelli, 30 giorni) =="
  N = 10; MIN = 30*24*60; L = 10                   # raffica media 10 minuti [ipotesi]
  split("0.05 0.20 0.50", Uv, " ")
  for (i=1;i<=3;i++) {
    u = Uv[i]; poff = 1/L; pon = u/(1-u)/L        # probabilita' di spegnersi / accendersi ogni minuto
    for (m=1;m<=N;m++) st[m] = (rnd()<u)
    delete cnt
    for (k=1;k<=MIN;k++) {
      att = 0
      for (m=1;m<=N;m++) { if (st[m]) { if (rnd()<poff) st[m]=0 } else { if (rnd()<pon) st[m]=1 }; att += st[m] }
      cnt[att]++
    }
    cum = 0; need = 0
    for (x=0;x<=N;x++) { cum += cnt[x]; if (cum >= 0.99*MIN) { need = x; break } }
    if (need < 1) need = 1
    v1 = (N-need)*1.17*H - RAMANNO; v2 = (N-need)*3.90*H - RAMANNO
    printf "  u=%.2f: GPU che servono (99%% dei minuti) %d su %d -> valore meno RAM %7.0f (1,17 $/h) - %7.0f (3,90 $/h), a noi 25%%: %6.0f - %6.0f\n", u, need, N, v1, v2, v1/4, v2/4
  }
}
