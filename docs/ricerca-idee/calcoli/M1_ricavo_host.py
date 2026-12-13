# M1 - Ricavo in piu' per host KVM se la memoria fredda va su NVMe e si vendono VM intere in piu'.
# METODO A (Python): VM intere del piano piu' piccolo, prezzo di listino 2026 letto per intero.
# Cosa si conta: ricavo annuo lordo delle VM in piu' su un host gia' installato; meno il costo
#   dell'NVMe in piu' (disco delle VM nuove + livello di swap), ammortizzato su 5 anni; nostra quota 25%.
# Ipotesi (dichiarate, non verificate):
#   - host con 512 GB di DRAM (come R1/J1); quota fredda 25/30/35% [J1034, A029];
#   - anche le VM nuove hanno la stessa quota fredda: RAM logica = DRAM/(1-f);
#   - tutte le VM in piu' vendute (nessun posto vuoto) -> e' un TETTO;
#   - cambio 1 EUR = 7.09/5.99 USD (Better Stack, K2005);
#   - NVMe 22.600 $ per 30 TB [J1035]; RAID1/10 -> x2; ammortamento 5 anni.
EUR_USD = 7.09 / 5.99
NVME_USD_GB = 22600 / 30000
DRAM, ANNI_AMM, QUOTA = 512, 5, 0.25
# nome, GB RAM, prezzo mese, valuta, GB disco, vCPU, fonte
piani = [
    ("Hetzner CX23 (non ordinabile sul sito)", 4, 5.99, "EUR", 40, 2, "M1013"),
    ("Hetzner CPX22 NBG", 4, 19.99, "EUR", 80, 2, "M1012"),
    ("netcup VPS 500 G12.5 (12 mesi)", 4, 8.26, "EUR", 64, 2, "M1006"),
    ("IONOS VPS M+ (IT, IVA escl.)", 4, 12.00, "EUR", 120, 2, "M1044"),
    ("Contabo Cloud VPS 10 (feb 2026)", 8, 4.50, "EUR", 75, 4, "M1037"),
    ("Aruba Cloud VPS OpenStack O2A4", 4, 6.29, "EUR", 40, 2, "M1055"),
    ("OVH VPS-1 2027", 4, 4.54, "USD", 40, 2, "M1002"),
    ("Hostinger KVM 1 (rinnovo)", 4, 11.99, "USD", 50, 1, "M1010"),
    ("DigitalOcean Basic 4 GB", 4, 24.00, "USD", 80, 2, "M1007"),
    ("Vultr HP AMD 4 GB (mar 2026)", 4, 24.00, "USD", 100, 2, "M1018"),
    ("Linode 8 GB", 8, 48.00, "USD", 160, 4, "M1040"),
]
print("host 512 GB DRAM; quota 25%%; NVMe %.3f $/GB; 1 EUR = %.4f $" % (NVME_USD_GB, EUR_USD))
for f in (0.25, 0.30, 0.35):
    extra_gb = DRAM / (1 - f) - DRAM
    cold_gb = DRAM / (1 - f) * f
    print(f"\n== quota fredda {f:.0%}: +{extra_gb:.0f} GB vendibili, pagine fredde su NVMe {cold_gb:.0f} GB")
    for nome, gb, p, val, disco, vcpu, fonte in piani:
        p_eur = p if val == "EUR" else p / EUR_USD
        n = int(extra_gb // gb)
        ricavo = n * p_eur * 12
        nvme_gb = (n * disco + cold_gb) * 2
        costo = nvme_gb * NVME_USD_GB / EUR_USD / ANNI_AMM
        netto = ricavo - costo
        vcpu_prima = DRAM / gb * vcpu
        vcpu_dopo = vcpu_prima + n * vcpu
        print(f"{nome:40s} [{fonte}] VM+{n:3d} ricavo {ricavo:8,.0f} EUR/a  NVMe {costo:6,.0f} EUR/a  netto {netto:8,.0f}  nostra quota {netto*QUOTA:7,.0f}  vCPU su 192 thread: {vcpu_prima/192:.2f}->{vcpu_dopo/192:.2f}")

# Scenario prudente: +26% di VM come Coach di Azure (M1042), cioe' 0,26 x 512 GB in piu'.
extra_gb = 0.26 * DRAM
print(f"\n== scenario Coach (+26% VM): +{extra_gb:.0f} GB")
for nome, gb, p, val, disco, vcpu, fonte in piani:
    p_eur = p if val == "EUR" else p / EUR_USD
    n = int(extra_gb // gb)
    print(f"{nome:40s} VM+{n:3d} ricavo {n*p_eur*12:8,.0f} EUR/a lordo")

# Quanti mesi di affitto ripagano 1 GB di DRAM comprato oggi a ~47 EUR/GB (Hostinger, 64 GB a oltre 3.000 EUR [K2062]).
DRAM_EUR_GB = 3000 / 64
print(f"\n== mesi di affitto per ripagare 1 GB di DRAM a {DRAM_EUR_GB:.1f} EUR/GB (solo RAM, senza CPU/disco)")
for nome, gb, p, val, disco, vcpu, fonte in piani:
    p_eur = p if val == "EUR" else p / EUR_USD
    print(f"{nome:40s} {p_eur/gb:5.2f} EUR/GB-mese -> {DRAM_EUR_GB/(p_eur/gb):5.1f} mesi")
