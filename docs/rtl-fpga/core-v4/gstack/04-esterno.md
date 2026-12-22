# Revisore esterno: piano del core v4 (V = 1), 22/12/2026

Letti: il piano, `ISA-v4.md` con `isa-v4.csv`, `modello_v4.py`, `genera_v4.py`, i tre file RTL della v2 che servono (core, macchina, nodo),
il banco N4, `ISA.md` (v2, §1-§7) e i punti citati di `PIANO-v4.md` e `RISULTATI-A2.md`. Non letti: gli altri rapporti in questa cartella e
`lab/rtl-fpga/core-v4/`. Programmini in `/tmp/rev04/` (non salvati nel repository).

**Voti: 0 CRITICI, 0 ALTI, 2 MEDI, 1 BASSO.**

## M1 (MEDIO): programmi con più di 4.096 parole, il limite manca in §2.7
- §2.7 elenca cosa rifiuta il caricatore, ma non parla di **P**, le parole di programma per core. In tutto il piano P non c'è.
- Per il contratto P è un parametro senza tetto (ISA v2 §1: "R, Rn, W, P, L ... sono parametri"; `modello_v4.py` controlla solo
  `len(parole) <= self.P`). Il core di partenza ne tiene 4.096 (`fnx_core.sv`, `parameter int P = 4096`).
- **Controesempio provato:** un core, P = 8.192, 5.000 parole, VCPL 5.020, L = 14. La prima è `SET r600, 1` (il registro RTL `r`). Il modello lo
  accetta e dà r = 1. La porta della v2 scrive `im[h_off[11:0]]`: la parola 4.096 copre la parola 0, che diventa `SET r745, 4095`.
  La `SET r600` sparisce e r resta 0, senza errore.
- Non è un caso strano: Rocket piccolo su 4 core chiede 5.101 istruzioni per core (`fase2/COMPILATORE.md` r. 126).
- MEDIO e non ALTO perché 4.096 è il valore proposto dal contratto e il compilatore di oggi si ferma da solo a `P_MAX`.
- **Correzione:** aggiungere a §2.7 "programma di un core più lungo della memoria costruita (4.096 parole)", con la sua prova.

## M2 (MEDIO): "se quello più il trasporto è ≤ X, e Q basta, non ci devono essere pause" (§3) è falso
Il risultato resta giusto, ma il banco darebbe per rotto un core giusto, e chi sceglie X con quella misura avrebbe una pausa a ogni
periodo. Tre motivi:
1. **I DP registri (§2.2).** Il passo decide DP cicli prima dei core, quindi vuole il lotto pronto DP cicli prima. La misura "ultimo
   `XSEND` arrivato → lotto pronto" non li conta.
2. **L'agenda legge una voce per ciclo, in ordine.** Più lotti con la stessa scadenza chiedono un ciclo l'uno, anche se sono tutti pronti.
3. **Gli ingressi.** X vale solo per stato e fermata (ISA §5.4): per gli ingressi a flusso il contratto non promette niente.

**Prova di 1 e 2** (simulazione del passo come è scritto in §2.2): VCPL 1.000, L 14, X 40, ultimo `XSEND` a 946, scadenza 0. È valido:
946 + 14 + 40 = 1.000 ≤ 1.000. Scambio più trasporto = X esatto, Q non conta, 49 periodi:

| DP | Lotti con la stessa scadenza | Pause |
| --- | --- | --- |
| 0 | 1 | 0 |
| 0 | 8 | 49 |
| 1 | 1 | 49 |
| 4 | 1 | 49 |

Ogni pausa dura almeno hmax: 18 cicli su un toro 12 × 8, cioè l'1,8 % con questo VCPL.

**Prova di 3** (modello v4, V = 1, X = 12, ritardo 1, Q = 4, 59 programmi, 20 Vcycle): con ingressi fermi 0 programmi con pause; a flusso
42 su 59; con l'host reattivo 43 su 59.

**Correzione:** scambio da confrontare con X = misura + trasporto + DP + coda dell'agenda (al più una voce per ciclo); la prova "zero
pause" si fa con gli ingressi fermi. Lo stesso conto va detto al compilatore quando sceglie X.

## B1 (BASSO): "La raccolta e la consegna non dipendono da V" (§2.6) è falso per la consegna
- ISA §5.2: la fermata di k entra dal periodo **k + V − 2**: k − 1 con V = 1, k con V = 2. L'apertura la controlla la consegna, e
  l'elenco "Mancano" di §2.6 non la nomina.
- Provato: modello con V = 2 e l'apertura di V = 1: 1 programma rotto su 58 (seme 58, "fermata 2 sopra una non ancora usata").
- Con V = 1 non cambia niente. **Correzione:** aggiungere l'apertura della fermata all'elenco.

## Cosa ho attaccato e regge
- **Code e pause (§2.3):** "il caso peggiore è senza pause" è vero. 3.000 casi a caso, 0 in cui una pausa riempie di più una coda.
- **Blocchi:** con V = 1 ogni lotto che la FPGA più indietro aspetta è di un Vcycle già emesso tutto da chi lo manda. Quindi l'ordine
  fisso della raccolta, il credito al primo `XSEND` e le prenotazioni in anticipo non creano un'attesa in cerchio (ragionamento sulle
  regole di ISA §5.4, non una prova sull'RTL).
- **Ordine dei controlli della consegna, scolo, prenotazioni azzerate all'avvio, ingressi e fermate buttati in scolo:** d'accordo con ISA §5.2 e
  §5.6.
- **Zone doppie, `XRCV` allo stadio 2, L = 3, periodi attaccati:** tornano con i tempi di `fnx_core.sv` e del banco N4.
- **Conti:** le due tabelle danno 10 e 18; 4 − 0,5 − 0,5 = 3 BRAM36 per core; VCPL 4.450-5.040 (`RISULTATI-A2.md` r. 101 e 169); L fino a 5
  e al più 6 core in `genera_v4.py`; `compila_v2.py` solo F = 1; 5 + 2 g in `PIANO-v4.md`.

## Cosa non ho controllato
- "Il modello v4 ne rifiuta 60 su 60" (§1): la fonte è un rapporto che non dovevo leggere, e non ho rifatto la corsa.
- La conversione di prova di PicoRV32 e Rocket (§4): non l'ho provata.

## Esito
**PULITO** (0 critici, 0 alti).
