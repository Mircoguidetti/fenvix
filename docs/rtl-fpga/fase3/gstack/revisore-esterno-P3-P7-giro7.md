# Revisore esterno, P3-P7 (porta dell'host, prove, documenti), giro 7 (22/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 4.

Commit rivisto: 08145520 (ramo `claude/agenti`). Ho ricevuto solo i file e la domanda. Nessun file del repo cambiato
tranne questo rapporto; niente commit né push. Tutto il mio lavoro è in `/tmp/rev-est-p8-giro7/` (fuori dal repo):
`copia/` (`git archive 08145520` di `lab/rtl-fpga/fase3`, `lab/rtl-fpga/n4-memoria`, `docs/rtl-fpga/contratti`),
`costruito/` e cartelle temporanee per le librerie (mai `banco/costruito/`), `test_n1_vecchio.py` (`test_n1.py` del
commit prima, `08145520^`), `prog/guasti.py` (guasti: stessa `prepara` e stessa `prove` di `test_guasti_rtl.py`;
modo `n1` = le 10 prove di `test_n1.py`, `n1vecchio` = le prove del commit prima, `pieno` = `prove(40)` cioè 40
programmi 3 × 3, i 4 larghi e tutto `test_n1.py`), `prog/demo.py` e `prog/demo2.py` (mostrano che i miei guasti
cambiano davvero la porta), log `*.log`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 di questa macchina, 22/12, sulla copia del commit):
  - letti `git show 08145520`, `fnx_macchina.sv` per intero, `fnx_core.sv` per intero, `banco.cpp` (`tick`, `scrivi`,
    `leggi`, `br_comando_in_corsa`, `br_cicli_rtl`), `rtl.py`, `test_n1.py`, `test_guasti_rtl.py`, `CL-bozza.md`,
    `P3-P7-core-rtl.md`, i due rapporti del giro 6;
  - `test_n1.py` rifatto: **10 prove passate** (`test_n1.log`, 63 s);
  - `GUASTI` ha 102 voci (contate da Python); i 9 guasti nuovi rifatti con le 10 prove di `test_n1.py`: **9 presi**,
    ognuno dall'asserzione che la correzione nomina, con gli stessi messaggi dei log dell'autore
    (`/tmp/giro7/guasti_*.log`); i log dell'autore: 34 + 34 + 34 presi, 0 non presi, 1.966 + 1.998 + 2.115 s, bit 4
    acceso (`errori 0b10000`), `n1.log` "10 prove passate": uguali ai numeri di `P3-P7-core-rtl.md`;
  - gli stessi 9 guasti con il `test_n1.py` del commit prima (`n1_vecchio.log`): 6 non presi, 3 presi (sotto, BASSO 4);
  - i guasti dei due rapporti del giro 6 rifatti con il `test_n1.py` nuovo: tutti presi (tabella sotto);
  - 15 guasti miei (`prog/guasti.py`, `EXTRA`): 3 di controllo (versioni "solo a motore non fermo" dei guasti nuovi),
    presi; 8 non presi dal `test_n1.py` nuovo, e 7 di questi rifatti anche con `prove` intera (modo `pieno`):
    non presi; `demo.py` e `demo2.py` mostrano che ognuno cambia un valore o la durata del Vcycle;
  - le frasi e i numeri cambiati in `CL-bozza.md` e `P3-P7-core-rtl.md` (tabella sotto).
- NON verificato: non ho rifatto `test_guasti_rtl.py` intero (102 guasti, circa 6.000 s di macchina: la macchina era
  carica con un altro revisore, carico fino a 10,6), ma solo i 9 nuovi con le prove di `test_n1.py`; un guasto preso
  da `test_n1.py` è preso anche da `prove`, che corre `test_n1.py` per intero. Non rifatti `test_caso.py`,
  `test_dirette.py`, i chip veri: il commit non tocca RTL, `banco.cpp`, `rtl.py`, `genera.py` (`git show --stat`).
  I miei tempi non dicono niente sui tempi del documento (macchina carica). Sintesi e frequenza: fuori da questo
  lavoro.

## Risposte alle domande

**La porta dell'host fa quello che dice `CL-bozza.md`?** Sì. Il commit non cambia il RTL. Lette e provate: le scritture
nei posti "—" non scrivono niente (`fnx_macchina.sv` scrive solo VCPL ed errori, e solo a motore fermo; `fnx_core.sv`
scrive solo tabella e lunghezza nello spazio 3); il ciclo fuori dalla corsa (tiene il valore fino a `prep_fine`, lì 0;
a fine corsa VCPL − 1; 0 al reset); registri 6-15 della macchina letti 0 (`default: q_reg <= '0`); bit 0 per ogni
comando a un core e ogni scrittura nella macchina a motore non fermo (`cmd_vietato`). Sul commit, in tutte le mie
prove, ogni scrittura a motore non fermo (VCPL, errori, un core, registri 2, 4, 5, 6, 9, 15, `avvio`) lascia il Vcycle
di 47 cicli come una lettura sola (`demo2.log`, `demo.log`: 21 = 21 sul programma piccolo).

**Ogni riga della tabella "riga per riga" è controllata dalla prova che nomina?** Quasi tutte. Giuste, con il guasto
preso: registri, memoria, programma (64 bit), buffer degli XSEND, la riga "VCPL, avvio, stato, ciclo, Vcycle fatti"
(ora anche ciclo dopo il reset e dopo VCPL 0), errori bit 0-3 e spegnimento, regole 2-5. Non del tutto vere:
- riga "regola 1": "stessa durata del Vcycle, un Vcycle contato" è scritta per tutte le scritture della lista, ma la
  prova la guarda solo per i registri 2, 4, 5, 6, 15 e `avvio`, non per VCPL, errori e un core (BASSO 1);
- stessa riga, "registri 6-15": provati solo 6 (in corsa) e 15 (in preparazione); lo stesso per "6-15 letti 0" in
  `P3-P7` (BASSO 2);
- riga "posti senza scrittura": a motore fermo la prova non rilegge VCPL dopo le scritture nei registri della
  macchina, e non rilegge le voci 1 e 4.095 del buffer dopo averle scritte (BASSO 3).

**I rilievi del giro precedente sono chiusi?** Sì, con due resti piccoli (BASSO 2 e la parte VCPL del BASSO 3).

| Rilievo del giro 6 | Guasto (descritto nel rapporto del giro 6) | Mia corsa con `test_n1.py` nuovo |
| --- | --- | --- |
| esterno BASSO 1 / gstack BASSO 1: ciclo dopo VCPL 0 e dopo il reset | G1 (`ciclo <= ciclo` con VCPL 0), G2 (reset a 7): sono i guasti nuovi `host: ciclo non azzerato ...` | presi: "ciclo dopo un Vcycle con VCPL 0" (r. 322), "ciclo dopo il reset" (r. 324) |
| esterno BASSO 2: registri 2, 4, 5 senza effetto | G3, G4, G5 nelle versioni solo a motore non fermo (miei `c: ...`) | presi: durata 45 contro 47 (r. 298), durata 13 contro 47 (r. 298), "Vcycle fatti" (r. 299) |
| esterno BASSO 2: registro 5 senza bit 0 | G10 | preso: `('scrittura a motore non fermo: errore', '0x80000005', 8, 0)` (r. 297) |
| esterno BASSO 3: durata dopo `avvio` | G8 (preparazione), G9 (corsa) | presi: durata 49 e 52 contro 47 (r. 298) |
| gstack BASSO 2: stato che ferma il motore; registri 2 e 4 in preparazione senza errore | gstack G9, G6 | presi: durata 13 contro 47; `('...errore', '0x80000002', 1, 0)` |
| gstack BASSO 3: posti "—" del core | gstack G3 (= guasto nuovo della lunghezza), G4 (`h_off[11:5]`) | presi: "lunghezza cambiata", "tabella cambiata" (r. 341-342) |
| esterno note: registri 6-15 non nel contratto | riga 6-15 aggiunta | vero sul RTL; provato su 6 e 15 (BASSO 2) |
| gstack BASSO 3, parte macchina: "anche VCPL" dopo le scritture a motore fermo | non fatto | BASSO 3 |

**Le frasi e i numeri cambiati nei documenti sono veri?**

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove | 10 passate |
| guasti | 102 guasti, 102 presi, 1.966 + 1.998 + 2.115 s | 102 voci; log dell'autore 34 + 34 + 34 presi, stessi secondi; i 9 nuovi presi anche da me |
| `/tmp/giro7/` | `test_n1.py` 10/10, guasti 102/102 | uguale ai log; i messaggi dei 9 guasti nuovi nei log sono uguali ai miei |
| giro 6 nella tabella | 0/0/0/3 e 0/0/0/3, PULITO | uguale ai due rapporti |
| "6 guasti nuovi" del giro 5 (era 7) | 6 + 1 | vero (rapporto del giro 6) |
| correzioni del giro 6: 2 + 4 + 2 + 1 guasti | 9 | 9 voci nuove nel diff, tutte prese |
| contratto r. 59-60: ciclo fuori dalla corsa; 6-15 letti 0 | | vero sul RTL |
| tabella r. 23 e `P3-P7` r. 60: "stessa durata, un Vcycle contato" | | vero sul RTL, **non provato per VCPL, errori, core** (BASSO 1) |
| tabella r. 23, `P3-P7` r. 60 e r. 155: "6-15" | | **provati 6 e 15** (BASSO 2) |
| `P3-P7` r. 153: i 4 guasti nuovi provano le scritture a motore non fermo | | **3 su 4 li prendeva già la prova vecchia** (BASSO 4) |

## Rilievi (provati)

### BASSO 1. Regola 1: "stessa durata del Vcycle, un Vcycle contato" non è provato per VCPL, errori e comandi a un core

- Dove: `CL-bozza.md` r. 23: "scritture di core e macchina (VCPL, errori, avvio, registri 2, 4, 5, 6-15) senza effetto
  (stesso valore, stessa durata del Vcycle, un Vcycle contato) e con il bit 0"; `P3-P7-core-rtl.md` r. 60: "VCPL,
  errori, avvio e registri 2, 4, 5, 6-15 scritti senza effetto (stesso valore, stessa durata, un Vcycle contato)".
- Codice: la durata e i Vcycle contati si guardano solo nel giro di `test_n1.py` r. 288-301 (stato, ciclo, Vcycle
  fatti, 6, 15, `avvio`). VCPL a motore non fermo (r. 217, 268) controlla solo `(x, y, e)`; errori (r. 231, 255) solo
  `e`; la scrittura in un core (r. 112) solo `y` ed `e`.
- Prova 1 (guasti miei, `fnx_macchina.sv`, una riga dopo `vcpl <= h_wd[31:0];`; `n1_extra2.log` e `pieno_extra2.log`):

  | Guasto | `test_n1.py` | `prove` intera |
  | --- | --- | --- |
  | x5: `if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd0) ciclo <= ciclo + 32'd3;` | NON PRESO | NON PRESO |
  | x6: lo stesso con `4'd3` (errori) | NON PRESO | NON PRESO |
  | x7: `if (h_req && !macch && h_we && occupato) ciclo <= ciclo + 32'd3;` (comando a un core) | NON PRESO | NON PRESO |

- Prova 2 (`demo2.log`, scrittura 8 cicli dopo l'avvio, VCPL 40): commit "durata base 47; con scrittura in corsa di
  VCPL 47, errori 47, core 47"; x5 VCPL **45**; x6 errori **45**; x7 core **45** (il Vcycle salta 2 cicli).
- Perché BASSO: il RTL è giusto (commit 47 = 47); nessun programma valido cambia. Ma la frase è nuova in questo commit
  e dice provato quello che la prova non guarda.
- Come si sistema: usare `durata` (r. 288) anche per le scritture di VCPL, errori e del core, con i Vcycle contati;
  x5-x7 nella lista. Oppure scrivere nella riga che durata e Vcycle contati sono provati per 2, 4, 5, 6, 15 e `avvio`.

### BASSO 2. "Registri 6-15": provati solo il 6 e il 15

- Dove: `CL-bozza.md` r. 23 ("registri 2, 4, 5, 6-15 senza effetto"); `P3-P7-core-rtl.md` r. 60 (lo stesso) e r. 155
  ("riga 6-15 nel contratto (letti 0, provato)").
- Codice: in corsa si scrive solo il 6 (r. 294, `quando` 8), in preparazione solo il 15 (`quando` 1); a motore fermo si
  leggono solo 6 e 15 (r. 307). Il guasto nuovo `registri 6-15 della macchina letti non 0` cambia tutto il `default`.
- Prova 1 (`n1_nuovo.log`, `pieno_extra.log`):

  | Guasto (`fnx_macchina.sv`) | `test_n1.py` | `prove` intera |
  | --- | --- | --- |
  | x1: `4'd9: q_reg <= {32'b0, vcpl};` prima del `default` (registro 9 letto VCPL) | NON PRESO | NON PRESO |
  | x2: dopo `vcpl <= h_wd[31:0];`: `if (h_req && macch && h_we && h_addr[3:0] == 4'd9) ciclo <= h_wd[31:0];` | NON PRESO | NON PRESO |

- Prova 2 (`demo.log`, VCPL 14): commit "reg9 letto 0", Vcycle con scrittura in 9 "21 cicli, base 21"; x1 "reg9 letto
  **14**"; x2 "**26** cicli, base 21".
- Perché BASSO: il RTL tratta 6-15 tutti allo stesso modo (`default`, nessuna decodifica in scrittura), quindi 6 e 15
  sono gli estremi giusti per questo RTL; il buco vale solo per un guasto su un registro in mezzo. È il resto del
  BASSO 2 esterno del giro 6 (che diceva "solo per 2, 4 e 15").
- Come si sistema: il giro di r. 294 e la lettura di r. 307 su tutti i 6-15 (10 Vcycle in più), x1 e x2 nella lista;
  oppure scrivere "6 e 15 (gli estremi)" nelle tre frasi.

### BASSO 3. Posti "—" a motore fermo: la prova non rilegge tutto quello che la riga dice che non cambia

- Dove: `CL-bozza.md` r. 19: "posti senza scrittura (—): una scrittura non fa niente ... (stato, ciclo, Vcycle fatti,
  registro 15 della macchina; numero e voci del buffer degli XSEND, che non cambiano nemmeno lunghezza e tabella)";
  contratto r. 43-44.
- Codice: r. 303-306 scrivono 123 in stato, ciclo, Vcycle fatti e 15 e rileggono stato, ciclo, Vcycle fatti ed errori,
  non VCPL (lo suggeriva il gstack del giro 6, BASSO 3: "in r. 291-294, anche VCPL"). R. 338-340 scrivono 0x5A5A nelle
  voci 4.096, 4.097 e 8.191 e rileggono solo la voce 4.096 (e il numero, la lunghezza e la tabella).
- Prova 1 (`n1_extra2.log`, `pieno_extra2.log`, `n1_nuovo.log`, `pieno_extra.log`):

  | Guasto | `test_n1.py` | `prove` intera |
  | --- | --- | --- |
  | x8 (`fnx_macchina.sv`): `if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd4) vcpl <= vcpl + 32'd1;` | NON PRESO | NON PRESO |
  | x4 (`fnx_core.sv`): `else if (h_v && h_we && h_sp == 2'd3 && h_off == 18'd4097) xb[1] <= h_wd[31:0];` | NON PRESO | NON PRESO |

- Prova 2: `demo2.log` commit "VCPL dopo scrittura del ciclo a motore fermo 40", x8 **41**; `demo.log` commit "voce 1
  0x20222 -> 0x20222 dopo scrittura in 4097", x4 "0x20222 -> **0x5a5a**".
- Perché BASSO: il RTL è giusto (prova 2, commit); il banco non scrive mai in questi posti a motore fermo.
- Come si sistema: dopo r. 305 rileggere anche VCPL; dopo r. 340 rileggere le voci 1 e 4.095 (la 4.095 vuota: 0, o il
  valore di prima); x4 e x8 nella lista.

### BASSO 4. Tre dei quattro guasti nuovi "scritti in corsa" agiscono anche a motore fermo: li prendeva già la prova vecchia

- Dove: `P3-P7-core-rtl.md` r. 153: rilievo "scritture a motore non fermo ... (guasti che cambiano il ciclo, fermano il
  motore, cambiano i Vcycle fatti o fanno ripartire la preparazione non presi)", correzione con "4 guasti nuovi";
  `test_guasti_rtl.py`: `host: ciclo scritto in corsa`, `host: stato scritto in corsa`, `host: Vcycle fatti scritti in
  corsa` hanno la condizione `h_req && macch && h_we && h_addr[3:0] == ...` **senza `occupato`**: scrivono anche a
  motore fermo.
- Prova 1 (`n1_vecchio.log`, `test_n1.py` del commit `08145520^`): quei tre sono **presi** già dalla prova vecchia, a
  `test_n1_vecchio.py:294`, che è il controllo a motore fermo (`assert [...] == prima and ...`); il quarto (`avvio in
  corsa che fa ripartire la preparazione`) e gli altri 5 nuovi sono NON PRESI dalla prova vecchia.
- Prova 2 (`c3_nuovo.log`, `c3_vecchio.log`): le versioni dei tre con `occupato` (solo a motore non fermo) sono NON
  PRESE dalla prova vecchia e PRESE da quella nuova (durata 45 e 13 contro 47, r. 298; Vcycle fatti, r. 299).
- Perché BASSO: la prova nuova è giusta (prova 2); è la lista dei guasti che non protegge le asserzioni nuove: se
  qualcuno togliesse il giro di r. 293-301, quei tre guasti resterebbero presi dal controllo a motore fermo.
- Come si sistema: aggiungere `&& occupato` ai tre guasti (le mie versioni `c: ...` in `prog/guasti.py`).

## Note (non rilievi)

- Regola 3 del contratto, "Il core non azzera niente da solo": il core azzera da solo il numero degli XSEND
  (`xn <= '0` a `prep_inizio`); la riga "XSEND dell'ultimo Vcycle" lo dice, quindi non è falso, ma la frase della
  regola 3 parla di tutto. Frase di prima di questo commit.
- `avvio` parte con qualsiasi valore scritto (il RTL non guarda `h_wd`); la regola 2 dice "scrive 1". Il contratto non
  dice cosa fa un altro valore. Non è un errore provato.

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 4 | 1: "stessa durata, un Vcycle contato" non provato per VCPL, errori, core (x5-x7 non presi); 2: "6-15" provato su 6 e 15 (x1, x2 non presi); 3: posti "—" a motore fermo, VCPL e voci 1 e 4.095 del buffer non riletti (x8, x4 non presi); 4: 3 guasti nuovi agiscono anche a motore fermo, presi già dalla prova vecchia. Il RTL è giusto in tutti i casi |

Divisione dei punti:
- **Confermati:** la porta fa quello che dice `CL-bozza.md`; `test_n1` 10/10; 102 voci in `GUASTI`, i 9 nuovi presi
  dalla riga giusta; i numeri e i log di `P3-P7` (102/102, tempi, `/tmp/giro7/`, giro 6 nella tabella, 6 + 1); i
  rilievi del giro 6 chiusi (tutti i guasti dei due rapporti presi); le righe della tabella tranne le parti dei BASSO.
- **Corretti (con la prova):** "stessa durata, un Vcycle contato" per VCPL, errori e core (BASSO 1); "6-15" (BASSO 2);
  "una scrittura non fa niente" a motore fermo per VCPL e le voci del buffer scritte (BASSO 3); i 4 guasti nuovi come
  prova delle scritture a motore non fermo (BASSO 4).
- **Aperti:** i 4 BASSO; le note; quello che è in "NON verificato" (corsa intera dei 102 guasti non rifatta da me).
