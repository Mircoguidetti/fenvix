# Giro Y: valore annuo per cliente (cosa si conta: quanto incasserebbe il venditore da UN cliente tipo).
# Correzione giro 1 del revisore: per A dentro GitHub non c'è un valore provato DELL'ANGOLO (GHES, rete isolata,
# non AWS); si usano tre riferimenti vicini, ognuno con il suo limite:
#  - 549 $/anno: ricavo medio di licenza RunsOn (Y3_calcoli.out §6) - clienti solo AWS, fuori dall'angolo;
#  - 2.340 $/anno: 30% del risparmio di un team (caso Thoughtworks, Y3_calcoli.out §5) - stesso modello di B;
#  - 4.200 $/anno: livello Enterprise RunsOn, "3,600€ / $4,200 per year" [Y3013 r.78] (correzione giro 2).
# A-GitLab: 5.000-10.000 $/anno, ricavo medio Blacksmith (Y1_calcoli.out §4), diviso per TUTTI gli utenti (anche
# gratuiti): non provato per GitLab.
# B-Proxmox: 50 host x 150-495 $/host/anno (Y2_valore_mercato.out), 25% del risparmio sugli host [ipotesi 10-33%].
EUR_USD = 1.0820
a_github = {"RunsOn medio": 549, "modello risparmio": 2340, "RunsOn Enterprise": 4200}
b_lo, b_hi = 50*150, 50*495
print("A GitLab (ospitato)       5,000 - 10,000 $/anno")
for k, v in a_github.items():
    print(f"A GitHub {k:20s} {v:>6,} $/anno  -> B/A = {b_lo/v:.1f} - {b_hi/v:.1f} volte")
print(f"B Proxmox, 50 host        {b_lo:,} - {b_hi:,} $/anno")
# correzione giro 4: anche il cluster da 20 host (Y2_valore_mercato.out §F)
b20_lo, b20_hi = 20*150, 20*495
print(f"B Proxmox, 20 host        {b20_lo:,} - {b20_hi:,} $/anno")
for k, v in a_github.items():
    print(f"  20 host vs A GitHub {k:20s} B/A = {b20_lo/v:.2f} - {b20_hi/v:.2f} volte")
lo = b_lo/max(a_github.values()); hi = b_hi/min(a_github.values())
print(f"B/A GitHub, intervallo intero: {lo:.1f} - {hi:.1f} volte")
print("clienti per 1 M$/anno: A GitHub %d-%d, B %d-%d" % (round(1e6/max(a_github.values())), round(1e6/min(a_github.values())), round(1e6/b_hi), round(1e6/b_lo)))
