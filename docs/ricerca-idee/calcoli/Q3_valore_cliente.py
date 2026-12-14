#!/usr/bin/env python3
"""Q3 - Valore per cliente dei tre candidati migliori del tema Q3 (finanza, sanita, servizi).

A) Cosa vendiamo e a chi: software che ricalcola ogni commissione delle carte (interchange, scheme fee,
   margine dell'acquirer) e prepara le richieste di correzione/rimborso, a commercianti con 50-1000
   milioni l'anno di incassi con carta in UE, Regno Unito, USA, Australia. Prezzo: pilot fisso, poi quota
   del recuperato e del risparmio.
   Cosa si conta: incasso con carte T x costo medio delle carte f x quota di errori/risparmio e
   x nostra quota q.
   - f USA = 1,57% (Nilson, 2024) [Q3034]. f UE = 0,5% e 1,0%: IPOTESI (non ho letto un dato UE totale).
   - e = 2%, 5%, 10% delle commissioni: IPOTESI. (CMSPI: 1 fattura su 4 con errori sostanziali,
     numero del venditore [Q3006]; Pagos: alcune voci +60-250% l'anno [Q3010].)
   - q = 25% e 50%: IPOTESI (25% e' la quota di Redress nei software [Q3020]; 20-30% AP [Q3001]).
B) Cosa vendiamo e a chi: software che confronta ogni pagamento delle assicurazioni con il contratto e
   trova i sottopagamenti, a ospedali e gruppi ospedalieri USA. Prezzo: quota del recuperato.
   Cosa si conta: ricavo netto dei pazienti NPR x recupero r x quota q.
   - r = 0,25% / 0,5% / 1,25% del NPR (Revecore, numero del venditore) [Q3017].
   - q = 20% e 30%: IPOTESI (contingenza nel settore non letta su pagina, solo su risultati di ricerca).
C) Cosa vendiamo e a chi: software di recupero pagamenti doppi/errati ai fornitori (AP recovery), a
   aziende con spesa fornitori di 1-10 miliardi in piu' paesi. Prezzo: quota del recuperato.
   Cosa si conta: spesa S x recupero 0,1% (apexanalytix) [Q3001] x quota 20-30% [Q3001].
"""

def riga(*c):
    print("  ".join(str(x) for x in c))

print("A) Commissioni carte: quota per noi all'anno (valuta locale)")
for zona, f in (("USA f=1.57%", 0.0157), ("UE f=0.5% (ipotesi)", 0.005), ("UE f=1.0% (ipotesi)", 0.010)):
    for T in (50e6, 200e6, 1000e6):
        fees = T * f
        parti = []
        for e in (0.02, 0.05, 0.10):
            for q in (0.25, 0.50):
                parti.append(f"e{int(e*100)}%q{int(q*100)}%={fees*e*q:,.0f}")
        riga(f"{zona:22s} T={T:>13,.0f} commissioni={fees:>12,.0f}", " ".join(parti))

print("\nA-bis) Contesto (non e' il nostro mercato, solo ordine di grandezza)")
us_fees = 187.20e9  # [Q3034]
for e in (0.01, 0.02):
    print(f"  USA: se il {e:.0%} delle commissioni fosse recuperabile: {us_fees*e:,.0f} $/anno; a noi 25%: {us_fees*e*0.25:,.0f}")
print("  UK: aumento scheme fee = almeno 170 milioni GBP/anno in piu' (PSR) [Q3008]")
print("  Australia: scheme fee nette 1,8 miliardi AUD nel 2023/24 (RBA) [Q3009]")

print("\nB) Sottopagamenti ospedali USA: quota per noi all'anno (USD)")
for npr in (500e6, 2000e6):
    for r in (0.0025, 0.005, 0.0125):
        rec = npr * r
        riga(f"  NPR={npr:>14,.0f} r={r:.2%} recuperato={rec:>12,.0f}",
             f"q20%={rec*0.2:>11,.0f}", f"q30%={rec*0.3:>11,.0f}")

print("\nC) Recupero AP: quota per noi (USD, una tantum sul periodo controllato)")
for S in (1e9, 5e9, 10e9):
    rec = S * 0.001
    riga(f"  spesa={S:>15,.0f} recuperato(0,1%)={rec:>12,.0f}", f"q20%={rec*0.2:>11,.0f}", f"q30%={rec*0.3:>11,.0f}")
print("  Controllo con l'esempio di apexanalytix: 5 mld x 0,1% = 5 mln, fee 25% = 1,25 mln [Q3001]:",
      f"{5e9*0.001:,.0f} {5e9*0.001*0.25:,.0f}")
