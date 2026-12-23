# K1, piano: revisore esterno, giro 4 (23/12/2026)
Rivisto: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N). Senza skill. Prove mie in `/tmp/rev-k1-piano4-esterno/`:
`c1.py` (C1 applicata alla lettera, con i giudizi scritti dalle frasi della tabella) e 2 corse da 3.000 cicli sul chip.
## Esito: PULITO. 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI
**Le prove Q1-Q14 danno una risposta vera, oggi e a un commit successivo:** non ho trovato una prova che passa con un guscio
rotto né una che fallisce con un guscio sano. I rilievi sono tutti nelle controprove, stesso tipo dei giri 2 e 3. I due MEDI danno
un falso errore, che si vede alla prima corsa, non un falso sì.
## Rilievi
### MEDIO 1. C1 dà un falso errore dove la tabella non dice un valore atteso
R. 108-110: si cambia ogni campo dell'esito, da solo, e il giudizio "deve rispondere «non torna»". R. 121: se risponde "torna", lo
script esce con 1. Ma per alcuni campi la regola della tabella resta vera anche con il campo cambiato (`c1.py`):

| Prova | Regola del piano | Campi cambiati, e il giudizio dice ancora "torna" |
| --- | --- | --- |
| Q8 a 6db27969 (r. 73) | "almeno una fra `tutto` e `altre` diversa", `tutto` = 5ecf... | `altre` |
| Q8 a un altro commit | solo "almeno una diversa" | `tutto` e `altre`: cambiata una, è ancora diversa dal chip |
| Q10 oggi (r. 75) | "sul chip si legge", nessun valore | `reg_pc` letto sul chip |
| Q11 oggi (r. 79), `OMIT` piena | guscio "sempre 0" | le 5 impronte del chip |

- **Effetto:** con tutto sano, lo script scritto alla lettera esce con 1, oggi e nel rilancio. La lista dei campi non giudicati (r. 110)
  nomina solo secondi e clock, e `tutto` di Q8 è il cuore della prova: non può finire lì.
- **Rimedio, senza corse in più:** Q8: a 6db27969 attesi esatti per tutte e due (`5ecfc5aeca77d195`, `232cf090af3908ad`); a un altro
  commit la controprova mette la **coppia del chip**, che deve fallire. Q10 e Q11: scrivere come attesi fissi il `reg_pc` e le 5
  impronte che il chip dà nella prima corsa (il chip non cambia).

### MEDIO 2. C2 dà un falso errore se il bit cambiato arriva al banco
R. 117: "il test cambia un bit di una sola uscita [...] deve cambiare l'impronta che la contiene, **e solo quella**". Il piano non
dice dove si cambia. Nel codice di K0 da riusare il valore letto `u` va sia all'impronta sia alla risposta del banco (`test_pico.py`,
`corri`: `b.traccia(u...)` e `rispondi(dut, b, u)`): un bit cambiato lì cambia gli ingressi del chip, quindi le altre uscite.
- **Prova, 2 corse sul chip:** un bit cambiato in `u`, confronto con la corsa sana del giro 3 (`rev-k1-piano3-gstack/corse/chip`).

| Bit cambiato | Altre uscite che cambiano davvero (cicli diversi su 3.000) |
| --- | --- |
| `mem_valid`, ciclo 1.500 | `mem_wdata` 1.047, `pcpi_rs1` 97, `pcpi_rs2` 143, `mem_la_addr` 19, `mem_la_wdata` 143 |
| `mem_addr` bit 31, ciclo 1.497 | 11 altre, compreso `trap` (1.498): il chip si ferma |

- `pcpi_rs1` e `pcpi_rs2` stanno in `altre`, gli altri due in `tutto`: "solo quella" è falso con un test sano.
- **Rimedio:** scrivere che il bit si cambia **solo nella copia che va all'impronta**, dopo che il banco ha preso il valore vero; e
  che "l'impronta che la contiene" è `tutto`, `altre` o quella della singola `mem_la_*`, non l'`impronta` del firmware.

### BASSO 1. C1 non vede se Q3 dimentica i suoi due controlli propri
R. 104-105: l'esito contiene passato, messaggio, nomi, Vcycle e i valori scritti dal test. Gli scambi del resoconto e l'impronta
del `.fnxm` nell'eseguibile (r. 67) non li scrive il test, quindi non sono campi dell'esito e C1 non li cambia.
- **Controesempio:** un giudizio di Q3 che li dimentica. Con il guscio di 1 FPGA al posto di quello di 2 (scambi 0 invece di 91,
  prima riga di `gen1` e `gen2/guscio_picorv32.txt`) valori e Vcycle sono gli stessi: Q3 torna e nessuna controprova lo dice.
- **Rimedio:** mettere nell'esito di Q3 `scambi` e l'impronta trovata nell'eseguibile, così C1 li prende.

### BASSO 2. Q9: il messaggio da cambiare non è quello di `results.xml`
R. 97 e 112: il fallimento vale con il suo messaggio, e C1 cambia il messaggio. In `results.xml` di Q9 sul guscio c'è solo
"Simulator shut down prematurely" (`rev-k1-piano-gstack/b-inv-g1/results.xml`); "scritta da fuori" sta nel log. Se il campo messaggio
viene da `giudica` di K0, che legge l'xml, e il giudizio cerca nel log, C1 su Q9 risponde "torna": falso errore.
- **Rimedio:** per Q9 il campo messaggio dell'esito è la riga `%Fatal` del log.
## Controllato e giusto
- **Rilancio a un commit successivo:** fra 6db27969 e il ramo di oggi `fase1/`, `fase2/`, `contratti/` e `installa.sh` sono uguali;
  in `genera.py` non cambiano né la riga che serve a Q5b né i messaggi di Q9. `--senza` vuoto è accettato come opzione.
- Rilievi del giro 3 corretti: Vcycle esatti in Q5b e Q7, Q12 sul chip, un campo alla volta. C3 regge oggi e con `OMIT` vuota.
- Q14: letture subito dopo il fronte e alla discesa già riuscite sul guscio generato, 621.533 Vcycle (corse del giro 1).
- **Non verificato:** il codice di K1 e un guscio dopo G3 o G4 (non esistono); non ho rigenerato il guscio con il `genera.py` nuovo.
