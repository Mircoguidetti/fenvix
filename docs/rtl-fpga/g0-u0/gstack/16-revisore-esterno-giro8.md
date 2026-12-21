# G0 e U0: revisore esterno, giro 8 (21/12/2026)

**Cosa ho rivisto:** `git diff c94316a7 3e46d049 -- lab/rtl-fpga/g0-u0`. Cambia un solo file, `RISULTATI.md`. Ho
controllato il diff contro i rilievi del giro 7 (`13-review-giro7.md`, `14-revisore-esterno-giro7.md`) e contro i
rapporti 10-14.

Fra `3e46d049` e `HEAD` la cartella non cambia (`git diff --stat` vuoto).

**Dove ho lavorato:** ho solo letto il repo con comandi git, grep e sed. Ho scritto una copia del file in `/tmp/r8.md`,
poi l'ho cancellata. Non ho fatto prove con corse, perché il diff è solo testo. Nel repo ho scritto solo questo file,
senza commit.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO)

## Il rilievo del giro 7 è corretto?

**Sì.** Il BASSO, lo stesso per i due revisori, diceva che la riga "Note: commenti di `costruisci.sh` e `traccia.sh`…"
era finita sotto il giro 6.
- In `3e46d049` la riga è l'ultima voce di "Correzioni del giro 5" (r. 314), subito prima di "Correzioni del giro 6".
- In `a1216b89` era proprio lì: `git show a1216b89:…/RISULTATI.md | tail -4` la mostra come ultima riga del giro 5.
- Sotto il giro 6 non c'è più.

## Le frasi nuove o cambiate sono vere?

- **Riga 7 della tabella:** "commit `c94316a7` (correzioni del giro 6) | PULITO 0/0/0/1 (`13-review-giro7.md`) |
  PULITO 0/0/0/1 (`14-revisore-esterno-giro7.md`)". `13` ha come bersaglio `c94316a7` e dice "0 CRITICO, 0 ALTO,
  0 MEDIO, 1 BASSO", PULITO. `14` dice "PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)". Il messaggio di `c94316a7` è
  "…correzione del basso" del giro 6. La riga ha 4 colonne come le altre. È vera.
- **Giro 6, "Ora i tre punti parlano dei bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)":**
  - r. 174 dice "usa per rispondere (`banco_pico.usate`, non `mem_instr`)";
  - r. 207 dice "dei bit che il banco usa per rispondere";
  - `pico_pkg.sv` r. 200 dice "bit usato dal banco per rispondere (non mem_instr)".

  Ora è un riassunto e non una citazione letterale. Così risolve anche la nota "citazione non letterale" di `13` e
  `14`. È vera.
- **Giro 6, "Prova: … MISURATO dal revisore gstack del giro 6 e rifatto dall'esterno del giro 7, cartelle cancellate;
  l'esterno del giro 6 cita la corsa del giro 5":**
  - `11-review-giro6.md` r. 112-123 ha la corsa (`if (u.valid) v.instr ^= 1;`, `UVM_ERROR : 0` con impronta
    `68aff4b0567ced7e`, `tutto 520f5ae30a1ee389`, chip `05a0b1b32028b015`), in `/tmp/rev6`.
  - `14-revisore-esterno-giro7.md` ha la stessa corsa rifatta, con gli stessi numeri, in `/tmp/rev7ext`, "cancellata
    alla fine".
  - `12-revisore-esterno-giro6.md` r. 72 dice "il revisore esterno del giro 5 l'ha già fatta
    (`10-revisore-esterno-giro5.md`…)", e `10` r. 96 ha `520f5ae30a1ee389`. Non ha una corsa sua.
  - Anche "passa il banco UVM con l'impronta del chip" è vero: `UVM_ERROR : 0` e l'impronta è quella attesa
    `68aff4b0567ced7e`.

  Tutto vero.
- **Il "Prova dei due revisori" di prima è stato tolto:** era la nota dell'esterno del giro 7. È corretto.
- **Blocco "Correzioni del giro 7 (solo testo)":**
  - "solo testo": `git diff --stat c94316a7 3e46d049 -- lab/rtl-fpga/g0-u0` tocca solo `RISULTATI.md`. Vero.
  - "BASSO (gstack e esterno, lo stesso)": è il rilievo 1 di `13` e il rilievo 1 di `14`, con la stessa riga. Vero.
  - "è del giro 5 ed è tornata lì": vero (sopra).
  - "Nota dell'esterno: la prova del giro 6 l'aveva misurata solo il revisore gstack; scritto": è la seconda nota di
    `14`, ed è stata scritta nel blocco del giro 6. Vero.
- **Segreti:** nelle righe del diff ho cercato `key`, `token`, `secret` e `password`. Non c'è niente.

## Errori nuovi

Nessuno serio e provato.

Una nota che non conto come rilievo. Il blocco del giro 7 non dice che anche la frase "Ora dice «…»" del giro 6 è
stata riscritta, cioè la nota "citazione non letterale" di `13` e `14`. Il cambio però è vero e si vede nel diff.
Nessuna frase diventa falsa.

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 0 |

**Esito: PULITO.**

## Cosa non ho verificato

- Non ho rifatto la corsa con il guscio che sbaglia `mem_instr`. Mi sono fidato dei rapporti `11` e `14`, che mostrano
  i loro output. Il diff di questo giro non cambia codice né numeri.
