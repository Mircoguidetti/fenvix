"""W2 - idea B (pratiche edilizie). Cosa vendiamo e a chi: pre-istruttoria agentica delle pratiche
edilizie (completezza + conformita alle regole scritte) per progettisti/sviluppatori e per gli uffici tecnici
comunali; firmano il progettista (asseverazione, art.20 c.1 DPR 380) e il dirigente comunale (c.6).
Cosa si conta:
(1) effetto misurato del pre-controllo AI dove esiste (Honolulu/CivCheck, W2006): cicli e giorni;
(2) mole dei condoni pendenti in Italia (W2021) contro le scadenze proposte: quante persone servono a mano.
Le ORE per pratica di condono sono un'IPOTESI (nessuna fonte letta le misura).
"""
# --- dati letti ---
cicli_prima, cicli_dopo = 3.4, 1.4        # W2006 Honolulu
giorni_prima, giorni_dopo = 73, 32.5      # W2006 Honolulu
correz_con, correz_senza = 7.7, 23.5      # W2006
denver_contratto, denver_anni = 4.6e6, 5  # W2006, USD
greenlite_giorni, industria_giorni = 45, 90   # W2028 (numeri del venditore)
condoni = {"Sogeea 2019": 4.2e6, "stima recente": 3.0e6}   # W2021
mesi_semplici = 6                          # W2021: riattivazione entro 30/4/2027, decisione entro 31/10/2027
torre_greco = 10000                        # W2021, pratiche inevase
# --- ipotesi ---
ore_pratica = (2, 8)
ore_anno = 1600

print(f"Honolulu: cicli -{(1-cicli_dopo/cicli_prima)*100:.0f}%, giorni -{(1-giorni_dopo/giorni_prima)*100:.0f}%, "
      f"correzioni -{(1-correz_con/correz_senza)*100:.0f}%")
print(f"Denver: {denver_contratto/denver_anni/1e3:.0f} mila USD/anno per una citta")
print(f"GreenLite (venditore): -{(1-greenlite_giorni/industria_giorni)*100:.0f}% giorni")
for k, n in condoni.items():
    for h in ore_pratica:
        fte_anno = n*h/ore_anno
        fte_6m = fte_anno*12/mesi_semplici
        print(f"Condoni {k}: {n/1e6:.1f} M pratiche x {h} h = {fte_anno:,.0f} anni-persona; "
              f"per chiudere in {mesi_semplici} mesi servono {fte_6m:,.0f} persone a tempo pieno")
for h in ore_pratica:
    print(f"Torre del Greco: {torre_greco} x {h} h in {mesi_semplici} mesi = {torre_greco*h/(ore_anno*mesi_semplici/12):.0f} persone")
