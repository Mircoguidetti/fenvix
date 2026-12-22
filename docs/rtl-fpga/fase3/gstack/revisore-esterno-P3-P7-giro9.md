# Revisore esterno, P3-P7 (porta dell'host, prove, documenti), giro 9 (22/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

Commit rivisto: 132005c5 (ramo `claude/agenti`). Ho ricevuto solo i file e la domanda. Nessun file del repo cambiato
tranne questo rapporto; niente commit né push. Tutto il mio lavoro è in `/tmp/rev-est-p8-giro9/` (fuori dal repo):
`copia/` (`git archive 132005c5` di `lab/rtl-fpga` e `docs/rtl-fpga`), librerie costruite in `costruito-n1/` e in
cartelle temporanee lì dentro (mai `banco/costruito/`), `prog/guasti.py` (guasti miei z1-z6 con le stesse `prepara` e
`prove` di `test_guasti_rtl.py` della copia; modo `n1` = le 10 prove di `test_n1.py`), log `n1.log`, `n1_a.log`,
`n1_b.log`, `n1_c.log`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator di questa macchina, 22/12, sulla copia del commit):
  - letti `git show 132005c5` per intero (4 file cambiati più i due rapporti del giro 8), `fnx_macchina.sv` r. 1-140,
    la porta di `fnx_core.sv` (r. 95-96, 260, 273, 307), `br_comando_in_corsa` di `banco.cpp`, `prepara`/`prove`/`main`
    di `test_guasti_rtl.py`, `prova_porta_della_macchina` di `test_n1.py` per intero, `CL-bozza.md` r. 1-80, le righe
    cambiate di `P3-P7-core-rtl.md`, i due rapporti del giro 8;
  - che dopo 132005c5 la cartella `fase3` non cambia (`git diff --stat 132005c5 HEAD -- lab/rtl-fpga/fase3
    docs/rtl-fpga/fase3`: vuoto);
  - `test_n1.py` rifatto: **10 prove passate** (`n1.log`); la copia senza guasti passa anche nel mio programma
    (`n1_a.log`, "NON PRESO n1 pulito", cioè nessuna prova ferma);
  - `GUASTI` ha **111** voci (contate da Python); i log dell'autore `/tmp/giro9/guasti_*.log`: 37 + 37 + 37 presi, 0
    non presi, 3.284 + 3.344 + 3.492 s, "senza guasti: tutte le prove passano" in tutti e tre, bit 4 acceso; i 111
    nomi dei log sono esattamente le 111 voci (confronto da Python: nessuna differenza); `/tmp/giro9/n1.log`: "10
    prove passate";
  - i 7 guasti nuovi della lista: dal messaggio d'errore nei log dell'autore, quale riga li prende (tabella sotto);
  - 6 guasti miei (z1-z6) contro `test_n1.py` del commit (risultati sotto);
  - le frasi e i numeri cambiati in `CL-bozza.md` e `P3-P7-core-rtl.md`.
- NON verificato: non ho rifatto `test_guasti_rtl.py` intero (111 guasti, circa 10.100 s di macchina, con un altro
  revisore in parallelo); ho letto i log dell'autore. Che quei log vengano proprio dai file del commit lo dico solo
  dai nomi (uguali alle 111 voci) e dai messaggi, che sono le righe nuove di `test_n1.py` ("avvio con il valore",
  "buffer degli XSEND dopo le scritture della tabella", "in un core: valore dopo"); i log sono delle 05:55-05:58, il
  commit delle 06:00. Non rifatti `test_caso.py`, `test_dirette.py`, i chip veri: il commit non tocca RTL,
  `banco.cpp`, `rtl.py`, `genera.py` (`git show --stat 132005c5`). Sintesi e frequenza: fuori da questo lavoro.

## Domanda 1: i rilievi del giro 8 sono chiusi? Sì, tutti; uno con una prova più debole di quella scritta (BASSO 1)

| Rilievo del giro 8 | Correzione nel commit | Prova della chiusura |
| --- | --- | --- |
| gstack B1 / esterno B1: parola del programma scritta a motore non fermo, valore non guardato | `test_n1.py` r. 301-303: per i posti dei core legge il valore a motore fermo prima e lo confronta con `y` | guasto dell'autore "programma scritto anche a motore non fermo" preso da quella riga (`('scrittura a motore non fermo in un core: valore dopo', '0x180005', 1, 7)`); mio z2 (= P1 del gstack: solo in preparazione) **preso** dalla stessa riga (`n1_a.log`) |
| gstack B2 / esterno B2: `avvio` con qualsiasi valore | r. 359-364: `avvio` scritto a motore fermo con 0, 2, 0xFFFF, 1, ogni volta Vcycle fatti + 1 | guasti "avvio solo con il bit 0 a 1" e "avvio solo con il valore 1" presi da questa riga (`('avvio con il valore', 0)`) |
| esterno B2: `avvio` letto 0 a motore fermo | r. 365 | mio z1 (= y3 del giro 8: VCPL solo a motore fermo) **preso** (`('avvio letto a motore fermo', 0)`), mio z6 (letto 1 a motore fermo) **preso**. Ma il guasto della lista messo per questo non passa da qui (BASSO 1) |
| gstack B3: controllo del buffer contro `letti` perso | r. 351 `assert prima[:3] == letti` | guasto "tabella scritta anche nel buffer degli XSEND" preso da questa riga (`['0x1000', '0x1001', '0x1002', '0x0']`) |
| gstack note: guasti di stato e ciclo scritti a motore fermo | 2 guasti rimessi | presi da r. 316 ("scrittura a motore fermo in un posto senza scrittura") |
| gstack note: "registro 15" in `CL-bozza.md` r. 19 | "registri 6-15" | vero: r. 314 scrive 6-15 a motore fermo, r. 316 rilegge |
| gstack note: docstring | docstring allungato | vero: elenca le parti nuove |
| esterno nota: data | "21-22/12" | vero: le prove dell'ultima correzione sono del 22/12 (`/tmp/giro9/`) |

## Domanda 2: la correzione ha rotto o tolto qualcosa? No

- Il diff dei due file di prova aggiunge solo righe (in `test_n1.py` cambia una riga del docstring; nessuna
  asserzione tolta o allargata). `test_n1.py` passa sulla copia (10/10).
- Le 104 voci del giro 8 sono ancora tutte nella lista e prese (111 nomi = 111 voci, 0 non presi).
- La lettura `vecchio` (r. 301) si fa a motore fermo, quindi non accende errori e non sposta la durata: `e == 1` e
  `dl == base` restano veri (prova passata).
- I 4 Vcycle nuovi (r. 359-365) sono alla fine della prova e su una macchina che dopo non si usa.

## Domanda 3: le frasi e i numeri cambiati sono veri? Sì, con l'eccezione del BASSO 1

| Voce | Documento | Mio |
| --- | --- | --- |
| `CL-bozza` r. 9: data | 21-22/12 | vero |
| `CL-bozza` r. 19: "registri 6-15 della macchina" | | vero (r. 314-316) |
| `P3-P7` r. 61: guasti | 111 guasti, 111 presi, 3.284 + 3.344 + 3.492 s | 111 voci; log 37 + 37 + 37, stessi secondi, stessi nomi |
| `P3-P7` r. 128: `/tmp/giro9/` | `test_n1.py` 10/10, guasti 111/111 | uguale ai log; `test_n1.py` 10/10 anche nella mia corsa |
| `P3-P7` r. 103: giro 8 | 0/0/0/3 e 0/0/0/2, PULITO | uguale ai due rapporti del giro 8 |
| `P3-P7` r. 174: parola del programma, riletta | guasto "programma scritto anche a motore non fermo" | vero (preso dalla riga nuova) |
| `P3-P7` r. 175: avvio 0, 2, 0xFFFF, 1; letto 0 | "3 guasti nuovi" | 2 dei 3 provano la riga nuova; il terzo no (BASSO 1) |
| `P3-P7` r. 176: controllo del buffer rimesso | guasto "tabella scritta anche nel buffer" | vero |
| `P3-P7` r. 177: 2 guasti rimessi, "registri 6-15", data | | vero; 104 + 1 + 3 + 1 + 2 = 111 |
| `P3-P7` r. 163 (giro 7): "valore controllati anche per ... un registro di un core, una parola di programma" | | ora vero (r. 301-303; z2 preso) |
| `CL-bozza` r. 23 (regola 1), "valore giusto riletto dove il contratto lo dà ... una parola del programma di un core in preparazione" | | ora vero (z2 preso) |
| `CL-bozza` r. 56, `avvio` "con qualsiasi valore scritto", lettura 0 | | vero sul RTL (`fnx_macchina.sv` r. 58 non guarda `h_wd`; r. 135-141 `default` dà 0) e provato da r. 359-365 (z1, z6 presi; vedi nota su z3) |

## Rilievi (provati)

### BASSO 1. "letto 0" di `avvio` a motore fermo: il guasto nuovo della lista non passa dalla riga nuova, e nessun guasto della lista la rompe

- Dove: `P3-P7-core-rtl.md` r. 175: "B (tutti e due) `avvio` "con qualsiasi valore" e "letto 0" a motore fermo senza
  prova | scritto con 0, 2, 0xFFFF, 1: ogni volta un Vcycle; letto 0 | **3 guasti nuovi**". Il rilievo del giro 8
  (esterno, BASSO 2) chiedeva un guasto che legge `avvio` diverso da 0 **solo a motore fermo** (`y3`).
- Codice: il guasto aggiunto, `'host: avvio letto come VCPL'` (`test_guasti_rtl.py` r. 160), fa leggere VCPL anche a
  motore non fermo. Lì lo prende già il giro `casi` (r. 296-307, voci `(A_AVVIO, 8, 0)`), che viene prima della riga
  nuova r. 365. Log dell'autore:

  ```text
  preso     host: avvio letto come VCPL  (AssertionError: ('scrittura a motore non fermo: valore', '0x80000001', 8, 40))
  preso     host: registri 6-15 della macchina letti non 0  (AssertionError: ('scrittura a motore non fermo: valore', '0x80000001', 8, 40))
  ```

  Stesso messaggio, stessa riga: per `avvio` è lo stesso effetto di un guasto che c'era già (r. 149, il `default`
  comprende il posto 1), ed era il guasto di controllo `c3` del revisore del giro 8, già preso prima della correzione.
- Prova 1: `grep "avvio letto a motore fermo" /tmp/giro9/guasti_*.log` → **nessuna riga**: nessuno dei 111 guasti è
  preso dalla r. 365. Se la r. 365 si togliesse, la lista resterebbe 111/111.
- Prova 2 (la riga serve): mio z1, `fnx_macchina.sv`: `default: q_reg <= '0;` →
  `4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};` (il `y3` del giro 8): con `test_n1.py` **preso**,
  `('avvio letto a motore fermo', 0)` (`n1_a.log`, 98 s). Lo stesso il mio z6 (letto 1 a motore fermo).
- Perché BASSO: il RTL è giusto e la prova nuova c'è e funziona (z1, z6 presi); manca solo il guasto nella lista che
  la protegge, e la colonna "Prova" del documento dice per "letto 0" una prova che non lo tocca.
- Come si sistema: al posto di (o accanto a) "avvio letto come VCPL" mettere z1
  (`4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};`); oppure scrivere in r. 175 "2 guasti nuovi più la riga di
  lettura" senza darla come provata da un guasto.

## Note (non rilievi: nessuna frase falsa)

- Mio z3, `avvio` solo se `h_wd[63:32] == 0`: **non preso** (`n1_b.log`, 179 s). I valori scritti (0, 2, 0xFFFF, 1)
  stanno tutti nei 16 bit bassi. Il RTL non guarda `h_wd` (r. 58), quindi "qualsiasi valore" è vero; un valore con i
  bit alti (per esempio `1 << 40`) nella r. 359 chiuderebbe anche questo caso. Non lo conto come rilievo: la frase è
  vera e provata con valori diversi, compreso 0.
- Mio z5, programma scritto **in corsa** (`stato == CORSA && h_we && h_addr[19:18] == 2'd2`): **non preso**
  (`n1_c.log`). Il RTL lo permetterebbe (`fnx_core.sv` r. 95 scrive `im` con `h_v` senza guardare `corre`), quindi è
  un guasto vero. Ma `CL-bozza.md` r. 23 dice provata la parola del programma solo "di un core in preparazione", e la
  regola 1 in corsa è provata per un registro di un core: la tabella dice esattamente cosa è provato. Se si vuole la
  regola 1 intera, aggiungere `(ind(1, 2, 5), 8, QUALSIASI)` a `casi`.
- Mio z4, registro di un core scritto in preparazione: **preso** da `prova_comando_in_corsa` ("quando 1"): controllo.

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 1 | 1: "letto 0" di `avvio` a motore fermo: il guasto nuovo "avvio letto come VCPL" lo prende il giro `casi` (come il guasto r. 149), nessun guasto della lista è preso dalla r. 365; z1 lo sarebbe. Il RTL è giusto |

Divisione dei punti:
- **Confermati:** i rilievi del giro 8 (3 gstack, 2 esterni) e le note sono chiusi nel codice e nel testo;
  `test_n1.py` 10/10; 111 voci e 111 prese nei log, con i tempi del documento; nessun controllo tolto o allargato;
  tutte le frasi e i numeri cambiati, tranne la colonna "Prova" della r. 175 per "letto 0".
- **Corretti (con la prova):** r. 175 di `P3-P7-core-rtl.md`, "3 guasti nuovi" per `avvio` letto 0: il terzo guasto
  non passa dalla riga nuova (BASSO 1).
- **Aperti:** il BASSO 1; le note su z3 e z5; quello che è in "NON verificato" (corsa intera dei 111 guasti non
  rifatta da me).
