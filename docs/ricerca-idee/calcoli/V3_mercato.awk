# V3 - Forbice di mercato, MODO 2 (dall'alto), indipendente dal modo 1 (V3_mercato.py).
# Uso: awk -f V3_mercato.awk /dev/null
#
# COSA VENDIAMO E A CHI: software che riduce la spesa di calcolo dei cluster Kubernetes in cloud,
# pagato con una quota del risparmio verificato, ad aziende che pagano i server dei loro cluster.
#
# COSA SI CONTA: fondo commissioni annuo = spesa cloud totale x quota su Kubernetes
#   x quota della spesa in aziende abbastanza grandi x quota risparmiabile x quota pagata al venditore.
#   Dati DIVERSI dal modo 1: qui non si contano aziende, si parte dalla spesa totale.
#   In piu': controllo con i ricavi attuali dei venditori (quanto si incassa gia' oggi).
#
# IPOTESI E FONTI:
#   Spesa cloud mondiale (AWS, Azure, GCP e simili): "600 G$+" nel 2024 (Sacra, V3015);
#     2026 alto = 600 x 1,24 [ipotesi: crescita Europa 2025 +24% di Synergy V3033 applicata al mondo].
#   Europa: 61 G EUR = 70 G$ nel 2024, +24% nel 2025 (Synergy V3033; include hosted private cloud).
#   Quota su Kubernetes: basso 17,5% = 35% della spesa EC2 di calcolo nei container (Datadog V3002)
#     x 50% calcolo sul conto totale [ipotesi Claude]; alto 27,6% (CNCF FinOps 2023, V3038, media pesata).
#   Quota della spesa in aziende >= 50k $/mese: 85% - 95% [ipotesi Claude: la spesa cloud e'
#     concentrata nei grandi; Flexera: il 76% delle grandi aziende spende > 5 M$/mese, V3017].
#   Quota risparmiabile: 20% - 50% (Flexera 29% V3017; Datadog 83% idle V3002; Cast AI ~50% V3005).
#   Quota al venditore: 15% - 30% (Cast AI 15-20% G3031; Xosphere ~14% V3023 [deduzione];
#     nOps 25% G3028; ProsperOps 30-35% G3055).
#   C: spesa calcolo delle sandbox di agenti su Kubernetes proprio = 0,25 - 1 volte il mercato
#     delle piattaforme pure (~500 M$ di run rate, G2022) [ipotesi Claude: i piu' grandi produttori
#     di sandbox stanno FUORI da Kubernetes, G2]; risparmio 30-50%, quota 25% (memo nicchia-gke-aks).
#   Ricavi dei venditori oggi (M$/anno), tutti numeri incerti:
#     ScaleOps 10-90 ("from a few million dollars in sales to tens of millions", V3008);
#     Cast AI 50-100 (valutazione ~1 G$, V3006, diviso 10-20 volte i ricavi [ipotesi Claude;
#       multipli di riferimento Datadog 11,8x, New Relic 7x in V3015]);
#     Spot (Flexera) 20-50 (venduto a ~100 M$, V3012, a 2-5 volte i ricavi [ipotesi Claude]);
#     altri (Kubecost/IBM, PerfectScale/DoiT, StormForge, Zesty, nOps, Xosphere) 20-80 [ipotesi Claude].

function riga(nome, spesa, k8s, grandi, risp, fee,    base, pool) {
  base = spesa * k8s * grandi
  pool = base * risp * fee
  printf "%-26s spesa cloud=%7.1f G$  K8s=%5.1f%%  grandi=%3.0f%%  spesa K8s utile=%6.1f G$  risparmio=%2.0f%%  quota=%2.0f%%  FONDO=%9.1f M$/anno\n", \
    nome, spesa, k8s*100, grandi*100, base, risp*100, fee*100, pool*1000
  return pool*1000
}

BEGIN {
  print "V3 modo 2 (dall'alto)"
  print "--- scenario basso ---"
  aL = riga("A mondo 2024", 600, 0.175, 0.85, 0.20, 0.15)
  bL = riga("B Europa 2025", 70*1.24, 0.175, 0.85, 0.20, 0.15)
  cL = 0.5*0.25 * 0.30 * 0.25 * 1000
  printf "%-26s spesa sandbox su K8s proprio=%5.3f G$  risparmio=30%%  quota=25%%  FONDO=%9.1f M$/anno\n", "C agenti", 0.5*0.25, cL
  print "--- scenario alto ---"
  aH = riga("A mondo 2026", 600*1.24, 0.276, 0.95, 0.50, 0.30)
  bH = riga("B Europa 2025", 70*1.24, 0.276, 0.95, 0.50, 0.30)
  cH = 0.5*1.0 * 0.50 * 0.25 * 1000
  printf "%-26s spesa sandbox su K8s proprio=%5.3f G$  risparmio=50%%  quota=25%%  FONDO=%9.1f M$/anno\n", "C agenti", 0.5, cH
  print ""
  print "FORBICE (fondo commissioni annuo, tetto teorico, tutti i venditori):"
  printf "  A: %.1f - %.1f M$/anno\n  B: %.1f - %.1f M$/anno\n  C: %.1f - %.1f M$/anno\n", aL, aH, bL, bH, cL, cH
  print ""
  vL = 10 + 50 + 20 + 20; vH = 90 + 100 + 50 + 80
  printf "Ricavi dei venditori oggi (stima): %d - %d M$/anno\n", vL, vH
  printf "Quota del fondo A gia' incassata oggi: %.1f%% - %.1f%%\n", 100*vL/aH, 100*vH/aL
  printf "Quota di B sul totale A (stesse ipotesi): %.1f%%\n", 100*bL/aL
}
