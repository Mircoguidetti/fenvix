#!/usr/bin/env python3
"""T1 - memoria e dati: quanto vale per il cliente e quanto a noi (25% del valore verificato).

Cosa si conta (una riga per idea):
  A) KV cache a livelli su GPU proprie: dollari di ore-GPU risparmiate in un anno per 1 GPU H100,
     se riusare la KV cache toglie una quota s del lavoro GPU (prefill ripetuti).
  B) GPU come cache dei modelli: GPU liberate mettendo N modelli poco usati su meno GPU
     (pesi parcheggiati in RAM), in dollari l'anno.
  C) SAP HANA: euro/dollari l'anno di memoria HANA tolta (archiviazione/estensione su disco).
Fonti dei numeri d'ingresso (ID in docs/ricerca-idee/fonti/):
  prezzo H100 3,00 / 3,38 / 3,90 $/h  [T1039: GCP, Spheron, AWS listino on demand]
  Llama-3.1-8B: pagina vLLM 62,5 KB = 16 token x 1 layer [T1003]; 32 layer [ipotesi: architettura nota, non letta qui]
  HANA TCO 250.000 EUR per TB l'anno [T1022, numero del venditore SNP]
  HANA Enterprise: 1.500.000 $ ~ 1.500-1.600 GB [T1008]; supporto 22%/anno [T1006]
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
for p in (3.00, 3.38, 3.90):
    for s in (0.10, 0.25, 0.50):   # quota di lavoro GPU tolta [ipotesi]
        v = p * ORE_ANNO * s
        print(f"  prezzo {p:.2f} $/h, quota tolta {s:.0%}: valore {v:8.0f} $/GPU/anno, a noi {v*QUOTA_NOSTRA:7.0f}")

print("== B) GPU come cache dei modelli: N modelli, uso medio u, obiettivo di uso 60% ==")
N = 10
for u in (0.05, 0.20, 0.50):       # uso medio per modello [ipotesi; 5% = media Cast AI su cluster cloud, T1030]
    servono = max(1, math.ceil(N * u / 0.60))
    liberate = N - servono
    for p in (3.00, 3.90):
        v = liberate * p * ORE_ANNO
        print(f"  u={u:.0%} p={p:.2f}: GPU {N}->{servono}, liberate {liberate}, valore {v:9.0f} $/anno, a noi {v*QUOTA_NOSTRA:8.0f}")
pesi_gb = 8e9 * 2 / 1e9            # modello 8B in BF16 [deduzione: 2 byte per parametro]
print(f"  RAM per parcheggiare {N} modelli 8B BF16 (sleep livello 1): {N*pesi_gb:.0f} GB")

print("== C) SAP HANA: memoria tolta ==")
for tb in (2, 5):                  # dimensione sistema [esempi SNP: T1022 2 TB, T1025 5 TB]
    for r in (0.10, 0.25, 0.30):   # quota tolta [venditore: 25-30%]
        v = tb * r * 250_000
        print(f"  {tb} TB, tolto {r:.0%}: valore {v:9.0f} EUR/anno (TCO SNP), a noi {v*QUOTA_NOSTRA:8.0f}")
for gb_lic in (1500, 1600):
    per_gb = 1_500_000 / gb_lic
    print(f"  licenza Enterprise: {per_gb:6.0f} $/GB una tantum, supporto {per_gb*0.22:5.0f} $/GB/anno")
