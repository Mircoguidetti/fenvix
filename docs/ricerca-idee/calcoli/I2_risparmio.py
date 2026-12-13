#!/usr/bin/env python3
"""I2 - Quanto vale il risparmio di un modello piccolo addestrato al posto di un modello di punta.

Cosa vendiamo e a chi (una riga): a un'azienda che manda un compito ripetitivo (classificare, estrarre,
instradare) a un modello di punta, un modello aperto piccolo addestrato sul suo compito, servito su GPU
pagate dal cliente nel suo account, pagato con una percentuale del risparmio verificato.

Si conta SOLO la bolletta del modello per quel compito (token o ore GPU). Non si conta: lavoro
degli ingegneri del cliente, costo dei dati, latenza, qualita'.

Due metodi indipendenti:
  M1 = aritmetica dei token (prezzi di listino) + ore GPU (prezzi di listino) con capacita' misurata.
  M2 = costo per milione di richieste misurato da Distil Labs [I2004], riscalato ai prezzi di dicembre 2026.

Fonti dei numeri (tutte in docs/ricerca-idee/fonti/):
  E047  prezzi Anthropic dic. 2026: Opus 5.5 4/20 $/M (cache 0,20 nella pagina I2018); Haiku 5.5 0,10/0,50,
        cache read 0,01; Opus 4.6 5/25; Haiku 4.5 1/5.
  I2018 catalogo Inference.net: Opus 5.5 4,00 / 0,20 cached / 20,00; GPT-6 Luna 0,10/0,50.
  I2023 Distil Labs: H100 4,50 $/h, L40S 2,76 $/h, GPU dedicata "above roughly 30% utilization".
  I2027 Together: H100 on-demand 5,49 $/h, riservata 31-90 gg 3,45 $/h; LoRA SFT Qwen3.5 4B 0,34 $/M token.
  I2004 Distil Labs: Qwen3-4B fine-tuned 222 richieste/s su una H100 (Text2SQL); $/1M richieste:
        Opus 4.6 6.241, Haiku 4.5 1.331, fine-tuned 3 (a piena utilizzazione).
  E018  LeanLM: esempio 1.000.000 richieste/giorno, 1.200 token in (1.000 di prefisso fisso), 150 out.
"""

HOURS_MONTH = 730
DAYS_MONTH = 30

# Prezzi $/M token (dic. 2026)
OPUS55 = dict(inp=4.00, cached=0.20, out=20.00)        # E047 / I2018
HAIKU55 = dict(inp=0.10, cached=0.01, out=0.50)        # E047
# GPU $/ora
H100_DISTIL = 4.50   # I2023
H100_TOGETHER_RES = 3.45  # I2027
L40S_DISTIL = 2.76   # I2023
RPS_4B_H100 = 222    # I2004 (misura del venditore, Text2SQL)

# Carico tipo (E018): richieste al giorno variabili, forma fissa
TOK_IN, TOK_PREFIX, TOK_OUT = 1200, 1000, 150


def api_cost_month(req_day, p, cache=True):
    n = req_day * DAYS_MONTH
    if cache:
        inp = n * ((TOK_IN - TOK_PREFIX) * p["inp"] + TOK_PREFIX * p["cached"]) / 1e6
    else:
        inp = n * TOK_IN * p["inp"] / 1e6
    out = n * TOK_OUT * p["out"] / 1e6
    return inp + out


def gpu_cost_month(req_day, price_h, rps_cap=RPS_4B_H100, headroom=0.5, min_gpus=2):
    """GPU dedicate: almeno 2 (ridondanza), ognuna usata al massimo al 50% della capacita' misurata
    (picchi: il carico medio e' meta' del picco)."""
    avg_rps = req_day / 86400
    need = avg_rps / (rps_cap * headroom)
    gpus = max(min_gpus, int(need) + (0 if need == int(need) else 1))
    return gpus * price_h * HOURS_MONTH, gpus


def metodo1(req_day):
    opus = api_cost_month(req_day, OPUS55, cache=True)
    opus_nocache = api_cost_month(req_day, OPUS55, cache=False)
    haiku = api_cost_month(req_day, HAIKU55, cache=True)
    ft_hi, g = gpu_cost_month(req_day, H100_DISTIL)
    ft_lo, _ = gpu_cost_month(req_day, H100_TOGETHER_RES)
    return dict(opus=opus, opus_nocache=opus_nocache, haiku=haiku, ft_hi=ft_hi, ft_lo=ft_lo, gpus=g)


def metodo2(req_day):
    """Costi per 1M richieste misurati da Distil [I2004] sui LORO compiti (non quello di E018),
    riscalati: Opus 4.6 -> 5.5 x0,8 (5/25 -> 4/20); Haiku 4.5 -> 5.5 x0,1 (1/5 -> 0,10/0,50).
    Modello piccolo: 3 $/1M a piena utilizzazione; uso 30% (soglia di Distil [I2023]) => 10 $/1M,
    con un minimo di 2 GPU H100 a 4,50 $/h."""
    m = req_day * DAYS_MONTH / 1e6
    opus = 6241 * 0.8 * m
    haiku = 1331 * 0.1 * m
    ft = max(3 / 0.30 * m, 2 * H100_DISTIL * HOURS_MONTH)
    return dict(opus=opus, haiku=haiku, ft=ft)


def fmt(x):
    return f"{x:>12,.0f}"


if __name__ == "__main__":
    print("Carico: 1.200 token in (1.000 fissi in cache), 150 out per richiesta. Valori in $/mese.\n")
    print("METODO 1 (token di listino + ore GPU)")
    print(f"{'rich/giorno':>12} {'Opus5.5':>12} {'Opus noCache':>12} {'Haiku5.5':>12} {'FT H100 4.5':>12} {'FT H100 3.45':>12} GPU")
    rows1 = {}
    for rd in (10_000, 100_000, 1_000_000, 10_000_000):
        r = metodo1(rd)
        rows1[rd] = r
        print(f"{rd:>12,} {fmt(r['opus'])} {fmt(r['opus_nocache'])} {fmt(r['haiku'])} {fmt(r['ft_hi'])} {fmt(r['ft_lo'])} {r['gpus']}")

    print("\nMETODO 2 (costo per richiesta misurato da Distil, riscalato)")
    print(f"{'rich/giorno':>12} {'Opus5.5':>12} {'Haiku5.5':>12} {'FT':>12}")
    rows2 = {}
    for rd in (10_000, 100_000, 1_000_000, 10_000_000):
        r = metodo2(rd)
        rows2[rd] = r
        print(f"{rd:>12,} {fmt(r['opus'])} {fmt(r['haiku'])} {fmt(r['ft'])}")

    print("\nRISPARMIO e QUOTA NOSTRA (20% del risparmio), $/mese")
    print("Base A = cliente resta su Opus 5.5 (con cache). Base B = il cliente potrebbe passare gratis a Haiku 5.5")
    print("(vale solo se Haiku passa la soglia di qualita': quando NON la passa, la base giusta e' A).")
    print(f"{'rich/giorno':>12} {'risp. vs A':>12} {'20% di A':>12} {'risp. vs B':>12} {'20% di B':>12}   (M1, GPU 4,50 $/h)")
    for rd, r in rows1.items():
        sa = r["opus"] - r["ft_hi"]
        sb = r["haiku"] - r["ft_hi"]
        print(f"{rd:>12,} {fmt(sa)} {fmt(0.2*max(sa,0))} {fmt(sb)} {fmt(0.2*max(sb,0))}")

    print("\nCONTROLLO INCROCIATO M1 vs M2 (Opus 5.5 a 1M richieste/giorno)")
    a, b = rows1[1_000_000]["opus"], rows2[1_000_000]["opus"]
    print(f"M1 {a:,.0f}  M2 {b:,.0f}  rapporto {b/a:.2f} (compiti diversi: stesso ordine di grandezza atteso)")

    # Punto di pareggio contro Haiku 5.5 e contro Opus 5.5 (minimo 2 GPU H100 a 4,50 $/h)
    fixed = 2 * H100_DISTIL * HOURS_MONTH
    per_req_opus = api_cost_month(1, OPUS55) / DAYS_MONTH
    per_req_haiku = api_cost_month(1, HAIKU55) / DAYS_MONTH
    print("\nPAREGGIO (2 GPU H100 fisse = %.0f $/mese)" % fixed)
    print(f"contro Opus 5.5: {fixed / (per_req_opus*DAYS_MONTH):,.0f} richieste/giorno")
    print(f"contro Haiku 5.5: {fixed / (per_req_haiku*DAYS_MONTH):,.0f} richieste/giorno")

    # Costo di addestramento: 20.000 esempi x 1.350 token x 3 epoche, LoRA Qwen3.5 4B a 0,34 $/M (I2027)
    train_tok = 20_000 * 1350 * 3
    print(f"\nAddestramento (20k esempi, 3 epoche, Together LoRA 4B): {train_tok/1e6:.0f} M token = {train_tok/1e6*0.34:,.0f} $")
