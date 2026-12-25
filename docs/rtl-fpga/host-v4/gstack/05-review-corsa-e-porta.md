**Corsa: 0 critici, 0 alti, 1 medio, 0 bassi. PULITO. Porta: 1 critico, 1 alto, 1 medio, 1 basso. NON PULITO**

# Revisione della corsa (secondo giro) e della porta verso la CL (primo giro), 25/12/2026

Skill gstack `review`, revisione completa in sola lettura. Codice al commit 6ca363c5, esportato e provato in una copia fuori dal repository. Qui ho scritto solo questo file.

**Risposta breve**
- **Corsa:** tutti i rilievi dei rapporti `04-*` e `04b-*` sono chiusi, tranne uno chiuso quasi del tutto (M1). Quello che resta dà un errore chiaro, mai un valore sbagliato.
- **Porta:** i 5 passi del `reset` sono giusti e le attese che ho guardato finiscono. Ma c'è un caso in cui un valore sbagliato esce senza errore (C1): una FPGA che non risponde più.
- **Prove:** guardano davvero il circuito costruito. Con i core che ignorano il reset, `reset.py` lo vede. C'è un buco: il conto delle riletture nelle FPGA può essere rotto e la prova dice "giusto" (A1).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove:** la corsa sul modello; la porta sulla CL intera in Verilator; 26 guasti di `faults.py`; 14 guasti miei nella libreria; 2 guasti miei nel circuito; le correzioni proposte per C1 e M1.
- **Verificato solo leggendo:** le regole di `SCAMBIO.md` §4 e di `CL.md` §4 contro `cl.c`; il circuito `fnx4_cl.sv`; l'SDK di AWS per il numero del DMA.
- **NON verificato:**
  - la F2 vera e la shell vera;
  - gli altri guasti di `faults.py`;
  - `map.py --change` intero: ho cambiato solo 5 numeri;
  - i gruppi `runs`, `q` e `deliver` di `map.py`;
  - PicoRV32 intero (fatti 200 cicli sulla CL);
  - il caricatore, già rivisto.

## Rilievi della porta

### C1, CRITICO: una FPGA che non risponde più dà un valore sbagliato, senza errore
**Dove:** `src/cl.c:61-72`, `read_one`. Le letture di meno di 4 parole passano dai registri, e nessuno guarda se la risposta è tutta a 1.
**Contratto:** `SCAMBIO.md` §4 regola 7.1: se la CL non risponde, la shell può dare `0xFFFFFFFF`. `cl_check` lo sa già e lo controlla, `read_one` no.
**Prova:** programma `counter`, 3 cicli, poi la scheda smette di rispondere (guaio `DEAD` del banco, lo stesso di `dead_load`), poi si legge il registro per nome:
```
counter               | alive: read q 0x3            dead card: read gives 0xffff code 0
wide input and output | alive: read q 0x2fdfffdfffd  dead card: read gives 0xffffffffffff code 0
```
**Conseguenza:** `fnxrt_read` torna "tutto bene" con un valore inventato. Succede se la larghezza del nome è un multiplo di 16 bit; con le altre il nucleo si ferma, ma dice "bits set above the width". Una lettura più lunga passa dal DMA, che nel banco dà errore: la fotografia si è fermata.
**Quanto è probabile:** poco, serve una scheda che cade fra una corsa e una lettura. È CRITICO perché la scala dice così: risultato sbagliato senza errore.
**Perché le prove non lo vedono:** `dead_load` prova solo il caricamento.
**Correzione, provata in una copia:** se la parte bassa è tutta a 1, rileggere l'identità; se è tutta a 1 anche quella, errore "does not answer: load its AFI again". Con questa la lettura dà l'errore 7 con quel testo, e 20 sequenze sulla CL restano RIGHT. Aggiungere una lettura per nome a `dead_load`.

### A1, ALTO: la prova della mappa dice "giusto" anche se le FPGA non contano le riletture
**Dove:** `tests/map.py:348-367`, `group_rereads`. Guarda solo che il totale sia più di 0, ma nel totale c'è anche il conto dell'host, che da solo basta.
**Contratto:** `SCAMBIO.md` §7: il registro 22 va scritto accanto a ogni risultato. `PIANO.md` §7, prova 6: ogni numero provato sul circuito, e ogni numero cambiato deve essere visto.
**Prova:**

| Che cosa ho rotto | Esito di `map.py --groups rereads` |
| --- | --- |
| niente | `[0, 6876]`, RIGHT |
| nel circuito: il registro 22 resta sempre a 0 | `[0, 6732]`, **RIGHT** |
| nella mappa: 22 diventa 24, che non esiste | **missed**, RIGHT |
| nella mappa: 22 diventa 31 | **missed**, RIGHT |
| in `cl.c`: il conto delle FPGA non si somma | **missed** (anche con `cl.py`) |
| in `cl.c`: il conto dell'host non si somma | **missed** |

`map.py --change` prova solo 21 e 23. Il 21 si vede perché è un altro contatore, che non è a 0.
**Conseguenza:** oggi il codice è giusto. Ma se K1 o E3 rompono quel contatore nessuna prova se ne accorge, e il numero accanto ai risultati sarebbe troppo basso. È il numero che dice quanto fidarsi del CRC.
**Correzione:** leggere il registro 22 di ogni FPGA e il conto dell'host a parte; chiedere che siano tutti e due più di 0 e che la somma sia quella della libreria. Aggiungere i due guasti di `cl.c` a `faults.py` e il numero 24 a `INSTEAD`.

### M2, MEDIO: `map.py --change` dice RIGHT anche se non è stato costruito niente
**Dove:** `tests/map.py:415` e `:425`. Conta come "visto" qualunque riga `DIFFERENT`, anche "does not build", e nessuno prova prima la mappa non cambiata.
**Prova:** con la cartella dell'SDK che non esiste:
```
seen   V4_MAX_VCPL = 65534 ... RuntimeError does not build: ... fpga_dma.h: No such file
70 numbers; 7 of 7 changes seen
RIGHT
```
Nello stesso ambiente la mappa **non cambiata** dà `WRONG: 1`, e `faults.py` si ferma e lo dice.
**Conseguenza:** su una macchina preparata male (per esempio GitHub Actions) la prova è verde a vuoto. È lo stesso difetto di `04` M3, corretto in `faults.py` ma non qui. In un ambiente a posto funziona.
**Correzione:** come in `faults.py`: prima ogni gruppo sulla mappa com'è, che deve dire RIGHT; e "does not build" vuol dire "non provato".

### B1, BASSO: quattro guasti di `cl.c` e `aws.c` che nessuna prova vede e nessuno spiega
**Contratto:** `PIANO.md` §7, prova 7: ogni guasto visto, o scritto perché non cambia niente. Per il primo anche l'incarico, §3 prova 4, che nomina la lettura di 0x08.

| Guasto | Dove | Esito | Che cosa succede davvero |
| --- | --- | --- | --- |
| 0x08 non si legge prima di pulirlo | `cl.c:199` | `reset.py`: RIGHT | sbagliato solo il testo "before the last reset" |
| `reset` solo delle FPGA del programma, non di tutte | `cl.c:189` | `cl.py` e `reset.py`: RIGHT | niente: chi apre dopo le pulisce tutte |
| versione della CL non guardata | `cl.c:220` | `cl.py`: RIGHT | una CL di un'altra versione verrebbe accettata |
| file del DMA mai chiusi | `aws.c:24-25` | `cl.py`: RIGHT | chi apre e chiude tante volte finisce i file |

**Correzione:** guardare il testo dopo un errore acceso apposta; una versione sbagliata accanto all'identità sbagliata; contare i file aperti nel banco; scrivere perché il secondo non fa danno.

## Rilievo della corsa

### M1, MEDIO: il tempo massimo può ancora scattare per sbaglio dopo una pausa del processo
**Dove:** `src/run.c:217-219`. È il resto di `04` B1 e `04b` M2. Scaduto il tempo si fa un giro in più, ed è giusto. Ma se proprio quel giro sblocca la macchina, i registri si riguardano subito, prima che la FPGA abbia avuto tempo di muoversi. Un credito partito con `flush` non conta come movimento.
**Prova:** `runs.py --sequences 1500 --first 1300000`: **2 sequenze sbagliate su 1.500** (1300011 e 1300279), sempre le stesse:
```
sequence 1300011: (6, 0, 0, -1), it should have been (8, 6, 0, 0): nothing moves, no error; state/j/t: r/30/7 s/31/0 s/31/0
```
Con le stampe si vede: due volte non c'è posto per i crediti della FPGA 0, il processo dorme, il giro in più li manda, e l'errore arriva pochi istanti dopo.
**Conseguenza:** la corsa si perde con un errore chiaro e serve un caricamento. Sulla macchina vera serve un anello pieno verso la FPGA e insieme il processo fermo per più di 2 s: raro. In più la prova 2 è rossa con certi semi anche se la macchina è giusta.
**Correzione, provata in una copia:** al primo scatto far ripartire il tempo (`r->moved = r->polled`), e dare l'errore solo al secondo. Le stesse 1.500 sequenze: RIGHT. Un blocco vero si dice dopo 4 s invece di 2.

## I rilievi del giro prima

| Rilievo | Stato | Come l'ho visto |
| --- | --- | --- |
| `04` A1, maschera senza fermata | chiuso | guasto "a mask that nobody looks at" visto |
| `04` M1, registri letti troppo | chiuso | 3 FPGA, 40 cicli sulla CL: 30 accessi, contro 2.136 con la regola di prima |
| `04` M2, quattro guasti non visti | chiuso | tutti visti |
| `04` M3, `faults.py` RIGHT a vuoto | chiuso | si ferma se la prova sotto non parte; vedi però M2 qui sopra |
| `04` B1 e `04b` M2, pausa del processo | quasi chiuso | M1 qui sopra |
| `04b` M1, conto `rel` | chiuso | `reset` a ogni programma; guasto visto |
| `04b` M3, `flush` | chiuso | due guasti visti |
| `04b` B1, fine senza guardare j | chiuso | guasto visto |

## Che cosa ho fatto girare

| Prova | Esito |
| --- | --- |
| `make`, senza avvisi | bene |
| `cl.py`, 6 sequenze nuove; 4 con AddressSanitizer e UBSan | RIGHT |
| `cl.py`, 20 sequenze, con la correzione di C1 | RIGHT |
| `runs.py`, 100 sequenze nuove | RIGHT |
| `runs.py`, 1.500 sequenze nuove | 2 sbagliate: M1 |
| `runs.py` con i sanitizer, 25 sequenze | 1 differenza, la 1300011 di M1; nessun errore di memoria |
| `map.py`, 9 gruppi, più `rereads` a parte | RIGHT |
| `pico.py --cl`, 200 cicli | RIGHT |
| `faults.py`: 9 della corsa, 17 della porta | tutti visti |
| 14 guasti miei in `cl.c` e `aws.c`, in 16 prove (due guasti provati con due prove) | 7 prove li vedono, 9 no |
| Circuito con i core che ignorano il registro 0x30 | `reset.py` lo vede al primo caso |
| Circuito con il registro 22 fermo a 0 | `map.py` **non** lo vede: A1 |

**Le 9 prove che non vedono:** 3 sono in A1, 5 in B1. L'ultima toglie il controllo in fondo al `reset`: non cambia niente, perché il caricamento lo rifà.

## Letto e giusto
- I 5 passi del `reset`, nell'ordine di `RISULTATI.md` §3 di E2 e per tutte le FPGA con lo scambio.
- Le attese: DMA con tempo massimo di 100 ms, `fermo` con 1 s, corsa e svuotamento con `wait_ns`, caricamento con 3 tentativi.
- Un DMA al più da 8 KB; l'avvio parte solo dopo che le parole sono state contate.
- Le code dei crediti dell'host (1.024 posti) bastano: al più 64 lotti per 4 copie.
- Il numero del DMA lo cerca l'SDK, non è lo slot.

## Dettagli senza conseguenze
- Se si ferma `faults.py` a mano, le prove che ha lanciato restano in piedi: ho dovuto chiuderne due.
- `tests/circuit.py` tiene le librerie già fatte per impronta dei file, ma nell'impronta non ci sono `piattaforma.h`, `piattaforma_cl.h` e `fnx_rt.h`.

## Parti della skill
- **Eseguite:** `SKILL.md` (sicurezza, passi 1, 3, 4, 5 in sola lettura, 5.8), `sections/review-army.md`, `specialists/cross-cutting.md`, `gate-integrity.md`. In questa versione non c'è `checklist.md` e lo specialista è uno solo, quello trasversale: l'ho fatto io, senza lanciare altri.
- **Specialista trasversale:**
  - danno che non si annulla: nessuno;
  - guasti silenziosi: C1;
  - confini fra due sistemi: C1 e M1;
  - risposte non controllate: C1;
  - casi limite: M1.
- **Integrità delle prove:** M2 è PL-1 (il codice di uscita non è una prova). A1 è RH-5 (una prova che in quel punto non può fallire). Nessun controllo allentato fra 081210cf e 6ca363c5.
- **Pre-Landing Review: 5 issues (1 critical, 4 informational).** Per la skill anche A1 e M2 sarebbero bloccanti; qui i voti sono quelli della scala del progetto.
- **Gate edits:** none.
- **Saltate:** telemetria, aggiornamento, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision` (gstack non è installato). `edge-case-audit.md` letto ma non eseguito: Codex non c'è, e il revisore esterno è un lavoro a parte.
- **Punti dove la skill chiede a una persona:** nessuno.
