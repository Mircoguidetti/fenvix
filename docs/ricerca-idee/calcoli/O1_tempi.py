#!/usr/bin/env python3
"""O1 - tempi del rischio "Red Hat / comunita' lo rendono gratis".
Cosa si conta: (A) durate gia' osservate (fatti, date lette nelle fonti O1xxx e M2/M3);
(B) ritardo tra uscita QEMU e uscita Proxmox che la include; (C) cadenza delle versioni CNV;
(D) scenari [deduzione] per "gratis, accendi e funziona, con regolazione per VM" su Proxmox.
Tutte le date vengono dalle fonti indicate a fianco. Oggi = 2026-12-13."""
from datetime import date

OGGI = date(2026, 12, 13)
def giorni(a, b): return (b - a).days
def mesi(a, b): return round(giorni(a, b) / 30.4375, 1)

print("A) Durate osservate (fatti)")
A = [
 ("RFE-8136/CNV-75356 aperta -> oggi, ancora In Progress (M2072,O1014)", date(2025,9,9), OGGI),
 ("Swap tiers RFC v1 (nov 2025, O1053) -> v12 ancora non unita (O1040)", date(2025,11,9), date(2026,12,2)),
 ("KVM Forum talk Peter Xu -> oggi, nessuna patch ram-tiering su qemu-devel (M3043,O1034)", date(2026,11,12), OGGI),
 ("VIRTSTRAT-440 aperta -> chiusa 'Obsolete' (O1019)", date(2024,9,30), date(2026,2,27)),
 ("VIRTSTRAT-492 swap DP aperta -> chiusa Done (O1006)", date(2025,6,25), date(2026,7,3)),
]
for n,a,b in A: print(f"  {n}: {giorni(a,b)} giorni = {mesi(a,b)} mesi")

print("B) Ritardo QEMU -> Proxmox (O1005 date Proxmox, O1062 tag QEMU, slide M3043 per 10.x non lette qui)")
B = [
 ("QEMU 11.0 (2026-04-21) -> PVE 9.2 (2026-05-21)", date(2026,4,21), date(2026,5,21)),
 ("QEMU 11.1 (2026-08-11) -> PVE 9.3 (2026-11-25)", date(2026,8,11), date(2026,11,25)),
]
rit = []
for n,a,b in B:
    rit.append(giorni(a,b)); print(f"  {n}: {giorni(a,b)} giorni")
print(f"  ritardo min {min(rit)} gg, max {max(rit)} gg")

print("C) Cadenza QEMU e CNV")
q = [date(2026,4,21), date(2026,8,11)]
print(f"  QEMU 11.0 -> 11.1: {giorni(q[0],q[1])} giorni (11.2 in rc4 al 2026-12-10, O1061)")
cnv = [("4.21",date(2026,2,12)),("4.22",date(2026,6,16)),("5.0",date(2026,11,3)),("5.1",date(2027,2,25)),("5.2",date(2027,6,8))]
for (v1,d1),(v2,d2) in zip(cnv,cnv[1:]): print(f"  CNV {v1} -> {v2}: {giorni(d1,d2)} giorni")
passi = [giorni(d1,d2) for (_,d1),(_,d2) in zip(cnv,cnv[1:])]
media = sum(passi)/len(passi); print(f"  media passo CNV: {media:.1f} giorni")
from datetime import timedelta
d53 = cnv[-1][1] + timedelta(days=round(media)); d54 = d53 + timedelta(days=round(media))
print(f"  [deduzione] CNV 5.3 ~ {d53}, CNV 5.4 ~ {d54} (stessa cadenza; date non pubblicate)")

print("D) Scenari [deduzione]: quando un provider medio su Proxmox ha tiering gratis 'accendi e funziona' per VM")
# QEMU 12.0 ~ aprile 2027 (cadenza 3/anno), 12.1 ~ agosto 2027, 12.2 ~ dicembre 2027
qemu = {"12.0": date(2027,4,21), "12.1": date(2027,8,11), "12.2": date(2027,12,15)}
S = [
 ("ottimista: patch in QEMU 12.0 + PVE dopo il ritardo minimo, + integrazione UI subito", qemu["12.0"], min(rit)),
 ("centrale: patch in QEMU 12.1 + ritardo massimo osservato", qemu["12.1"], max(rit)),
 ("lento: patch in QEMU 12.2 + ritardo massimo, + una versione PVE per l'interfaccia (~6 mesi)", qemu["12.2"], max(rit)+182),
]
for n,d,r in S:
    f = d + timedelta(days=r)
    print(f"  {n}: {f} -> finestra da oggi {mesi(OGGI,f)} mesi")
