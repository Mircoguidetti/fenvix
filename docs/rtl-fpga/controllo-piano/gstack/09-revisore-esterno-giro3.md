# Revisore esterno, giro 3, su `CONTROLLO.md` (18/12/2026)

Revisore: istanza di Claude separata, con i file e la domanda. Nessun file modificato tranne questo.

## Esito: PULITO (0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO)

## Cosa ho rifatto (comandi e risultati)

- `python3 conta_stati.py <CONTROLLO.md>` e `awk -f conta_stati.awk <CONTROLLO.md>`: APERTO 4, FATTO 7, FUORI 19,
  MANCA 17, PIANO 9, SUPERATO 4, totale 60. Torna con il testo (r. 39-41, r. 167-168).
- `awk -f somma.awk minimo/lavori.csv lavori.csv` e `python3 somma.py`: 24,00 e 34,75. Torna.
- Somma a mano delle tabelle di §2: N1 2,5-4; N2 5,5-7,5; N3 1,5-2; N4 1-1,5; N5 8,5-11,5; N6 1-1,5 (N6a 0,5 + N6b
  0,5-1); N7 2-3,75 (N7 1,5-2,75 + N7f 0,5-1); N8 1; N9 1-2 → 24-34,75. Ogni riga N di `lavori.csv` e di
  `minimo/lavori.csv` coincide con il testo e con la tabella del §11 del piano.
- `calendario.py` e `calendario_awk.sh` nelle due cartelle: fine 92,5 (alto) e 89,5 (basso), uguali fra i due modi e
  uguali ai file `risultato_*` salvati (`cmp`: nessuna differenza). Piano di partenza
  (`lab/rtl-fpga/piano-v4/calendario.py`): 86,5. Quindi +3/+6 g: torna.
- Cammino critico: basso N1, N6b, N7f; alto anche N2 (`critici:` dell'awk). Torna con r. 48-49.
- Dipendenze cambiate rispetto a `piano-v4/lavori.csv` (5 righe: 3a.2, F3.1, F3.2, F3.6, F4.4, F6.2): ogni
  dipendenza tolta resta vera passando per la riga N nuova (es. F3.6 ← N6b ← F3.5). Nessun errore.
- Verilator a due stati: `languages.rst` r. 263 del ramo master dice proprio "Verilator is mostly a two-state
  simulator, not a four-state simulator" (scaricato oggi).
- Git: 35211c7 (Gemmini, 17/12 17:25) è prima di 9407c5b (riparto, 17/12 19:17). Torna.
- Copie in `/mnt/project-files/`: diverse dal repo solo `testbench-clienti/STIMA.md`. Torna.

## Citazioni controllate (circa 95, tutte a mano con `sed -n`)

`PIANO-v4.md` al commit 924dc4a: r. 36-38, 63, 69, 267, 269, 271, 275-276, 282-287, 291-293, 310-318, 335, 344,
348-349, 362, 365, 372, 376-377, 389, 403, 412, 414, 419, 432, 445, 451, 467, 471 (2,23 €/h e "fotografia non si può
ripristinare"), 478-481, 492-496, 503-505, 533, 601. Tutte giuste.

Altri file: `esecuzione-selettiva/RISULTATO.md` r. 5, 26, 114, 120-122, 132, 134-137, 255; `fase2/FRA-FPGA.md` r. 85;
`fase2/RISULTATI-fase2.md` r. 1, 14, 28, 32, 38-42; `fase2/DEBUG-B.md` r. 19; `fase2/NUMERI.md` r. 175-181;
`sovrapposizione/RISULTATO.md` r. 21-22, 102; `idee-fable/RISULTATI-RISVEGLIO.md` r. 19, 25, 103-107;
`RISULTATI-BANDA-HOST.md` r. 24; `idee-fable/REVISIONE.md` r. 23, 29, 162, 214, 224, 246-256;
`gemmini/PIANO-GEMMINI.md` r. 3-5; `RISULTATI-GEMMINI.md` r. 126-133, 165-167; `verifica-fable/VERIFICA.md` r. 87,
97, 109, 121-125; `verdetto-fable.md` r. 48; `memo-debug-v4.md` r. 6, 63, 71, 87, 108-112, 115, 119-120, 145, 149;
`CONCORRENTI-16-12.md` r. 17-21; `testbench-clienti/STIMA.md` r. 201, 232; `aziende-ai/ANALISI.md` r. 460, 469, 482;
`capacita/CAPACITA.md` r. 276-282; `aziende-ai-revisione/REVISIONE.md` r. 187, 194, 198, 202;
`studi/prezzi/PREZZI.md` r. 60-66, 123, 229-239; `vendita/COME-VENDERE.md` r. 190, 207, 219-232;
`concorrenti/VERIFIRE.md` r. 145, 150, 155; `provider/CONFRONTO-PROVIDER-FPGA.md` r. 41-46, 67-71;
`vendita/landing/PIANO-PAGINE.md` r. 107-109; `verilator-veloce/RISULTATI.md` r. 35, 47-53;
`office-hours-*` r. 74, 107, 108-110; `ceo-review-39x-contro-3x.md` r. 51; `fase1/RISULTATI-fase1.md` r. 43.
Giuste tranne le due del BASSO 1 e 2.

## Rilievi

### M1. MEDIO: 8,92 € non esce da un programma ed è diverso dal listino; il piano dice 8,90 € per le stesse 4 h

- CONTROLLO r. 44, r. 173, r. 221, r. 228 ("4 h × 2,23 €/h"), r. 362 e titolo del §11 del piano (r. 632): 8,92 €.
- Il 2,23 €/h di r. 471 è arrotondato. Prezzo vero dal programma del piano (`costi_v4.py`: listino × 1,22 / 1,0855):
  `grep f2.6xlarge lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` → 1,98 $/h;
  `python3 -c "print(4*1.98/1.0855*1.22)"` → **8,90**.
- Lo stesso piano scrive 8,90 € per 4 h di f2.6xlarge (r. 191 e r. 521), e il revisore giro 2 del piano aveva già
  corretto "8,92 → 8,90 €" (r. 621). La correzione di giro 2 del controllo (`07-correzioni-giro2.md`, "8,92 non 8,90")
  ha rimesso il numero sbagliato, partendo dal prezzo arrotondato.
- Effetto: 0,02 €, nessuna decisione cambia; ma è un numero che il documento dà come conto e contraddice il piano.
- Correzione: 8,90 € (4 h × 1,98 $ al cambio e IVA di `costi_v4.py`) in tutti i punti.

### M2. MEDIO: la strada (b) per Lotus viene esclusa nel documento, ma il file la lascia a Mirco

- `CONCORRENTI-16-12.md` r. 18-21: due strade, (a) Vl-NTT e Vl-Chronos nel nostro motore, (b) lr10 nel compilatore
  di Lotus "sulla nostra macchina, gratis"; "Nessuna delle due è stimata: va stimata e approvata da Mirco".
- CONTROLLO r. 312-314: "La strada (b) ... resta fuori", con un motivo non misurato ("quanta memoria serva a quello di
  Lotus non è misurato (STIMATO: simile)"). D6 (r. 362) chiede a Mirco solo N7, cioè la strada (a). La (b) non ha
  stima e non è fra le decisioni del §3.
- Il documento scrive che la (b) chiederebbe il sì di Mirco, quindi non spende niente; ma toglie a Mirco una delle
  due scelte che il file gli assegna, e la toglie con una stima, non con un dato.
- Correzione: una riga in D6 (o fra le non urgenti): "strada (b): non stimata; memoria richiesta non misurata;
  raccomandazione: fuori", e la scelta resta a Mirco.

### B1. BASSO: `contratti/ISA.md` r. 45 è vuota; "Caricamento (una volta)" è r. 46

- `sed -n 45p docs/rtl-fpga/contratti/ISA.md` → riga vuota; `grep -n "una volta" .../ISA.md` → `46:1. **Caricamento
  (una volta):**` (uguale al commit 924dc4a). `07-correzioni-giro2.md` scrive di averlo controllato con
  `sed -n 45p`: non torna.

### B2. BASSO: riga 33 cita "memo r. 64" per le X; le X sono a r. 67

- `sed -n 64p memo-debug-v4.md`: "Abbiamo già i nomi giusti..."; r. 67: "in FNX-IR non esistono X e Z".

### B3. BASSO: "lì finisce insieme alla fase 6 o mezza giornata dopo" vale solo nel caso alto

- CONTROLLO r. 49-50. `minimo/calendario.py`: N2 82,5-88,0, F6.2 82,5-89,5: nel caso basso N2 finisce 1,5 g prima
  della fase 6. Nel caso alto 92,5 contro 92,0: mezza giornata dopo. Il testo dice "nel caso alto", ma la frase dopo
  si legge per tutti e due i casi.

### B4. BASSO: riga 57 cita "Parendi tab. 2"; il repo ha quei numeri come tab. 3

- `lab/rtl-fpga/dati/parendi_tab3.csv`, riga lr10: 9,27 (Xeon, multithread) e 6,27 (EPYC, multithread);
  `PIANO-v4.md` r. 41: "Parendi tab. 3". I numeri tornano, il numero della tabella no (dichiarato "non riletto da me").

### B5. BASSO: N4 e N6a stanno nel calendario ai giorni 0-2 (16-17/12), prima della data del documento (18/12)

- `risultato_calendario.txt`: N4 0,0-1,5, N6a 1,5-2,0. Il documento è del 18/12 (giorno 2). Nessun effetto sulla fine
  (F3.1, che li aspetta, parte al giorno 18), ma le date di N4 e N6a nel calendario sono nel passato.

## Cosa non ho trovato

- Nessuna decisione che i file danno a Mirco presa nel documento, tranne la strada (b) di M2: D1, D2 (knock-out
  in riserva), D3, D4 (solo raccomandazione), D5 (O5, O8), D6 (N2, N7), S1, sito, N5, Nitro, O3, sintesi del chip del
  cliente, I1-I7, S3 parte 2 restano a lui o fuori con il suo sì scritto.
- Nessuna contraddizione fra conteggi, somme, calendario e testo; le 17 righe MANCA vanno tutte in N0-N9 (12, 55 →
  N3; 19, 20, 36 → N6; 21 → N1; 23 → N2; 28 → N7; 32 → N5; 38-40 → N4; 48, 51, 59 → N0; 49 → N9; 52 → N8).
- Non ho controllato che la tabella copra ogni idea di tutto il repo (ho guardato solo che le cartelle elencate a
  r. 15-20 siano lette e che `FASE0-crediti-quota.md` e `PARALLELO-fasi.md` non abbiano decisioni nuove).
