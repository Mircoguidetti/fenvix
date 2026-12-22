# Revisione gstack `review` dei risultati "quanto scambio si nasconde con V = 1", giro 3 (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 4 bassi, tutti con la prova. Nessun file del lavoro cambiato da me.

I sei periodi, la risposta "sì, si recupera" e la decisione consigliata reggono. I rilievi del giro 2 sono corretti. I quattro bassi sono frasi da sistemare in `RISULTATI.md`: due riguardano il §4, che passa dati al confronto D4.

- **Skill:** gstack `review`, "full review" con `--all-specialists`, commit `681bb1d6` (lavoro intero: ultimi 3 commit).
- **Specialisti fatti da me, uno dopo l'altro**, senza altri agenti: prove, affidabilità, stati, manutenzione, semplificazione, prestazioni, sicurezza, controllo incrociato, casi limite. Contratti API, dati e grafica: niente da guardare.
- **Diverso dalla skill:** script `gstack-*`, registro e telemetria non eseguiti; le liste degli specialisti le ho scorse, non applicate voce per voce. Il revisore esterno di questo giro è un lavoro a parte: non l'ho letto.

## Cosa ho verificato / cosa NON ho verificato
**Verificato (eseguito qui, script in `/tmp/rev-gs3`):**
| Controllo | Risultato |
| --- | --- |
| `controlla.py` sui 6 calendari | uscite identiche ai file salvati, `CONTROLLO: OK` |
| `conto.awk` e `prove.py` | identici a `conto.txt` e `prove.txt` |
| RTL rifatto: a0 lento (trasporto 2.032, corse da 1, 2, 4 e 16 Vcycle) e a2 veloce (982) | 4.690,0 e 4.327,0 cicli a regime |
| RTL a0 lento con 1.878, il trasporto della tabella | 4.690,0 cicli, 0 pause, scambio più lungo 2.663: sta sotto X = 2.666 |
| Il caricatore adesso controlla le scadenze con l'X vero (a0 lento) | accetta P 4.690 con X 2.666; rifiuta X 2.667 e P 4.689 |
| `periodo` senza fasi, `non_lette`, `verifica_lotti` contro un conto mio (`periodo.py`) | 400 casi a caso uguali; con P − 1 rifiutati tutti i 340 casi in cui decide lo scambio |
| Lotti e margini rifatti dai 9 file `nuovo-X*.pkl` (`dati.py`) | 20.165 parole (17.216 lette), al più 49 lotti per verso e 7 per coppia, margine minimo 0 |
| Numeri di `RISULTATI.md` §1-§4 contro `risultati/` e `scartato/` | tornano, tranne i rilievi qui sotto |

**Non verificato:** compilazioni e divisioni rifatte da capo; `insieme.py` e `limite.py` rieseguiti per intero; `tutto.sh` dall'inizio alla fine; le altre 4 corse RTL salvate (lette, non rifatte); i tempi di lavoro del §5.

## BASSI
### B1. §4: i periodi del core di oggi valgono solo con le FPGA sfasate, e non è scritto
`tutto.sh` calcola quella tabella con `--fasi`, mentre il §2 dice che lo sfasamento si lascia. Il §4 non avverte.

**Prova** (`oggi.py`, stessi tempi salvati in `oggi-X*.pkl`):
| | a0 | a1 | a2 |
| --- | --- | --- | --- |
| X 2.666, scritto (sfasate: la FPGA 3 è avanti di 558-693 cicli) | 5.080 | 5.131 | 5.057 |
| X 2.666, partenza insieme | 5.643 | 5.824 | 5.615 |
| X 1.700, scritto | 4.114 | 4.606 | 4.258 |
| X 1.700, partenza insieme | 4.677 | 4.858 | 4.649 |

**Perché basso:** i numeri sono giusti con le fasi (`core-di-oggi-a*.txt` le scrive) e la decisione su V = 1 non li usa.
**Correzione:** scrivere "con le FPGA sfasate" sopra la tabella e aggiungere le due righe senza sfasamento, prima di passare i dati a D4.

### B2. §4: "più del suo tempo di oggi con consegna gratis (6.483)" confronta due cose diverse
Il 6.800-7.600 comprende circa 2.500 cicli per scrivere i valori nei registri. Il 6.483 no, ma anche oggi quel core li paga (`CL.md` §4, regola 2: l'host consegna le caselle fra due Vcycle).

**Prova** (a0 lento, stessa stima della porta): 2.463 / 8 × 8,2 = 2.524; oggi 4.605 + 1.878 + 2.524 = **9.007**. Mandando mentre calcola: 5.080 − 788 + 2.524 = 6.816 oppure 5.080 + 2.524 = 7.604, cioè il **16-24 % in meno**, non di più. Con partenza insieme (B1): 7.379-8.167, il 9-18 % in meno.

**Perché basso:** la frase dice "consegna gratis", quindi alla lettera è vera, e il confronto fra i core è di un altro lavoro. Ma chi legge capisce che al core di oggi non conviene, ed è il contrario.
**Correzione:** mettere accanto 9.007 (STIMATO), o togliere il confronto con 6.483.

### B3. §1: "il periodo non si allunga: quei lotti avevano margine" non vale per a0 lento
**Prova** (`lunga.py`, trasporto 2.032): in a0 lento l'RTL fa 7 pause nella corsa da 2 Vcycle e 13 in quella da 16, la più lunga di 153 cicli. Le pause sono anche in `rtl-a0-X2666.txt` (12 e 25, somma delle corse). Negli altri tre casi le pause sono 0 e la frase è giusta.

A regime sono sempre 4.690,0 cicli, anche con 16 Vcycle: dopo le prime pause chi riceve resta un po' indietro e i lotti arrivano in tempo. Costa circa 140 cicli per corsa, una volta sola.
**Correzione:** "in a0 lento le FPGA si fermano all'inizio di ogni corsa, circa 140 cicli in tutto, poi il periodo è lo stesso; negli altri tre casi c'era margine". Vale la pena aggiungere che con 1.878, il trasporto della tabella, le pause sono 0.

### B4. §3: "col trasporto veloce il guadagno è al più il 3-10 %" non è un massimo
Era il conto del giro 2 sulla seconda FPGA dei calendari vecchi. Ma quei calendari non spingono le altre FPGA sotto la 3.

**Prova** (`senza3.py`, scadenze trattate di nuovo a X 1.700 senza contare la FPGA 3, 12 giri): 4.163 → 3.924, 4.643 → 4.108, 4.327 → 4.108, cioè **5,7 / 11,5 / 5,1 %**. È una ricerca, non un limite provato: il vero può essere più alto.
**Perché basso:** l'ordine dei rimedi non cambia, anzi il primo si rafforza.
**Correzione:** "circa il 5-12 % (MISURATO con una ricerca, non un massimo)".

## Punti confermati, corretti, aperti
| Stato | Punti |
| --- | --- |
| **Confermati** | i 6 periodi e i due confronti del §1; limiti del core v4; quando partono gli `XSEND`; tabella dei passi e sfasate del §2; sensibilità e limiti del §3; decisione (V = 1, divisione in due passi, 1 g) |
| **Corretti dal giro 2** (`04`) | M1 (niente sfasamento: tabelle, codice e RTL rifatti), M2 (parole non lette in un lotto loro, stima a 1 g), B1 (2.463 parole), B2 ("e con queste `XRCV`"), B3 (numero scritto, ma da aggiornare: B4 qui) |
| **Corretti dal giro 2** (`04b`) | 1 (V = 2 chiede anche il core), 2 (3 g presi in prestito), 3 (i 788 tolti nel conto basso), 4 (da dove viene il 15 %) |
| **Aperti** | B1, B2, B3, B4 di questo giro |

**Nota, non un rilievo:** `prove.py` non prova `periodo` senza fasi né `non_lette`, le due parti nuove. I miei 400 casi non trovano errori: `periodo.py` si può copiare lì.
