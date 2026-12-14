# W2 idea A - METODO 2 (indipendente dal metodo 1: altra serie di dati, stessa grandezza).
# Conta le valutazioni nuove dai CERTIFICATI rilasciati per la PRIMA volta (W2005 r.474-511):
# QMS (allegato IX cap. I / XI A) + prodotto (allegato IX cap. II, X, XI B). Ogni certificato nuovo richiede
# almeno una valutazione del fascicolo (per QMS a campione): e' un minimo.
# Lettura: QMS S#7=2.690 S#13=4.301 S#18=7.069; prodotto S#7=1.487 S#13=2.494 S#18=3.493.
BEGIN {
  q7=2690; q13=4301; q18=7069; p7=1487; p13=2494; p18=3493
  lo=7140; hi=45600
  c24 = (q13-q7) + (p13-p7)
  c25 = ((q18-q13) + (p18-p13)) * 12 / 10
  printf "METODO 2 - certificati nuovi (QMS + prodotto)\n"
  printf "  2024: %d (QMS %d + prodotto %d)\n", c24, q13-q7, p13-p7
  printf "  2025 annualizzato: %.0f (QMS %.0f + prodotto %.0f)\n", c25, (q18-q13)*1.2, (p18-p13)*1.2
  printf "  2024: spesa valutazione fascicolo = %.1f - %.1f M EUR/anno\n", c24*lo/1e6, c24*hi/1e6
  printf "  2025: spesa valutazione fascicolo = %.1f - %.1f M EUR/anno\n", c25*lo/1e6, c25*hi/1e6
  printf "  2025: pre-verifica a 4.900 EUR = %.1f M; a 23.000 EUR = %.1f M EUR/anno\n", c25*4900/1e6, c25*23000/1e6
  # confronto con il metodo 1 (valori copiati dall'uscita di W2_mdr_v2.py)
  m1_24=8462; m1_25=4839.6
  printf "Confronto 2024: metodo1/metodo2 = %.2f  (domande includono modifiche e pratiche ancora aperte)\n", m1_24/c24
  printf "Confronto 2025: metodo1/metodo2 = %.2f\n", m1_25/c25
}
