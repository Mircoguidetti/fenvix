# Revisione esterna del piano K0, giro 1 (23/12/2026)

Revisore indipendente, senza skill. Letti: `PIANO.md`, `CONTROLLO-COCOTB.md`, il codice al commit 7e39d9e0, cocotb 2.0.1.

**Esito: PULITO** (zero critici, zero alti). **Conteggio: 0 critici, 0 alti, 3 medi, 5 bassi.**

## Risposta alle domande

- **Domanda 1 (cocotb regge il guscio?): la risposta sarà vera.** Ho scritto un mio test cocotb con il ciclo del piano e
  l'ho lanciato con cocotb 2.0.1 e Verilator 5.054 (MISURATO): i valori attesi scritti nel piano sono giusti.

  | Corsa | Risultato |
  | --- | --- |
  | `banco` sul chip | 621.533 / 153.693 / 11.075, `ok\n`, 3331305460, `68aff4b0567ced7e` |
  | fronte di discesa, chip e guscio | gli stessi |
  | `traccia`, chip e guscio | `banco` uguale, `tutto` = `05a0b1b32028b015` |
  | `traccia` su `GUSCIO_ISTR` | `banco` uguale, `tutto` = `b642092267ecad95` |
  | `banco` su `GUSCIO_SOTTILE` | cambia solo l'impronta: `cc24953d101cd4ef` |
  | `sonda`, chip e guscio | 307.385 letture diverse in tutti e due |

  P3 (`GUSCIO_ROTTO`): compilato ma **non lanciato**.
- **Domanda 2 (quanto costa?): la formula misura la cosa giusta**, cioè il costo in più rispetto al banco semplice. Ma
  "un numero" non basta: dipende da due cose che il piano non fissa (rilievi 2 e 3).
- **Prova che passa per sbaglio:** sì, se si usa `get_results` come è scritto e si allenta il controllo (rilievo 1).
- **Limiti del controllo:** rispettati. Solo K0, cartelle nuove, commit fissato, ambiente Python a parte, stesse opzioni
  `--vpi --public-flat-rw`, solo 6 uscite.

I tempi qui sotto sono presi con altri lavori in corso sulla macchina: valgono per gli ordini di grandezza, non come misura.

## Rilievi medi

**1. MEDIO: `get_results` non dice quanti test sono stati eseguiti.** Il piano ("Un errore che sembra un successo") legge
`results.xml` con `get_results` "e pretende un test eseguito esattamente". `check_results.py` r. 34-38 conta ogni
`testcase`, anche quelli saltati, e cocotb scrive come saltati tutti i test del modulo esclusi dal filtro
(`regression.py` r. 333-336).
- Prova: 6 test nel modulo, lanciato solo `banco`: `get_results` dà `(6, 0)`, non `(1, 0)`.
- Controesempio: lanciato `bancoo`, che non esiste. **Nessun test eseguito**, uscita 0, `get_results` = `(6, 0)`.
- Effetto: con "uguale a 1" lo script si ferma sempre. Se poi si allenta in "zero falliti", una corsa senza test passa.
- Correzione: leggere il file XML e pretendere un solo `testcase` senza `<skipped>`, con il nome giusto. Per P3 e P4
  leggere anche il motivo (`error_msg` in `<failure>`), che `get_results` non dà.

**2. MEDIO: manca la regola per quando modo 1 e modo 2 danno numeri diversi.** Il 5% vale solo fra i due orologi della
stessa corsa. La domanda 2 vuole "un numero", e la riga lr10 non dice quale modo usa.
- In G0 è già successo: UVM 2017 dà 9,02 µs nel modo 1 e 10,44 nel modo 2, +16% (`g0-u0/risultati/analisi.txt`).
- Con cocotb, tre giri alternati (µs per ciclo, formula del piano): modo 1 = 74,5 / 56,0 / 55,2; modo 2 = 83,0 / 98,1 /
  74,1. Mediane 56,0 e 83,0: **+48%** (macchina occupata: la grandezza vera va rimisurata).
- Correzione: scrivere prima che si danno tutti e due, quale va nella riga lr10 (o tutte e due le righe), e che cosa si
  fa se si allontanano. Controllare che la macchina sia libera e scrivere lo scarto fra le ripetizioni.

**3. MEDIO: il costo dipende da un'impostazione di cocotb che il piano non nomina.** `runner.py` r. 1460-1461 mette
`COCOTB_TRUST_INERTIAL_WRITES=1` solo se non c'è già nell'ambiente; `clock.py` r. 196 sceglie con quella il clock in C
(`gpi`) o in Python (`py`).

| Impostazione | `banco` | `solo_clock` |
| --- | --- | --- |
| predefinita (1, clock `gpi`) | 41,6 µs | 4,0 µs |
| 1, clock `py` | 64,2 µs | 16,6 µs |
| 0, clock `py` | 95,4 µs | 33,1 µs |

- Una corsa per casella, tempo dentro il test, chip compreso. L'impronta è giusta in tutte e tre: le prove non lo vedono,
  il costo cambia fino a 2,3 volte (`solo_clock` 8 volte).
- Conta anche per il confronto con i 4,7 µs RIPORTATI: sono di cocotb 1.x, e la scelta `gpi`/`py` esiste solo dalla 2.0
  (`clock.py`, "versionadded:: 2.0").
- Correzione: fissare la variabile nello script, scrivere `Clock.impl` nei risultati, dire che il numero vale così.

## Rilievi bassi

**4. BASSO: `solo_clock` non ha una formula.** Il piano dice solo "da mettere accanto ai 4,7 µs", ma quelli sono già
senza il simulatore: (580 − 17) s (`velocita.py`, `PY_CLK`). Il tempo di `solo_clock` comprende invece il chip. Non è
scritto nemmeno se `resetn` è 0 o 1. Correzione: dire che cosa si toglie, o scrivere "chip compreso", e fissare `resetn`.

**5. BASSO: P2 non prova che davanti c'era il guscio.** Chip e guscio danno un eseguibile con lo stesso nome
(`picorv32`), e quello del chip accetta senza errori `+FNXM=/non/esiste` (provato). Se per uno sbaglio di cartella `gus`
punta al chip, P2, P5 e P7 passano. P3, P4 e P6 provano solo le cartelle dei gusci rotti. Correzione: una corsa di `gus`
senza `+FNXM` deve fallire (provato: sul guscio esce con 1, sul chip passa).

**6. BASSO: il replay fuori dal simulatore conta meno Python di quello vero.** Ho messo un secondo banco nello stesso
ciclo, a blocchi alternati: in opera il nostro Python costa 2,7-4,3 µs, nel replay 1,6-2,9 µs (quattro corse). La
differenza, 1,0-2,2 µs su 43-60, finisce in "cocotb vero". Correzione: scriverlo come limite, o misurare così.

**7. BASSO: `banco_discesa` è descritto in modo che si può sbagliare.** "Legge e scrive lì": se risponde alle uscite
appena lette, la risposta arriva un ciclo prima. Provato: **481.536 cicli** e impronta `5e552bce3771c8df` invece di
621.533. P1 lo prende, quindi non passa in silenzio. Correzione: scrivere che si usano le uscite lette alla discesa prima.

**8. BASSO: il "secondo modo indipendente" non è indipendente.** Sono due orologi sulla stessa corsa: 25,87 s dentro e
26,35 s fuori senza l'avvio (1,8%). Se la corsa è rallentata lo sono tutti e due: `rtl-banco` è andato da 35,7 a 47,9 s
fra una ripetizione e l'altra, e questo controllo non può vederlo. Va bene come controllo dell'avvio, con un altro nome.

## Cosa NON ho verificato

- P3 non lanciato; nessuna misura a macchina libera; i valori di `solo_clock` e della tabella 3 sono di una corsa sola.
- Le stime in ore del piano. Quelle in minuti tornano con i miei tempi: circa 16 minuti per le 5 ripetizioni (STIMATO).

Prove: `/tmp/rev-piano-esterno/` (`test_rev.py`, `fai.py`, `faigus.py`, `modi.txt`, `ris-*.xml`, `o-*.txt`).
