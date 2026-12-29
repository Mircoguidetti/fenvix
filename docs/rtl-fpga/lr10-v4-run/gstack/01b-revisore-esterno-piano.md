# Revisore esterno sul piano (26/12/2026)

**PULITO: 0 critici, 0 alti, 5 medi, 2 bassi.** Letto `PIANO.md` contro `CONTROLLO-26-12.md` (§1 "Lavoro 2", §7), `CLAUDE.md` e gli strumenti. Il codice in `lab/rtl-fpga/lr10-v4-run/` non è stato letto.

**Il piano risponde alla domanda?** Sì, per quello che l'incarico chiede: P3 confronta i 40 segnali con il chip pubblicato in tutti i 491.400 cicli, più la memoria da 64 KiB, con e senza corsia. Se una differenza arriva lì, il programma è bocciato. Sui registri dentro lr10 la prova è più debole (M1). Tutte le parti tecniche dell'incarico ci sono: corse intere, ritardi a parte, caricatore vero e programma host con 8 FPGA, attesa del lavoro 3, limite di macchine.

## Medi
**M1. I registri interni di lr10 non sono mai confrontati con Verilator, e il piano non lo dice.** In P3 la "stessa serie di impronte dei registri" confronta due programmi dello stesso compilatore: `compile_multi.py` usa per tutti e due lo stesso `front_end` e la stessa divisione. Un errore nato lì dà due serie uguali. Restano i bus, che vedono poco: nel 3x3 le uscite del programma corto hanno visto 36 guasti su 112 (`faults-count.txt`), e su lr10 27 finestre su 50 sono identiche a quella prima (`lr10-all-cores/RISULTATI.md`). Quel foglio lo dichiarava fra le cose non verificate; il §6 del piano no.
*Correzione:* scriverlo nel §6 e nei risultati. "Le due serie sono uguali" non vuol dire "uguali al chip".

**M2. P5: "zero pause con trasporto X" è falso se gli ingressi arrivano a ogni ciclo.** Provato su 8 circuiti a caso, 2-8 FPGA, 10 cicli, `modello_v4`/`v5` con ritardo X: con ingressi a flusso pause in 8 casi su 8 (da 2 a 583), con ingressi fermi 0 su 8. È l'attesa dell'avvio: `tests.py`, `six_more`, la toglie apposta ("without the start and the end of a run"). Il chip a 6 core dal reset ha bisogno del flusso, perché il programma entra una parola per ciclo. Così un programma giusto sarebbe bocciato.
*Correzione:* contare le pause come `six_more` (differenza fra due corse), o usare ingressi fermi dopo il reset.

**M3. P5: "pause con trasporto più lungo" è falso se è solo un po' più lungo.** Le pause cominciano sopra `exchange_tolerated`, non sopra X. Con X 1.919, `words-1` tollera 2.023 (corsia, seme 3) e 1.965 (senza, seme 2) (`run2-86c3a8fd2.txt`). Negli stessi 8 circuiti: 0 pause al valore tollerato, pause a uno in più, 8 su 8.
*Correzione:* provare `exchange_tolerated` (0 pause) e `exchange_tolerated` + 1 (pause).

**M4. P5 non sta dove il piano la mette, e per il 6 core non dice quanti cicli.**
- lr10: parte da stati di P3, che "non si pubblica", quindi sta nello stesso lavoro da 6 ore. Conversione 516 s, compilazione 1.465-2.961 s, P3 1,4-4,5 ore, P5 "5 ore": da 6,9 a 10,5 ore.
- 6 core: il modello con i ritardi fa lr10 in circa 325 giorni (stima di gstack), cioè 57 s a ciclo. In proporzione alle istruzioni (320.296 contro 4.053.577) il 6 core chiede 4,5 s a ciclo: 105 ore per una corsa intera, per ogni programma e ogni trasporto. La regola delle 5 ore vale solo per lr10. I primi 145 cicli sono reset e carico: una finestra corta dal reset non proverebbe quasi niente.
*Correzione:* P5 nel container, da stati salvati; scrivere prima quanti cicli e da quale punto, a core al lavoro.

**M5. P6: "le impronte dei registri di P3 li vedono" non si può passare così com'è.** Un'istruzione cambiata a caso può non avere effetto: su 112 guasti del 3x3, gli stati a caso, che guardano tutti i registri a ogni ciclo, ne hanno visti 71, e 33 non li ha visti nessuna prova. Mancano anche quanti guasti e su quale chip: su lr10 un guasto non visto costa una corsa intera, 1,4-4,5 ore.
*Correzione:* numero fissato prima, sul 6 core, e si scrive quanti se ne vedono. Devono essere visti tutti solo la riga di impronte cambiata e un guasto scelto che cambia di sicuro un registro.

## Bassi
**B1. Manca il controllo che il programma provato sia quello scelto.** Ogni macchina ricompila, ma il piano controlla solo l'impronta del chip. `lr10-all-cores/PIANO.md` §2 controllava anche quella del programma. Programmi detti "gemelli" hanno cicli diversi: 2.243 nel container, 2.236 su GitHub (senza corsia, scambio 2.700). La causa non l'ho verificata: possono essere opzioni diverse.
*Correzione:* scrivere le impronte di `.fnxp.json`, `.fnxp.bin` e `.fnxc.bin` in ogni prova, e confrontarle fra P3, P4, P5 e il lavoro 3.

**B2. L'incarico chiede di misurare la durata "anche con quello di `multi-fpga/`".** Il §5 dice "si misura la velocità su `words-1`" senza dire di quale modello.
*Correzione:* una riga con le due velocità, `fast_multi` e `run_v4`.

## Cosa NON ho verificato
Non ho compilato lr10 né il 6 core, e non ho provato se il programma host regge un programma grande come lr10: l'ho solo letto, e non ho trovato limiti che lo rifiutino. La velocità di `run_v4` è quella stimata dal piano.
