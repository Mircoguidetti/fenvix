# Revisione del piano della prova 18 (gstack `plan-eng-review`)

Target: `lab/exp18-segnale-contro-linux/PIANO.md` (nominato esplicitamente). Ramo `claude/agenti`. 14/12/2026.
Sessione di thread senza domande interattive: ai punti di approvazione ho scelto la raccomandazione, segnata
"deciso da Claude, da rivedere" (regola di `CLAUDE.md`, sezione gstack). Nessuna raccomandazione rientra nei casi 1-5
di "Autorizzazione" tranne lo swap su file e `drop_caches`, coperti dal "fai la misura" di Mirko e dichiarati nel
thread.

## Scope Challenge

- Cosa esiste già: `fenvixd.py` della prova 6 (pageout, force_empty, rilettura) si riusa in sola lettura, così
  l'azione di C è la stessa della variante S misurata nella prova 6. senpai (`facebookincubator/senpai`, 184 righe)
  si copia per B-press. Il banco KVM del ramo `claude/festive-planck-nqs3n9` misura Redis in VM: non serve qui.
- Complessità: 6 file nuovi (estrai, rigioca, regolatori, banco, analisi.py, analisi.sh) e 3 regolatori nuovi →
  supera la soglia (8 file o 2 classi). Struttura: "Original arrangement" tenuta, perché ogni file ha un compito
  diverso e i regolatori devono stare in un processo a parte dal rigiocatore (la loro CPU va misurata).
  Deciso da Claude, da rivedere. Nessun taglio di funzioni.
- Risultato: scope accepted as-is.

### Premesse (premise-table)
| Premessa | Prova | Esito |
|---|---|---|
| Le tracce non hanno tempi | schema parquet stampato il 14/12 (campi role, content, reasoning_content, tool_calls) | vera |
| Le cartelle SWE-agent sono vuote | `ls` delle 5 cartelle | vera |
| DeepSeek V4 Flash 98,8 tok/s, TTFT 1,29 s | artificialanalysis.ai, pagina providers (copia senza data di lettura) | fonte, data della copia non nota |
| cgroup v1, niente PSI per cgroup | `mount`, file del cgroup (`memory.pressure_level` solo) | vera |
| Parametri di senpai | `senpai.py` righe 173-180 | vera |
| Limite fisso con swap non uccide | sonda 4 (`risultati/sonde.txt`) | vera |
| Svuotamento con limite a 1 MiB | non provato; sostituito da pageout + force_empty (sonda 1) | corretta (F2) |
| Ogni sandbox ha immagine diversa → niente pagine condivise | strati di base comuni | falsa (F1) |
unverified=1 (data della fonte sui tempi del modello).

REALITY: premise-table finding 1 premessa falsa, 1 corretta, unverified=1 PIANO.md:35
REALITY: already-done pass nessuna prova precedente confronta segnale, limite fisso e regolatore su tracce eseguite (lab/exp3 confronta R con S su Vite, lab/exp9 K con S) lab/exp9-densita-vera/RISULTATI.md:15
REALITY: surface-check pass i file di cgroup v1 usati esistono (sonde) risultati/sonde.txt:1
REALITY: binding-decisions pass nessuna decisione registrata sul ramo; regole di CLAUDE.md rispettate CLAUDE.md:1
REALITY: numbers finding i numeri delle sonde sono [misurato], i tempi del modello [fonte], i tempi della prova [stima] PIANO.md:118
REALITY: deferred-asks pass la richiesta del coordinatore (RAM a parità di rallentamento; rallentamento a parità di RAM; ripristini; OOM) è tutta nel piano PIANO.md:18
REALITY: pr-count pass nessuna PR: commit sul ramo PIANO.md:1

## Rilievi e decisioni

1. [CRITICAL] (9/10) PIANO.md (rischi) — le immagini condividono strati di base: una pagina di cache è attribuita
   alla prima sandbox che la legge. La RAM per sandbox sarebbe falsata. **Correzione:** numero principale = RAM del
   cgroup padre `docker`. Accettata (deciso da Claude, da rivedere).
2. [CRITICAL] (9/10) PIANO.md ("Svuotare") — "limite a 1 MiB" non provato; in v1 l'abbassamento sotto l'uso può
   fallire con EBUSY. **Correzione:** pageout + force_empty di `fenvixd.py`, provati nella sonda 1. Accettata.
3. [CRITICAL] (8/10) PIANO.md (regola) — "a parità di RAM" con soli punti discreti non regge: i punti di A e B
   difficilmente cadono alla RAM di C. **Correzione:** interpolazione lineare sulle curve, più le curve intere.
   Accettata.
4. [INFORMATIONAL] (7/10) B-press — senza PSI per cgroup la pressione è stimata: fault × 77 µs (sonda 3). Scritto nel
   piano come limite. Accettata.
5. [INFORMATIONAL] (7/10) Ripristini d'urgenza — definizione vaga. **Correzione:** fault maggiori in più rispetto a N
   nello stesso passo, soglie 0 e 1.000. Accettata.
6. [INFORMATIONAL] (7/10) C+pre — non era detto se il tool aspetta la rilettura. **Correzione:** non aspetta (più
   severo per C+pre). Accettata.
7. [INFORMATIONAL] (6/10) Attese corte con TTFT fisso favoriscono C. **Correzione:** controllo con attese ×3 per il
   miglior B-inatt e C. Accettata.
8. [INFORMATIONAL] (6/10) Comandi non deterministici. **Correzione:** passi con codice d'uscita diverso tra le
   ripetizioni di N esclusi dalle statistiche per passo, contati. Accettata.

## Sezione 1, architettura
Flusso: `banco.py` → avvia 10 container (rete spenta) → avvia il regolatore della condizione (processo a parte) e il
campionatore → un rigiocatore per sandbox (`rigioca.py`) che alterna attesa del modello (sleep, con segnali dormi e
sveglia al regolatore) e tool (shell persistente / editor) → JSON per passo → `analisi.py`.
```
traiettorie.json -> rigioca.py --(dormi/sveglia)--> regolatori.py --(pageout, force_empty, limit)--> cgroup
       |                                                                                   ^
       +--> docker exec bash (shell persistente) / editor  ---- passi.json        campionatore 200 ms
```
Guasto realistico: il comando di un passo non finisce → limite di 180 s e uccisione della shell, poi nuova shell
(come OpenHands dopo un timeout). Rilievi: nessuno oltre 1-3.

## Sezione 2, qualità del codice
Riuso di `fenvixd.py` per import (non copia): una sola versione dell'azione di svuotamento. Rilievi: nessuno.

## Sezione 3, test
Aggiunti al piano: test dell'editor rigiocato (0, 1, 2 occorrenze; insert; undo), della funzione tempi, della scelta
del punto migliore su dati finti; prova di fumo per condizione. Value: protects=rigioco fedele dei passi;
fails_when=lo str_replace sostituisce più occorrenze; why_new=codice nuovo; seam=none; no_claim=fedeltà ai comandi.

## Sezione 4, prestazioni
Campionatore: 11 letture di `memory.stat` ogni 200 ms, trascurabile. CPU del regolatore misurata a parte.
Rilievi: nessuno.

## Voce esterna
Vedi in fondo (revisore esterno, istanza di Claude separata, solo file e domanda).

## Completion summary
- Step 0: scope accepted as-is. Rilievi: 3 critici, 5 informativi, tutti accettati e applicati a `PIANO.md`.
- Approval readiness: PASS (decisioni prese da Claude, da rivedere).

## Voce esterna, giro 1 (istanza di Claude separata, tipo Plan, solo file e domanda; finita entro i 5 minuti)
Codex non è installato: si usa il revisore di riserva della skill. Esito: VERDICT: FINDINGS, 4 ALTI, 3 MEDI, 1 BASSO.
Tutti accettati dopo controllo (nessuno smentito dai dati):
1. ALTO, C senza manopola e nessun esito se C non passa la soglia → C ha la manopola d (0/1/2 s); esito scritto.
2. ALTO, attese stimate corte che favoriscono C; controllo a attese lunghe facoltativo → obbligatorio (scala 3) per
   C, B-inatt e A-padre, più stima a tavolino. Il rilievo sulla pagina "Non-reasoning": difeso in parte (i token di
   ragionamento si generano alla stessa velocità e sono già contati); la pagina "Reasoning" non si è aperta.
3. ALTO, A troppo debole (un limite per sandbox) → aggiunta A-padre (limite fisso sul padre).
4. ALTO, finestra della media non definita → integrale GiB·s, sandbox cancellata a fine traiettoria.
5. MEDIO, ripristini senza refault dei file → aggiunti `workingset_refault_file/anon`.
6. MEDIO, 77 µs gonfia la pressione di senpai → B-press a 13 e 77 µs.
7. MEDIO, p99 su 4 passi → punti migliori ripetuti 3 volte e bootstrap.
8. BASSO, conteggio per linguaggio sbagliato → corretto (3 Python, 2 Go, 2 TS, 3 JS).
Le correzioni tornano a un revisore nuovo (giro 2).

## Voce esterna, giro 2 (nuova istanza di Claude, tipo Plan, solo file e domanda)
Esito: VERDICT: FINDINGS, 1 ALTO, 2 MEDI, 1 BASSO. Accettati tutti dopo controllo:
1. ALTO, B-inatt parte da T = 1 s: con la stima delle attese perde già il 21,2% del tempo d'attesa (T=0,1: 2,1%;
   T=0,5: 10,6%) → griglia T = 0,2 / 0,5 / 1 / 3 s.
2. MEDIO, `min_size` di senpai 100 MiB limita B-press → 1 MiB, scritto.
3. MEDIO, swap e `drop_caches` senza sì al passo preciso (CLAUDE.md punto 4): vero. Il "fai la misura" non basta per
   la regola. → domanda a Mirco; la misura aspetta il sì.
4. BASSO, contraddizione sulla rilettura nel tempo dei tool e conteggio dei passi → corretti.
Le correzioni tornano a un revisore nuovo (giro 3).

## Voce esterna, giro 3 (nuova istanza di Claude, tipo Plan)
Esito: VERDICT: FINDINGS, 1 ALTO, 1 MEDIO, 2 BASSI. Accettati dopo controllo:
1. ALTO, senza runtime la sandbox in attesa tiene solo cache; la sonda da 212 MiB era sintetica → vero (nessun
   processo in background nelle tracce). Correzione: runtime vero di OpenHands 0.62.0 in ogni sandbox, tool eseguiti
   dal suo server (provato: 656 MiB anonimi a riposo).
2. MEDIO, scala 3 senza B-press e con 2 N → aggiunti B-press e un terzo N.
3. BASSO, C+pre senza manopola → usa la d del C migliore.
4. BASSO, swap-in contato due volte → ripristini = pgmajfault + refault dei file; refault anonimi a parte.
Il container della sonda è stato cancellato. Le correzioni tornano a un revisore nuovo (giro 4).
Nota installazione: `pylatexenc` 2.10 e `func_timeout` non hanno wheel su PyPI; presi già compilati da conda-forge
(regola "solo pacchetti già compilati" rispettata). Una prima prova di compilarli da sorgente è stata bloccata.

## Voce esterna, giro 4 (nuova istanza di Claude, tipo Plan)
Esito: VERDICT: FINDINGS, 1 ALTO, 3 MEDI, 1 BASSO. Controllati il formato dei tempi, i campi dei cgroup e le opzioni di
OpenHands 0.62 (corretti).
1. ALTO, permessi incompleti (scritture nei cgroup di memoria dei container e del padre `docker`) e swap acceso prima
   del sì → vero. Nuova domanda a Mirco che copre tutto e dice chiaro che lo swap era già acceso.
2. MEDIO, il ripiego "senza swap" non risponde alla domanda → vero; scritto che senza swap la prova non si fa.
3. MEDIO, C+pre con preavviso corto non finisce la rilettura → difeso in parte: è una proprietà del segnale, non del
   banco; scritto nel piano. Sonda del runtime aggiunta a `risultati/sonde.txt`.
4. MEDIO, scala 3 senza A e con B-press parziale → aggiunti A (2 valori migliori), B-press completo e C+pre.
5. BASSO, elenco "non si potrà dire" contraddittorio → corretto.
