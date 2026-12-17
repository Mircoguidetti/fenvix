"""Pareggio fra noi e Verilator su una build (revisione 17/12/2026). STIMATO.
Cosa si conta: quanti cicli di simulazione servono, per una compilazione dell'RTL, perche' il tempo totale
(compilazione + corsa) del nostro motore sia uguale a quello di Verilator.
Dati: nostra compilazione 2.202-2.711 s (Rocket 64 core, MISURATO in ANALISI.md par. 1 punto 3, somma di corse diverse);
Verilator 377 s per una compilazione (STIMATO: 754,9 s / 2); Verilator migliore su lr10 9,27 kHz
(RIPORTATO, Parendi tab. 3, lab/rtl-fpga/dati/parendi_tab3.csv); nostro traguardo 27,8 kHz (3 volte, PIANO, non misurato)."""
# La compilazione e' misurata sul Rocket a 64 core; le velocita' sono di lr10 (97 core) e di lr8 (61 core, il piu' vicino al 64):
# lr8 Verilator migliore 12,52 kHz (Parendi), noi 3 volte = 37,56 kHz o 1,5 volte = 18,78 kHz.
for noi_s in (2202.0, 2711.4):
    for v_khz, n_khz in ((9.27, 27.8), (9.27, 13.9), (12.52, 37.56), (12.52, 18.78)):
        diff = noi_s - 377.45
        risparmio_per_ciclo = 1/(v_khz*1e3) - 1/(n_khz*1e3)
        c = diff / risparmio_per_ciclo
        print(f"compilazione nostra {noi_s:.0f} s, Verilator {v_khz} kHz, noi {n_khz} kHz: pareggio {c/1e6:.1f} milioni di cicli = {c/(v_khz*1e3)/60:.0f} min di Verilator")
