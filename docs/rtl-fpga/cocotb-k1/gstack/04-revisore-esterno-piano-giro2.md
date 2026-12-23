# K1, piano: revisore esterno, giro 2 (23/12/2026)

Rivisto: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N). Senza skill. Prove mie in
`/tmp/rev-k1-piano2-esterno/`; corse del giro 1 rilette in `/tmp/rev-k1-piano-gstack/` e `/tmp/rev-k1-piano-esterno/`.

## Esito: PULITO. 0 CRITICI, 0 ALTI, 1 MEDIO, 6 BASSI

Al commit 6db27969 il piano dà una risposta vera: non ho trovato una prova del sì che fallisce con il guscio sano, né una
che passa con un guscio rotto. Il MEDIO e il BASSO 1 riguardano il rilancio dopo G3. Gli ALTI del giro 1 (Q9, Q5) sono corretti.

## Rilievi

### MEDIO 1. Dopo G3, Q11 accetta ancora 0: il rilancio dice "sì" con le `mem_la_*` rotte
R. 79-80: la prova si ferma solo se il guscio dà una cosa diversa "sia dal limite scritto sia dal chip"; r. 41: dopo G3
`SENZA` "sarà vuota". Con `SENZA` vuota il guscio dice di riprodurre tutte le 18 uscite, ma 0 resta accettato.
- **Controesempio:** `dopo_g3_rotto.sv`, il guscio generato senza la riga "Uscite lasciate a X" e con le 5 `mem_la_*` legate a
  0 al posto di `'x`. Corsa intera: valori del firmware giusti, `tutto` 05a0b1b32028b015, `altre` 232cf090af3908ad, 621.533
  Vcycle, `mem_la_read` a 1 per **0** cicli (chip 142.618). Con le regole del piano tutto torna.
- Le altre 4 `mem_la_*` non le guarda nessuna prova: non sono né in `tutto` né in `altre`.
- **Rimedio:** 0 vale solo se `mem_la_read` è in `SENZA`; se non c'è, si pretende 142.618. Le uscite che non sono in `SENZA`
  vanno confrontate con il chip a ogni ciclo, oppure il risultato scrive che il sì vale solo per le 13.

### BASSO 1. Il numero di Vcycle è del guscio, non del chip, ma manca fra i valori "che dipendono dal guscio"
R. 38-39 mette lì solo Q8, Q11 e Q15; r. 87-88 e Q5, Q5b, Q13 fissano 621.533, 621.534 e 1.243.066 a ogni commit.
- **Prova:** il conto è `g->vcycle++` in `guscio_comune.cpp`, funzione `fnxg_ciclo`. G3 aggiunge Vcycle: "fotografia dello
  stato, `vcycle`, lettura delle uscite, ripristino" (`testbench-clienti/STIMA.md` r. 163).
- **Non provato:** che G3 li metterà in quel conto (G3 non esiste). Se lo fa, un guscio sano darà "non torna" in Q2-Q6 e Q13.
- **Rimedio:** numeri fissi al commit 6db27969; agli altri commit Q5 = Q2 + un fronte e Q13 = 2 × Q2, con Q2 scritto nei risultati.

### BASSO 2. Q14 passa anche se davanti c'è il chip e non il guscio
R. 87-88 pretende la riga dei Vcycle solo da Q2-Q4 e Q6 (Q5 e Q13 hanno il loro numero). Q14 no, e il suo atteso è "come sul chip".
- **Prova:** `cocotb-k0/risultati/prove.txt`, sul chip: `banco_discesa` e `sonda` passano con gli stessi valori, vecchi
  307385, nuovi 0. Una cartella sbagliata non si vedrebbe.
- **Rimedio:** pretendere 621.533 Vcycle anche qui. Misurato adesso sul guscio generato: li fanno tutti e due.

### BASSO 3. "Scrivere una sua uscita non ha effetto né sul chip né sul guscio" è falso per le `mem_la_*`
R. 76-77, "provato dai revisori in tutti i modi di scrivere": il giro 1 aveva provato `mem_valid`, `mem_addr` ed `eoi`.
- **Prova:** test `scrivi_tutte`, 18 uscite, scrittura normale, `Immediate`, `Force`, `Freeze`. Per le 13 uscite riprodotte la
  frase è vera. Per le 5 `mem_la_*`, scrivendo 1 in modo normale: chip fermo al suo valore (`mem_la_read` [0,0,0,0]), guscio
  **[0,1,1,1]**, cioè il valore scritto resta, senza errori.
- **Rimedio:** dire "una delle 13 uscite riprodotte" e aggiungere il caso al limite di Q11.

### BASSO 4. Q13: `tutto` del secondo test non è quello della riga 54-56, e il piano non lo dice
R. 54-56 dà `tutto` = 05a0b1b32028b015 per "tutte quelle che passano".
- **Prova:** `c-chip-due.txt` e `c-g1-due.txt`: nel secondo test `tutto` = **d6e43b1c7b3555ed** su chip e guscio, perché le
  uscite partono da dove le ha lasciate il primo. Chi scrive `porte_di_nuovo` con lo stesso controllo di `porte` ha un falso errore.
- **Rimedio:** scrivere d6e43b1c7b3555ed come atteso del secondo test (`altre` resta 232cf090af3908ad).

### BASSO 5. Il limite di Q15 non è un valore, quindi la regola di r. 79-80 non si può applicare
"Il guscio parte" non dice che cosa confrontare, né come il test risponde a `mem_ready`.
- **Prova:** `c-g1-primo-1.txt`, con `mem_ready` che risponde: `mem_valid` va a 1 dal secondo ciclo, `trap` dal settimo;
  chip tutto 0 per 24 cicli. Un programma ha bisogno di questa sequenza, o di una regola come "`mem_valid` va a 1".
- **Rimedio:** scrivere la regola e che cosa fa `mem_ready`; dire anche se una Q15 diversa fa uscire `rifai.sh` con 1 (r. 16 dice
  che non fa il sì, r. 42 dice che ogni prova che non torna esce con 1).

### BASSO 6. Il piano non dice da dove `rifai.sh` prende cocotb
R. 47: "gli strumenti ci sono già". `installa.sh` non contiene la parola cocotb (`grep` vuoto); cocotb 2.0.1 sta solo in
cartelle di lavoro di K0, che in un contenitore nuovo non ci sono. **Rimedio:** installarlo come `cocotb-k0/rifai.sh`
(`cocotb==2.0.1 find_libpython==0.5.1`).

## Controllato e giusto

| Voce | Risultato |
| --- | --- |
| Q14 sul guscio generato (rifatta adesso, test di K0 senza cambiarli) | firmware giusto in tutti e due; `sonda` 307.385 vecchie, 0 nuove |
| Q3, impronta nell'eseguibile | `strings`: quello a 2 FPGA ha 1972ca48… e non 924658ef…; quello a 1 il contrario; 91 scambi |
| Q9 con un modulo sopra | log del giro 1: chip va avanti (legge 0), guscio fermo con il messaggio atteso |
| Q5 e Q5b, Q7, Q8, Q10, Q13 | corse del giro 1 rilette: 621.534 contro 621.533; valori di Q7 e Q8 giusti; 1.243.066 |
| Valori attesi di r. 54-56 | uguali a `g1-g2/risultati/risultato-rifai.txt`, riga `rtl-porte` |
| Rilancio: bastano le cartelle elencate | sì: con `git archive` di quelle sole, firmware identico e `.fnxm` 924658ef… (confronto a caso saltato) |
| `SENZA` vuota oggi | `genera.py` si ferma e nomina le 5 uscite: non passa in silenzio |
| Frasi su cocotb (valore di serie della variabile, `start_high`, `EXTRA_ARGS`) | vere, lette in `Makefile.inc`, `clock.py`, `Makefile.verilator` |

**Non verificato:** `rifai.sh` e il codice di K1 (non esistono); il rilancio su un commit dopo G3 o G4; Q6 e Q12 non rifatte.
