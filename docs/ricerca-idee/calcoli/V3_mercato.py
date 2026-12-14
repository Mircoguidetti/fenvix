#!/usr/bin/env python3
"""V3 - Forbice di mercato, MODO 1 (dal basso: numero di aziende x spesa per azienda).

COSA VENDIAMO E A CHI (riga obbligatoria):
  un software che riduce la spesa di calcolo (CPU, memoria, nodi, spot, GPU) dei cluster
  Kubernetes in cloud, pagato con una quota del risparmio verificato, ad aziende che pagano
  i server dei loro cluster. Ogni numero fuori da questa riga non entra.

COSA SI CONTA:
  "fondo commissioni" annuo = aziende x spesa Kubernetes annua per azienda
                              x quota della spesa che si risparmia davvero
                              x quota del risparmio pagata al venditore.
  E' il soldo che TUTTI i venditori insieme potrebbero incassare se servissero TUTTI i clienti
  possibili (tetto teorico, non quanto incassiamo noi). Le varianti:
  A = tutte le aziende con Kubernetes; B = solo Europa; C = solo agenti/sandbox su Kubernetes proprio.

IPOTESI E FONTI (file in docs/ricerca-idee/fonti/):
  N aziende con Kubernetes: 96.784 (6sense, 2026, V3019) - 189.468 (TheirStack, annunci di
     lavoro, V3021). Dati dei venditori di dati, non verificabili.
  Distribuzione della spesa cloud mensile (CNCF FinOps microsurvey 2023, ~100 risposte, V3038):
     <10k 21%, <50k 26%, <250k 17%, <1M 12%, >1M 22%, nessuna 2%.
  Quota della spesa cloud che va a Kubernetes (stessa fonte V3038): 0-25% 50%, 26-50% 28%,
     51-75% 10%, 76-100% 5%, nessuna 7% -> media pesata con i punti medi = 27,6% [calcolo].
  Punto medio della fascia >1M $/mese: 1,5 M$ (basso) - 3 M$ (alto) [ipotesi Claude].
  Distorsione del campione CNCF (risponde chi e' grande e attento ai costi): le fasce sopra
     50k $/mese pesano d volte quelle del sondaggio; d = 0,10 (basso) - 0,25 (alto)
     [ipotesi Claude: nessuna fonte letta da' la vera distribuzione]. Il caso d = 1 (sondaggio
     preso alla lettera) e' stampato come CONTROLLO: da' una spesa Kubernetes vicina a tutta la
     spesa cloud mondiale, quindi e' impossibile e non entra nella forbice.
  Clienti utili per una quota del risparmio: solo chi spende >= 50k $/mese di cloud
     (sotto, il risparmio non paga un venditore) [ipotesi Claude; ProsperOps chiedeva ~10k $/mese
     di spesa minima, D002].
  Quota risparmiabile della spesa Kubernetes: 20% (basso) - 50% (alto).
     Fonti: Flexera 2026 spreco cloud stimato 29% (V3017); Datadog 83% del costo dei container
     e' "idle" (V3002, dati 2023-24); Cast AI: CPU usata 8%, memoria 20% (V3005), riduzione
     media ~50% della CPU fornita (V3005, numero del venditore).
  Quota del risparmio pagata al venditore: 15% (basso) - 30% (alto).
     Fonti: Cast AI ~15-20% del risparmio (G3031); Xosphere 10% del prezzo on-demand per istanza
     spot gestita (V3023) = circa 14% del risparmio se lo spot costa il 70% in meno [deduzione];
     nOps 25% (G3028, D002); ProsperOps 30-35% secondo un concorrente (G3055); Espresso 40% (D009).
  B (Europa): aziende = 24.629 (TheirStack Europa, V3020) - 35.600 (6sense x quota Europa di
     TheirStack 36,8% fra le aziende con paese, V3020) [calcolo]; spesa per azienda = media
     globale x k, k = 0,33 (spesa cloud Europa ~12% del mondo / aziende Europa 36,8%) - 1,0.
     12%: Synergy, Europa 70 G$ nel 2024 (V3033) su "600 G$+" mondiali 2024 (V3015) [calcolo].
  C (agenti su Kubernetes proprio): aziende = 10 (nomi letti: Mistral, Lovable, LangChain,
     SeaVerse su GKE [T1011, T1005, J5004, G2036]; Brex, Money Forward, Notion con Cursor
     self-hosted [G2021]; Amazon Sandman [K4024]; Together/DeepSWE [K4016]; Kuaishou [K4022])
     - 2% delle aziende A che spendono >= 50k $/mese [ipotesi Claude, nessun dato pubblico].
     Spesa calcolo sandbox per azienda: 0,5 - 2 M$/anno [ipotesi; ordine di grandezza dal memo
     nicchia-gke-aks: RAM sandbox Mistral 0,18-5,2 M$, Lovable 0,12-1,4 M$, calcolo T1].
     Quota risparmiabile 30-50% (RAM ferma liberata, memo e G2); quota a noi 25% (memo).
"""

BANDS = [  # (nome, quota aziende CNCF 2023, punto medio $/mese basso, alto)
    ("<10k", 0.21, 5_000, 5_000),
    ("10-50k", 0.26, 30_000, 30_000),
    ("50-250k", 0.17, 150_000, 150_000),
    ("250k-1M", 0.12, 600_000, 600_000),
    (">1M", 0.22, 1_500_000, 3_000_000),
]
K8S_SHARE = (0.50 * 0.125 + 0.28 * 0.38 + 0.10 * 0.63 + 0.05 * 0.88 + 0.07 * 0.0)

SC = {  # scenario: basso, alto
    "N": (96_784, 189_468),
    "d": (0.10, 0.25),
    "risp": (0.20, 0.50),
    "fee": (0.15, 0.30),
}


def per_company_targets(i, d=None):
    """Ritorna (quota aziende target, spesa K8s annua media di un'azienda target)."""
    d = SC["d"][i] if d is None else d
    weights = []
    for name, p, lo, hi in BANDS:
        big = name not in ("<10k", "10-50k")
        weights.append((name, p * (d if big else 1.0), (lo, hi)[i], big))
    tot = sum(w for _, w, _, _ in weights) + 0.02  # 2% "nessuna spesa cloud"
    share_target = sum(w for _, w, _, big in weights if big) / tot
    spend_target = sum(w * m for _, w, m, big in weights if big) / sum(w for _, w, _, big in weights if big)
    return share_target, spend_target * 12 * K8S_SHARE


def riga(nome, n, spesa, risp, fee):
    tot_spesa = n * spesa
    pool = tot_spesa * risp * fee
    print(f"{nome:<28} aziende={n:>9,.0f}  spesa K8s/azienda/anno={spesa/1e6:7.2f} M$  "
          f"spesa totale={tot_spesa/1e9:8.2f} G$  risparmio={risp:.0%}  quota={fee:.0%}  "
          f"FONDO COMMISSIONI={pool/1e6:9.1f} M$/anno")
    return pool


def main():
    print("V3 modo 1 (dal basso). Quota media della spesa cloud su Kubernetes (CNCF 2023):",
          f"{K8S_SHARE:.3f}")
    out = {}
    for i, sc in enumerate(("basso", "alto")):
        print(f"\n--- scenario {sc} ---")
        share, spend = per_company_targets(i)
        nA = SC["N"][i] * share
        out[("A", sc)] = riga("A tutte (>=50k$/mese cloud)", nA, spend, SC["risp"][i], SC["fee"][i])
        nB = (24_629, 96_784 * 0.368)[i] * share
        kB = (0.33, 1.0)[i]
        out[("B", sc)] = riga("B Europa", nB, spend * kB, SC["risp"][i], SC["fee"][i])
        nC = (10, nA * 0.02)[i]
        spC = (0.5e6, 2e6)[i]
        out[("C", sc)] = riga("C agenti su K8s proprio", nC, spC, (0.30, 0.50)[i], 0.25)
        print(f"  (quota aziende target={share:.1%})")
    print("\nFORBICE (fondo commissioni annuo, tutti i venditori, tetto teorico):")
    for v in "ABC":
        print(f"  {v}: {out[(v,'basso')]/1e6:,.1f} - {out[(v,'alto')]/1e6:,.1f} M$/anno")
    # Controllo di coerenza con il totale mondiale (dato diverso, usato solo come tetto):
    for i, sc in enumerate(("basso", "alto")):
        sh, sp = per_company_targets(i)
        print(f"Controllo {sc}: spesa K8s totale A = {SC['N'][i]*sh*sp/1e9:,.0f} G$/anno"
              " (tetto: 600 G$+ di spesa cloud mondiale 2024, V3015, x 17-28% su Kubernetes)")
    sh, sp = per_company_targets(1, d=1.0)
    print(f"CONTROLLO sondaggio alla lettera (d=1, N alto): {SC['N'][1]*sh*sp/1e9:,.0f} G$/anno"
          " -> impossibile, escluso.")


if __name__ == "__main__":
    main()
