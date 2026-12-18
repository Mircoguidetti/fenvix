# Revisione gstack `review`, giro 5 (full review, `--all-specialists`) della prova N5 passo 1 (18/12/2026)

- **Skill:** gstack `review`, file in `/tmp/gstack/review/` (gstack commit `c2a5f2a`, non installato in `~/.claude`),
  eseguita a mano. Modo "full review" con `--all-specialists`. Letti: `SKILL.md`, `sections/` (preamble,
  full-workflow, review-army, edge-case-audit), `checklist.md`, `references/` (blocker-gate, specialist-dispatch),
  l'elenco di `specialists/`.
- **Bersaglio:** ramo `claude/agenti`, `git diff a2727f4 HEAD` (un commit, `e793ea1`): 7 file, 375 righe cambiate
  (266 sono i rapporti 07 e 08). In più lo stato finale di `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e di
  `lab/rtl-fpga/n5-clock/prova-divisore/controesempi/` (nuovi `misura_q5.sh`, `risultato_q5.txt`, `qvf.v`; `qc.v`
  cambiato). Rapporti del giro 4 letti: `gstack/07-*.md`, `gstack/08-*.md`; di 01-06 solo cercato con `grep` chi ha
  trovato buchi di Q5. Nessun altro file di `gstack/` letto.
- **Regola rispettata:** nessun file del repo cambiato tranne questo rapporto. Miei programmi in `/tmp/g5s/`, uscite
  in `/tmp/g5_q5` e `/tmp/g5c`. Nessun commit.

## Cosa ho verificato (rifatto da me, Verilator 5.054)

1. **Tabella di Q5 (r. 122-131), comando del chiamante:** `source /home/claude/strumenti/ambiente.sh; bash
   lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_q5.sh`. Primo giro: 9 righe su 10 uguali; la riga
   `qvf.v r_o=r2` è uscita **vuota** con `FileNotFoundError: /tmp/n5_q5/qvf_r2.fnx`. Causa: un'altra sessione
   (processo con `/tmp/rev5`, visto con `pgrep -af misura_q5`) faceva girare lo stesso programma nello stesso
   momento e il suo `rm -rf /tmp/n5_q5` ha cancellato i miei file (rilievo 2). Rifatto con una copia del programma
   che cambia solo la cartella (`/tmp/g5s/misura_q5_privato.sh`, `diff` col programma: solo le righe `C=` e `L=`):
   uscita **identica byte per byte** a `risultato_q5.txt` (`diff`: nessuna differenza). Tutti e 10 i casi
   accettati, **5.061 / 5.092 / 5.006** ovunque.
2. **"Accettato" senza errore, in un secondo modo:** convertitore lanciato a parte sui 10 file generati: exit 0 per
   tutti, "3 registri, 1 ingressi, 2 uscite" (anche `qc.v`: il registro del sotto-modulo è dentro).
3. **I numeri in un secondo modo indipendente:** mio modello a mano (`/tmp/g5s/modello.py`: Verilator `y` legge
   `r2` nuovo, FNX-IR `y` legge `r2` di inizio ciclo, stessi ingressi casuali): 5.061 / 5.092 / 5.006 per `r_o = r2`
   e per `r_o = r1`. Uguale.
4. **`qc.v` (rilievi 07/1 e 08/2):** ora `r2` va alla porta `d` del sotto-modulo `reg1`, che lo registra. È davvero
   "porta di un sotto-modulo". Corretto.
5. **`qvf.v` (rilievo 08/1):** uguale al file del revisore esterno; accettato, 5.061 / 5.092 / 5.006. La regola
   proposta (r. 136-138) ora dice "direttamente o in una funzione o un task chiamati da lì". Corretto.
6. **Varianti `r_o = r1` (rilievo 07/2):** fatte da `misura_q5.sh` con `sed` e controllo `grep` della riga; in
   nessuna `r2` esce da un filo verso l'uscita. Corretto.
7. **r. 110-111 "MISURATO su `g.v`, `rsC.v`, `rsD.v` e `rp.v`" (rilievo 07/3):** convertitore su tutti e quattro:
   exit 2, messaggio S8c-bis, nessun `.fnx`. Vero.
8. **r. 116-118 (rilievo 07/4):** ora "letta da un altro blocco con fronte" e "i giri 3 e 4 ne hanno trovati altri".
   Corretto (nel codice è "nominata", `converti.py` r. 311-313; differenza piccola, senza voto).
9. **r. 179 "controllato con `grep -n`, sono 283-284, lasciato" (rilievo 08/3):** `grep -n` su
   `docs/rtl-fpga/controllo-piano/CONTROLLO.md` (a `HEAD` e ad `a2727f4`): le due frasi sono alle righe **283 e
   284**. Il revisore esterno sbagliava; il documento fa bene a lasciarlo. Anche "fase 1 chiusa: passa a questo
   lavoro" è alla r. 273: giusto.
10. **r. 140 "Sui sorgenti di PicoRV32 il controllo rovesciato trova 0 casi", con la regola allargata a funzioni e
    task:** in `/home/claude/strumenti/src-picorv32/picorv32.v` non c'è nessuna `function`; c'è un solo `task`
    (`empty_statement`, r. 214-218) con corpo vuoto (`begin end`), quindi l'allargamento non aggiunge casi. Lo 0
    dei giri 3 e 4 (05, 07, 08) vale anche per la regola di oggi.
11. **Fonti delle righe RIPORTATO (r. 140-141):** PicoRV32 0 casi in 05 (r. 41), 07 (punto 5), 08 (tabella); Rocket
    e FIRRTL in 07 (punto 6). Giuste.

## Cosa NON ho verificato

- La parte del documento fuori dal diff (casi 1 e 2, durata): solo letta.
- Che il controllo rovesciato, scritto davvero, non fermi i test della fase 1: non esiste ancora (il documento dice
  "non ancora provata" e "da verificare").
- Altri buchi di Q5 (nomi gerarchici, `task` che scrivono, generate): non cercati; il documento dice che la tabella
  non è completa.
- Se la corsa con l'altra sessione ha rovinato anche la sua uscita in `/tmp/n5_q5`: non controllato.

## Rilievi del giro 4: sono corretti davvero?

| Rilievo del giro 4 | Esito nel documento finale |
|---|---|
| 07, MEDIO 1: `qc.v` era `always @*`, la porta mancava | **Corretto** (punto 4) |
| 07, MEDIO 2: i file uscivano tutti da un filo | **Corretto** (punti 1 e 6) |
| 07, BASSO 3: `rs.v` al posto di `g.v` | **Corretto** (punto 7) |
| 07, BASSO 4: "letta da un altro blocco"; chi ha trovato cosa | **Corretto** (punto 8) |
| 08, ALTO 1: `qvf.v`, scrittura dentro una funzione | **Corretto** nella tabella e nella regola principale (punto 5); la frase del piano B no (rilievo 3) |
| 08, MEDIO 2: `qc.v` non è una porta | **Corretto**, e ora misurato anche il seme 23 (punto 4) |
| 08, BASSO 3: righe 284-285 | **Respinto con la prova giusta**: sono 283-284 (punto 9) |

## Passi della skill fatti

`~/.claude/skills/gstack/bin/` non esiste (`ls`: "No such file or directory"): **script assente** per ogni
`gstack-*`; ogni passo fatto a mano. Strumento Agent non disponibile: specialisti fatti da me in fila.

| Passo | Cosa dice la skill | Cosa ho fatto |
|---|---|---|
| Preambolo | `gstack-skill-load`, `gstack-skill-start` | script assente; modo degradato (interattivo, niente telemetria) |
| Step 0-1 base e ramo | `gh pr view`, fetch, `gstack-review-log`, `gstack-review-precision select`, `gstack-gate-diff` | base data dal chiamante `a2727f4`; script assenti; diff non vuoto, nessun file non tracciato |
| Step 1.5 piano | `plan-completion.md` | nessun piano legato né `TODOS.md`: "Plan completion audit: not run". Intento dal commit `e793ea1` e dai rapporti 07-08 |
| Step 2 checklist | `checklist.md`, `references/` | letti. **PR type: mixed** (Markdown + `.sh` + `.v` + `.txt`) |
| Step 2.5 bot | `greptile-triage.md` | nessuna PR: saltato |
| Step 3 diff e scansioni | `git diff`, `gstack-gate-diff`, `gstack-banned-terms`, learnings, ricerca web | diff letto tutto. Gate a mano: un programma di prova nuovo, nessuna soglia o prova allentata, vecchi `risultato_*.txt` lasciati. Script assenti. Ricerca web non servita |
| Step 4 passo critico | checklist passo 1 e 2 | Passo 1: SQL, LLM, enum non applicabili; shell (`misura_q5.sh`): nessun dato esterno nei comandi, percorso fisso; corse: rilievo 2. Passo 2: completezza e documentazione (rilievi 1 e 3) |
| Step 4.5 specialisti | `gstack-review-precision select --all-specialists`, Agent | script assente; DIFF_LINES = 375 > 200, quindi anche cross-cutting; in fila (sotto) |
| Step 4.7 QA | prove funzionali | fatte: punti 1-10 |
| Step 4.8 casi limite | `gstack-codex-probe`, voce esterna | `command -v codex` vuoto: `CODEX_MODE: not_installed`, voce esterna non disponibile (copertura mancante). Audit Claude inline (sotto) |
| Calibrazione | `gstack-review-precision gate` se CRITICAL ≥ 1 | 0 critici: non serve; rilievi verificati a mano (riga, testo, prova) |
| Step 5 / 5.8 | Fix-First, registro | sola lettura: nessuna correzione; il registro è questo file |

### Specialisti (`--all-specialists`, in fila)

| Specialista | Esito |
|---|---|
| testing | rilievo 2 (`misura_q5.sh` non controlla se Verilator o `prova_q.py` falliscono) |
| maintainability | rilievi 1 e 3 (frase "ogni revisore"; piano B) |
| security | NO FINDINGS (`rm -rf` solo su un percorso fisso in `/tmp`, nessun dato esterno) |
| performance, data-migration, api-contract, state-machines, simplification | NO FINDINGS |
| design | non applicabile (niente interfaccia) |
| cross-cutting | rilievo 2 (due sessioni sulla stessa cartella: provato oggi) |

### Audit dei casi limite (inline)

- Due esecuzioni insieme di `misura_q5.sh`: successo davvero durante questa revisione (rilievo 2).
- Fallimento di una misura: il programma stampa lo stesso "ACCETTATO" con i numeri vuoti e finisce con exit 0.
  Non dà numeri sbagliati: la riga vuota e l'errore si vedono (rilievo 2).
- Variante `r_o = r1` su `q.v`: `r2` passa ancora dal filo `rr` verso `y`; va bene, è la strada che `q.v` prova.

## Rilievi

### 1. BASSO — r. 133-134: "In quattro giri ogni revisore ne ha trovato uno nuovo" non è vero

Prova (`grep` di `Q5` in 01-06, più 07 e 08): giro 1 (01, 02): nessun buco di Q5 (0 righe su Q5). Giro 2: 03 (gstack)
nessuno ("controesempi ... fermati da Q5"), 04 trova `q.v`. Giro 3: 05 trova `q2.v`, 06 trova funzione e porta.
Giro 4: 07 nessuna strada nuova (rifà la porta del giro 3 e fa le varianti senza filo), 08 trova `qvf.v`. Quindi i
buchi sono venuti in tre giri (2, 3, 4) e da 4 revisori su 8, non da "ogni revisore". La conclusione della frase
("un controllo che elenca le forme una per una resta aggirabile") resta giusta: in ognuno dei giri 2, 3 e 4 è
uscita una forma nuova. Correzione: "Nei giri 2, 3 e 4 è uscita ogni volta una forma nuova".

### 2. BASSO — `misura_q5.sh` r. 7 e 16-18: cartella fissa cancellata a ogni avvio, e nessun controllo se la misura fallisce

Testo: r. 7 `L=/tmp/n5_q5; rm -rf "$L"; mkdir -p "$L"`; r. 17-18 `r=$(for s in 7 11 23; do python3 -I ... | grep -o
"[0-9]*$"; done | paste -sd/)` e subito `echo "$f.v r_o=$var: ACCETTATO ..., differenze semi 7/11/23: $r"`.

Prova (successo oggi): un'altra sessione ha avviato lo stesso programma mentre girava il mio; il suo `rm -rf
/tmp/n5_q5` ha cancellato `qvf_r2.fnx` fra il controllo `-s` e `prova_q.py`. Uscita: `qvf.v r_o=r2: ACCETTATO dal
convertitore, differenze semi 7/11/23: ` (vuoto) più tre `FileNotFoundError`, e il programma finisce con exit 0.

Perché solo BASSO: i numeri del documento escono identici rifacendo la prova da sola (punto 1) e in un secondo modo
(punto 3); un fallimento si vede (riga vuota o con meno di tre numeri, errore stampato), non dà un numero sbagliato.
Correzione: cartella propria (`L=$(mktemp -d)`), e controllare che Verilator e `prova_q.py` finiscano bene e che ci
siano tre numeri, altrimenti stampare "MISURA FALLITA" ed exit 1.

### 3. BASSO — r. 144-146: il piano B non dice "anche in una funzione o un task", quindi "più severo" non è vero alla lettera

Testo: "**Piano B** ...: fermare ogni `=` dentro un blocco con fronte su una variabile che sopravvive al blocco (più
severo ...)". La regola principale (r. 136-137) dice "direttamente o in una funzione o un task chiamati da lì"; il
piano B no. In `qvf.v` il blocco è `always @(posedge clk) scrivi();` (r. 5): nel blocco non c'è nessun `=`, che sta
nella funzione (r. 3). Letto così, il piano B lascia passare `qvf.v`, che la regola principale ferma: è lo stesso
buco del rilievo ALTO 08/1, corretto nella regola principale ma non qui. Perché BASSO: è un piano di riserva, dichiarato
"da misurare", e il lettore può capire che vale la stessa portata della frase prima. Correzione: "fermare ogni `=`
dentro un blocco con fronte, o in una funzione o un task chiamati da lì, su una variabile ..." e provarlo con gli
stessi cinque file.

## Esito

```
Pre-Landing Review: 3 issues (0 critical, 3 informational)
  CRITICO 0, ALTO 0, MEDIO 0, BASSO 3 (rilievi 1, 2 e 3)
Gate edits: none detected (a mano, gstack-gate-diff assente)
Voce esterna (Codex): non disponibile (not_installed): copertura mancante
```

**PULITO** (zero critici, zero alti). I sette rilievi del giro 4 sono corretti (il basso 08/3 respinto con la prova
giusta: le righe sono 283-284). I numeri della tabella di Q5 escono identici rifacendo `misura_q5.sh` (in una cartella
mia, dopo una corsa con un'altra sessione) e in un secondo modo con un modello a mano; il convertitore accetta tutti e
10 i casi con exit 0. Il dato su PicoRV32 vale anche per la regola allargata a funzioni e task. Il documento non
presenta come provato niente che non lo sia: la tabella è detta non completa e la soluzione non ancora provata.
Restano tre bassi: una frase che esagera chi ha trovato i buchi, il programma di misura che non regge due esecuzioni
insieme e non segnala un fallimento, e il piano B che non nomina funzioni e task.
