#!/usr/bin/env python3
"""T2 - calcoli delle idee del tema "calcolo ed energia" (giro OLIX, 14/12/2026).

Ogni blocco scrive COSA si conta. Fonti tra parentesi quadre (file in docs/ricerca-idee/fonti/).
Ipotesi nostre segnate "IPOTESI". Il secondo modo indipendente e' in T2_calcoli.awk.
"""
ORE_ANNO = 8760
QUOTA = 0.25  # IPOTESI: nostra percentuale del risparmio verificato (una sola quota per tutto il giro, come T1 e T3)

print("=" * 78)
print("IDEA A - inferenza su parco misto (decode sulle GPU gia' pagate)")
print("Cosa si conta: risparmio annuo di chi serve inferenza su un parco di GPU tipo H100,")
print("se la parte 'decode' passa su GPU meno care, a parita' di token. Nostra quota 25%.")
print("ATTENZIONE: 25% e 39% vengono da una tabella che Spheron chiama 'representative. Actual results vary'")
print("[T2004 riga 300]: numeri illustrativi, non misurati.")
print("-" * 78)
# Prezzi per GPU-ora (tre fonti diverse, tre livelli)
prezzi = {
    "TCO proprietario H100 (InferenceX, lug 2026) [T2021]": 1.17,
    "affitto on-demand H100 Spheron [T2004]": 2.86,
    "mediana neocloud H100 dic 2026 [T2030]": 4.29,
}
# Quota di risparmio sul costo a parita' di lavoro
risparmi = {
    "basso 10% (IPOTESI)": 0.10,
    "medio 25% (Spheron FAQ, venditore) [T2004]": 0.25,
    "alto 39% (Spheron, stesso throughput, venditore) [T2004]": 0.39,
}
UTILIZZO = 0.80  # IPOTESI: ore pagate e usate
for n in (32, 128, 512):
    for pn, p in prezzi.items():
        spesa = n * p * ORE_ANNO * UTILIZZO
        riga = [f"{n:4d} GPU | {pn:52s} | spesa {spesa:12,.0f} $/anno"]
        for rn, r in risparmi.items():
            riga.append(f"   {rn:55s}: risparmio {spesa*r:11,.0f} $  nostro {spesa*r*QUOTA:10,.0f} $")
        print("\n".join(riga))
    print()

print("Conto con i token (NON e' una conferma: usa lo stesso 39% di Spheron, la coincidenza con la riga 128 GPU e' automatica):")
# Spheron [T2004]: 4xH100 = 3200 tok/s a 10.28 $/h (0,89 $/Mtok); 2xH100+4xA100 = 4800 tok/s a 9.30 $/h (0,54 $/Mtok)
base_mtok = 10.28 / (3200 * 3600 / 1e6)
etero_mtok = 9.30 / (4800 * 3600 / 1e6)
f = 1 - etero_mtok / base_mtok
print(f"  costo per milione di token: omogeneo {base_mtok:.3f} $, misto {etero_mtok:.3f} $, risparmio {f:.1%}")
for n in (32, 128, 512):
    token_anno = n / 4 * 3200 * 3600 * ORE_ANNO * UTILIZZO
    risp = token_anno / 1e6 * (base_mtok - etero_mtok)
    print(f"  {n:4d} GPU H100 a 2,57 $/h: {token_anno/1e12:6.2f} mila mld token/anno -> risparmio {risp:11,.0f} $, nostro {risp*QUOTA:10,.0f} $")

print()
print("Contro-prova 1 (HBM contro GDDR, stessa generazione): Qwen 3.5 397B, 118 tok/s/utente, traccia 8k/1k fp4")
print("  B200 0,049 $ contro RTX PRO 6000 0,35 $ per Mtok [T2020]: la B200 costa", f"{1-0.049/0.35:.0%}", "in meno per token.")
print("Contro-prova 2 (NUOVO contro VECCHIO, stessa traccia agentica fp8, stessa pagina) [T4007]:")
# (giro 2, rilievo B1) il rapporto si prende come lo SCRIVE la pagina: "4.2x" (riga 51), "6.3x" (riga 52),
# "83% lower" (riga 53) = 1/(1-0,83) = 5,9x; 0,091/0,014 = 6,5 viene solo dai prezzi arrotondati.
for tps, b, h, rap in ((71, 0.013, 0.054, 4.2), (123, 0.014, 0.091, 6.3), (176, 0.022, 0.13, 1 / (1 - 0.83))):
    print(f"  {tps:3d} tok/s/utente: B200 {b:.3f} $/Mtok, H100 {h:.3f} $/Mtok -> H100 costa {rap:.1f} volte la B200 (scritto sulla pagina)")
print("  Vale per UN modello grande (Qwen 3.5 397B MoE); per i modelli piccoli non verificato.")
print("  Quindi chi deve CRESCERE compra GPU nuove; il parco misto vale solo per le GPU gia' pagate.")

print()
print("Valore sul PARCO GIA' PAGATO (rilievo M5): il mix da' k% di capacita' in piu' con le stesse GPU;")
print("vale solo se la domanda cresce di g%: si evita di comprare/affittare min(g,k) x N H100 in piu'.")
print("k e g sono IPOTESI (k=39% e' il caso Spheron illustrativo, convertito in capacita' = 1/(1-0,39)-1 = 64%).")
for n in (128,):
    for k in (0.10, 0.25, 0.64):
        for g in (0.0, 0.20, 0.50):
            for pn, p in (("TCO 1,17", 1.17), ("affitto 2,86", 2.86)):
                v = min(g, k) * n * p * ORE_ANNO * UTILIZZO
                print(f"  {n} H100, k={k:.0%} g={g:.0%} {pn}: evitati {v:10,.0f} $/anno, nostro {v*QUOTA:9,.0f} $")

print()
print("REGOLA UNICA delle GPU proprie (giro 2, rilievi M1 e M2; la stessa e' in T1_valore.py, sezione R):")
print("  domanda ferma -> qui 0; (giro 3, rilievo B3) con la regola unica vale l'energia delle H100 che si spengono")
print("  (tetto al TDP): 3,2-42,9 k$ l'anno, a noi 0,8-10,7 k$, in T1_T2_regola_unica.py / .awk;")
print("  domanda che cresce -> capacita' NUOVA evitata al prezzo di quella che si comprerebbe davvero.")
print("  Chi cresce compra B200 ([deduzione], rilievo B5: CoWoS 'booked through 2027' [T2030]): costo per token 4,2-6,3 volte piu' basso dell'H100 [T4007],")
print("  quindi la capacita' evitata vale 1,17/6,3 - 1,17/4,2 $ per ora-H100 (un solo modello grande: vedi B1).")
for k in (0.10, 0.25, 0.64):
    for g in (0.0, 0.20, 0.50):
        h100 = min(g, k) * 128 * 1.17 * ORE_ANNO * UTILIZZO
        lo, hi = h100 / 6.3, h100 / 4.2
        print(f"  128 H100 propri, k={k:.0%} g={g:.0%}: al prezzo H100 {h100:9,.0f} $; al costo B200 {lo:8,.0f}-{hi:8,.0f} $/anno, nostro {lo*QUOTA:7,.0f}-{hi*QUOTA:7,.0f} $")

print()
print("=" * 78)
print("IDEA B - inferenza che segue la potenza (allaccio flessibile ottenuto spostando l'inferenza)")
print("Cosa si conta: valore di accendere un sito di inferenza N mesi prima grazie a un allaccio")
print("flessibile; due livelli: ricavi di mercato e ricavi contrattuali dello sviluppatore.")
print("SONO RICAVI LORDI, NON MARGINE, e RINVIATI, NON PERSI ('defers' [T2036 riga 21]): il valore vero dell'anticipo")
print("e' il valore nel tempo di quei ricavi (molto piu' piccolo), non calcolato: il margine non e' noto.")
print("24 mesi = caso Aligned/PGE, ottenuto con una BATTERIA da 31 MW [T2010 riga 151],")
print("non con lo spostamento del software: e' il caso 'con batteria', non il caso del nostro prodotto.")
print("-" * 78)
mercato_mw_mese = (0.7e9 / 1000, 0.9e9 / 1000)  # Occam: 0,7-0,9 mld $ per GW-mese, gia' con utilizzo 80-90% [T2036 righe 21, 30]
svil_mw_mese = 150e6 / 1000                              # Occam: ~150 M$ per GW-mese [T2036]
for mw in (5, 20, 100):
    for mesi in (6, 24):  # 24 mesi: Aligned/PGE "due anni prima" [T2010]; 6 mesi IPOTESI bassa
        lo = mw * mercato_mw_mese[0] * mesi
        hi = mw * mercato_mw_mese[1] * mesi
        sv = mw * svil_mw_mese * mesi
        print(f"  {mw:4d} MW, {mesi:2d} mesi prima{' (con batteria)' if mesi == 24 else ''}: ricavi di mercato {lo/1e6:8.1f}-{hi/1e6:8.1f} M$; "
              f"ricavi sviluppatore {sv/1e6:7.1f} M$; 1% di questi a noi {sv*0.01/1e6:5.2f} M$")
print("  (1% e' IPOTESI: nessun prezzo pubblico di Emerald/GridCARE trovato)")

print()
print("=" * 78)
print("IDEA C - CI che non ricalcola (cache verificata senza migrare a Bazel)")
print("Cosa si conta: minuti di runner evitati x prezzo di un minuto di MACCHINA. Prezzo: listino GitHub dei")
print("runner OSPITATI Linux x64 [T4005]: 1 core 0,002; 2 core 0,006; 4 core 0,012; 8 core 0,022 $/min.")
print("Per un runner proprio e' un TETTO (la propria macchina costa meno del listino GitHub: non verificato quanto),")
print("e vale ZERO se le macchine proprie restano accese comunque (stessa regola delle GPU proprie, giro 2 rilievo M1).")
print("Minuti: utente che stimava 3.500 $/mese alla tassa di 0,002 $/min, cioe' 1,75 M min/mese [T2016].")
print("-" * 78)
minuti_mese = 3500 / 0.002  # [T2016]
for core, pm in ((1, 0.002), (2, 0.006), (4, 0.012), (8, 0.022)):
    for f in (0.20, 0.50):  # IPOTESI: quota di minuti evitabili
        risp = minuti_mese * 12 * pm * f
        print(f"  {core} core ({pm} $/min), evitati {f:.0%}: risparmio {risp:10,.0f} $/anno, nostro {risp*QUOTA:9,.0f} $/anno")
print("  Il tempo degli sviluppatori e degli agenti che aspettano non e' contato.")
