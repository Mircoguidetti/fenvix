# Revisore esterno, giro 2: controllo del piano v4 (18/12/2026)

Revisore: istanza di Claude nuova, con solo i file e la domanda. Nessun file toccato tranne questo.

Domanda: `CONTROLLO.md` dice, per ogni idea o decisione, dove sta nel piano v4 o perché è fuori, aggiunge N0-N10
con stime e piano B ed elenca le decisioni aperte di Mirco (D1-D5). È vero e coerente?

## Esito: NON PULITO

0 CRITICO, 1 ALTO, 2 MEDIO, 5 BASSO.

## Cosa ho controllato, e regge

- **Programmi rifatti girare** (in `lab/rtl-fpga/controllo-piano/`):
  - `python3 calendario.py` e `sh calendario_awk.sh`: uscita uguale byte per byte a `risultato_calendario*.txt`;
    fine 92,0. Stessa cosa in `minimo/`: fine 89,5. Piano di base `lab/rtl-fpga/piano-v4/calendario.py`: 86,5.
    Spostamento 3-5,5 g: giusto. (I due `calendario.py` sono lo stesso programma: `diff` vuoto.)
  - `python3 somma.py` e `awk -f somma.awk minimo/lavori.csv lavori.csv`: 24,0 e 35,2. Rifatto a mano dai titoli
    N1-N10 (2,5+5+1,5+1+8,5+1+2+1+1+0,5 = 24; 4+7+2+1,5+11,5+1,5+3,75+1+2+1 = 35,25): giusto. Le righe delle
    tabelle di N1, N2, N3, N4, N5, N6, N7, N8 sommano ai loro titoli.
  - `python3 conta_stati.py ../../../docs/rtl-fpga/controllo-piano/CONTROLLO.md` e `conta_stati.awk`: APERTO 4,
    FATTO 7, FUORI 17, MANCA 19, PIANO 9, SUPERATO 4, totale 60. Uguale al testo (r. 39-41, r. 166).
- **Dipendenze di `lavori.csv` contro il testo.** `diff` con `piano-v4/lavori.csv`: le righe vecchie cambiano solo
  in 3a.2 (←N3), F3.1 (←N4), F3.2 (←N1), F3.6 (←N6b), F4.4 (←N7f N8 N10), F6.2 (←N9 N5); i legami tolti restano per
  via indiretta (N3←3a.1, N1←F3.1, N6b←F3.5, N9←F6.1). Corrispondono al testo: N1 prima delle 30 sintesi, N3 nella
  3a, N4 prima del core, N5 dopo la fase 2 e prima della prova della fase 6, N6b in fase 3, N7f dopo le 20 sintesi,
  N2 dopo F5.3 e nessun lavoro della fase 6 lo aspetta, N10 prima del numero vero.
- **Git:** 35211c7 (Gemmini, 17/12 17:25) non è antenato di 9407c5b (riparto, 19:17): giusto.
- **Citazioni a campione: circa 75 righe in 30 file**, tutte lette al testo. Reggono, fra le altre: `PIANO-v4.md`
  r. 36-38, 41, 63, 69, 269, 271, 275, 282-287, 291-293, 310-318, 335, 344, 346, 348-349, 362, 365, 372, 376, 389,
  403, 412, 414, 416, 419, 432, 434, 443, 445, 451, 467, 471, 478-481, 492-496, 503-505, 533 (le righe prima della 598
  non sono spostate dalle modifiche dopo 924dc4a: `git diff 924dc4a HEAD` le cambia sul posto);
  `esecuzione-selettiva/RISULTATO.md` r. 5, 26, 114, 120-122, 132, 134-137, 255; `fase2/FRA-FPGA.md` r. 85;
  `fase2/RISULTATI-fase2.md` r. 1, 28, 38, 40, 42; `fase2/DEBUG-B.md` r. 19; `fase2/NUMERI.md` r. 175-181;
  `sovrapposizione/RISULTATO.md` r. 21, 102; `idee-fable/RISULTATI-RISVEGLIO.md` r. 19, 25, 103-107;
  `RISULTATI-BANDA-HOST.md` r. 24; `idee-fable/REVISIONE.md` r. 23, 29, 162, 214, 224, 246-256;
  `verifica-fable/VERIFICA.md` r. 87, 97, 109, 121, 123, 124; `verdetto-fable.md` r. 48; `gemmini/PIANO-GEMMINI.md`
  r. 3-5; `RISULTATI-GEMMINI.md` r. 126-133, 165-167; `memo-debug-v4.md` r. 63, 69-71, 87, 108-112, 115, 119-120,
  149; `CONCORRENTI-16-12.md` r. 17-21; `capacita/CAPACITA.md` r. 276-282; `testbench-clienti/STIMA.md` r. 201, 232;
  `aziende-ai/ANALISI.md` r. 460, 469, 482; `aziende-ai-revisione/REVISIONE.md` r. 187, 194, 198, 202;
  `vendita/COME-VENDERE.md` r. 190, 207, 219-224, 227-232; `studi/prezzi/PREZZI.md` r. 60-66, 123, 229-239;
  `concorrenti/VERIFIRE.md` r. 145, 150, 155; `provider/CONFRONTO-PROVIDER-FPGA.md` r. 41-46, 67-71;
  `verilator-veloce/RISULTATI.md` r. 35, 47-53; `landing/PIANO-PAGINE.md` r. 107-109; i tre `office-hours-*` e
  `ceo-review-39x-contro-3x.md` r. 51.
- **Decisioni di Mirco rispettate:** D1 (selettiva), D2, D3, D4 (ISA v2, `PIANO-v4.md` r. 310-318), D5 (O5 e O8,
  `CAPACITA.md` r. 279 e 281 "decisione di Mirco"), S1, pagine del sito, U6 (`PIANO-v4.md` r. 495-496) sono elencate
  come aperte, con una raccomandazione e non una scelta. Il riordino dei testbed (N3) era "deciso da Claude, da
  rivedere" (`CONFRONTO-PROVIDER-FPGA.md` r. 46), non di Mirco.

## Rilievi

### A1. ALTO: il confronto con Lotus sullo stesso design (N7) è una decisione che i file danno a Mirco, e il documento la prende

- Fonte: `CONCORRENTI-16-12.md` r. 17-21: due strade, "(a) far girare il nostro motore anche su Vl-NTT e Vl-Chronos
  ... (b) compilare lr10 con il compilatore aperto di Lotus ... **va stimata e approvata da Mirco prima della fase 4**".
- Il documento la riporta (riga 28 della tabella, r. 112: "va stimata e approvata da Mirco prima della fase 4"), poi:
  - mette (a) nel piano come aggiunta N7 (r. 299-310; `PIANO-v4.md` §11, riga N7) e nel calendario sul cammino
    critico (`lavori.csv`: `F4.4` dipende da `N7f`; `risultato_calendario_awk.txt`, "critici: ... N7f");
  - scarta (b): "La strada (b) ... resta fuori" (r. 308-310);
  - nella sezione 3 "Decisioni aperte (di Mirco, non decise qui)" (r. 365-376) l'approvazione di N7 non c'è:
    `grep -n "N7\|Lotus" CONTROLLO.md` nelle righe 365-376 non trova nulla. Non è nemmeno segnata "deciso da Claude, da
    rivedere".
- Perché conta: la domanda chiede che nessuna decisione assegnata a Mirco sia presa nel documento; qui la stima è
  fatta (giusto), ma l'approvazione e la scelta fra (a) e (b) sono prese, e un giorno della fine del progetto
  (91 → 92 nel caso alto, N7f in serie fra F4.3 e F4.4) dipende da essa.
- Correzione: una riga in §3 (es. D6: "Lotus sullo stesso design: strada (a), (b) o nessuna?") con stima e
  raccomandazione; in N7 e nel §11 del piano "da approvare da Mirco".

### M1. MEDIO: anche il debug sul motore vero (N2) viene da un memo che "propone, Mirco decide", e non è fra le decisioni aperte

- Fonte: `debug-e-luce/memo-debug-v4.md` r. 6: "Il piano `PIANO-v4.md` non cambia: questo memo propone, Mirco
  decide." Il sì di Mirco registrato copre solo il test gratuito della fase 2 (`fase2/PROGETTO-fase2.md` r. 41, "sì di
  Mirco del 15/12 ... il test gratuito del debug, alternativa A"); `office-hours-copiare-o-distinguere.md` r. 72-73:
  "Si può fare dentro la fase 2 o spostare più avanti: decide Mirco".
- Il documento mette N2 (5-7 g) nel piano (§11 del piano, riga N2) e nel calendario (`N2,5b,7,F5.3 N1`; nel caso alto
  N2 finisce a 92,0 come F6.2). Solo il posto (5b) è segnato "Deciso da Claude, da rivedere" (r. 225); la sezione 3 non
  chiede a Mirco il sì al debug sul motore vero.
- Correzione: una riga in §3 (sì a N2, con il suo costo in FPGA, vedi M2).

### M2. MEDIO: "le aggiunte costano 0 €" contraddice N2, che nello stesso paragrafo dice fino a 8,90 €

- `CONTROLLO.md` r. 44: "Le aggiunte costano 0 €"; r. 171: "Tutte 0 €"; tabella di N2 r. 217: "2-4 h di f2.6xlarge
  dentro le 40 h già previste (r. 434)" e r. 219 "**5-7 g, 0 € in più**"; `PIANO-v4.md` §11, titolo "aggiunte (0 €)".
- Ma r. 225-227, stesso N2: "Le ore su FPGA (2-4 h di f2.6xlarge) **non sono più dentro le 40 h** della prova finale:
  fino a 8,90 € (2,23 €/h, r. 471), da chiedere con la 5b". Le due frasi non possono essere vere insieme: con N2 nella
  5b, dopo F5.3 (`lavori.csv`), le 40 h di r. 434 sono già usate dalla prova finale.
- Il testo dice "da chiedere", quindi nessuna spesa senza sì; ma il numero di testa (0 €) è sbagliato, la riga di
  tabella dice il contrario della nota e la spesa non è fra le decisioni di §3.
- Correzione: "0 € tranne N2: fino a 8,90 € (sì di Mirco)" in r. 44, r. 171, tabella di N2 e §11 del piano.

### B1. BASSO: la riga 18 è MANCA ma va nella riserva (R7), non in un'aggiunta

- r. 97: riga 18 "MANCA | ... leva condizionata R7". Le righe 13, 14 e 60, trattate allo stesso modo (leve di
  riserva R5, R3, R8), sono FUORI. La riserva "nessun lavoro finché la 3a non dà t_x" (r. 346) non è un'aggiunta.
- Quindi r. 39-41 ("19 mancano ... raggruppate in 10 aggiunte, N1-N10, più ... N0") non vale per la riga 18; con la
  regola del documento il conteggio sarebbe MANCA 18, FUORI 18. In più r. 166-167 dice "aggiunte N0-N9", r. 40
  "N1-N10": N10 c'è (riga 57).

### B2. BASSO: elenco del cammino critico impreciso

- r. 47-48: "Sul cammino critico stanno N1, N6 parte b e N7". Il programma (`sh calendario_awk.sh`) dà "critici: ...
  N1 N6b N2 N7f": è N7f, non N7 (N7 finisce a 50,8 e ha margine), e nel caso alto anche N2 (finisce a 92,0, come F6.2).

### B3. BASSO: N0 dice "due decisioni" e ne elenca tre

- r. 177-179: "aggiungere due decisioni di Mirco ...: forma della prima vendita, prezzo e prova gratuita".

### B4. BASSO: nel piano la sezione 9, voce 9 dice ancora "senza fase né padrone: da stimare e collocare"

- `PIANO-v4.md` (HEAD) voce 9 di §9, invariata; il §11 dello stesso file colloca e stima U6 (N5, 8,5-11,5 g, "thread
  suo, dopo la fase 2").

### B5. BASSO: tre citazioni spostate di una riga

- `contratti/ISA.md` r. 45 (piano B di N1, r. 202 del controllo): la riga 45 è vuota, "Caricamento (una
  volta)" è alla r. 46.
- `fase2/RISULTATI-fase2.md` r. 13 (N4, r. 250, "il FNX-IR di lr10 non c'è"): è alla r. 14.
- `memo-debug-v4.md` r. 146: vuota, il testo è alla r. 145 (già noto al giro 1, lasciato).

## Cosa non ho verificato

- Le durate N1-N10 sono stime: ho controllato solo che le somme tornino e che stiano nei programmi.
- Non ho riletto `docs/guide/languages.rst` di Verilator (il giro 1 l'ha scaricato e trovato), né le porte delle URAM
  né i sorgenti di Lotus (il documento li dichiara NON VERIFICATI).
- Non ho letto per intero i rapporti gstack delle cartelle sorgente: le citazioni sono a campione.
