# T3 idea 1, cliente gia' configurato: SECONDO MODO INDIPENDENTE (simulazione evento per evento).
# Il Python usa formule chiuse; qui si generano gli eventi (refresh, caricamenti dei dati, arrivi casuali)
# e si applicano le regole di fatturazione: il warehouse si accende alla prima query, resta acceso fino a
# 60 s dopo l'ultima (AUTO_SUSPEND 60 [T3025]), ogni accensione si paga almeno 60 s [T3027]; result cache:
# un refresh non costa se i dati non sono cambiati dall'ultima esecuzione [T4002]. X-Small = 1 credito/h.
# (giro 2 della revisione, rilievo M3) aggiunti: rho = quota dei refresh su dati invariati servita davvero dal
# result cache (non garantito [T4002]); motore DuckDB al secondo 0,25 $/CU-ora, 1-4 CU [T3025 righe 113-119],
# con il lavoro contato evento per evento (non con la formula).
# Uso: awk -f T3_snowflake_configurato.awk
function chiudi() { if (on) { d = fine - inizio; if (d < 60) d = 60; fatt += d; on = 0 } }
function query(a, durata) {          # query che parte al secondo a e dura 'durata'
  if (on && a > fine) chiudi()
  if (!on) { on = 1; inizio = a; fine = a }
  if (a + durata + 60 > fine) fine = a + durata + 60
  lavoro += durata
}
function interna(L, rho,   g, r, t0, ultimo_calc, ultimo_car) {
  fatt = 0; lavoro = 0; on = 0; lavduck = 0
  for (g = 0; g < 22; g++) {
    t0 = g * 86400
    ultimo_car = t0 - 1                      # i dati sono stati caricati prima dell'inizio della giornata
    ultimo_calc = -1e18
    for (r = 0; r < 8*3600; r += 300) {      # refresh ogni 5 minuti per 8 ore
      # ultimo caricamento avvenuto entro l'istante del refresh (caricamenti ogni L minuti da mezzanotte)
      car = t0 + int(((8*0+0)*3600 + r) / (L*60)) * L*60
      if (L >= 1440) car = t0 - 1
      if (car > ultimo_car) ultimo_car = car
      lavduck += 40                                                 # su DuckDB vanno tutte le query
      if (ultimo_car >= ultimo_calc || (rho < 1 && rnd() >= rho)) { query(t0 + r, 40); ultimo_calc = t0 + r + 1 }   # 10 query x 4 s
    }
  }
  chiudi(); return fatt / 3600
}
function esterna(lam,   a, T) {             # arrivi Poisson, lam query al minuto, 30 giorni, 4 s a query
  fatt = 0; lavoro = 0; on = 0; T = 30*86400; a = 0
  while (1) { a += -log(1 - rnd()) * 60 / lam; if (a > T) break; query(a, 4) }
  chiudi(); if (lavoro > fatt) fatt = lavoro   # se il carico supera 1 warehouse si paga almeno il lavoro
  return fatt / 3600
}
function rnd() { seme = (seme * 16807) % 2147483647; return seme / 2147483647 }
BEGIN {
  seme = 7  # generatore proprio (Park-Miller): srand() di mawk non da risultati ripetibili
  print "SIMULAZIONE (awk) crediti/mese, da confrontare con T3_snowflake_configurato.py"
  split("5 60 1440", Lv, " ")
  for (i = 1; i <= 3; i++) { c = interna(Lv[i], 1.0); printf "  interna, dati ogni %4d min: %7.1f crediti/mese -> %5.0f-%5.0f $/mese; DuckDB VM 132 $/mese\n", Lv[i], c, 2*c, 3*c }
  split("0.2 1 5 20", Ev, " ")
  for (i = 1; i <= 4; i++) { c = esterna(Ev[i]); s1 = (2*c-540)*12; if (s1<0) s1=0; s2=(3*c-540)*12; if (s2<0) s2=0
    printf "  esterna 24/7, %4.1f query/min: %7.1f crediti/mese -> risparmio %6.0f-%6.0f $/anno, a noi %5.0f-%5.0f\n", Ev[i], c, s1, s2, s1/4, s2/4 }
  print "(giro 2) motore DuckDB AL SECONDO (1-4 CU x 0,25 $/CU-ora) e result cache non garantito (rho)"
  split("1.0 0.5 0.0", Rv, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) {
    if (i == 1 && j > 1) continue
    c = interna(Lv[i], Rv[j]); d1 = lavduck/3600*0.25; d4 = 4*d1
    s1 = (2*c - d4)*12; if (s1 < 0) s1 = 0; s2 = (3*c - d1)*12; if (s2 < 0) s2 = 0
    printf "  interna, dati ogni %4d min, rho %.1f: %5.1f crediti/mese, DuckDB %5.2f-%5.2f $/mese -> risparmio %5.0f-%5.0f $/anno, a noi %4.0f-%4.0f\n", Lv[i], Rv[j], c, d1, d4, s1, s2, s1/4, s2/4
  }
  for (i = 1; i <= 4; i++) { c = esterna(Ev[i]); d1 = lavoro/3600*0.25; d4 = 4*d1
    s1 = (2*c - d4)*12; if (s1 < 0) s1 = 0; s2 = (3*c - d1)*12; if (s2 < 0) s2 = 0
    printf "  esterna 24/7, %4.1f query/min: %6.1f crediti/mese, DuckDB %6.2f-%6.2f $/mese -> risparmio %5.0f-%5.0f $/anno, a noi %4.0f-%4.0f\n", Ev[i], c, d1, d4, s1, s2, s1/4, s2/4 }
}
