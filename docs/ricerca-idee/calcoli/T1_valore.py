#!/usr/bin/env python3
"""T1 - memoria e dati: quanto vale per il cliente e quanto a noi (25% del valore verificato).

Cosa si conta (una riga per idea):
  A) KV cache a livelli su GPU proprie: dollari di ore-GPU risparmiate in un anno per 1 GPU H100,
     se riusare la KV cache toglie una quota s del lavoro GPU (prefill ripetuti).
  B) GPU come cache dei modelli: GPU liberate mettendo N modelli poco usati su meno GPU
     (pesi parcheggiati in RAM), in dollari l'anno.
  C) SAP HANA: euro/dollari l'anno di memoria HANA tolta (archiviazione/estensione su disco).
Fonti dei numeri d'ingresso (ID in docs/ricerca-idee/fonti/):
  prezzo H100 3,00 / 3,38 / 3,90 $/h  [T1039: GCP, Spheron, AWS listino on demand] -> solo per chi AFFITTA
  costo di possesso H100 1,17 $/h       [T2021 riga 57, InferenceX "owning hyperscaler", luglio 2026] -> chi ha GPU PROPRIE
  RAM server DDR5 64 GB RDIMM 3.066,99 $ [T4001, CDW, 14/12/2026] = 47,9 $/GB
  Llama-3.1-8B: pagina vLLM 62,5 KB [T1003 riga 432]; "16 token x 1 layer" e 32 layer [deduzione dall'architettura nota, non letti in una pagina]
  HANA TCO 250.000 EUR per TB l'anno [T1022, numero del venditore SNP]
  HANA Enterprise: 1.500.000 $ ~ 1.500-1.600 GB [T1008, articolo JNC del 7/12/2021: prezzi di 5 anni fa]; supporto 22%/anno [T1006]
  HANA Runtime: 15% del valore delle applicazioni SAP, NON dipende dai GB [T1008 righe 33-36]
  archiviazione: 30% il primo anno [T1022, venditore]; 25% del TCO in 5 anni [T1025, venditore]
Le quote s, u, e le dimensioni dei sistemi sono IPOTESI (scritte sotto), non dati.
"""
import math

ORE_ANNO = 8760
QUOTA_NOSTRA = 0.25

print("== A) KV cache: dimensione e valore per 1 GPU ==")
kb_tok_layer = 62.5 / 16          # KB per token per layer [T1003]
layer = 32                        # Llama-3.1-8B [ipotesi]
kb_tok = kb_tok_layer * layer
for ctx in (8_000, 32_000, 128_000):
    gb = kb_tok * ctx / 1e6
    print(f"  contesto {ctx:>7} token -> KV {gb:6.1f} GB (H100 = 80 GB HBM [T1039])")
PREZZI = ((1.17, "GPU propria (possesso) [T2021]"), (3.00, "affitto GCP [T1039]"),
          (3.38, "affitto Spheron [T1039]"), (3.90, "affitto AWS [T1039]"))
for p, nome in PREZZI:
    for s in (0.10, 0.25, 0.50):   # quota di lavoro GPU tolta [ipotesi]
        v = p * ORE_ANNO * s
        print(f"  {nome:32s} {p:.2f} $/h, quota tolta {s:.0%}: valore {v:8.0f} $/GPU/anno, a noi {v*QUOTA_NOSTRA:7.0f}")

print("== B) GPU come cache dei modelli: N modelli, uso medio u, obiettivo di uso 60% ==")
N = 10
pesi_gb = 8e9 * 2 / 1e9            # modello 8B in BF16 [deduzione: 2 byte per parametro]
RAM_USD_GB = 3066.99 / 64          # [T4001]
ram_gb = N * pesi_gb
ram_anno = ram_gb * RAM_USD_GB / 3  # ammortamento 3 anni [ipotesi]
print(f"  RAM per parcheggiare {N} modelli 8B BF16 (sleep livello 1): {ram_gb:.0f} GB = {ram_gb*RAM_USD_GB:.0f} $ una tantum, {ram_anno:.0f} $/anno in 3 anni")
for u in (0.05, 0.20, 0.50):       # uso medio per modello [ipotesi; 5% = media Cast AI su cluster cloud, T1030]
    servono = max(1, math.ceil(N * u / 0.60))
    liberate = N - servono
    for p in (1.17, 3.00, 3.90):
        v = liberate * p * ORE_ANNO - ram_anno
        print(f"  u={u:.0%} p={p:.2f}: GPU {N}->{servono}, liberate {liberate}, valore meno RAM {v:9.0f} $/anno, a noi {v*QUOTA_NOSTRA:8.0f}")

print("== C) SAP HANA: memoria tolta ==")
print("  C0) TCO dichiarato da SNP (venditore, 250.000 EUR/TB l'anno): solo come TETTO, non vale per Runtime")
for tb in (2, 5):                  # dimensione sistema [esempi SNP: T1022 2 TB, T1025 5 TB]
    for r in (0.10, 0.25, 0.30):   # quota tolta [venditore: 25-30%]
        v = tb * r * 250_000
        print(f"  {tb} TB, tolto {r:.0%}: valore {v:9.0f} EUR/anno (TCO SNP), a noi {v*QUOTA_NOSTRA:8.0f}")
print("  C1) cliente RUNTIME: la licenza non cambia [T1008]; resta solo la RAM, e solo se la macchina si rimpicciolisce")
for tb in (2, 5):
    for r in (0.10, 0.30):
        gb = tb * 1000 * r
        for anni in (3, 5):        # ammortamento [ipotesi]
            v = gb * RAM_USD_GB / anni
            print(f"  {tb} TB, tolto {r:.0%} ({gb:.0f} GB), RAM {anni} anni: {v:8.0f} $/anno, a noi {v*QUOTA_NOSTRA:7.0f}")
print("  C2) cliente ENTERPRISE (a GB): supporto 22% sulla licenza dei GB tolti, SE SAP lascia ridurre i GB (non verificato)")
for gb_lic in (1500, 1600):
    per_gb = 1_500_000 / gb_lic
    print(f"  licenza Enterprise: {per_gb:6.0f} $/GB una tantum, supporto {per_gb*0.22:5.0f} $/GB/anno")
for tb in (2, 5):
    for r in (0.10, 0.30):
        gb = tb * 1000 * r
        lo, hi = gb * 1_500_000 / 1600 * 0.22, gb * 1_500_000 / 1500 * 0.22
        print(f"  {tb} TB, tolto {r:.0%} ({gb:.0f} GB): supporto evitato {lo:8.0f}-{hi:8.0f} $/anno, a noi {lo*QUOTA_NOSTRA:7.0f}-{hi*QUOTA_NOSTRA:7.0f}")

print("== R) REGOLA UNICA per le GPU PROPRIE liberate (giro 2 della revisione, rilievo M1; la stessa regola e' in T2_calcoli.py) ==")
print("  Una GPU propria gia' pagata che si libera vale:")
print("   (i)  domanda FERMA: 0 di capacita'. Al massimo l'energia, e solo se la GPU si spegne davvero:")
print("        350-700 W [T5005 riga 376: H100 PCIe 350-400 W, SXM fino a 700 W] x 8760 h x 9,52-14,27 c/kWh")
print("        [T5006: media USA settembre 2026, industria-commercio]; solo la scheda, senza server e raffreddamento.")
print("   (ii) domanda che CRESCE: il costo evitato della capacita' NUOVA, al prezzo di quella che si comprerebbe davvero:")
print("        - lavoro a token (T1-A, T2-A): B200, costo per token 4,2-6,3 volte piu' basso dell'H100 [T4007 righe 51-52,")
print("          un solo modello grande, Qwen 3.5 397B]: un'ora-H100 liberata vale 1,17/6,3 - 1,17/4,2 $;")
print("        - posti per modelli (T1-B: serve memoria per un modello, non token): la scheda nuova piu' economica nelle")
print("          fonti, RTX PRO 6000 0,68 $/h di possesso [T2020 riga 57], fino a ricomprare una H100 1,17 $/h [T2021].")
print("          (Una B200, 1,73 $/h [T2020 riga 54], per un modello 8B non e' un acquisto credibile: non la uso.)")
print("        Tutti costi di possesso da grande compratore [T4007 riga 45]: un piccolo paga di piu'.")
print("  (giro 3, rilievo M2) Le righe 'domanda che cresce' qui sotto sono un TETTO: suppongono che la crescita assorba")
print("  TUTTA la capacita' liberata (crescita >= s in T1-A, 70-90% in T1-B). Con la regola min(g, k) di T2-A e g = 20%")
print("  i numeri sono in T1_T2_regola_unica.py (.out) e .awk (_awk.out).")
E_LO = 350 * ORE_ANNO / 1000 * 0.0952
E_HI = 700 * ORE_ANNO / 1000 * 0.1427
ORA_B200 = (1.17 / 6.3, 1.17 / 4.2)
print(f"  energia per GPU spenta: {E_LO:.0f}-{E_HI:.0f} $/anno; ora-H100 al costo per token B200: {ORA_B200[0]:.3f}-{ORA_B200[1]:.3f} $/h")
print("  T1-A (quota s del tempo-GPU tolta, 10-50% IPOTESI come sezione A):")
for s in (0.10, 0.50):
    e = (s * E_LO, s * E_HI)
    b = (s * ORE_ANNO * ORA_B200[0], s * ORE_ANNO * ORA_B200[1])
    print(f"    s={s:.0%}: domanda ferma {e[0]:4.0f}-{e[1]:4.0f} $/anno (a noi {e[0]*QUOTA_NOSTRA:3.0f}-{e[1]*QUOTA_NOSTRA:3.0f});"
          f" domanda che cresce, B200 {b[0]:5.0f}-{b[1]:5.0f} (a noi {b[0]*QUOTA_NOSTRA:4.0f}-{b[1]*QUOTA_NOSTRA:4.0f});"
          f" se si ricomprano H100 {s*ORE_ANNO*1.17:5.0f} (a noi {s*ORE_ANNO*1.17*QUOTA_NOSTRA:4.0f})")
print("  T1-B (10 modelli 8B; GPU liberate dalla formula / dalla simulazione T1_indipendente.awk; RAM in piu' 2.556 $/anno):")
for u, lib_f, lib_s in ((0.05, 9, 7), (0.20, 6, 5), (0.50, 1, 1)):
    for nome, lib in (("formula", lib_f), ("simulazione", lib_s)):
        fermo = (lib * E_LO - ram_anno, lib * E_HI - ram_anno)
        nuova = (lib * 0.68 * ORE_ANNO - ram_anno, lib * 1.17 * ORE_ANNO - ram_anno)
        print(f"    u={u:.0%} {nome:11s} liberate {lib}: domanda ferma {fermo[0]:7.0f} - {fermo[1]:7.0f} $/anno;"
              f" domanda che cresce {nuova[0]:7.0f} (RTX PRO 6000) - {nuova[1]:7.0f} (H100), a noi {nuova[0]*QUOTA_NOSTRA:6.0f} - {nuova[1]*QUOTA_NOSTRA:6.0f}")
