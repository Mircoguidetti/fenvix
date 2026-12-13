# Revisione CEO del memo ricerca-prodotto-14-12, candidato 1.
# Cosa si conta: ricavo in piu' per host KVM GIA' INSTALLATO se la memoria fredda va su NVMe
# e il provider vende VM in piu' sulla stessa RAM (il "metodo diverso" del memo), contro il
# risparmio una tantum di DRAM non comprata (calcolo J1). Ipotesi dichiarate:
# - host con 512 GB di DRAM fisica (come J1, scenario centrale);
# - quota fredda vendibile 25-35% (Google 32% a 2 min [J1034], Meta 35% a 5 min [A029]);
# - prezzo di vendita: Hetzner CX23 4 GB a 5,99 EUR/mese dal 15/6/2026 [K2005] (fascia bassa;
#   il prezzo include anche vCPU e disco: si usa come tetto del ricavo per GB);
# - la CPU dell'host non e' il collo di bottiglia (NON verificato);
# - nostra quota 25% del ricavo in piu' (come J1).
DRAM = 512
prezzo_vm, gb_vm = 5.99, 4
for fredda in (0.25, 0.30, 0.35):
    # anche le VM nuove hanno la loro quota fredda: RAM logica = DRAM / (1 - fredda)
    gb_extra = DRAM / (1 - fredda) - DRAM
    ricavo = gb_extra * prezzo_vm / gb_vm * 12
    print(f"quota fredda {fredda:.0%}: +{gb_extra:.0f} GB vendibili, ricavo in piu' {ricavo:,.0f} EUR/anno per host, nostra quota 25% {ricavo*0.25:,.0f} EUR/anno")
for host in (100, 1000):
    r = (DRAM/(1-0.30)-DRAM)*prezzo_vm/gb_vm*12
    print(f"{host} host, fredda 30%: ricavo in piu' {r*host:,.0f} EUR/anno, nostra quota {r*host*0.25:,.0f} EUR/anno")
