# Revisore esterno, P3-P7 (porta dell'host, guasti, documento), giro 10 (22/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

Bersaglio: `git diff 132005c5 3e7b5e67 -- lab/rtl-fpga/fase3 docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (ramo
`claude/agenti`). Ho ricevuto solo i file e la domanda. Nessun file del repo cambiato tranne questo rapporto; niente
commit né push. Il mio lavoro è in `/tmp/rev-est-p8-giro10/` (fuori dal repo): `copia/` (`git archive 3e7b5e67` di
`lab/rtl-fpga` e `docs/rtl-fpga`), `copia_senza365/` (la stessa, con la sola r. 365 di `banco/test_n1.py` tolta),
log `A_nuovo.log`, `B_senza365.log`. Librerie costruite nelle cartelle temporanee di `test_guasti_rtl.py`
(`FNXR_CARTELLA`), mai `banco/costruito/`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator di questa macchina, 22/12, sulla copia del commit 3e7b5e67):
  - letti per intero il diff del bersaglio (una riga in `test_guasti_rtl.py`, 13 righe in `P3-P7-core-rtl.md`), i due
    rapporti del giro 9, `prepara`/`prove`/`main` di `test_guasti_rtl.py`, `test_n1.py` r. 286-365, la lettura dei
    registri della macchina in `fnx_macchina.sv` (r. 55-58, 130-145);
  - che nel bersaglio, dentro `lab/rtl-fpga/fase3`, cambia solo `test_guasti_rtl.py` e solo con una riga aggiunta
    (`git diff --stat`): RTL, `banco.cpp`, `rtl.py`, `test_n1.py` uguali a 132005c5; HEAD = 3e7b5e67;
  - che il testo che il guasto cambia (`default: q_reg <= '0;`) compare una sola volta in `fnx_macchina.sv` (`grep -c`:
    1; `prepara` altrimenti si ferma);
  - `GUASTI` ha **112** voci (contate da Python); i nomi dei 3 log `/tmp/giro9/guasti_*.log` sono 111, e l'unica voce
    di `GUASTI` che non c'è è quella nuova;
  - **il guasto nuovo sulla copia** (`--solo "avvio letto come VCPL solo a motore fermo"`): "senza guasti: tutte le
    prove passano", poi `preso host: avvio letto come VCPL solo a motore fermo (AssertionError: ('avvio letto a motore
    fermo', 0))`, 1 guasto, 1 preso, 512 s (`A_nuovo.log`; con l'altro processo in parallelo). Stesso messaggio del log
    dell'autore `/tmp/giro10/guasto_nuovo.log` (295 s);
  - **lo stesso guasto con la r. 365 tolta** (`copia_senza365`, `--solo "avvio letto come VCPL"`, che prende i due
    guasti di `avvio` letto): `preso host: avvio letto come VCPL (AssertionError: ('scrittura a motore non fermo:
    valore', '0x80000001', 8, 40))` e **`NON PRESO host: avvio letto come VCPL solo a motore fermo`**, 716 s
    (`B_senza365.log`). Quindi il guasto nuovo lo prende solo la r. 365, e il guasto vecchio lo prende la lettura in
    corsa (`casi`, q = 8);
  - le frasi e i numeri cambiati in `P3-P7-core-rtl.md` (tabella sotto).
- NON verificato: non ho rifatto i 111 guasti di prima (circa 10.100 s di macchina, con un altro revisore in
  parallelo): per quelli ho letto i log dell'autore `/tmp/giro9/` (già controllati dai due revisori del giro 9) e ho
  controllato che RTL, banco e `test_n1.py` non sono cambiati da allora. Non ho rifatto `test_n1.py` da solo, né
  `test_caso.py`, `test_dirette.py`, i chip veri: il bersaglio non tocca nessun file che usano (la corsa "senza guasti"
  di `test_guasti_rtl.py` rifà però tutte le 10 prove di `test_n1.py` e i 44 programmi, e passa). Sintesi e FPGA: fuori
  da questo lavoro.

## Domanda 1: il rilievo del giro 9 è chiuso? Sì

Il rilievo (BASSO 1, lo stesso nei due rapporti del giro 9): la riga `assert m.leggi_host(0, A_AVVIO) == 0` (r. 365,
`avvio` letto 0 a motore fermo) non la proteggeva nessun guasto della lista, perché "avvio letto come VCPL" lo prende
prima la lettura in corsa. La correzione aggiunge il guasto che il revisore del giro 9 chiamava z1, uguale carattere
per carattere (`4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};`). Prova: con la r. 365 il guasto è preso
(`A_nuovo.log`), senza la r. 365 non è preso (`B_senza365.log`). Ora, se la r. 365 si togliesse, la lista lo
segnerebbe (prima restava 111/111).

## Domanda 2: il guasto nuovo prova quello che il documento dice? Sì

- Documento r. 176: per "letto 0 a motore fermo" il guasto "avvio letto come VCPL solo a motore fermo". Vero: rompe solo
  la lettura a motore fermo (`occupato` = stato diverso da FERMO, `fnx_macchina.sv` r. 55; in preparazione e in corsa dà
  0 come il RTL giusto), e lo prende solo la r. 365 (prova sopra).
- Documento r. 176 e r. 184: "avvio letto come VCPL" lo prendeva già la lettura in corsa. Vero: messaggio
  `('scrittura a motore non fermo: valore', '0x80000001', 8, 40)`, cioè `casi` con q = 8 (in corsa), anche senza la
  r. 365 (`B_senza365.log`).
- Documento r. 184: preso con `('avvio letto a motore fermo', 0)`, `/tmp/giro10/guasto_nuovo.log`. Vero: il file
  esiste e dice questo; la mia corsa dà lo stesso messaggio. Lo 0 del messaggio è il valore scritto in `avvio` (primo
  dei 4, r. 359), non il valore letto: la frase non dice altro.

## Domanda 3: le frasi e i numeri cambiati sono veri? Sì

| Riga | Documento | Mio |
| --- | --- | --- |
| r. 61 | 112 guasti, 112 presi | 112 voci (Python); 111 presi nei log `/tmp/giro9/` (nomi = le 111 voci di prima) + 1 nel log `/tmp/giro10/` e nella mia corsa |
| r. 61 | 111 in 3.284 + 3.344 + 3.492 s (`/tmp/giro9/`) | uguale ai log (già controllato al giro 9); valgono ancora: RTL, banco e `test_n1.py` non cambiati |
| r. 61 | quello aggiunto dopo il giro 9 in 295 s (`/tmp/giro10/`) | `guasto_nuovo.log`: "(295 s)" |
| r. 104 | giro 9: 0/0/0/1 e 0/0/0/1, PULITO tutti e due, lo stesso basso | uguale ai due rapporti del giro 9: tutti e due danno un solo BASSO, sulla r. 365 e "avvio letto come VCPL" |
| r. 129 | dopo il giro 9 (`/tmp/giro10/`): il guasto nuovo preso; il resto non cambia | vero: nel bersaglio cambia solo la riga aggiunta a `GUASTI` |
| r. 176 | 2 guasti nuovi per la scrittura; per "letto 0" il guasto nuovo | vero (Domanda 2); i 2 guasti di scrittura presi da `('avvio con il valore', 0)` nei log del giro 9 |
| r. 181-184 | tabella del rilievo del giro 9 | vera (Domanda 1 e 2) |

## Rilievi (provati)

Nessuno.

## Note (non rilievi)

- La nota del giro 9 su `avvio` scritto con i bit alti (z3: valori di prova tutti sotto 16 bit) e quella sulla parola del
  programma scritta in corsa (z5) restano come erano: non sono nel bersaglio e il documento non dice di più di quello che
  è provato.
- In `test_guasti_rtl.py`, un `RuntimeError` che non è di compilazione conta come preso (`main`), mentre r. 61 dice "conta
  come preso solo una differenza col modello o una prova fallita". Non è nel bersaglio e il guasto nuovo è preso con
  `AssertionError`, quindi non tocca questo giro; i log del giro 9 non hanno guasti presi per `RuntimeError` (rapporto
  gstack del giro 9).

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 0 | |

Divisione dei punti:
- **Confermati:** rilievo del giro 9 chiuso (guasto preso con la r. 365, non preso senza); il guasto nuovo prova
  esattamente "avvio letto 0 a motore fermo"; "avvio letto come VCPL" preso dalla lettura in corsa; 112 voci, 112 prese
  (111 + 1); 295 s; la riga del giro 9 nella tabella dei giri; "il resto non cambia".
- **Corretti (con la prova):** nessuno.
- **Aperti:** quello che è in "NON verificato" (i 111 guasti di prima non rifatti da me); le note z3 e z5 del giro 9.
