# K0, codice e risultati: revisore esterno, giro 1 (23/12/2026)

**Esito: PULITO** (zero critici, zero alti). **Conteggio: 0 critici / 0 alti / 2 medi / 3 bassi.**

Le due risposte di K0 reggono: cocotb regge il guscio a mano, e il costo è "circa 36 µs, singole corse 26-49".
I due medi sono frasi sbagliate attorno ai numeri, non il numero principale.
Prove mie in `/tmp/rev-cod-esterno/` (copie; le cartelle originali non le ho cambiate).

## Rilievi

### M1. MEDIO: la riga "solo clock" non segue la regola scritta sotto la tabella
- **Che cosa dice** `RISULTATI.md`, "Costo per ciclo": "Che cosa conta: il tempo in più rispetto al banco SystemVerilog
  di G0 [...], tolto l'avvio". E in fondo: "quei 4 sono il clock di cocotb".
- **Che cosa fa il codice:** `analisi.py` r. 34 è `t['rtl-solo_clock'] - avvio`. `rtl-base` non viene tolto, a
  differenza di `banco`, `banco_discesa` e variabile a 0 (r. 31-33). `analisi.awk` fa lo stesso.
- **Numeri:** con la regola scritta verrebbe 2,46 e 2,04 µs, non 4,04 e 3,82 (conto rifatto dai due CSV).
- **Dentro i 4 µs c'è anche il chip fermo in reset.** Il piano lo dice ("Comprende il chip fermo in reset, quindi è un
  tetto"), `RISULTATI.md` no. L'ho misurato senza cocotb: stesso chip, stesse opzioni, `resetn` a 0, 621.533 cicli:
  0,41-0,51 s in 5 corse, media 0,73 µs per ciclo, avvio e clock SystemVerilog compresi. È fino a un quinto dei 4 µs.
- **Effetto:** piccolo su lr10 (con 2,46 µs: 2,87 / 2,73 / 2,28 invece di 2,80 / 2,66 / 2,24) e dalla parte prudente.
- **Correzione:** il conto va bene. Scrivere che per questa riga si toglie solo l'avvio, che comprende il chip in reset
  e che quindi è un tetto; cambiare "quei 4 sono il clock di cocotb".

### M2. MEDIO: la spiegazione dei 46,5 e 56,3 µs davanti al guscio è sbagliata
- **Che cosa dice:** "Non è il costo di cocotb: c'è dentro il nostro modello software del motore".
- **Perché non torna:** la formula (`analisi.py` r. 37) toglie `gus-base`, che contiene già il motore: 31,9 e 38,6 s, cioè
  51,4 e 62,1 µs per ciclo. Se il motore fosse dentro per intero, la differenza sarebbe circa 98 e 118 µs.
- **Misurato** con un orologio attorno a `fnxm_vcycle` in una copia del guscio (3 coppie, secondi):

| Coppia | Motore in `gus-base` | Motore in `gus-banco` | Motore in più | Modo 2 (avvio 0,33 s) |
| --- | --- | --- | --- | --- |
| 1 | 25,95 | 32,36 | +6,41 | 31,06 |
| 2 | 33,47 | 32,10 | -1,37 | 22,16 |
| 3 | 29,08 | 32,19 | +3,10 | 26,73 |

  In media il motore pesa 2,7 s su 26,7: circa il 10%, e il segno cambia. Il resto (38,5 µs su 42,9) è fuori dal motore.
- **Si contraddice** con la stessa pagina: "Causa non dimostrata: perché cocotb costa di più davanti al guscio".
- **Correzione:** scrivere che il motore è già tolto con `gus-base`, che resta solo la sua variazione fra le due corse,
  e che la causa del di più non è dimostrata.
- **Limite mio:** macchina condivisa (carico 1-2) e 3 coppie. Il verso della formula non dipende dai tempi.

### B1. BASSO: P3 passerebbe anche con un chip morto
- `k0.py` r. 137 chiede solo il testo "nessun trap in 1000000 cicli".
- **Controesempio:** `banco.py` con tutte le uscite sempre a 0 dà proprio quel messaggio, con 0 accessi. Quindi P3 da sola
  non distingue "uscite in ritardo di un ciclo" da "non si muove niente".
- **Oggi il risultato è giusto:** ho contato nella stessa corsa 326.412 accessi, 683 scritture, impronta
  `7b7be821e2cf026e`, gli stessi di `rotto-uvm17` in `g0-u0/risultati/prove_rotte.txt`.
- **Correzione:** scrivere l'esito anche con `NessunTrap` e pretendere questi tre valori.

### B2. BASSO: in `analisi-serie2.txt` una media sta fuori dal suo intervallo
- Riga "modo 2 meno modo 1": `19.96   da 21.38 a 25.04 (3)`. La media usa 5 corse di `rtl-banco` e 3 di `gus-banco`,
  l'intervallo solo le prime 3 ripetizioni. In `RISULTATI.md` questo numero non c'è.
- **Correzione:** dirlo nell'uscita, o usare le stesse ripetizioni per tutti e due.

### B3. BASSO: la frase sopra la tabella dei costi non descrive la tabella
- "fra parentesi, minimo e massimo delle singole ripetizioni": non ci sono parentesi, sono nella colonna "Singole corse".

## Controllato, senza rilievi
- **File:** `prove.txt` e `macchina.txt` sono uguali a quelli di `k0-rifatto/lav/`; i due CSV a quelli di `k0/lav/`;
  le quattro analisi rifatte dai CSV sono identiche. `pico.fnxm` ha l'impronta giusta. I file di cocotb nell'ambiente
  hanno le impronte del pacchetto (118 su 118). `g0-u0/` è uguale al commit fissato.
- **Numero principale:** (`rtl-banco` - `rtl-vuoto` - `rtl-base`) / 621.533 dà 36,63 e 36,33; medie, estremi, 5% del
  nostro Python, 2-3 volte con la variabile a 0 e righe lr10 tornano, 1,85-2,16 compreso.
- **Rifatto da me, 5 ripetizioni:** 29,1 / 30,8 / 33,0 / 33,9 / 32,3 µs, media 31,8, con carico 1,4-2,1. È dentro la
  forchetta scritta (26-49) ma sotto 36: conferma che "circa" serve, e che l'1% fra le due medie non è la precisione.
- **"Se entrasse in quello stesso ciclo, cicli e impronta sarebbero diversi":** vero. Con gli ingressi anticipati di un
  fronte escono 481.536 cicli e impronta `5e552bce3771c8df`, e il test fallisce.
- **Variabile a 0 di serie** fuori da Verilator, GHDL e NVC: confermato in `Makefile.inc` e `runner.py` di cocotb 2.0.1.
- **Errori che sembrano successi:** i vecchi esiti si cancellano prima di ogni corsa, si pretende un solo test con il nome
  chiesto, e ogni corsa cronometrata deve passare. A parte B1, non ho trovato una prova che passa quando non dovrebbe.

## Non verificato
- La causa del di più davanti al guscio e quella delle corse sparse; una serie completa a macchina libera; `rifai.sh`
  rilanciato da me (ho controllato solo ciò che ha lasciato).
