# Revisore esterno, giro 8: contratto ISA v4

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 1 basso (22/12/2026). Revisore: un'altra istanza di Claude, che ha avuto
solo i file e la domanda. Non ho aperto gli altri file di questa cartella né i messaggi dei commit.

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (tutto in copia sotto `/tmp/rev8-esterno`, nessun file del repo toccato tranne questo):
- `ISA-v4.md`, `isa-v4.csv`, `contratti/ISA.md`, `modello_v4.py` e `genera_v4.py` letti per intero; `prove_v4.py` e
  `guasti_v4.py` in parte; `PIANO-v4.md` r. 285-340 e le righe citate dal contratto.
- `prove_v4.py` rifatto: 66 s, uscita uguale a `risultati/prove.txt`. `conti_v4.py` e `conti_v4.awk` danno le stesse righe,
  uguali a `risultati/conti.txt`. I numeri della sezione "Verificato", di §5, §9 e §10 tornano con quelle uscite
  (anche da 7 a 38 operazioni, fino a 94 con le letture anticipate; somme di §10 13 g e 6 g).
- Guasti: 142 nella lista e 100 controlli nel modello, come dice il testo; 5 guasti rifatti a mano, 5 presi. Per il
  resto ho letto `risultati/guasti.txt` (142 su 142; 91 + 2 + 7 = 100).
- **Il testo basta per scrivere il core?** Ho scritto un simulatore nuovo partendo dal testo e dal csv, con un decodificatore
  mio e senza il motore di `modello_v4.py`: 5.956 programmi, 93.386 Vcycle, 3.616 fermate. Registri, memorie, uscite e
  Vcycle della fermata uguali all'interprete RTL. Consegna ideale: non prova i ritardi.
- **Ritardi, pause e host su programmi nuovi** con il modello: 1.185 programmi mai usati prima (semi da 300.001, fino a
  6 FPGA), 28.220 Vcycle, 5,6 milioni di pause, 1.839 corse reattive: nessuna differenza e nessun blocco.
- **Il modello accetta in silenzio programmi sbagliati?** Programmi giusti con 1 o 2 cambi a caso (registri, bit `u`,
  ordine, scadenze), corsi in 4 modi (corse divise in modo diverso, ritardi, code). Senza `LUT`: 5.172 programmi cambiati ed
  eseguiti, mai due risultati diversi senza errore; in 13 l'errore (uscita mandata diversa dal registro) esce solo in
  alcune corse, perché il modello lo guarda solo sull'ultimo Vcycle di ogni corsa. Con le `LUT`: 1 caso su 3.650, ed è il buco già dichiarato in cima al
  contratto (una `LUT` che legge un temporaneo del Vcycle accanto).
- Dimostrazione di §5.4 e regole di §5.5 rifatte a mano per V = 1 e V = 2, coda per mittente, FPGA ferma o non partita.
- Riferimenti: righe di `PIANO-v4.md` (302, 406, 409, 585, 759) e di `compila.py` (149-155, 173); numeri di A2 (matrice, VCPL,
  t_x) in `RISULTATI-A2.md`; la FPGA 1 è davvero la più carica (2.666 parole).

**NON verificato:**
- le due citazioni RIPORTATE (Manticore, Lotus): la rete di questa sessione rifiuta arxiv.org e people.csail.mit.edu (HTTP 403);
- i numeri che il testo prende da `gstack/07b` (28 fermate su 57) e `gstack/11` B3: la cartella non andava aperta;
- `guasti_v4.py` intero (non rifatto, come chiesto);
- le stime in giorni di §10 e tutto quello che il contratto dichiara già non verificato (chip veri, RTL, sintesi).

## Rilievi

### B1. BASSO: "partita almeno L + X cicli prima" è X, non L + X
- **Dove:** `ISA-v4.md` §5.5, "Non può bloccarsi", r. 310.
- **Prova:** §5.4 chiede s + L + X ≤ V · VCPL, con s il ciclo di **emissione** dell'`XSEND`. Il lotto parte quando la casella è
  scritta (§5.1), cioè al ciclo s + L: quindi almeno **X** cicli prima della fine, non L + X. Provato sul modello con
  VCPL 20, L 3, X 5, V 2: l'`XSEND` al ciclo 12 dell'ultimo stadio è accettato e il lotto parte al ciclo 15, 5 cicli prima
  della fine (L + X sarebbe 8). Al ciclo 13 è rifiutato, quindi 5 è il minimo.
- **Perché BASSO:** la conclusione resta vera, perché basta X ≥ 1. La regola da seguire è quella di §5.4, che è giusta.
- **Correzione:** al posto di "la fermata di k − 1 è partita almeno L + X cicli prima della fine del periodo k (§5.4)" scrivere
  "la fermata di k − 1 è partita almeno X cicli prima della fine del periodo k (§5.4)".
