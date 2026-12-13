"""Q1 - Recupero somme pagate in piu' ai fornitori, azienda media italiana, a partire dalle fatture XML SdI.

Cosa vendiamo e a chi: a un'azienda media italiana (50-249 addetti) un servizio software che legge le fatture
passive XML e prepara le richieste ai fornitori; pagato con una quota (20-30%) di quanto il fornitore restituisce.
Cosa si conta: euro restituiti dai fornitori a UN cliente tipo e quota a noi. Nient'altro.

Fonti (ID in docs/ricerca-idee/fonti/):
- Spesa del cliente tipo: ISTAT 2022, classe 50-249 addetti: 24.796 imprese, fatturato 901.778 M EUR,
  valore aggiunto 178.986 M EUR [Q1037]; costi esterni ~ fatturato - valore aggiunto (approssimazione:
  il VA toglie anche variazioni delle rimanenze e oneri diversi). Mediana: fatturato dell'impresa media mediana
  ~13 M EUR (Cerved, scenario base 2028) [Q1035]; applico lo stesso rapporto costi/fatturato (ipotesi).
- Tassi "trovati" (modo A): LBB Texas 0,1% della spesa nel privato, 0,03-0,05% nel pubblico [Q1011, Q1010];
  Xelix: le ditte recuperano 0,10-0,15% della spesa annua [P2007]; Xelix audit storico 0,25-0,5% (venditore) [P2007].
- Incassato su trovato (modo A): Texas 2020-21: 205.475 su 840.613 $ di richieste valide = 24% [Q1003];
  Missouri: 1,13 su 1,67 M$ = 68% [Q1011].
- Tassi "incassati" osservati da enti pubblici (modo B, dati indipendenti dai venditori):
  Texas 2006-10: 1,08 M$ su 57,6 mld$ analizzati [Q1011]; Texas 2012-14: 121.784 $ su 14,25 mld$ [Q1009];
  Texas 2016-19: 205.475 $ su 54,1 mld$ di spesa ammessa [Q1003, Q1004]; Missouri 1997-2002: 1,13 M$ su 1,75 mld$ [Q1011].
- Quota del valore visibile dall'XML (ipotesi, deduzione): apexanalytix: >meta' dei recuperi nel caso europeo
  vengono dagli estratti conto dei fornitori [Q1048], che non sono nell'XML; cause: doppi pagamenti 18%,
  contratti annullati 14%, prezzi 13%, resi 13%, premi 10% [P2004]. Uso x = 0,3 (basso) e 0,5 (alto).
- Commissione: 22,5% (Texas 2020) [Q1004]; 20-30% (apexanalytix via Sentra) [P2005].
- Anni di storico: 2 (le fatture XML restano nell'area AdE fino al 31/12 del secondo anno dopo la ricezione) [Q1014].
"""
ANNI = 2
FEE = 0.225
istat_imprese, istat_fatt, istat_va = 24796, 901778e6, 178986e6
costi_ratio = (istat_fatt - istat_va) / istat_fatt
S_media = (istat_fatt - istat_va) / istat_imprese
S_mediana = 13e6 * costi_ratio
print(f"rapporto costi esterni/fatturato medie imprese ISTAT 2022: {costi_ratio:.3f}")
print(f"spesa esterna media per impresa media: {S_media/1e6:.1f} M EUR; mediana stimata: {S_mediana/1e6:.1f} M EUR")

print("\n== Modo A: tasso trovato x quota visibile nell'XML x incassato/trovato x commissione ==")
trovati = {"LBB pubblico 0,04%": 0.0004, "LBB privato 0,10%": 0.0010, "ditte (Xelix) 0,125%": 0.00125, "Xelix storico 0,375%": 0.00375}
incasso = {"Texas 24%": 205475/840613, "Missouri 68%": 1.13/1.67}
for nomeS, S in (("mediana", S_mediana), ("media", S_media)):
    for nt, t in trovati.items():
        for x in (0.3, 0.5):
            for ni, c in incasso.items():
                rec = S * ANNI * t * x * c
                print(f"{nomeS:8s} S={S/1e6:5.1f}M  {nt:22s} x={x:.1f} {ni:12s} -> restituito {rec/1e3:7.1f} k  a noi {rec*FEE/1e3:6.2f} k")

print("\n== Modo B: tasso INCASSATO osservato da enti pubblici x quota XML x commissione ==")
oss = {"Texas 2006-10": 1.084944e6/57.650285e9, "Texas 2012-14": 121784/14253079188,
       "Texas 2016-19": 205475/54101749140.76, "Missouri 1997-02": 1.13e6/1.75e9}
for n, t in oss.items():
    print(f"{n:16s} tasso incassato = {t*100:.5f}% della spesa")
for nomeS, S in (("mediana", S_mediana), ("media", S_media)):
    for n, t in oss.items():
        for x in (0.3, 0.5, 1.0):
            rec = S * ANNI * t * x
            print(f"{nomeS:8s} S={S/1e6:5.1f}M  {n:16s} x={x:.1f} -> restituito {rec/1e3:7.2f} k  a noi {rec*FEE/1e3:6.3f} k")

print("\n== Quanti clienti per 1 M EUR/anno a noi (caso migliore del modo A, mediana e media, x=0,5, Missouri 68%, Xelix storico) ==")
for nomeS, S in (("mediana", S_mediana), ("media", S_media)):
    a_noi = S * ANNI * 0.00375 * 0.5 * (1.13/1.67) * FEE
    print(f"{nomeS}: {a_noi/1e3:.1f} k per cliente (2 anni) -> {1e6/a_noi:.0f} clienti per 1 M EUR")

print("\n== Controlli ==")
print(f"Texas 2016-19 richieste valide / spesa: {840613/54101749140.76*100:.5f}%  (la lettera parla di 'failure' 0,05%)")
print(f"Texas 2016-19 trovati lordi / spesa: {4095290.42/54101749140.76*100:.5f}%; contestati dalle agenzie: {2917355.02/4095290.42*100:.1f}%")
print(f"Texas 2006-10: proiezione LBB 0,04% = {23060114/1e6:.2f} M$ contro 1,08 M$ incassati: {1.084944e6/23060114*100:.1f}%")
