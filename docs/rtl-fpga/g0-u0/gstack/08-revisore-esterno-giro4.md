# G0 e U0: revisore esterno, giro 4 (21/12/2026)

Cosa ho rivisto: `lab/rtl-fpga/g0-u0/` al commit `6fbc8165` (uguale a HEAD `17e4072e` per questa cartella:
`git diff --stat 6fbc8165 HEAD -- lab/rtl-fpga/g0-u0` vuoto), soprattutto `RISULTATI.md`, `risultati/`, `analisi.py`,
`analisi.awk`, `prove_rotte.sh`, `traccia.sh`, `uvm-pico/tb_traccia.sv`, `rifai.sh`, contro `docs/rtl-fpga/PIANO-v4.md`
r. 453-475 e `lab/rtl-fpga/testbench-clienti/velocita.py`. Binari e log di `/home/claude/g0u0-giro4` usati solo in
lettura (collegamenti simbolici da una cartella mia). Le mie prove erano in `/tmp/rev4-15681/` (1,3 MB, cancellata
alla fine). Nessun file del repo è cambiato, tranne questo. Nessun commit.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO)

Le affermazioni principali reggono e i controlli automatici si fermano dove devono. Ho trovato una riga di
`RISULTATI.md` con numeri che non escono da nessun file (MEDIO 1). Non cambia la conclusione (2,0-2,6× STIMATO).

## (a) I controlli si fermano quando qualcosa è sbagliato e non quando è tutto giusto: Sì

Ogni caso provato, con l'uscita del comando:

- **`analisi.py` e `analisi.awk`** (su copie di `risultati/misure.csv`): con il file buono uscita 0 tutti e due. Uscita 1
  tutti e due in questi casi: un carattere dell'impronta cambiato in una riga; tutte le impronte cambiate nello stesso
  modo (cioè uguali fra loro ma non quelle del chip in Verilator); un esito `ERRORE(uscita 1)`; cicli 621532; cicli 0;
  impronta `nessuna`; tolta la variante `gus-base`; tolta la variante `solo`; file con la sola intestazione.
- **`prove_rotte.sh`** (cartella mia con i binari di `g0u0-giro4`): `rotto-base sottile-base` → uscita 0 ("fallisce
  come deve"); `rtl-base` passato come se fosse rotto → uscita 1 ("NON VALIDA"); `rtl-uvm17 rtl-uvm20` passati come
  rotti → uscita 1 ("NON VALIDA", il banco UVM buono non scrive `UVM_ERROR ... [G0]`); variante che non esiste →
  uscita 1 (uscita del programma 127, "NON VALIDA").
- **`traccia.sh`**: binari giusti → uscita 0, `tutto 05a0b1b32028b015` due volte. `gus-traccia` sostituito dal binario
  `sottile` → uscita 1. `sottile-traccia` sostituito dal binario buono → uscita 1. `gus-traccia` sostituito da un
  binario che non stampa `tutto` → uscita 1.
- **`tutto` prende da solo un errore che l'impronta normale non vede** (prova nuova, mancava nei file: il binario
  `sottile` si ferma già sull'impronta normale prima di stampare `tutto`). Ho costruito un guscio con un solo bit
  cambiato: `mem_wdata` bit 0 al Vcycle 5000, solo se `mem_valid` = 0 (bit che il banco non legge). Risultato:
  `impronta 68aff4b0567ced7e` (uguale al chip, il banco dice OK), ma `tutto 1aeb345fcc16a77c` invece di
  `05a0b1b32028b015`; `traccia.sh` con questo binario → uscita 1. Quindi la frase "mescola TUTTI i bit delle 6 uscite"
  regge anche con una prova, non solo leggendo il codice.
- **Confronto delle liste di U0 in `rifai.sh`**: ho copiato il blocco (identico a `rifai.sh`, controllato con `diff`) e
  l'ho fatto girare con `set -euo pipefail` su registri finti: liste uguali → uscita 0; lista di `orig-20` diversa →
  uscita 1; liste vuote (nessun confronto nei registri) → uscita 1 (il `grep` senza righe ferma lo script); `gus-17`
  con un confronto in più → uscita 1. La correzione del giro 3 (due `cmp` su righe separate) funziona.
- Nota, non un rilievo: `prove_rotte.sh` senza varianti esce con 0; `rifai.sh` gli passa sempre le 6 varianti, quindi
  non succede. `misura.sh` esce sempre con 0, ma ogni corsa sbagliata ferma poi `analisi.py` (provato sopra).

## (b) I numeri escono dai file, rifatti in un secondo modo, con l'etichetta giusta: Sì, tranne una riga (MEDIO 1)

Controllati contro `risultati/analisi.txt`, `risultati/analisi_awk.txt`, `risultati/riassunti.txt`,
`risultati/rifai.txt`, `risultati/storico/` e `testbench-clienti/risultato_velocita.txt`: la tabella dei tempi (7
righe, media e min-max), gli scarti 1,2-5,7%, B 9,02 / 10,44 / 11,31 / 12,58 µs, G 0,84, modo 2 meno modo 1 (1,43 e
1,26 → "1,3-1,4"), tutte le celle della tabella di lr10, 2,03-2,60, 2,34-2,60, 13-32%, 2,1-3 e 8,6-12 volte, 16,4 µs →
2,37, 2,58 e 2,50 col banco semplice dentro B, modi mischiati 2,01-2,52, 59 volte, 153.693 accessi, le righe 20% e 50%
(da `risultato_velocita.txt` r. 20-21: 2,14/2,08/1,85 e 1,50/1,48/1,40), le corse storiche 8,99-12,40 / 9,07-12,63 /
9,02-12,58 / 8,78-12,91, VCPL 587, P1 7 funzioni `fnxm_*` e 5 simboli nel controllo negativo, U0 9/10 confronti, il
puntatore nullo in `sig_scoreboard.svh:24`, `size()` r. 93-95 e `used()` r. 102-104 in `uvm_tlm_fifos.svh` di uvm-core
`78c06547`, Verilator `bbb60a40` e PicoRV32 `ef203c2b` in `installa.sh`. Tutti giusti. Formula uguale a
`velocita.py` (`rel(1, banco, rt)`). Etichette giuste: B e G MISURATI su questa macchina; quota e velocità STIMATE;
T_VER RIPORTATO; T_NOI e RT STIMATI.

### MEDIO 1: i numeri attribuiti a `risultati/rifai.txt` non sono quelli del file

`RISULTATI.md` r. 128-129: "9,00-12,45 µs (`rifai.sh` con le correzioni del giro 3, `risultati/rifai.txt`: velocità
2,03-2,60×, 2,01-2,51× con i modi mischiati)".

Prova: `risultati/rifai.txt` (uguale a `/home/claude/g0u0-giro4.log` tolte le righe di costruzione) dice:

```
B uvm17: modo 1 (chip in Verilator) 9.183 us/ciclo, modo 2 (chip dietro il guscio) 10.467 us/ciclo
B uvm20: modo 1 (chip in Verilator) 11.596 us/ciclo, modo 2 (chip dietro il guscio) 12.615 us/ciclo
  B da 9.18 a 12.61 us; velocità da 2.02 a 2.59 (RT fino a 2 us: 2.34-2.59); perdita rispetto a 3x: 14%-33%
  modo 1 sul lato Verilator e modo 2 sul lato nostro: 2.01-2.52
B da 9.16 a 12.65 us; velocità da 2.02 a 2.59; perdita rispetto a 3x 14%-33%; modi mischiati 2.01-2.51   (awk)
```

Quindi la riga giusta è B = 9,18-12,61 µs (awk 9,16-12,65), velocità 2,02-2,59×, modi mischiati 2,01-2,52 (awk
2,01-2,51). `grep -rn "12.45\|12,45"` nella cartella e in `docs/rtl-fpga/g0-u0/` trova il 12,45 solo in questa riga
di `RISULTATI.md`: il numero non esce da nessun file. Voto MEDIO e non ALTO perché le forchette usate nella
conclusione restano vere anche con i numeri giusti: minimo 8,78 e massimo 12,91 µs sulle cinque corse (r. 21 e r. 263),
velocità 2,0-2,6× (la più bassa delle cinque corse è 2,02, la più alta 2,61). Correzione: scrivere i numeri del file.

## (c) La conclusione dice solo quello che i dati mostrano: Sì

- "costo per ciclo MISURATO": B è la differenza di due tempi misurati sulla stessa macchina, 35 corse valide con
  impronta controllata da programma; detto che è un banco piccolo (un agente, una porta di memoria) e una sola CPU.
- "2,0-2,6× su lr10 STIMATO": scritto STIMATO ovunque, con T_VER di un'altra macchina e T_NOI traguardo del piano;
  il caso dei modi mischiati (2,01-2,52) e il banco più caro del 30% sono scritti.
- "non confrontabile con la stima di prima": scritto esplicitamente ("non è lo stesso banco ... non dice che la stima
  di prima era sbagliata"), con la fonte del 20% e il 50% senza fonte (`STIMA.md` §2).
- Limiti scritti: 6 uscite su tutte (le altre a 0), `pcpi_*` e `irq` provati solo a 0, niente X, niente uscite
  combinatorie, niente FPGA, niente banco a più agenti. Non ho trovato frasi che vanno oltre questi limiti.

## Conteggio

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (numeri di `rifai.txt` sbagliati in `RISULTATI.md` r. 128-129) |
| BASSO | 0 |

Esito: **PULITO**.
