# Revisione 5 (gstack `review`, full review, `--all-specialists`): correzioni dei rapporti 07 e 08 (23/12/2026)

Letti: `conta_primo.py`, `risultati/primo.txt`, README e gli altri programmi della cartella, `RISULTATI.md`, il `git diff` di `corsia-lr10/RISULTATI.md`, i due documenti pubblicati con i loro `.json`, il codice agganciato.
Specialisti in fila, un solo revisore: sicurezza, prove, prestazioni, manutenzione, semplificazione, macchine a stati, contratti, dati, affidabilità, trasversale, casi limite. Saltati: preambolo, telemetria, domande, agenti. Prove in `/tmp/rip-rev5g`.

## Rilievi provati

**1. MEDIO. `RISULTATI.md` §2 r. 98-99 (e r. 13): 1.831 e 1.902 sono colpiti di sicuro, non "dubbi".** Il testo dice che i numeri del piano B 2 di Rocket grande e 6 core "non sono contati: da trattare come dubbie". Ma quando il B 2 non
migliora il B 1, `affina` rende la partenza (`if v < migliore[0]`): il calendario pubblicato come B 2 ha la divisione del B 1, che lo stesso §2 dà per colpita.
*Prova* (dai `.json`): `vincolo-br6_k256_Lf2_s2_lungo-gruppo-n4`: `vcpl_b1` 1831 = `vcpl_b2` 1831; `vincolo-br6_k256_Lf2_s2-gruppo-n4`: 1902 = 1902; due gruppi: 1840 = 1840 e 1924 = 1924. Nelle corse senza banchi, stesso VCPL **e** stesse istruzioni nella corsia
(l'insieme può solo crescere, quindi è lo stesso): 6 core Lf 2 gruppo 1885 (7.693 istruzioni), separati 2009 e 1919; Rocket grande separati 988, 975, 1085, 1053 e 1298, gruppo fuso k 64 Lf 4 1168. Legami spezzati di quell'insieme in `primo.txt`: 4, 14, 4 e 2, mai 0.
Conta perché 1.831 è il numero del 6 core citato in altri due documenti, e con lui cadono 2,12×, 2,06×, 1,94×, 2,03×, 1,65× e 1,87× (la forchetta "1,65-1,87×" dei core separati).
*Correzione:* "Colpiti anche i B 2 uguali al B 1 (stesso insieme): 6 core Lf 2: 1.885, 2.009, 1.919, con i banchi 1.831, 1.902, 1.840, 1.924; Rocket grande: 988, 975, 1.085, 1.053, 1.298, 1.168; con i loro guadagni (2,12×, 2,06×, 1,65×, 1,87×...).
Dubbi restano gli altri: 737, 747, 760, 779, 789, 1.787 (2,18×)...". A r. 13: "il piano B 2 di questi tre chip, dove è diverso dal B 1, e il B 3".

**2. BASSO. `corsia-lr10/RISULTATI.md`, nota del §6 (riga cambiata in questo giro): l'elenco dei chip colpiti salta il Rocket a 6 core con Lf 2.** Dice "Rocket piccolo, Rocket grande e PicoRV32 k 4 sì, PicoRV32 k 16 no".
*Prova:* `primo.txt`, `br6_k256_Lf2_s2 gruppo`: 4 spezzati su 2.118, 17 cicli sbagliati su 200. *Correzione:* aggiungere "Rocket a 6 core con Lf 2".

## Rilievi di prima: corretti
- **07 n. 1 e 08 n. 2 (ricetta dei chip):** eseguita davvero la ricetta del README (cambiata solo la cartella d'uscita): `sr1` c85b82ce, `br1` 7063d854, `multi1` 5bacdd29, `multi16` 8e43b67f, tutte uguali, 50 secondi. Il 6 core non rifatto qui; `/tmp/br6` ha 8a42bc60.
- **07 n. 2:** "3 dei 5 confronti" c'è. **08 n. 1:** la frase falsa non c'è più, i chip grandi sono contati; resta il rilievo 1 qui sopra. **08 n. 3:** `/tmp/rip/k4.json` dà 226 / 226 / 226, `isa` e `fuso`; 2.029 → 2.027 ritrovato nei rapporti di lr10.
- **08 n. 4:** k 4 c'è nella nota; manca il 6 core (rilievo 2).

## Altro controllato, regge
- **`conta_primo.py`** rilanciato su `m1_k4_Lf2_s2` e `m16_k128_Lf4_s4`: stesse righe di `primo.txt`, `.tsv` identici byte per byte. `conta.sh` su `/tmp/rip/tsv1`: 22 su 22 uguali all'ultima colonna; su `/tmp/rip/tsv` identico a `conto-awk.txt`.
- **Seconda tabella del §1:** tutte le celle uguali a `primo.txt`; 22 calendari, 16 dei tre chip nuovi: giusto.
- **"Il piano B 1 non cambia la divisione": vero.** `migliora` rifà solo i tempi sullo stesso piano `P`; il core delle istruzioni viene da `divisione_con_corsia`, chiamata prima, che non riceve nemmeno il tipo di invio: vale anche per il `fuso`.
- **§4:** un gruppo con `con_catene` dà 0 su tutte le 11 righe a gruppo; tempi 556 e 1.247 s giusti. **§5 e §6:** giusti. Citazioni O8 r. 228 e LR10 r. 199 giuste.
- Nessun segreto, nessun file di altri cambiato. EDGE-CASE AUDIT (inline): niente di nuovo. Gate edits: none.

Pre-Landing Review: 2 rilievi (0 critici).

NON PULITO: CRITICO 0, ALTO 0, MEDIO 1, BASSO 1
