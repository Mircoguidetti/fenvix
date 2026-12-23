# Giro 3, gstack: `plan-eng-review` e `review` completa sulle regole della corsia (C1), 23/12/2026

**Cosa vendiamo e a chi** (`PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

| Skill | Su cosa | Critici / alti / medi / bassi |
| --- | --- | --- |
| `plan-eng-review` | `PIANO.md`, `CORSIA-v4.md` | 0 / 0 / 0 / 1 (B2) |
| `review`, tutti gli specialisti | `prova/`, `corsia-v4.csv` | 0 / 0 / 0 / 3 (B1, B3, B4) |
| **Totale** | | **0 / 0 / 0 / 4** |

**Esito: PULITO** (zero critici, alti e medi). I 4 bassi non cambiano nessuna regola del contratto.

**Come:** ruoli degli specialisti fatti da me, uno dopo l'altro. Saltati: telemetria, aggiornamenti, scritture fuori dal repo, ricerche sul web, voce esterna (la fa il revisore a parte). Ai punti di scelta ho preso la raccomandazione: "deciso da Claude, da rivedere". I miei guasti sono in `/tmp`, non salvati; sotto c'è come rifarli.

## Bassi

### B1. "Se si toglie una regola dai controlli una prova se ne accorge" non vale per tutte (`CORSIA-v4.md` r. 18, `PIANO.md` r. 44)
I 55 cambi di P6 sono visti, ma l'elenco è scritto a mano. Ho cambiato `corsia_isa.py` anche in altri modi: con questi P1, P4, P5 e i controlli che P2 fa sui suoi programmi passano ancora.

| Cambio | Controllo | Programma sbagliato che allora passa |
| --- | --- | --- |
| tolto `< m['R']` | K7 | `SEND` dalla corsia al core 1 con `rd` 2.100. In v4 il campo era da 11 bit, qui da 12: è una regola nuova |
| `k` fino a 4.095 | K2 | `SHL` con `k` = 16 |
| `w` da 0 | K2 | `SLICE` con `w` = 0 |
| `c <= base` invece di `c < base` | K1 | un core normale con il numero della corsia, 324 (il guasto di oggi usa 325) |
| `<` invece di `<=` su VCPL (K6, K3 posto, K3 core) e su Pc (K3) | K3, K6 | al contrario: si rifiuta un programma giusto che finisce proprio a VCPL o riempie Pc |

- **Perché basso:** il codice è giusto, risponde K7, K2, K2 e K1 ai primi quattro. I 12 buchi del giro 2 sono chiusi. Resta una frase più larga della prova.
- **Correzione, provata (vede tutti e 8 i cambi):** quattro guasti in P5: `SEND` di `posti[0]` con `rd` 2.048 (K7); parole scritte a mano `SHL` con k 16 e `SLICE` con w 0 (K2); core 324 (K1).
  Più un programma al limite che deve passare: `Pc` 4, posto 4 = `NOP 95`, `SET`, `NOP 4`; posto 5 = `NOP 91`, `SEND` core 1 rd 1.792; `NOP 39` in fondo al core 1. Poi questi cambi in `CAMBI`.

### B2. K7 "la FPGA ne ha una" è nel testo ma non nei controlli (`CORSIA-v4.md` r. 142 e 150; `corsia_isa.py` r. 154-177)
- Il testo dice che `corsia_isa.py` fa K1-K12. `controlla` però vuole sempre una corsia. Con `corsia=None`, un core che fa `SEND #324` dà `TypeError`, non K7; lo stesso `TypeError` lo dà un programma giusto di quella FPGA. Con una corsia vuota il `SEND` passa (risposta 0). Nessun guasto in P5 o P6. Perché conta: K10 vale "per ogni core di un programma con `isa` = 5", quindi C3 deve controllare anche le FPGA senza corsia. Basso perché su lr10 la corsia c'è in tutte e 8.
- **Correzione:** accettare `corsia=None` (niente posti, niente costanti, `SEND` verso NX · NY = K7), con un guasto e un programma giusto. Oppure scrivere al §9 che questo pezzo lo fa C3.

### B3. P4: "di cui 2 con il riporto letto in un registro di arrivo" conta i nomi dei casi, non il campo (`prove.py` r. 264)
- Prova: in una copia ho messo nel caso "core -> corsia, diretto" `c` = 3.584, che è un registro dei posti. P4 stampa ancora "di cui 2".
- È il B5 del giro 2, chiuso a metà. Il numero di oggi è giusto (`c` = 0 e `c` = 1.800).
- **Correzione:** contarli da `c` (< 2.048 nella corsia, ≥ 1.792 in un core), o togliere la frase.

### B4. Il confronto con il registro 21 può confondere due campi (`corsia_isa.py` r. 115)
- Prova: `controlla_circuito` accetta Lf 260 e Sc 4 su un circuito con Lf 4 e Sc 5, perché 260 + 4 · 256 = 4 + 5 · 256. Serve un Lf oltre 255, che nessuno userà: per questo è basso.
- **Correzione:** confrontare i tre campi uno per uno, oppure K1 con Lf e Sc ≤ 255 e Pc ≤ 65.535.

## I rilievi del giro 2
| Rilievo | Stato, con prova |
| --- | --- |
| M1, registro 21 | **chiuso.** In `fnx4_macchina.sv` il numero del registro ha 5 bit, 21 è libero e oggi rende 0 (`q_reg <= '0`, poi `default`). Pc 4.096 sta nei 16 bit. Citato in K1, §8 e §10 (h) |
| M2, regole senza prova | **chiuso** per tutte e 12; resto in B1. P6 non passa a vuoto: la copia non cambiata supera P4 e P5; dei 55 cambi, 54 fermano un confronto di P4 o P5 e 1 (`dest in core`) dà `KeyError` |
| B1, K7 | chiuso nel testo, non nel codice (B2) |
| B2, K13 | **chiuso.** Scrittura e lettura tornano su due corsie; 15 guasti di P5 sul file, tutti presi da K13 |
| B3, elenco del §9 | **chiuso.** I due aggiunti ci sono davvero altrove: parte della rete in `modello_v4.py` r. 229, parole in `carica4.py` r. 85 |
| B4, coda degli `XSEND` | **chiuso.** Il §10 (e) torna con `corsia.v` (il `SEND` esce a t + Lf) e non contraddice il §5: i lotti restano a s + L |
| B5, conto di P4 | a metà (B3) |
| B6, `conta_salvati.py` | **chiuso.** Rilanciato: 109 e 27, 160 e 223, 1.751 e 2.181, come nel testo e in `risultati.txt`. Legge i file senza eseguire codice |

## Altro controllato
- **Prove:** P1-P6 passano, 22 s, righe uguali a `risultati.txt`. 59 guasti, 13 controlli, 55 cambi: tornano con testo e piano.
- **Specialisti:** prove B1, B3; contratto B2; affidabilità B4; manutenzione, velocità, sicurezza, semplificazione, dati, macchine a stati: nessun rilievo. **Prove indebolite:** nessuna.
- **Portata e forma:** come nel giro 2. **Fuori:** C2, C3, C7, V = 2. **Aperti:** quelli già scritti nel contratto (programma vero, incroci, frequenza, lettura dell'host).
