#!/usr/bin/env python3
"""J2 - Quanto vale spostare il freddo di un magazzino frigorifero italiano sulle ore che costano meno.

Cosa vendiamo e a chi (una riga): software che sposta il consumo dei compressori di un magazzino a
temperatura negativa (surgelati) sulle ore a prezzo basso, venduto agli operatori italiani del freddo.
Si conta SOLO l'energia dei compressori di magazzini frigoriferi; niente trasporto, niente supermercati.

Dati (tutti salvati accanto a questo file, in J2_dati/):
- prezzi day-ahead zona NORD Italia 2025 e 2026 (fino al 12/12/2026), da api.energy-charts.info
  (licenza CC BY 4.0, fonte dichiarata Bundesnetzagentur/SMARD; dati orari, poi quartorari da ott-2025:
  qui riportati a media oraria). La zona Nord e' una approssimazione del PUN (media 2025 Nord 115,6
  contro PUN 115,9 del tema C).
Parametri (fonte accanto):
- consumo annuo magazzino surgelati: regressione ICE-E kWh = 374.93 * V^0.8173 [J2018, fig. 8]
- quota compressori/refrigerazione sul totale: 60-70% [J2018, "60-70% of the electrical energy"]
- potenza spostabile: 30% dei compressori [C013: +26% in precooling, -30% dopo]
- durata accumulo: 5 ore a piena variazione [C031: "several hundred kilowatts ... up to five hours"];
  sensibilita' 3 e 10 ore [C014: compressori fermi "five to 10 hours"]
- perdita per sovra-raffreddamento: 5% dell'energia spostata (ICE-E: 2-3% per grado di setpoint
  piu' basso, J2018; EPRI dice "round-trip efficiency is high", C013); sensibilita' 0% e 10%
- tariffa MT oltre 500 kW (e-distribuzione MTA3 2026): 28,3493 EUR/kW/anno sulla potenza massima
  prelevata in ciascun mese [J2020]

Due metodi indipendenti per il valore dello spostamento:
- A: per ogni giorno abbina le H ore piu' care con le H ore piu' economiche: UN solo ciclo al giorno,
     senza rispettare l'ordine nel tempo (con H grande sovrastima, con H piccolo sottostima perche'
     l'Italia ha due picchi al giorno, mattina e sera, e un minimo solare a meta' giornata).
- B: programmazione dinamica cronologica con un "serbatoio di freddo" che parte e finisce vuoto
     ogni giorno (prima si raffredda, poi si risparmia); permette piu' cicli al giorno.
Contratti: (1) prezzo orario indicizzato al PUN; (2) prezzo per fasce F1/F2/F3 = media mensile per
fascia (come Enel Flex Impresa, J2003, e Axpo Business Dinamico, J2008); (3) prezzo fisso -> 0.
"""
import datetime as dt
import json
import pathlib
import zoneinfo

QUI = pathlib.Path(__file__).resolve().parent
ROMA = zoneinfo.ZoneInfo("Europe/Rome")

FESTE = {(1, 1), (1, 6), (4, 25), (5, 1), (6, 2), (8, 15), (11, 1), (12, 8), (12, 25), (12, 26)}
PASQUETTA = {2025: (4, 21), 2026: (4, 6)}


def carica(anno):
    d = json.loads((QUI / "J2_dati" / f"itn{anno}.json").read_text())
    somme = {}
    for t, p in zip(d["unix_seconds"], d["price"]):
        if p is None:
            continue
        loc = dt.datetime.fromtimestamp(t, ROMA)
        k = (loc.date(), loc.hour)
        s = somme.setdefault(k, [0.0, 0])
        s[0] += p
        s[1] += 1
    ore = {k: v[0] / v[1] for k, v in somme.items() if k[0].year == anno}
    giorni = {}
    for (g, h), p in sorted(ore.items()):
        giorni.setdefault(g, {})[h] = p
    # tieni solo giorni con 23-25 ore (cambi d'ora) e completali a 24 valori ordinati
    out = {}
    for g, hh in giorni.items():
        if len(hh) >= 23:
            out[g] = [hh[h] for h in sorted(hh)]
    return out


def fascia(g, h):
    festa = (g.month, g.day) in FESTE or (g.month, g.day) == PASQUETTA.get(g.year)
    wd = g.weekday()
    if festa or wd == 6:
        return "F3"
    if wd == 5:
        return "F2" if 7 <= h < 23 else "F3"
    if 8 <= h < 19:
        return "F1"
    if h == 7 or 19 <= h < 23:
        return "F2"
    return "F3"


def prezzi_fasce(giorni):
    acc = {}
    for g, pp in giorni.items():
        for h, p in enumerate(pp):
            k = (g.year, g.month, fascia(g, h))
            a = acc.setdefault(k, [0.0, 0])
            a[0] += p
            a[1] += 1
    med = {k: v[0] / v[1] for k, v in acc.items()}
    return {g: [med[(g.year, g.month, fascia(g, h))] for h in range(len(pp))] for g, pp in giorni.items()}, med


def metodo_a(pp, dP, H, perdita):
    s = sorted(pp)
    n = min(H, len(s) // 2)
    cari, economici = s[::-1][:n], s[:n]
    tot = 0.0
    for c, e in zip(cari, economici):
        g = c - e * (1 + perdita)
        if g > 0:
            tot += g * dP / 1000.0  # EUR (prezzi in EUR/MWh, dP in kW per 1 ora)
    return tot


def metodo_b(pp, dP, H, perdita, q=4):
    """DP: unita' = dP/q kWh; per ora u in [-q, q]; stato S in [0, H*q]; S0 = Send = 0."""
    smax = int(H * q)
    INF = float("inf")
    costo = [0.0] + [INF] * smax  # costo extra (negativo = risparmio) per arrivare allo stato s
    unit_mwh = dP / q / 1000.0
    for p in pp:
        nuovo = [INF] * (smax + 1)
        for s, c in enumerate(costo):
            if c == INF:
                continue
            for u in range(-q, q + 1):
                s2 = s + u
                if 0 <= s2 <= smax:
                    extra = u * unit_mwh * p * (1 + perdita) if u > 0 else u * unit_mwh * p
                    v = c + extra
                    if v < nuovo[s2]:
                        nuovo[s2] = v
        costo = nuovo
    return -costo[0]


def sito(V):
    e_tot = 374.93 * V ** 0.8173  # kWh/anno, ICE-E surgelati
    return e_tot


def main():
    righe = []
    def w(x=""):
        righe.append(x)
        print(x)

    V = 50_000
    e_tot = sito(V)
    quota_comp = 0.65
    p_comp = e_tot * quota_comp / 8760
    f = 0.30
    dP = f * p_comp
    w(f"Magazzino tipo: surgelati {V} m3 -> {e_tot/1e6:.2f} GWh/anno (ICE-E), SEC {e_tot/V:.1f} kWh/m3/anno")
    w(f"Compressori: {quota_comp:.0%} -> potenza media {p_comp:.0f} kW; spostabile {f:.0%} = {dP:.0f} kW")
    w()
    for anno in (2025, 2026):
        giorni = carica(anno)
        tutte = [p for pp in giorni.values() for p in pp]
        media = sum(tutte) / len(tutte)
        spread = sum(max(pp) - min(pp) for pp in giorni.values()) / len(giorni)
        top5 = sum(sum(sorted(pp)[-5:]) / 5 - sum(sorted(pp)[:5]) / 5 for pp in giorni.values()) / len(giorni)
        gf, med = prezzi_fasce(giorni)
        f1 = sum(v for k, v in med.items() if k[2] == "F1") / 12
        f3 = sum(v for k, v in med.items() if k[2] == "F3") / 12
        nmesi = len({(k[0], k[1]) for k in med})
        f1 = sum(v for k, v in med.items() if k[2] == "F1") / nmesi
        f2 = sum(v for k, v in med.items() if k[2] == "F2") / nmesi
        f3 = sum(v for k, v in med.items() if k[2] == "F3") / nmesi
        w(f"== {anno}: {len(giorni)} giorni, prezzo medio Nord {media:.1f} EUR/MWh")
        w(f"   scarto medio giornaliero max-min {spread:.1f}; media 5 ore piu' care - 5 piu' economiche {top5:.1f} EUR/MWh")
        w(f"   medie mensili per fascia (media dei mesi): F1 {f1:.1f}  F2 {f2:.1f}  F3 {f3:.1f}  (F1-F3 {f1-f3:.1f})")
        spesa = e_tot / 1000 * media * len(giorni) / 365
        comp_mwh = e_tot * quota_comp / 1000 * len(giorni) / 365
        w(f"   spesa sola materia energia del sito nel periodo: {spesa:,.0f} EUR")
        for H in (3, 5, 10):
            for perdita in (0.0, 0.05, 0.10):
                a = sum(metodo_a(pp, dP, H, perdita) for pp in giorni.values())
                b = sum(metodo_b(pp, dP, H, perdita) for pp in giorni.values())
                bf = sum(metodo_b(pp, dP, H, perdita) for pp in gf.values())
                w(f"   H={H:2d}h perdita={perdita:.0%}: orario A {a:9,.0f}  B {b:9,.0f} EUR | fasce B {bf:8,.0f} EUR"
                  f" | B = {b/spesa:.1%} della materia energia, {b/comp_mwh:.1f} EUR per MWh di compressori")
        # caso Lineage: compressori fermi (100% spostabile) per 5 ore
        b100 = sum(metodo_b(pp, p_comp, 5, 0.05) for pp in giorni.values())
        bf100 = sum(metodo_b(pp, p_comp, 5, 0.05) for pp in gf.values())
        w(f"   caso spinto (100% compressori, 5h, perdita 5%): orario B {b100:,.0f} EUR ({b100/spesa:.1%}); fasce {bf100:,.0f} EUR")
        # costo potenza se il preraffreddamento alza il massimo mensile
        costo_pot = 28.3493 * dP
        w(f"   rischio potenza: se il preraffreddamento alza il picco mensile di {dP:.0f} kW -> +{costo_pot:,.0f} EUR/anno (MTA3)")
        w()

    # mercato Italia (solo magazzini frigoriferi): due stime di volume
    w("== Mercato Italia (solo magazzini frigoriferi, materia energia, anno 2026 annualizzato)")
    giorni = carica(2026)
    tutte = [p for pp in giorni.values() for p in pp]
    media = sum(tutte) / len(tutte)
    b = sum(metodo_b(pp, dP, 5, 0.05) for pp in giorni.values()) * 365 / len(giorni)
    risp_per_kwh = b / e_tot  # EUR risparmiati per kWh totale del sito
    for nome, vol in (("GCCA 2020 (solo 3PL)", 6.15e6), ("ipotesi x3 (Italia sottostimata)", 18.45e6)):
        e_it = vol * 69.4  # kWh, SEC medio surgelati ICE-E (J2019)
        w(f"   {nome}: {vol/1e6:.2f} Mm3 -> {e_it/1e9:.2f} TWh -> materia energia {e_it/1000*media/1e6:,.0f} M EUR;"
          f" risparmio da spostamento {e_it*risp_per_kwh/1e6:,.1f} M EUR/anno; nostra quota 30% {e_it*risp_per_kwh*0.3/1e6:,.1f} M EUR")
    # efficienza (non e' spostamento): risparmi DICHIARATI dai venditori, non verificati
    for nome, vol in (("GCCA 2020", 6.15e6), ("x3", 18.45e6)):
        e_it = vol * 69.4
        for perc, fonte in ((0.10, "ipotesi prudente"), (0.20, "Flexality -20% [C031], CrossnoKaye -21% [J2043]")):
            r = e_it / 1000 * media * perc
            w(f"   efficienza+spostamento {perc:.0%} ({fonte}) su {nome}: {r/1e6:,.1f} M EUR/anno; nostra quota 30% {r*0.3/1e6:,.1f} M EUR")
    # secondo modo: numero di siti x valore per sito
    for nome, vol in (("GCCA 2020", 6.15e6), ("x3", 18.45e6)):
        n = vol / V
        w(f"   secondo modo: {n:.0f} siti equivalenti da {V} m3 x {b:,.0f} EUR = {n*b/1e6:,.1f} M EUR/anno")
    # servizi di flessibilita' (tetti, non ricavi certi): base d'asta Terna "modulazione prelievi" 2026
    # 46.000 EUR/MW/anno [J2049]; asta capacita' UVAM "fino a 30.000 EUR/MW/anno" (dato 2019-20) [J2050]
    w()
    w("== Servizi di flessibilita' per il sito tipo (tetti massimi lordi, prima della quota dell'aggregatore)")
    for nome, eur_mw in (("modulazione Terna base d'asta 2026", 46000), ("UVAM asta capacita' (2019-20)", 30000)):
        for kw, etichetta in ((dP, "30% compressori"), (p_comp, "100% compressori")):
            w(f"   {nome}, {etichetta} {kw:.0f} kW: {kw/1000*eur_mw:,.0f} EUR/anno"
              f" (controllo: {eur_mw/1000:.0f} EUR/kW x {kw:.0f} kW = {eur_mw/1000*kw:,.0f})")
    # pila del valore per il sito tipo, anno 2026 annualizzato
    w()
    w("== Pila del valore per il sito tipo (2026 annualizzato)")
    spesa_anno = e_tot / 1000 * media
    w(f"   materia energia del sito: {spesa_anno:,.0f} EUR/anno (primo modo: kWh x prezzo medio)")
    spesa2 = sum(sum(pp) / len(pp) for pp in giorni.values()) / len(giorni) * e_tot / 1000
    w(f"   controllo (media delle medie giornaliere x kWh): {spesa2:,.0f} EUR/anno")
    for perc in (0.05, 0.10, 0.20):
        tot = b + spesa_anno * perc
        w(f"   spostamento orario {b:,.0f} + efficienza {perc:.0%} {spesa_anno*perc:,.0f} = {tot:,.0f} EUR/anno;"
          f" nostra quota 30% {tot*0.3:,.0f} EUR/anno")
    (QUI / "J2_valore_freddo.out").write_text("\n".join(righe) + "\n")


if __name__ == "__main__":
    main()
