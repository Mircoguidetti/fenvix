# Revisione gstack del circuito e dei comandi AWS, giro 1

Skill `review` completa (full review, tutte le passate specialiste), fatta da un'altra istanza di Claude sulla copia con `graft.patch` del commit bfb70369. Rapporto del revisore, riportato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 0 medi, 1 basso.** Vale per il codice. Alcune prove lunghe non avevano ancora un esito.

## Rilievo
**BASSO, `try_copy.sh:14-18`: `make` cancella senza avviso le modifiche della copia non ancora salvate con `patch`.** Prova: `make`, una riga aggiunta a `fnx4_core.sv` nella copia, di nuovo `make`: esce con 0 e la riga non c'è più. Correzione proposta: confrontare la copia con `graft.patch` e fermarsi se è diversa. → **corretto**: ora si ferma con un errore (provato).

## Controllato e trovato giusto
- **Circuito:** nel core cambia solo l'attributo della cassetta; la copia ferma di K1 è identica al core di prima. `pair-k1` (parte 1/2: 1.021 programmi, 0 sbagliati) e `pair-k1-256` (2.042, 0 sbagliati, 1 rifiutato che vuole 316 posti) letti nei registri di GitHub. `places.py` e `form.py` rifatti. Cassetta sulla rete di Yosys: 7.947 letture sul posto scritto nello stesso ciclo, uscite uguali.
- **Prima di pagare:** `test_aws_finto.sh`, `regola.py --prova`, `fai_aws.py --controlla`, `fai_ponte.py --controlla`, il lint; `prova_design.py` (15 guasti visti), `prova_rapporti.py` (36 visti); `prova_design.py --taglia` con 18 × 18, 32.768 parole, 81 memorie, `256 lut` in 77 secondi; `prova_clock.py --solo` a 210 MHz. `lancia.sh` per 18 × 18: 486 URAM, 1.398 Block RAM, 870.400 LUT (senza il passaggio fra i clock, aggiunto dopo).
- **Sulla macchina:** casi `passa memoria uccisa forma`; `sulla_macchina.sh` rotto in 5 modi: quattro visti, uno (il contatore della memoria libera lasciato acceso) cambia solo un numero informativo. "Out of memory: Killed process" è la scritta di Red Hat 8, kernel 4.18.0 ([5188081](https://access.redhat.com/solutions/5188081), [5804881](https://access.redhat.com/node/5804881)); il sorgente di Rocky 8.10 non era leggibile da qui.
- **Corse inventate lette con `regola.py`:** memoria finita prima del piazzamento SENZA NUMERI; durante i rapporti non si decide; una forma diversa da quella chiesta non decide mai niente.
- **Spazio (Yosys):** core con cassetta nelle LUT e coda da 256 2.202 LUT e 4 Block RAM; cassetta in Block RAM e coda da 256 1.937 e 4,5; CL 3 × 3 nuova 32.869 LUT e 121,5 Block RAM.
- **Coda:** il conto a ogni ciclo e quello del compilatore uguali su 1.649 programmi a caso (code corte, al più 12 posti; quelle lunghe le copre `places.py`). I 6 cicli per liberare un posto sono 4 più i 2 registri della CL.

## Senza esito in quel momento
Prove 2, 5 e 6; `space_large.py` da rilanciare sulla versione nuova; che cosa fa Vivado con l'attributo si vede solo nella sintesi, e i rapporti lo contano.

## Passate
Tutte le sezioni della skill in sola lettura. La cartella `specialists/` ha una sola passata (`cross-cutting`), fatta dallo stesso revisore perché non poteva lanciare altri agenti: non è un lettore indipendente. Codex non è installato: per questo c'è il revisore esterno ([03b](03b-revisore-esterno.md)).
