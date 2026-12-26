# gstack `plan-eng-review` (1.115.0.0) sul piano `../PIANO.md`, 26/12/2026

Skill usata per intero, dai file di gstack. Le scelte ai punti di approvazione sono "decise da Claude, da rivedere".

## Passo 0: serve tutto?
- **Che cosa c'è già e si riusa:** `prove4.py`, `guasti4.py`, `run_tests.py`, `run_faults.py`, `prova_design.py`, `space_large.py`, il modello dei tempi di `tempi_yosys.py`, l'innesto di `fewer-bram` come forma. Di nuovo si scrivono solo la copia a 5 stadi, le forme da lanciare, il confronto vecchio e nuovo.
- **Quanti file:** più di 8, ma 9 sono generati da `fai_aws.py` o sono le sue prove. Ridurre toglierebbe o il controllo prima di pagare o quello dopo.
- **Scorciatoie rifiutate:** cambiare `FNX4_L` da 14 a 5 nel file e basta. Una sintesi lanciata con un programma compilato per altri stadi verrebbe rifiutata dal caricatore dopo averla pagata.

## 1. Architettura
| Domanda | Risposta, nel piano |
| --- | --- |
| Il numero di stadi può perdersi fra comando e circuito? | tre controlli: `lancia.sh`, `sulla_macchina.sh` che rilegge il file scritto, `rapporti.tcl` che lo conta nel circuito. E `prova_design.py` prima di pagare |
| Un cambio di cicli rompe il caricatore? | sì, se tocca raccolta o consegna verso i core: lì è vietato |
| Il traguardo di prima ("85% del core") bastava? | **no**: misurava solo la logica. Il percorso vero peggiore di questi pezzi ha 1 livello. Aggiunta la misura dei fili |
| Il piano promette 250 MHz? | no, e lo dice: il core resta a 229,9 ed è di un altro thread |

## 2. Qualità del codice
- Una copia del repository con sostituzioni esatte, invece di una variabile d'ambiente nei programmi veri: i file di altri non si toccano, e un testo che non c'è più è un errore.
- Il ponte si cambia nel generatore, non nel file generato.

## 3. Prove
```
stadi: comando ─ lancia.sh (manca, male scritto, limiti) ─ macchina (scritto, riletto) ─ circuito (contato) ─ regola.py
       ogni passo ha un guasto messo apposta
core a 5: prove4 ─ guasti4 ─ scambio ─ guasti dello scambio ─ due clock      tutti nella copia, con lo sbarramento
parte B:  vecchio | nuovo, stessi ingressi ─ stesse uscite (o stesso ordine) ─ un guasto per punto cambiato
          nodo: tutti gli ingressi, non a caso
          reset corto ─ programma muto
          tutte le prove del core e dello scambio, sui file nuovi, a 5 e a 14 stadi
```
Buco trovato e chiuso: con lo sbarramento un programma figlio non può restare a 4 stadi. Prima si leggeva solo il numero stampato.

## 4. Prestazioni
Le prove lunghe vanno su GitHub, 8 macchine al massimo; quelle corte qui, in parti che girano insieme.

## Guasti possibili senza prova e senza avviso
Nessuno trovato nella parte A. Nella parte B: due corsie dello stesso passo verso lo stesso core (la tabella non lo permette) darebbero un valore diverso da oggi. Si scrive come ipotesi e si prova che le tabelle vere la rispettano.

## Fuori dal lavoro
Il core, il passo e la macchina (corsia); DT = 3; ogni sintesi; `small-cl/` (si consegna solo la modifica).

## Esito
Piano da fare com'è scritto. Decisioni aperte: nessuna. Il revisore esterno è in `02-revisore-esterno.md`.
