#!/usr/bin/env python3
"""T2 - calcoli delle idee del tema "calcolo ed energia" (giro OLIX, 14/12/2026).

Ogni blocco scrive COSA si conta. Fonti tra parentesi quadre (file in docs/ricerca-idee/fonti/).
Ipotesi nostre segnate "IPOTESI". Il secondo modo indipendente e' in T2_calcoli.awk.
"""
ORE_ANNO = 8760
QUOTA = 0.20  # IPOTESI: nostra percentuale del risparmio verificato

print("=" * 78)
print("IDEA A - inferenza su parco misto (decode sulle GPU gia' pagate)")
print("Cosa si conta: risparmio annuo di chi serve inferenza su un parco di GPU tipo H100,")
print("se la parte 'decode' passa su GPU meno care, a parita' di token. Nostra quota 20%.")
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

print("Controllo con i token (modo 1, stesso conto fatto dai token in awk):")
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
print("Contro-prova (avvocato del diavolo): costo per milione di token, Qwen 3.5 397B, 118 tok/s/utente")
print("  B200 0,049 $ contro RTX PRO 6000 0,35 $ [T2020]: la GPU nuova costa", f"{1-0.049/0.35:.0%}", "in meno per token.")
print("  Quindi chi deve CRESCERE compra GPU nuove; il parco misto vale solo per le GPU gia' pagate.")

print()
print("=" * 78)
print("IDEA B - inferenza che segue la potenza (allaccio flessibile ottenuto spostando l'inferenza)")
print("Cosa si conta: valore di accendere un sito di inferenza N mesi prima grazie a un allaccio")
print("flessibile; due livelli: ricavi di mercato e ricavi contrattuali dello sviluppatore.")
print("-" * 78)
mercato_mw_mese = (10e9 / 1000 / 12, 12e9 / 1000 / 12)  # Occam: 10-12 mld $/GW-anno [T2036]
svil_mw_mese = 150e6 / 1000                              # Occam: ~150 M$ per GW-mese [T2036]
for mw in (5, 20, 100):
    for mesi in (6, 24):  # 24 mesi: Aligned/PGE "due anni prima" [T2010]; 6 mesi IPOTESI bassa
        lo = mw * mercato_mw_mese[0] * mesi
        hi = mw * mercato_mw_mese[1] * mesi
        sv = mw * svil_mw_mese * mesi
        print(f"  {mw:4d} MW, {mesi:2d} mesi prima: ricavi di mercato {lo/1e6:8.1f}-{hi/1e6:8.1f} M$; "
              f"ricavi sviluppatore {sv/1e6:7.1f} M$; 1% di questi a noi {sv*0.01/1e6:5.2f} M$")
print("  (1% e' IPOTESI: nessun prezzo pubblico di Emerald/GridCARE trovato)")

print()
print("=" * 78)
print("IDEA C - CI che non ricalcola (cache verificata senza migrare a Bazel)")
print("Cosa si conta: minuti di runner self-hosted evitati, valorizzati al prezzo della quota")
print("GitHub di 0,002 $/min (annunciata e rinviata) e al runner ospitato da 1 core (stesso prezzo) [T2016].")
print("-" * 78)
minuti_mese = 3500 / 0.002  # utente Reddit: 3.500 $/mese a 0,002 $/min [T2016]
for f in (0.20, 0.35, 0.50):  # IPOTESI: quota di minuti evitabili
    risp = minuti_mese * 12 * 0.002 * f
    print(f"  {minuti_mese/1e6:.2f} M min/mese, evitati {f:.0%}: risparmio {risp:9,.0f} $/anno, nostro {risp*QUOTA:8,.0f} $/anno")
print("  Nota: al prezzo di 0,002 $/min il valore e' piccolo; il valore vero (tempo degli sviluppatori) non e' contato.")
