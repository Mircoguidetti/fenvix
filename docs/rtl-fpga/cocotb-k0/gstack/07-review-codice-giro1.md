# 07: review sul codice e sui risultati di K0 (cocotb), giro 1 (23/12/2026)

- **Skill:** gstack `review` 1.113.3.0, non modificata. Revisore nuovo, sola lettura (scritto solo questo file).
- **Bersaglio:** commit `d580ac29`, base `HEAD~1` (`8db71281`): 22 file, 1.766 righe aggiunte. Nessuna PR.

## Esito: PULITO. Critici 0, alti 0, medi 0, bassi 4

Pre-Landing Review: 4 issues (0 critical, 4 informational). Gate edits: none (`gstack-gate-diff`: 1 elencato, 0 da leggere).

Nessuno dei quattro tocca il numero di K0 (36,6 e 36,3 µs) né le prove P1-P10.

## Rilievi

**B1. BASSO (sicurezza 9/10): "solo clock, 4 µs" non è contato come dice il testo, e non è tutto clock di cocotb.**
`RISULTATI.md` r. 55, 60 e 89-90; `analisi.py` r. 34.
- R. 60 dice che la tabella conta "il tempo in più rispetto al banco SystemVerilog", tolto l'avvio. Per questa voce il
  programma toglie solo l'avvio: `'cocotb, solo clock': t['rtl-solo_clock'] - avvio`. Dentro c'è anche Verilator che
  simula il chip. Il piano lo dice (r. 124: "Comprende il chip fermo in reset, quindi è un tetto"); `RISULTATI.md` no.
  Anzi, r. 90 dice "quei 4 sono il clock di cocotb, che con quel comando si può non dare".
- Prova (MISURATO): lo stesso chip fermo in reset, stesse opzioni, 621.533 fronti, clock in SystemVerilog, **senza
  cocotb** (`/tmp/rev-cod-gstack/tb_reset.sv`): 10 corse da 0,35 a 0,52 s, media 0,43 s = **0,7 µs per ciclo** (0,6-0,8).
  Quindi circa un sesto dei 4 µs non è cocotb.
- Effetto: piccolo. Con 3,3 µs la riga di lr10 passa da 2,80 a 2,83.
- Correzione: a r. 55 e 60 scrivere che da questa voce è tolto solo l'avvio e che è un tetto; a r. 90 "quasi tutti".

**B2. BASSO (9/10): niente controlla che `gus-base` sia davvero il guscio.** `k0.py` r. 164-171.
- È lo stesso buco del rilievo 2 del revisore esterno nel giro 3. P9 lo chiude per gli eseguibili di cocotb
  (`coco-rtl`, `coco-gus`), non per i due del banco SystemVerilog (`obj-vpi-rtl`, `obj-vpi-gus`).
- Prova: ho messo il chip al posto del guscio in `obj-vpi-gus` e chiamato la funzione della misura:
  `corsa_base('scambio','gus-base','gus')` → `(1.01, None)`, cioè "corsa buona", in 1 s invece di 30. Il modo 2 della
  serie 1 passerebbe da 46,5 a circa 96 µs e nessuna regola ferma la misura.
- **Oggi lo scambio non c'è:** l'eseguibile vero senza `+FNXM` si ferma con "guscio: manca +FNXM=programma.fnxm".
- Correzione: in P9 lanciare senza `+FNXM` anche i due `obj-vpi-*`: il guscio deve fermarsi, il chip no.

**B3. BASSO (10/10): in `analisi-serie2.txt` una media sta fuori dal suo minimo-massimo.** `analisi.py` r. 51-62.
- Prova, r. 23 del file: `modo 2 meno modo 1   19.96   da 21.38 a 25.04 (3)`. Una media non può stare sotto il minimo.
- Causa: la media usa 5 corse per il chip e 3 per il guscio; il minimo e il massimo usano solo le prime 3 ripetizioni.
  Sulle stesse 3 ripetizioni la media è 23,29 (serie 2) e 11,53 (serie 1, dove è scritto 9,86).
- Effetto: `RISULTATI.md` non riporta questa differenza, ma il file nel ramo sì. Lo stesso vale per tutte le voci che
  mescolano varianti da 3 e da 5 corse (modo 2, variabile a 0, solo clock col guscio).
- Correzione: per quelle voci fare la media sulle ripetizioni comuni, oppure scrivere accanto "media su 5 e 3 corse,
  intervallo sulle prime 3".

**B4. BASSO (9/10): i conti accettano una serie interrotta senza dirlo.** `analisi.py` r. 13-17, `k0.py` r. 196-213.
- Se una corsa non passa, `misura` esce con 1 ma lascia in `misure.csv` le righe già scritte. `analisi.py` controlla che
  ci siano tutte le varianti, non quante corse hanno.
- Prova: solo la prima ripetizione della serie 1 (11 corse su 47) → uscita 0 e "cocotb, banco (modo 1) 48.50". Il
  numero ufficiale della stessa serie è 36,63.
- **Le due serie nel ramo sono complete** (47 righe l'una: 5 o 3 per variante) e `rifai.sh` si ferma prima dei conti.
  Il caso c'è solo lanciando i comandi a mano, come è stato fatto per le due serie.
- Correzione: `analisi.py` pretende 5 o 3 corse per variante e se no esce con 1.

## Risposte alle domande

1. **Il codice fa quello che dice? Sì.** `banco.py` confrontato riga per riga con `tb_base.sv` e `tb_traccia.sv`: stessa
   memoria, tempi e impronte. Rifatte due corse di `banco` sul chip: tutti i valori attesi, in 19,8 e 28,8 s.
2. **Una prova P1-P10 può passare quando non dovrebbe? Non ci sono riuscito.** `giudica` provata con XML finti: caso
   buono, uscita 1, due test, test saltato, `failure`, `error`, file vuoto. Accetta solo il primo. Con
   `COCOTB_TESTCASE` e `COCOTB_TEST_FILTER` già nell'ambiente si ferma, non passa. Il buco è solo nella misura (B2).
3. **`RISULTATI.md` dice il vero? Sì, tranne la voce di B1.**
   - `analisi.py` e `analisi.awk` rilanciati sui due csv: uscite identiche a quelle nel ramo. I csv, `prove.txt` e
     `macchina.txt` sono byte per byte quelli delle cartelle di lavoro.
   - Tornano tutte le righe delle due tabelle, gli intervalli, il 5%, "meno dell'1%", le mediane 38,2 e 34,2, e lr10
     (rifatto con un conto mio, anche 1,85-2,16).
   - Tornano le citazioni: UVM 9-12,6 µs, 20/114/200 µs, C6, e la variabile a 1 solo per GHDL, NVC e Verilator
     (`runner.py` r. 1076, 1219, 1460).
   - R. 44 ("se entrasse in quello stesso ciclo, cicli e impronta sarebbero diversi") era senza prova: l'ho fatta.
     Scrivendo gli ingressi un ciclo prima: **481.536 cicli** e impronta `5e552bce3771c8df`. La frase è vera.
4. **Limiti rispettati? Sì.** Solo le due cartelle permesse; i file di G0 usati sono uguali al commit 7e39d9e0;
   `pico.fnxm` ha l'impronta `924658ef…`; cocotb 2.0.1 in un ambiente suo; solo le 6 uscite; niente K1 e K2; nessun
   segreto nel diff.

**Correzioni del giro 3 del piano, controllate:**

| Rilievo del giro 3 | Adesso |
| --- | --- |
| medio: cicli di `solo_clock` | corretto. `solo_clock` e `conta_clock` usano la stessa funzione `dormi` e la stessa costante; P10 conta 621.533 fronti |
| basso 2: scambio chip/guscio | corretto per cocotb (P9 nei due versi), non per il banco SystemVerilog: B2 |
| basso 3: corsa cronometrata valida solo se passata | corretto: `k0.py` r. 212-213, e "G0 base: OK" per il banco SystemVerilog |
| basso 4: scarto della differenza | corretto: "il segno cambia, non si distingue dal rumore" |
| basso di gstack: due serie nella stessa frase | corretto: `PIANO.md` r. 118-119 |

## Note (non sono rilievi)

- **Corse sparse:** nelle mie corse il tempo di CPU è uguale al tempo totale (19,65 su 19,78 s). Quindi il programma
  non stava aspettando: la macchina andava più piano. La causa resta non trovata, come scrive `RISULTATI.md`.
- **"I due orologi tornano entro l'1%"** vale per le medie; nelle singole corse lo scarto arriva al 3,9%
  (`rtl-solo_clock` 5, serie 1), sempre sotto il 5% del piano.
- **"Il nostro Python è circa il 5%"** conta solo `banco.py`. Con `leggi` e `rispondi` di `test_pico.py`, su porte finte,
  sale di 0,5-0,8 µs: circa il 7%. "Quasi tutto è cocotb" resta vero.
- `PIANO.md` r. 54 e 151 nominano `misura.py`, `prove.py` e `costruisci.py`: adesso sono un file solo, `k0.py`.
- `RISULTATI.md` non ha ancora la tabella dei giri di revisione del codice, che `CLAUDE.md` chiede a lavoro finito.

## Come ho seguito la skill

- **Letto:** `SKILL.md`, `preamble`, `plan-completion`, `review-army`, `edge-case-audit`, la lista `cross-cutting`, il
  `blocker-gate` e, di `full-workflow`, i passi 3-5. Quella sezione dice di saltarla in sola lettura: usate solo la
  scansione dei gate e le prove brevi. `shared-code-reuse` non serve: nessun rilievo saltato in passato.
- **Lettura trasversale: fatta da me**, perché qui non posso lanciare agenti. È una copertura più debole di quella che
  la skill chiede (un lettore separato).
- **Voce esterna della skill: non disponibile** (Codex non installato). Il revisore esterno lo lancia chi mi ha chiamato.
- **Non fatto:** avvio, fine e registro della skill (niente telemetria/onboarding), correzioni, commit, push, GitHub.
- **Scope Check: CLEAN.** Intento: K0. Diff letto tutto. Piano: test, prove, misura, conti e `rifai.sh` fatti; cambiato
  solo `k0.py` al posto di tre file. Mancano le revisioni del codice, che sono in corso.
- **Prove mie** in `/tmp/rev-cod-gstack/`, al massimo 2 corse insieme.

## Cosa NON ho verificato

- P1-P10 per intero: non rilanciate (ho riletto `prove.txt` e rifatto `banco` sul chip). Nessuna corsa di cocotb sul guscio.
- Le misure a macchina libera e la causa del modo 2.
- Il ramo "misura" di `rifai.sh` solo con un Python finto: esce 0 con i codici 0, 3-0 e 3-3; esce 1 con 1 e 3-1, come deve.
