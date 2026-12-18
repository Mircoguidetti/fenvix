# Rilettura del giro 5: correzione dei 3 bassi (18/12/2026)

- **Bersaglio:** ramo `claude/agenti`, `git diff e793ea1 491a536` (un commit, `491a536`): 4 file, 264 righe
  cambiate (243 sono i rapporti 09 e 10). Cambi veri: `PROVA-DIVISORE.md` (frase dei giri, piano B, voce "Giro 5")
  e `controesempi/misura_q5.sh` (cartella nuova a ogni avvio, errore con uscita diversa da 0).
- **Rilievi di partenza:** `gstack/09-review-prova-giro5.md` (3 bassi) e `gstack/10-revisore-esterno-prova-giro5.md`
  (1 basso, uguale al primo del 09).
- **Regola rispettata:** nessun file del repo cambiato tranne questo rapporto (`git status`: pulito prima di
  scriverlo). Miei file in `/tmp/r11/`. Cancellate solo le 10 cartelle `/tmp/n5_q5.*` create dai miei avvii (33 MB);
  lasciate `/tmp/n5_q5` e `/tmp/n5_q5.60X1Eq`, che c'erano già. Nessun commit.

## Esito: **pulito** (0 critici, 0 alti, 1 medio, 0 bassi)

I tre rilievi del giro 5 sono corretti. Resta un buco nella correzione del rilievo 2: se si rompe il convertitore
(o manca un file `.v`), il programma non scrive ERRORE ed esce con 0. Il convertitore non era nominato nel rilievo,
ma la voce "Giro 5" del documento dice "errore esplicito con uscita diversa da 0" senza limiti.

---

## Parte 1: skill gstack `review` (full review, `--all-specialists`, a mano)

Letti: `SKILL.md`, `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
`checklist.md` (indice e passi 1-2), l'elenco di `specialists/`. `~/.claude/skills/gstack/bin/` non esiste (`ls`:
"No such file or directory"): **script assente** per ogni `gstack-*`, passi fatti a mano. Strumento Agent non
disponibile: specialisti fatti da me in fila.

| Passo | Cosa dice la skill | Cosa ho fatto |
|---|---|---|
| Preambolo | `gstack-skill-load`, `gstack-skill-start` | script assente; modo degradato (interattivo, niente telemetria) |
| Step 0-1 base e ramo | `gh pr view`, fetch, `gstack-review-log --start`, `gstack-review-precision select`, `gstack-gate-diff` | base data dal chiamante (`e793ea1`); script assenti; diff non vuoto, nessun file non tracciato |
| Step 1.5 piano | `plan-completion.md` | nessun piano né `TODOS.md`: "Plan completion audit: not run". Intento: i rilievi 09 e 10 |
| Step 2 checklist | `checklist.md`, `references/` | letti. PR type: mixed (Markdown + `.sh`) |
| Step 2.5 bot | `greptile-triage.md` | nessuna PR: saltato |
| Step 3 diff e scansioni | `git diff`, gate, banned terms, learnings, ricerca web | diff letto tutto. Gate a mano: nessun test, soglia o confronto allentato; `risultato_q5.txt` non cambiato e ancora uguale all'uscita (sotto). Script assenti. Ricerca web non servita |
| Step 4 passo critico | checklist passo 1 e 2 | shell: `rm -rf` tolto, `mktemp -d` sicuro; codici di uscita: rilievo 1; completezza del documento: controllata |
| Step 4.5 specialisti | `--all-specialists`; DIFF_LINES = 264 > 200, quindi anche cross-cutting | in fila (sotto) |
| Step 4.7 QA | prove funzionali | fatte: prove 1-6 |
| Step 4.8 casi limite | `gstack-codex-probe`, voce esterna | `command -v codex` vuoto: `CODEX_MODE: not_installed`, voce esterna non disponibile (copertura mancante). Audit inline (sotto) |
| Calibrazione | `gstack-review-precision gate` se CRITICAL ≥ 1 | script assente; rilievo verificato a mano (riga, testo, prova) |
| Step 5 / 5.8 | Fix-First, registro | sola lettura: nessuna correzione; il registro è questo file |

### Prove fatte (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`, dalla radice del repo)

1. **Avvio normale:** `bash lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_q5.sh`: 63 s, **uscita 0**,
   10 righe **identiche byte per byte** a `risultato_q5.txt` (`diff`: nessuna differenza), stderr vuoto.
2. **Due avvii insieme**, fatto due volte: (a) il secondo partito 3 s dopo il primo; (b) tutti e due partiti nello
   stesso istante. In tutti e quattro gli avvii **uscita 0** e righe **identiche** a `risultato_q5.txt`, stderr
   vuoto. Ognuno ha la sua cartella (`/tmp/n5_q5.XXXXXX`, nomi diversi). Il rilievo 2 (cartella fissa cancellata
   dall'altro) è chiuso.
3. **Banco inesistente** (`/tmp/r11/a_banco.sh`: copia con `C=` fisso sulla cartella vera e `banco_NON_ESISTE.cpp`):
   10 righe "**ERRORE di Verilator**", **uscita 1**. Giusto.
4. **`prova_q.py` inesistente** (`/tmp/r11/b_prova.sh`): 10 righe "**ERRORE nella misura ()**", **uscita 1**. Giusto.
5. **Senza `source ambiente.sh`** (`env -i PATH=/usr/bin:/bin`): 10 righe "ERRORE di Verilator", **uscita 1**. Giusto.
6. **Convertitore rotto o file mancanti:** vedi rilievo 1: **uscita 0**, nessun ERRORE.

### Frase dei giri (rilievo 09/1 e 10/1): corretta

Nuovo testo (r. 133-134): "Nei giri 2, 3 e 4 ogni giro ha trovato almeno un buco nuovo (4 revisori su 8 in tutto)".
Controllato con `grep -n` di `q.v|q2.v|qf.v|qc.v|qvf.v|Q5` in `gstack/01-08`: 01 e 02 nessuna riga; 03 solo
"fermati da Q5"; 04 trova `q.v` (r. 123-126); 05 trova `q2.v` (r. 41); 06 trova `qf.v` e la porta (r. 90-100);
07 nessuna forma nuova (rilievi su `qc.v` copia e sui fili); 08 trova `qvf.v` (r. 38). Quindi buchi nei giri 2, 3,
4, da 04, 05, 06, 08: 4 revisori su 8. Vero.

### Piano B (rilievo 09/3): corretto

Nuovo testo (r. 145-146): "fermare ogni `=` su una variabile che sopravvive al blocco, scritto dentro un blocco con
fronte direttamente o in una funzione o un task chiamati da lì". Ora copre `qvf.v` (`r2 = r1` dentro la funzione
`scrivi()` chiamata da `always @(posedge clk)`; `r2` è del modulo, sopravvive) ed è più ampio della regola principale,
quindi "più severo" è vero.

### Voce "Giro 5" in "Revisioni": giusta, tranne una parola

Esiti e conti uguali a 09 e 10 (09: pulito, 3 bassi; 10: pulito, 1 basso, la stessa frase). "Errore esplicito con
uscita diversa da 0" vale solo per due guasti su quattro (rilievo 1).

### Specialisti (`--all-specialists`, in fila)

| Specialista | Esito |
|---|---|
| testing | rilievo 1 (guasto del convertitore e file `.v` mancante: uscita 0) |
| maintainability | NO FINDINGS (la frase "errore esplicito" fa parte del rilievo 1) |
| security | NO FINDINGS (`rm -rf` su percorso fisso tolto; `mktemp -d` crea una cartella `0700` con nome unico) |
| performance, data-migration, api-contract, state-machines, simplification | NO FINDINGS |
| design | non applicabile (niente interfaccia) |
| cross-cutting | NO FINDINGS (due avvii insieme: provato, non si disturbano) |

### Audit dei casi limite (inline)

- Due avvii insieme: provato, nessun disturbo (prova 2).
- Misura fallita in Verilator o in `prova_q.py`: ERRORE e uscita 1 (prove 3-5).
- Convertitore che si rompe, file `.v` che manca: uscita 0 (rilievo 1).
- Cartelle in `/tmp` mai cancellate: ogni avvio lascia circa 7,8 MB (`du -sh`). Prima la cartella fissa si
  riscriveva. Nota senza voto: non cambia nessun risultato.

### Rilievo

#### 1. MEDIO — `misura_q5.sh` r. 14-16: un convertitore rotto viene scritto "FERMATO" e un file `.v` mancante "riga non trovata", sempre con uscita 0

Testo (righe non toccate dal diff, ma è la stessa correzione del rilievo 2):

```
14    grep -q "assign r_o = $var;" "$v" || { echo "$f $var: riga r_o non trovata"; continue; }
15    esito=$(python3 -I "$CONV" verilog "$v" --top q -o "$L/${f}_$var.fnx" 2>&1 | head -1)
16    if [ ! -s "$L/${f}_$var.fnx" ]; then echo "$f.v r_o=$var: FERMATO dal convertitore: $esito"; continue; fi
```

Nessuno dei due rami mette `errori=1`. Il codice di uscita del convertitore si perde nel `| head -1`.

Prove (tutte con `/tmp/r11/*.sh`, `diff` col programma vero = solo le righe dette):

| Guasto | Uscita del programma | Codice |
|---|---|---|
| copia identica dello script in `/tmp/r11/` (l'esempio del chiamante) | 10 × "q r2: riga r_o non trovata", su stderr `sed: can't read /tmp/r11/q.v` | **0** |
| `CONV=` a un file che non c'è (`d_conv.sh`) | 10 × "FERMATO dal convertitore: python3: can't open file ..." | **0** |
| convertitore che va in errore Python (`e_conv_crash.sh`, file che fa `raise RuntimeError`) | 10 × "FERMATO dal convertitore: Traceback (most recent call last):" | **0** |

Il convertitore distingue i due casi: un rifiuto vero esce con **2** e scrive "ERRORE: ..." (`converti.py` r. 1705-1707;
provato su `rsC.v`: "ERRORE: registro x: reset asincrono ... (S8c-bis)", uscita 2), un errore Python esce con **1**
(provato). Il programma li tratta uguali.

Perché conta: il documento dice che il prossimo passo è "rovesciare il controllo" e provarlo "con i cinque file sopra
nelle due varianti" (r. 136-139): lì il risultato atteso è proprio "FERMATO" su tutte e 10 le righe. Se il
convertitore nuovo si rompe, il programma scrive "FERMATO" 10 volte ed esce con 0, cioè sembra un successo. In più la
voce "Giro 5" (r. 186-187) dice "errore esplicito con uscita diversa da 0" come se valesse per ogni guasto.

Perché solo MEDIO e non ALTO: oggi nessun numero del documento è sbagliato (prova 1 e 2), e il guasto si legge nel
testo dopo i due punti ("Traceback", "can't open file"). Etichetta gstack: la regola letterale "exit 0 on err" della
skill direbbe CRITICAL; sulla scala del progetto lo voto MEDIO per i motivi detti. Fiducia 9/10 (riga citata, guasto
riprodotto).

Correzione proposta: togliere il `| head -1` dal comando, prendere il codice del convertitore, e scrivere "FERMATO"
solo se il codice è 2 e il messaggio comincia con "ERRORE:"; ogni altro caso "ERRORE del convertitore" con
`errori=1`. Mettere `errori=1` anche nel ramo "riga r_o non trovata". Prova: le tre righe della tabella qui sopra
devono dare ERRORE e uscita 1, e l'avvio normale le stesse 10 righe di `risultato_q5.txt`.

```
Pre-Landing Review: 1 issue (etichetta gstack: 1 critical per "exit 0 on err"; scala del progetto: MEDIO)
  CRITICO 0, ALTO 0, MEDIO 1, BASSO 0
Gate edits: none detected (a mano, gstack-gate-diff assente: nessun test, soglia o risultato atteso cambiato)
Voce esterna (Codex): non disponibile (not_installed): copertura mancante
```

---

## Parte 2: revisore esterno indipendente (stesso diff)

Domanda: le correzioni sistemano i rilievi e non portano errori nuovi? Ho guardato solo il diff, `misura_q5.sh`
intero, `prova_q.py`, la parte `main` di `converti.py` e, per contare chi ha trovato cosa, i rapporti 01-08 con
`grep`.

| Rilievo | Corretto? | Prova |
|---|---|---|
| 09/1 e 10/1: "in quattro giri ogni revisore" | **Sì** | `grep` su 01-08: buchi solo da 04, 05, 06, 08, nei giri 2, 3, 4 |
| 09/2: cartella fissa e "ACCETTATO" con misura fallita | **Sì per quello che dice il rilievo** (Verilator, `prova_q.py`, due avvii insieme) | prove 1-5 |
| 09/3: piano B senza funzione o task | **Sì** | testo r. 145-146, controllato su `qvf.v` |

Errori nuovi portati dal diff: nessuno che cambi un numero o una decisione. Il diff non tocca `risultato_q5.txt`,
la tabella, la regola principale né il convertitore; l'uscita del programma corretto è identica a quella salvata.

Rilievo del revisore esterno: **lo stesso del rilievo 1 della parte 1** (stessa causa, quindi un solo rilievo,
MEDIO). Trovato in modo indipendente partendo dall'esempio del chiamante: una copia dello script in `/tmp` non dà
ERRORE ma "riga r_o non trovata" con uscita 0, perché lo script cerca i `.v` accanto a sé.

Note senza voto:
- Le cartelle `/tmp/n5_q5.XXXXXX` restano dopo ogni avvio (7,8 MB l'una). Un `trap 'rm -rf "$L"' EXIT` le toglierebbe.
- "4 revisori su 8 in tutto" vuol dire 8 revisori nei giri 1-4 (01-08): giusto, ma si può leggere "8 nei giri 2-4".

## Cosa NON ho verificato

- I numeri del documento fuori dal diff (casi 1 e 2, reset): non rifatti, solo la tabella di Q5.
- Le affermazioni dei rapporti 09 e 10 diverse da quelle sopra (per esempio i comandi del revisore 10 su arcilator):
  non rifatte.

## Nota sull'indipendenza della parte 2

La parte 2 l'ha fatta la stessa istanza di Claude che ha fatto la parte 1, come chiesto da chi mi ha lanciato. Per
`CLAUDE.md` ("Il revisore è indipendente se riceve solo i file e la domanda, non le mie conclusioni") **non conta
come revisore esterno indipendente**: serve ancora un'istanza nuova che riceva solo il diff e la domanda.
