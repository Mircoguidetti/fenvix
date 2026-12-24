# Revisore esterno: CONTROLLO-24-12-memorie.md (24/12/2026)

Istanza nuova di Claude, solo file e domanda, sola lettura. Rapporti riassunti; ogni rilievo ricontrollato nel codice da chi scrive.

## Giro 1: 0 / 2 / 1 / 3, NON PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Manca FNX-IR v2; ordine degli innesti circolare | il traduttore scrive `fnxir 2` e `abbassa.py` la porta alla v0; `abbassa.py:42`, `catene_mux.py:92`, `compila_fpga.py:66` e `anticipa.py` ricreano le memorie con quattro campi soli | cartelle, obiettivo 4, prova 7, tabella dell'innesto rifatta: tutto con R2, in ordine |
| 2 | ALTO | La prova 3 passa con l'`anticipa.py` sbagliato | PicoRV32 con 2 FPGA: letture anticipate solo dei registri della CPU, 621.533 cicli giusti; con lettura diretta cambia un registro solo, al ciclo 0 | prove 2, 3 e 5 riscritte. Rifatto qui: `rom_reg` con 2 FPGA dà 0 invece di 68 |
| 3 | MEDIO | La prova 6 non guarda il programma compilato | `modello_rif.Programma` accetta in silenzio campi che non conosce | prova 6 |
| 4 | BASSO | Trappole su Verilator non esatte | 10 programmi con Verilator 5.054 | trappola riscritta, prova 1 |
| 5 | BASSO | "Grande quanto serve al firmware" inganna | `start.S:38`: pila a `0x10000` | 64 KiB esatti |
| 6 | BASSO | Tempi diversi dai piani | `works.csv`: R2 dopo R1 e U3 | tabella dell'innesto |

Verificato dal revisore: `run.sh` rifatto uguale; righe citate; porta dell'host; prove 3 e 4 eseguibili (compilazione sotto 1 s, corsa intera 20-30 s); nessuna collisione con i rami dei thread in corso; l'incarico rispetta il sì di Mirco. Non verificato: durata, `--meminit` di OpenTitan, prova 1 su 2.000 file.

## Giro 2 (istanza nuova): 0 / 2 / 2 / 2, NON PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | ALTO | La prova 4 passa se il registro anticipato tiene il valore dell'immagine di prima | `rom_reg`: con la prima parola uguale nelle due immagini il risultato è uguale, con la prima diversa dà 68 invece di 102 | prova 4: 1 e 2 FPGA, dal ciclo 0, prima parola diversa, guasto apposta |
| 2 | ALTO | Due lettori del programma compilato fuori | `runtime-host/src/program.c` e il modello della fase 2 (UVM) accettano campi sconosciuti; `fnxm_scrivi_m` era chiesta nella fase 2 | obiettivo 4, prova 6, pezzi 4 e 5 |
| 3 | MEDIO | Stato fra i pezzi 2 e 3 senza prova | i passi del compilatore ricopiano quattro campi | prova 7, blocco in `fnx.py` |
| 4 | MEDIO | Immagine da fuori senza prova sua | `romfree` in `results.txt`: 0 memorie | prova 2 |
| 5 | BASSO | Data dei chip 26-100 | il 22/01 è la fine di C2 | data d'inizio |
| 6 | BASSO | Documento non ancora sul ramo | `git status` | salvato prima di dare il testo |

I rilievi del giro 1 sono chiusi, tranne i due pezzi ripresi qui. Nessuna collisione con sei rami in corso.

## Giro 3 (istanza nuova): 0 / 1 / 1 / 2, NON PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Con una seconda immagine restano i valori che il traduttore ha calcolato dalla prima | `first = mem[0]` in un `initial` diventa una costante nel programma; in Verilator, con lo stesso eseguibile e un altro file, cambia (11, poi 66) | quarto vincolo nell'obiettivo 1, due circuiti e un guasto nella prova 4 |
| 2 | MEDIO | Mancano contratto e lettori della v4 | `ISA-v4.md` r. 332, `carica4.py` r. 311, `modello_v4.py` r. 85 | obiettivo 4, prova 6, pezzo 5, cartelle da leggere |
| 3 | BASSO | `isa` 5 è della corsia | `modello_v5.py`, `emit_v5.py` | prova 6 |
| 4 | BASSO | Frase in cima diversa dalla tabella | | corretta; riga dei chip 26-100 anche |

I rilievi dei giri 1 e 2 sono chiusi. Verificato: tutti i passi del compilatore ripassano da `fnx.leggi_testo`, quindi il blocco nel lettore regge.

## Giro 4 (istanza nuova): 0 / 0 / 2 / 1, PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | La prova 5 può fallire per il motivo sbagliato | `anticipa.py` di oggi perde tutto il contenuto: 0, 0, 0, 0 invece di 0, 51, 34, 17 | guasto separato |
| 2 | MEDIO | Manca il compilatore con la corsia | `emit_v5.py` r. 52-58 e 97, `chip4.py` r. 48 | cartelle, prova 7, riga sotto la tabella dell'innesto |
| 3 | BASSO | Prova 6: solo il lettore della versione 0 | `fnx2.py`, `modello_v5.py` | prova 6 |

I rilievi dei giri 1-3 sono chiusi; nessuna collisione; l'ordine dell'innesto non ha un momento di errore silenzioso.

## Giro 5 (istanza nuova): 0 / 1 / 1 / 1, NON PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Fra i pezzi 2 e 3 il blocco nel solo lettore si aggira passando il circuito come oggetto | `catene_mux.py` restituisce lo stesso oggetto se non ci sono catene; `g1-g2/genera.py` passa un oggetto; compilato in una copia: 0, 0, 0, 0 invece di 68, 51, 34, 17. Con il blocco anche nell'oggetto si fermano tutti gli 8 casi | prova 7 |
| 2 | MEDIO | La strada di UVM non ha un padrone nell'innesto | `g1-g2/programma.py`, `genera.py` | pezzo 4b, cartelle da leggere |
| 3 | BASSO | Nessuna memoria oltre 32 bit nella catena intera | un caricatore da 2 parole passa a 32 bit e sbaglia a 40 | prova 2 |

La frase del giro 3 "il blocco nel lettore regge" era vera solo per i circuiti letti da file.

## Giro 6 (istanza nuova): 0 / 1 / 1 / 1, NON PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Con il compilatore cambiato e il resto no, i programmi v4 escono a 0 senza avviso | in una copia, `compile_lane.py`, `compila_v2.py` r. 117 e `chip4.py`: 0, 0, 0, 0 invece di 68, 51, 34, 17 | innesto rifatto |
| 2 | MEDIO | La fermata della strada di UVM non ha una prova | `esporta.py` non scrive traccia del contenuto | prova d'apertura |
| 3 | BASSO | `morti.py` ricrea le memorie e non era nell'elenco | | prova 7 |

**Cambio di metodo.** Giri 2, 5 e 6: sempre uno stato a metà dell'innesto in cui il contenuto si perde. Invece di aggiungere un blocco per ogni punto, il traduttore, che oggi rifiuta questi file, smette di rifiutarli per ultimo. Le due correzioni dei giri 2 e 5 (blocco in `fnx.py`) non servono più. Una prova sola, prima dell'apertura, fa passare lo stesso circuito da tutte le strade.

## Giro 7 (istanza nuova): 0 / 1 / 1 / 1, NON PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | ALTO | "Il traduttore apre per ultimo" non ferma le immagini date da fuori per nome | `rom_reg` senza `$readmemh` è già accettato oggi; sulla strada di UVM, 2 FPGA, con la sola `fnxm_scrivi_m` aggiunta: 0 invece di 68 | secondo cancello in chi carica, prova 6 al contrario, prova d'apertura anche per nome |
| 2 | MEDIO | `nomi.cpp` non era nell'innesto | r. 304 | pezzo 4 |
| 3 | BASSO | La prova d'apertura può passare a vuoto | | elenco delle strade, messaggio previsto, una strada deve dare i valori giusti |

Per le immagini scritte nel circuito l'ordine nuovo chiude i giri 2, 5 e 6.

## Giro 8 (istanza nuova): 0 / 0 / 1 / 2, PULITO
| # | Gravità | Rilievo | Prova | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | Due caricatori per nome esistono già e non controllano | `modello_v4.py` r. 783, `state.c` r. 203; 33 programmi v4 a caso senza `derivati`: 5 sbagliati senza avviso | secondo cancello, prova 6 |
| 2 | BASSO | Mancano quattro cartelle da leggere | `import modello_v5` e `compile_lane` falliscono con le sole cartelle elencate | elenco e incarico |
| 3 | BASSO | Il pezzo 5 può restare senza padrone | `calendar.txt`: A3 finisce l'01/01 | sostituto |
