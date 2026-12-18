# Correzioni dopo il giro 2 (18/12/2026)

Giro 2: plan-ceo-review (`05-...`) PULITO, 3 MEDIO, 6 BASSO; revisore esterno (`06-...`) NON PULITO, 1 ALTO, 2 MEDIO,
5 BASSO. Rilievi controllati sui file: veri, tranne "ISA.md r. 45 vuota" (la r. 45 è "1. **Caricamento (una volta):**",
controllato con `sed -n 45p`: la citazione resta).

| Rilievo | Correzione |
| --- | --- |
| Esterno ALTO 1 (N7 va approvato da Mirco) | D6 nuova: sì a N7; piano B "senza il sì, solo i numeri pubblicati" |
| Esterno MEDIO 2 (N2: "Mirco decide", memo r. 6) | N2 dentro D6 |
| Esterno MEDIO 3, CEO M2 (N2 non è 0 €; 8,92 non 8,90) | "0 €, tranne N2 fino a 8,92 €" nel riassunto, in §2, nel titolo del §11 del piano |
| CEO M1 (motivo di N10 sbagliato: Parendi su Xeon 6348 56 core, EPYC 9554 6,27 kHz) | N10 tolta; riga 57 FUORI con il motivo (RIPORTATO dal revisore) |
| CEO M3 (comando debug perso) | 0,5 g nella prima riga di N2: 5,5-7,5 g; calendario rifatto: fine 89,5-92,5, +3-6 g; somma 24-34,75 g |
| CEO B1, esterno 5 (cammino critico) | testo: N1, N6b, N7f e N2 nel caso alto |
| CEO B2 (riga 3) | 1,0001 MISURATO dal revisore |
| CEO B3 (35,25 arrotondato) | programmi con due decimali |
| CEO B4 (thread ctl) | N6a dopo N4 |
| CEO B5, esterno 8 (memo r. 146, RISULTATI-fase2 r. 13) | r. 145, r. 14 |
| CEO B6 (N0-N9 / N1-N10) | ora N0-N9 ovunque (N10 tolta) |
| Esterno 4 (riga 18 nella riserva) | riga 18 FUORI; conteggio rifatto: MANCA 17, FUORI 19 |
| Esterno 6 ("due decisioni" ne elenca tre) | "tre decisioni" |
| Esterno 7 (§9 voce 9 del piano) | aggiornata: "stimato e collocato come N5" |
