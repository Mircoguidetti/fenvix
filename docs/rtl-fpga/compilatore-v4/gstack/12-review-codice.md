# Review del codice del compilatore v4, prima parte (giro 2 del codice, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su tutti i file di
`lab/rtl-fpga/compilatore-v4/` (non in git: il diff sono i file interi) contro `PIANO-compilatore-v4.md` §3 e §4. PR type: application.
Il revisore esterno è un altro rapporto: non l'ho letto (né `11b` né `12b`).

**Esito: 0 critici, 1 alto, 1 medio, 2 bassi. NON PULITO.**

In breve: **nessun programma sbagliato trovato**, e il compilatore fa quello che dice il §3. Le correzioni del giro 1 funzionano, ma le prove
nuove di 3.7 e 3.8 guardano solo `compila()`, la strada in memoria. I programmi veri escono da `compila_su_disco()`, che nessuna prova esegue.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (1 processo, tetto 1,8 GB):** `prove.py` mano, divisione (100), morti con PicoRV32, uguale (300), caso (2.000: 1.720 eseguiti, 0
  sbagliati); i 36 guasti dell'elenco su 100 semi, tutti presi; 866 circuiti con opzioni strane (tori 1 × 7, 5 × 3, 8 × 8; N 1-8; L 1-20; F 1-8; Rn 1-256) eseguiti
  sul modello Python e C++, 0 sbagliati; 22.465 programmi guastati a caso contro `controlla4.py`; 400 compilazioni su disco contro le stesse in memoria;
  PicoRV32 da riga di comando (F 2, `--divisione`, `--sposta`, `--anche-un-passo`, N 4) e una FPGA alla volta da stati a caso; 11 guasti miei.
- **NON verificato:** Rocket, 64 core, lr10 (P3, P7, P8): troppo grandi per il limite di 1 minuto e di memoria, con lr10 in corsa. Il firmware intero di PicoRV32.
- File di prova in `/tmp/rv-c2gs/` (`mut.py`, `disco.py`, `fuzzc.py`, `strani.py`, `gua.py`, `sole2.py`). Il codice non è cambiato (`diff` con la copia presa all'inizio).

## ALTO

### A1. La strada che produce i programmi veri non la esegue nessuna prova (`compila4.py:188-279`)
`grep compila_su_disco prove.py`: niente. `prove.py` chiama solo `compila()` (`compila4.py:160`), anche per i guasti di P6. La riga di comando e `misura_c64.py` (quindi P3, P7 e P8) usano
`compila_su_disco()`, che ha una **copia sua** del giro dello spostamento (r. 239-248), dell'elenco dei semi (r. 228) e del controllo finale (r. 259-270).
Il guasto "spostata la FPGA più svelta" di P6 cambia solo la copia in memoria (`prove.py:496`: il testo cercato finisce con `provate`, che c'è solo lì).

Guasti messi da me in `compila_su_disco` (`mut.py`; ognuno: mano, divisione, morti, uguale 300, caso 300):

| Guasto | Riga | `prove.py` |
| --- | --- | --- |
| si sposta la FPGA più **svelta** (3.8) | 240 | TUTTO BENE |
| si unisce il candidato **senza** lo spostamento (3.8) | 248 | TUTTO BENE |
| si compila solo il **primo seme** (3.7) | 228 | TUTTO BENE |
| gli **errori del controllo finale** si ignorano (3.9, P5 "a ogni compilazione") | 269 | TUTTO BENE |
| il programma vecchio non si cancella (correzione B1 del giro 1) | 195 | TUTTO BENE |

- Effetto vero (`disco.py`, 200 circuiti con `--sposta`): col primo guasto 12 programmi su 176 sono diversi da quelli di `compila()`, con VCPL fino a 287 contro 270 e 687 contro 673.
- Perché conta: sono le regole del rilievo A1 del giro 1, e P7 e P8 misurano proprio il VCPL che esce di qui. Col quarto guasto un errore preso dal controllo a parte non fermerebbe più niente.
- **Oggi il codice è giusto:** 400 compilazioni (200 semi, con le opzioni a caso e poi con `--sposta` sempre acceso), i 352 programmi usciti sono identici sulle due strade e gli altri 48 casi danno lo stesso errore.
- **Correzione:** in `prove.py` una prova che, su 100-200 semi di `caso()`, compila con `compila_su_disco` in una cartella temporanea (1 e 2 processi) e
  pretende stesso documento e stesse istruzioni di `compila()`, e nessun `.fnxp.json` dopo un errore (`disco.py` è già questa prova: 20 secondi per 200 semi, un processo).
  Più tre guasti in P6: r. 240, r. 228, r. 269. In alternativa un solo giro dello spostamento, usato dalle due strade, più la prova degli errori del controllo.

## MEDIO

### M1. I "due tetti" del riparto si possono togliere e le prove restano verdi (`registri4.py:132-134`, `prove.py:476`)
Il piano §3.6 vuole il riparto "con due conti e due tetti", e P6 il guasto "un tetto solo". Il guasto scritto cambia un'altra riga, il controllo finale
di `scegli` (`registri4.py:93`), non il riparto.
- Prova: `eccesso` cambiato in `max(0, a + b + k - self.tetti[2])` (un tetto solo). `prove.py caso` con 2.000 semi: **TUTTO BENE**, ma il rimedio (b) riesce
  in 21 programmi invece di 98, il rimedio (a) in 65 invece di 115, e "nessun rimedio" sale da 228 a 303. A `prove.py` basta che i contatori siano sopra zero (r. 606-608).
- Non esce un programma sbagliato: un chip che ci sta viene rifiutato, con il motivo. Per questo è medio.
- **Correzione:** un caso a mano (o pochi semi fissi) in cui il core sta solo grazie al riparto con due tetti: rete piena di copie, totale basso, deve compilare. Più il guasto su `eccesso`.

## BASSI

### B1. Con un parametro sbagliato resta ancora il programma di prima (`compila4.py:191-195`, `306-315`)
Il commento di r. 193 dice "se la compilazione si ferma non resta il programma di prima". Vale dopo quella riga, ma i parametri e la divisione si controllano prima.
- Prova: `--uscita a` compilato bene, poi di nuovo con `--R 3000`, `--F 9`, `--memorie-ogni 0`, `--divisione` di un file che non c'è o fatto per 2 FPGA con `--F 4`:
  5 volte su 5 uscita 1 e `a.fnxp.json` è ancora quello vecchio. Con il file del chip che non c'è, invece, è cancellato: giusto.
- **Correzione:** cancellare i quattro file in `main`, appena letti gli argomenti (e in `misura_c64.py`), oppure prima del controllo di F.

### B2. `prove.py` resta appeso se un suo processo muore (`prove.py:581`)
È il rilievo M2 del giro 1, rimasto nel programma delle prove: usa ancora `multiprocessing.Pool`. Qui KaHyPar può cadere davvero, perché i guasti cambiano la divisione.
- Prova: un processo che riceve SIGKILL al seme 30 di `uguale`: fermo dopo 40 secondi, senza un messaggio (senza guasto finisce in 9).
- **Correzione:** `processi.in_processi` anche in `gira` e per i guasti.

## Le correzioni del giro 1, rilette
| Rilievo | Esito |
| --- | --- |
| A1 prove di 3.4, 3.7, 3.8 | 3.4 (due passi e semi) presa: 12 su 12 per ogni guasto. 3.7 e 3.8 prese solo sulla strada in memoria: A1 qui sopra. `--osserva` su una memoria: fatta |
| M1 `SEND` fuori dal toro | fatto: preso in 82 programmi su 88 (gli altri non hanno `SEND`), mai appeso in 22.465 guasti a caso |
| M2 processo morto | fatto in `processi.py`: dice quale lavoro. Resta in `prove.py`: B2 |
| B1 file vecchi | fatto a metà: B1 |
| B2 larghezze | fatto: prese 88 su 88 |

## Il piano §3 e gli specialisti
- **3.1-3.9:** tutti fatti. 3.4: memorie senza `LLD` né `LST` provate a mano (N 2, 3, 4, anche da 20.000 parole): core giusto, o rifiuto con il motivo. 3.6: M1. 3.7, 3.8, 3.9: A1.
- **Controllo a parte:** su 22.465 guasti, quelli passati puliti ma rifiutati dal modello sono 80: 77 volte manca una parola di un'uscita, 3 volte un posto in un core che non c'è.
  Li ferma `scrivi_file` prima di scrivere il file (`modello_rif.py:258`), quindi non è un rilievo. Nessun guasto passato pulito ha dato uscite o stato diversi.
- **Prove:** A1, M1. **Affidabilità, trasversale:** B1, B2. **Contratto ISA v2:** niente. **Prestazioni, sicurezza, manutenzione, semplificazione:** niente di serio (la copia del giro in `compila4.py` è dentro A1).
  **Migrazioni, macchine a stati, interfaccia:** non c'entrano. **Gate edits:** none, i file sono tutti nuovi.

`Pre-Landing Review: 4 issues (1 alto, 3 informativi)`
