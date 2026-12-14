#!/usr/bin/env python3
"""X2 - chi paga e quanto (metodo 1: Python).
Cosa vendiamo e a chi (una riga per idea; ogni numero fuori da questa riga non si conta):
 A) software di controllo certificato per "connessione flessibile" a depositi di camion/bus elettrici e
    stazioni di ricarica (USA, California) che aspettano un potenziamento della rete: chi paga = la flotta / il gestore.
 B) software di sovra-allocazione sicura della potenza in colocation: chi paga = il gestore della colocation.
 C) software di allocazione del tempo di sala operatoria: chi paga = l'ospedale.
 D) software che usa le celle frigo come batteria termica: chi paga = il gestore del magazzino frigo.
Dati presi dalle fonti (ID tra parentesi); ipotesi segnate con IPOTESI (non verificate).
"""
# --- A: connessione flessibile depositi ---
pepsi_usd, pepsi_mesi, pepsi_camion = 1_000_000, 18, 20          # X2011, X2012
usd_camion_mese = pepsi_usd / pepsi_mesi / pepsi_camion
mesi_prima_sce = 20                                               # X2034 media 20 mesi
camion_sito = 20                                                  # IPOTESI = caso PepsiCo
valore_sito = usd_camion_mese * camion_sito * mesi_prima_sce
quota = 0.10                                                      # IPOTESI: 10% del risparmio verificato
pilot = 25_000                                                    # IPOTESI: pilot a prezzo fisso
siti_anno_ca = (9 + 9) / 2                                        # X2033 (PG&E 9 siti), X2034 (SCE 9 in 2 anni)
ricavo_sito = pilot + quota * valore_sito
print(f"A usd/camion/mese={usd_camion_mese:.0f} valore_sito={valore_sito:.0f} ricavo_sito={ricavo_sito:.0f} "
      f"ricavo_anno_CA_oggi={ricavo_sito*siti_anno_ca:.0f}")
# --- B: colocation, potenza bloccata ---
quota_non_usata = 0.40                                            # X2035 (<60% usato)
prezzo_kw_mese_lo, prezzo_kw_mese_hi = 150, 210                   # X2041 Q2 2026 wholesale
mw = 1.0
rivendibile = 0.25                                                # IPOTESI: si rivende 1/4 della potenza non usata
kw_liberi = mw * 1000 * quota_non_usata * rivendibile
print(f"B kW_liberi_per_MW={kw_liberi:.0f} usd_anno_per_MW={kw_liberi*prezzo_kw_mese_lo*12:.0f}-{kw_liberi*prezzo_kw_mese_hi*12:.0f}")
nova_mw_non_usati = 800                                           # X2035 (2000 assegnati, 1200 usati)
print(f"B NoVA teorico usd_anno={nova_mw_non_usati*1000*prezzo_kw_mese_lo*12:.0f}")
# --- C: sala operatoria ---
usd_min = 36.5                                                    # X2024 (36-37 $/min, California FY2014)
min_anno_sala = 8 * 60 * 250                                      # IPOTESI: 8 ore x 250 giorni
sale = 20                                                         # IPOTESI: ospedale con 20 sale
guadagno_utilizzo = 0.05                                          # IPOTESI (X2005 dice "fino a 15-20%" di accesso, venditore)
valore_c = usd_min * min_anno_sala * sale * guadagno_utilizzo
print(f"C valore_anno_costo_minuti={valore_c:.0f}")
# --- D: magazzino frigo ---
bolletta = 1_000_000                                              # X2006 ("oltre 1 milione", venditore)
risparmio = 0.10                                                  # IPOTESI prudente (X2008 dice 38% in un pilot, venditore)
quota_d = 0.25                                                    # IPOTESI
print(f"D risparmio_anno={bolletta*risparmio:.0f} ricavo_anno={bolletta*risparmio*quota_d:.0f}")
