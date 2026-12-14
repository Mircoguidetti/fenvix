"""W2 - idea D (farmacovigilanza), versione 2. METODO 1.
Cosa vendiamo e a chi: lavorazione dei casi ICSR per aziende farmaceutiche MEDIE.
COSA SI CONTA: ore e valore risparmiati PER CASO (non piu' il totale FAERS: conteneva tutte le aziende, anche le
grandi, quindi era fuori dalla riga "a chi" - rilievo D2). Fonte metodo 1: Capgemini (venditore), "fino a 8 ore"
-> "circa 30 minuti" (W2029 r.88-90). Costo orario 30-60 EUR = IPOTESI.
Quanti casi fanno le aziende medie: NON TROVATO -> mercato delle aziende medie non calcolato."""
prima, dopo = 8.0, 0.5   # "up to" 8 h = MASSIMO dichiarato, non media
for c in (30, 60):
    print(f"Capgemini (max): risparmio fino a {prima-dopo:.1f} h/caso x {c} EUR/h = fino a {(prima-dopo)*c:,.0f} EUR/caso")
