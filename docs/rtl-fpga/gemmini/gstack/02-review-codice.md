# Review del codice di Gemmini (gstack `review`, full, `--all-specialists`)

Cosa ha verificato: il codice in `lab/rtl-fpga/gemmini/` (senza `risultati/`), diff da 5b4288c più i file nuovi.
Cosa NON ha verificato: i moduli di fase 1 e di idee-fable che il codice usa da fuori (non sono di questo lavoro).

## Specialisti (9, in parallelo, ognuno con solo checklist e codice)
testing, maintainability, security, performance, simplification, state-machines, reliability, api-contract,
data-migration. Design non lanciato: nessun file di interfaccia (nessun HTML/CSS/UI).

SPECIALIST REVIEW: 12 rilievi (0 critici, 12 informativi; 2 consigli) da 9 specialisti. security e state-machines: NO FINDINGS.

| # | Rilievo | Fonte | Esito |
|---|---|---|---|
| 1 | La cache di installa-gemmini.sh non salta mai: compila.sh riscrive sempre rom.img | data-migration + reliability + maintainability (CONFERMATO da 3) | Corretto: compila.sh sostituisce rom.img solo se cambia (`cmp`). Provato: due compilazioni, stessa md5 e stessa data |
| 2 | La cache ignora MidasFinto.scala, prepara_fir.py, togli_plusarg.py | maintainability + reliability | Corretto: aggiunti ai controlli `-nt` |
| 3 | "minstret" nel resoconto di `--controllo` viene da MMIO[5], che il programma non scrive | maintainability + reliability | Scritto nel docstring di prova_gemmini.py e nei risultati che minstret non vale nulla. Il programma NON si cambia ora: L4 e L5 girano con questa ROM, e cambiarla renderebbe la ROM nel repo diversa da quella provata |
| 4 | ErroreConcat esce con traceback e codice 1 invece di "ERRORE:" e codice 2 di converti | api-contract | Corretto: il wrapper la rilancia come converti.ErroreConversione. Provato con un array_concat rotto |
| 5 | Il test non usa le opzioni di converti (manca loc): il ramo della posizione non è provato | testing | Corretto: il test usa `--hw-flatten-modules --mlir-print-op-generic --mlir-print-debuginfo` e controlla che la loc passi a 2 costanti e all'array_create |
| 6 | Rami d'errore di riscrivi senza test | testing | Corretto: 4 casi nuovi (costante non i1, campo non true/false, conteggio, rientro diverso); provato che ognuno arriva al suo messaggio |
| 7 | Senza circt-opt nel PATH il test cade con FileNotFoundError | testing + reliability | Corretto: messaggio chiaro e uscita 1. Provato con PATH vuoto |
| 8 | Commento di main.c indica il file sbagliato per controllo_atteso | maintainability | Corretto (atteso.py) |
| 9 | verilator_solo.py usa converti._esegui (privato) | maintainability | Lasciato, con motivo: _esegui imposta LD_LIBRARY_PATH per firtool; copiarlo duplicherebbe codice di fase 1, e fase 1 non si tocca |
| 10 | spente_gemmini.top20 è O(istanze × op) | performance | Lasciato, con motivo: 6,5 s su 102 s (MISURATO dallo specialista); risultato giusto; è uno script da lanciare una volta |
| 11 | [CONSIGLIO] togli_plusarg.py ha un `__main__` senza chiamanti | simplification | Lasciato: è l'uso a mano documentato, 4 righe |

Punteggio specialisti: 10 − 12 × 0,5 = 4/10 prima delle correzioni (solo informativi).

## Controllo dei casi limite (passo 4.8, nel thread principale)
- prepara_fir.py su un FIRRTL senza plusarg_reader: si ferma (SystemExit) se non trova DEFAULT; già nel test.
- array_concat.riscrivi su testo senza concat: restituisce il testo e 0 (prima riga della funzione).
- atteso.py: la saturazione int8 non scatta mai con valori −2..1 (|c| ≤ 64), quindi il valore atteso non dipende da come Gemmini arrotonda.

## Dopo le correzioni
`test_gemmini.py`: "tutto giusto" (MISURATO). `bash -n` su installa-gemmini.sh e compila.sh: ok.

## Revisore esterno
(sotto, giro per giro)

### Giro 1 (revisore nuovo, solo file e domanda): PULITO, 0 critici, 0 alti, 0 medi, 2 bassi
Ha provato: test giusti; codifica ISA uguale a gemmini.h di gemmini-rocc-tests 1a1a1c6; ROM ricompilata identica;
modello Python delle istruzioni e programma C indipendente danno 0x6dbde01e; il convertitore sul testo riscritto dà
83.694 op, 8.896 registri, 161 memorie (come le nostre misure).
- BASSO 1: il docstring di prova_gemmini.py prometteva "codice 2" anche per questo script; vale solo per
  converti_gemmini.py (prova_rocket.main non cattura l'errore). Corretto il testo.
- BASSO 2: il commento di MidasFinto.scala diceva che SynthesizePrintf non genera hardware; genera una printf (solo
  stampa, scartata dal convertitore). Corretto il testo.

### Giro 2 (revisore nuovo): PULITO, 0 critici, 0 alti, 0 medi, 1 basso
Ha provato in più: verilator_solo su piccolo e serie dà 0x6dbde01e (GIUSTO, mcycle 12.453 e 12.435); il .fnx di
converti_gemmini.py è identico byte per byte a quello usato nelle misure.
- BASSO: le classi e i FIRRTL non si rifacevano se cambiavano fnx-classi o il jar di rocket-chip. Corretto.

### Giro 3 (revisore nuovo, solo i due script di installazione): PULITO, 0 critici, 0 alti, 2 medi, 1 basso
- MEDIO 1: prepara_fir.py scriveva p.fir direttamente; un p.fir a metà sarebbe stato preso per buono. Corretto: file
  temporanei e rinomina, p.fir per ultimo. Provato: uscita identica byte per byte ai p.fir/p.anno.json esistenti.
- MEDIO 2: i sorgenti di Gemmini e lo script stesso non erano nei controlli. Corretto: aggiunti.
- BASSO: installa-rocket.sh ricompila sempre fnx-classi, quindi dopo di lui Gemmini rifà tutto. Lasciato, con motivo:
  costa solo tempo (circa 80 s MISURATO per l'installazione intera), mai un risultato sbagliato; fase 1 non si tocca.

### Giro 4 (revisore nuovo, sulle correzioni del giro 3): PULITO, 0 rilievi provati
Ha provato 8 casi con un java finto e gli strumenti veri: installazione da zero, secondo giro senza cambi (0 chiamate a
java), cambio di fnx-classi, commento in main.c (ROM uguale, niente da rifare), ROM diversa (si rifanno solo le due
cartelle che la usano), cambio di prepara_fir.py, elaborazione fallita e prepara_fir fallito (nessun p.fir rimasto).

**Esito: 4 giri; rilievi per giro: (0C 0A 0M 2B), (0C 0A 0M 1B), (0C 0A 2M 1B), (0C 0A 0M 0B). Ultimo giro PULITO.**

## Secondo pezzo: occupazione_rs.py e classifica_mai_stretti.py (review completa, `--all-specialists`)
9 specialisti: security, performance, simplification, state-machines NO FINDINGS; 9 rilievi informativi dagli altri
(raggruppati):
| Rilievo | Fonte | Esito |
|---|---|---|
| Il file dei permessi si scriveva anche con nomi DA GUARDARE (i commenti `#` si scartano: sarebbero diventati permessi) | data-migration + maintainability + api-contract (CONFERMATO da 3) | Corretto: con un nome da guardare si esce senza scrivere il file |
| Errori di verifica_mai_stretti.py ingoiati (codice e stderr non letti; con elenco vuoto usciva 0) | testing + maintainability + reliability + api-contract (CONFERMATO da 4) | Corretto: codice diverso da 0/1 o stderr non vuoto ferma con il traceback |
| Conteggi "ambiguo" sovrascritti invece che sommati | data-migration + api-contract | Corretto (somma) |
| Nessun test dei file nuovi | testing | Corretto: `analizza` separata e provata (righe vere, ambiguo, più di 8 nomi, riga non capita), `unita`, e 4 casi su file (regreset non ammesso, .fir mancante con elenco pieno e vuoto, caso buono) |
| vl_leggi che ritorna NULL darebbe un errore poco chiaro | maintainability | Corretto: messaggio chiaro |
`test_gemmini.py`: tutto giusto (MISURATO). Il file dei permessi sull'elenco della prova da fermo è uguale a prima.

### Revisore esterno, giro 1 sui due script: PULITO, 0 critici, 0 alti, 0 medi, 1 basso
Ha controllato in modo indipendente la classificazione sul .fir vero (226 nomi a doppia corrispondenza, i 153 `ram`,
nessun `reg ... with reset`), l'eccezione `copy_addr_data` e /tmp/rs8.json.
- BASSO: un nome di ECCEZIONI era accettato anche se verifica non lo trovava (percorso non trovato). Corretto:
  l'eccezione vale solo se il tipo è `regreset`; caso aggiunto al test.

### Revisore esterno, giro 2 sui due script: PULITO, 0 critici, 0 alti, 0 medi, 1 basso
Ha rifatto la classificazione in modo indipendente (5.440 nomi per prefisso, 599 esatti, nessuno coperto da wire o
node più lunghi) e provato i casi negativi.
- BASSO: se il giro fallisce, un file di uscita di un giro precedente resta com'è. Lasciato, con motivo: il file dei
  permessi finirà nel repo, e lo script non deve cancellare file del repo (regola di Mirko); il giro fallito esce con
  codice 1 e dice "file non scritto", e la prova si rifà solo dopo un giro riuscito.

**Esito dei due script: 2 giri; (0C 0A 0M 1B), (0C 0A 0M 1B, lasciato con motivo). Ultimo giro PULITO.**
