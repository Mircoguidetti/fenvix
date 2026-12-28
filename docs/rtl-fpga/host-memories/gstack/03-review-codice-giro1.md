# Codice, giro 1: skill gstack `review` completa (28/12/2026)

Un'istanza a parte, sola lettura. Rilievi corretti nel commit dopo f131ec4b; che cosa si è fatto di ognuno è in fondo.

# Pre-Landing Review: 5 issues (0 critical, 5 informational)
Commit letto: f131ec4b contro `base` cb017864, copia review1a. Skill gstack `review` completa, sola lettura.
**CRITICO 0, ALTO 0, MEDIO 1, BASSO 4. Verdetto: PULITO** (zero critici e zero alti provati).

## Rilievi
1. **MEDIO (9/10)** `lab/rtl-fpga/host-v4/github/memories.txt:34` (`lines 1/1`), causa `runtime-host/src/program.c:750`.
   La prova `lines` finisce rossa con il codice giusto. Il guasto automatico `rt->with_images = isa >= 100;` -> `isa > 100` non cambia niente (isa vale solo 4, 5, 104, 105:
   riga 749), quindi nessuna prova puo' vederlo, e non e' in `runtime-host/tests/known-faults.txt` (grep `with_images`: 0 righe).
   Prova: `owners_faults.host` sull'albero fatto come in memories.sh, tolti i 34 guasti "targeted":
   `NOT CAUGHT program.c:750 ... part 1/1: 29 faults, {'caught': 28, 'NOT CAUGHT': 1}, 1 wrong`; owners_faults.py:210 rende 1.
   Rimedio: una riga in known-faults.txt con il motivo, oppure una forma senza quel guasto.
2. **BASSO (9/10)** `docs/rtl-fpga/host-memories/PIANO.md`, prova 8: "1 e 3 anche con ASan e UBSan, **e un giro corto della 5**". memories.txt ha quattro righe `asan`
   (28-31: loader, runs, runs5, words), nessuna con `big.py`; in memories.sh il ramo `asan` non prepara l'albero `today` che `big.py` vuole.
   L'ho fatto a mano (pair e opening, 2 FPGA, 105): RIGHT, nessun errore di memoria. Manca la prova, non c'e' un difetto del codice.
3. **BASSO (9/10)** PIANO.md, prova 1: "parole, 104 e 105, 1-8 FPGA". Per 104 `loader.py` arriva a 3. Contati i lavori con `--programs 400`:
   images 57/88/32, both 57/88/32, pieces 64/106/34 per F = 1/2/3, nessuno con F > 3. (105 arriva a 8: filled.py:174.)
   Provato a mano 104 con 4-8 FPGA: 180 casi (images, pieces, both; in 3 niente da tagliare), 0 differenze. Manca la prova, non c'e' un difetto del codice.
4. **BASSO (10/10)** Documenti: `host-v4/README.md:60` e PIANO.md:9 mandano a `docs/rtl-fpga/host-memories/RISULTATI.md`, che non c'e' (la cartella ha solo PIANO.md e gstack/).
   PIANO.md:4 cita `../ISA.md`, che non c'e': e' `../contratti/ISA.md`. `docs/rtl-fpga/host-lane/RISULTATI.md:38` dice ancora
   "I formati 6, 104 e 105 restano rifiutati da host-v4", ora falso per 104 e 105.
5. **BASSO (9/10)** `runtime-host/src/program.c:813`: con un programma 105 su un backend senza corsia il testo dice "isa 5: this backend does not take a program with the lane".
   `rt->lane` c'e' anche per 105 (righe 750-751 e lanes()). Il caso lo prova run_tests.py (`refused(EUNSUITABLE, 'does not take a program with the lane', filled, lane=False)`), che guarda solo la seconda parte. Codice d'errore giusto, numero sbagliato.

Gate edits: none: `gstack-gate-diff` ha elencato 27 pezzi; quelli tolti sono i due guasti "a program with images is loaded" / "a memory in pieces is taken for one" e le attese di
rifiuto, sostituite da "caricato giusto" come dice il piano. I controlli tolti sul caricatore Python (`blocco`, `scritture`) stanno in stops.py `readers4`.

## Piano e codice
D'accordo su tutto tranne i rilievi 1-4. Verificato: 105 = regole di 5 + regole di 104; `backend.c` non toccato; ogni pezzo segna il suo core; i formati 6 e 106 rifiutati (words.py), 103 e 106 dal nucleo;
workflow solo `ubuntu-24.04`, solo sul ramo claude/project-thread-08j99f, al piu' 4 insieme, `contents: read`, nessun segreto nel diff; `opening.py --scan`: gli stessi 25 errori alla partenza e qui.

## Eseguito
| Prova | Risultato |
| --- | --- |
| loader.py images pieces both (25); filled.py words (60), runs (80), runs5 (80) | RIGHT |
| filled.py cl --often lost_access (4 sequenze), cl5 (5 sequenze) sulla CL intera | RIGHT |
| big.py, 300 cicli, pair e opening, 1 e 2 FPGA, 104 e 105, due immagini, contro Verilator | RIGHT, 8 su 8 |
| big.py --lie first / last (2 FPGA, 105) | WRONG, come deve |
| same.py, 60 programmi (first 5000), contro old | 780 casi, 10.669.579 parole, 0 diverse; 6 rifiuti con altro testo su `isa` |
| guasti nuovi di faults.py | 17 su 17 visti; guasti di oggi della prova `loader`: 12 su 12 |
| run_tests.py lane programs images | ALL PASSED |
| host-lane/words.py --only machine | RIGHT |
| stops.py host, readers4, loaders4 | 0 errori |
| guasti miei: errore delle immagini ignorato; derivati sempre dalla fetta 0 | le corse a caso corte (40) non li vedono; li vedono run_tests.py images e big.py |

## Non fatto, e limiti
- **Lettore a parte (review-army): non lanciato.** Non ho uno strumento per lanciare sotto-istanze. Ho fatto io la lista cross-cutting.md in un secondo passaggio, letti anche i file di prova: nessun rilievo in piu'. Non e' un lettore indipendente.
- **Secondo modello (Codex): assente, saltato** come chiesto; lo sostituisce il revisore esterno lanciato altrove.
- Skill non installata in ~/.claude/skills: letta da la cartella di gstack. Non eseguiti gstack-skill-start/end e gstack-review-log (niente telemetria).
- Non eseguiti: `lines 1/1` intero (fermato dal mio limite di 560 s; rifatte solo le righe nuove), words.py intero (fermato a 280 s), stops.py loaders5 e write_fnxm (mancavano file preparati da altre prove), i guasti di oggi oltre a `loader`, le righe lunghe di memories.txt, il workflow su GitHub.
- F2 vera e tempi reali di caricamento: non misurabili qui.
- `gstack-gate-diff` ha scritto un file in la cartella di gstack. `run_tests.py` ha girato una volta con 4 processi per 18 s (limite chiesto: 2). Un `opening.py --scan` ha letto l'albero old, senza scriverci, ed e' fallito perche' non e' un repository; rifatto su una copia mia.

## Che cosa si è fatto dei rilievi
1. `known-faults.txt` ha la riga con il motivo. 2. `memories.sh`: `big` rifà l'ultima parte con ASan e UBSan. 3. `filled.py runs8`: sequenze a caso su 4-8 FPGA, 104 e 105. 4. Indirizzi corretti, `RISULTATI.md` scritto;
la frase superata in `../../host-lane/RISULTATI.md` resta: quel documento è di un altro lavoro, lo dice `../RISULTATI.md`. 5. I due testi dicono "isa 5 or 105".
