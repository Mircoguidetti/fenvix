# Revisore esterno, P3-P7 (porta dell'host, prove, documenti), giro 8 (22/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.

Commit rivisto: 6a70ec81 (ramo `claude/agenti`). Ho ricevuto solo i file e la domanda. Nessun file del repo cambiato
tranne questo rapporto; niente commit né push. Tutto il mio lavoro è in `/tmp/rev-est-p8-giro8/` (fuori dal repo):
`copia/` (`git archive 6a70ec81` di `lab/rtl-fpga` e `docs/rtl-fpga/contratti`), librerie costruite in
`costruito/` e in cartelle temporanee lì dentro (mai `banco/costruito/`), `prog/guasti.py` (guasti miei con le
stesse `prepara` e `prove` di `test_guasti_rtl.py`; modo `n1` = le 10 prove di `test_n1.py`, modo `pieno` =
`prove(40)`, cioè 40 programmi 3 × 3, i 4 larghi e tutto `test_n1.py`), `prog/demo.py` (mostra l'effetto dei guasti
sulla porta), log `*.log`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator di questa macchina, 22/12, sulla copia del commit):
  - letti `git show 6a70ec81`, `fnx_macchina.sv` per intero, la porta di `fnx_core.sv` (spazi 0-3, buffer degli
    XSEND, `prep_inizio`), `banco.cpp` (`tick`, `scrivi`, `leggi`, `corri_rtl`, `br_comando_in_corsa`), `rtl.py`,
    `test_n1.py` per intero, `test_guasti_rtl.py`, `CL-bozza.md`, `P3-P7-core-rtl.md`, i due rapporti del giro 7;
  - `test_n1.py` rifatto: **10 prove passate** (`n1.log`, 88 s);
  - `GUASTI` ha **104** voci (contate da Python); i log dell'autore `/tmp/giro8/guasti_*.log`: 35 + 35 + 34 presi,
    0 non presi, 2.092 + 2.055 + 2.056 s, bit 4 acceso (`errori 0b10000`); i 104 nomi dei log sono esattamente le
    104 voci di `GUASTI` (confronto da Python: nessuna differenza); `/tmp/giro8/n1.log`: "10 prove passate";
  - i 6 guasti del revisore esterno del giro 7 rimasti (x2, x4, x5, x6, x7, x8) rifatti con le 10 prove di
    `test_n1.py` nuovo: **6 presi** (`n1_chiusura.log`); x1 è ora il guasto dell'autore "registro 9 letto come VCPL",
    preso nei log dell'autore;
  - 6 guasti miei nuovi (`n1_extra.log`, `pieno_a.log`, `pieno_b.log`): 2 di controllo presi; 4 non presi né da
    `test_n1.py` né da `prove` intera (rilievi sotto); `demo.log` mostra che sul commit la porta fa quello che dice il
    contratto e su ogni guasto no;
  - le frasi e i numeri cambiati in `CL-bozza.md` e `P3-P7-core-rtl.md` (tabella sotto).
- NON verificato: non ho rifatto `test_guasti_rtl.py` intero (104 guasti, circa 6.200 s di macchina, con un altro
  revisore che lavorava in parallelo: carico fino a 11); ho controllato i log dell'autore e rifatto i guasti dei
  rilievi del giro 7. Non rifatti `test_caso.py`, `test_dirette.py`, i chip veri: il commit non tocca RTL,
  `banco.cpp`, `rtl.py`, `genera.py` (`git show --stat 6a70ec81`). Che i log `/tmp/giro8/` siano stati prodotti
  proprio con i file del commit lo dico solo dai nomi dei guasti (uguali) e dai messaggi (righe del `test_n1.py`
  nuovo, per esempio "ciclo in preparazione dopo un Vcycle con VCPL 0"); la mia corsa di `test_n1.py` è sul commit.
  Sintesi e frequenza: fuori da questo lavoro.

## Risposte alle domande

**La porta dell'host fa quello che dice `CL-bozza.md`?** Sì, in tutto quello che ho letto e provato. Il commit non
cambia il RTL. `fnx_macchina.sv`: scrive solo VCPL ed errori, e solo a motore fermo; `avvio` non guarda `h_wd`
(qualsiasi valore parte: sul commit 1, 2, 0 e 0xFFFF fanno ognuno un Vcycle, `demo.log`); `avvio` e 6-15 si leggono 0
(`default`); bit 0 per ogni comando a un core e ogni scrittura nella macchina a motore non fermo (`cmd_vietato`).
`fnx_core.sv`: a motore fermo nello spazio 3 scrive solo tabella (0-31) e lunghezza (32); l'unica cosa che il core
azzera da solo e che l'host vede è il numero degli XSEND (`xn <= '0` a `prep_inizio`; il resto azzerato lì, `pc`,
coda, testa, è interno), quindi la frase nuova della regola 3 è vera.

**Ogni riga della tabella "riga per riga" è controllata dalla prova che nomina?** Sì per tutte le righe, con due parti
piccole non controllate:
- riga "regola 1": per "una parola del programma di un core in preparazione" la prova guarda bit 0, durata e Vcycle
  contati, ma non che la parola resti la stessa (BASSO 1);
- riga "VCPL, avvio, ...": per `avvio` le due cose nuove del contratto (parte "con qualsiasi valore scritto"; si
  legge 0) non le guarda nessuna prova a motore fermo (BASSO 2).

Il resto della riga "regola 1" l'ho controllato voce per voce contro la lista `casi` di `test_n1.py` (r. 294-297):
stato, ciclo, Vcycle fatti, `avvio`, VCPL con `quando` 8 (corsa) e 1 (preparazione); errori, 6-15 e `ind(0, 0, 1730)`
con 8; 15 e `ind(1, 2, 5)` con 1. Per ognuna: `e == 1`, durata uguale a `base`, Vcycle fatti + 1, valore letto giusto
tranne dove il contratto non lo dà (lettura di un core a motore non fermo, `QUALSIASI`). La riga "posti senza
scrittura" ora rilegge VCPL, stato, ciclo, errori, Vcycle fatti e 6-15 dopo le scritture a motore fermo, e le voci
0, 1, 2, 4.095 del buffer.

**I rilievi del giro precedente sono chiusi?** Sì, tutti e 7 (i 3 del gstack e i 4 del revisore esterno).

| Rilievo del giro 7 | Prova della chiusura |
| --- | --- |
| esterno B1 / gstack B1: durata e conto non provati per VCPL, errori, core | x5 (VCPL), x6 (errori), x7 (core) ora **presi**: `('scrittura a motore non fermo: durata', '0x80000000' / '0x80000003' / '0x6c2', 8, 45, 47)` (`n1_chiusura.log`) |
| esterno B2 / gstack B3: 6-15 provati solo su 6 e 15 | x1 = guasto "registro 9 letto come VCPL" preso (log dell'autore: `'0x80000009', 8, 40`); x2 **preso**: durata 45 contro 47 su `0x80000009` |
| gstack B2: ciclo in preparazione dopo un Vcycle con VCPL 0 | guasto "ciclo letto in preparazione come VCPL - 1" preso dalla riga nuova (`4294967295, 0, 0`) |
| esterno B3: posti "—" a motore fermo, VCPL e voci 1, 4.095 | x8 **preso** ("scrittura a motore fermo in un posto senza scrittura"); x4 **preso** (asserzione delle voci, r. 350) |
| esterno B4: 3 guasti senza `occupato` | `occupato` aggiunto nei tre (diff); nei log dell'autore li prende la riga in corsa (durata 45 e 13 contro 47, Vcycle fatti) |
| note: regola 3 e `avvio` con qualsiasi valore | testo cambiato; vero sul RTL; per `avvio` non provato (BASSO 2) |

**Le frasi e i numeri cambiati nei documenti sono veri?**

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove | 10 passate (`n1.log`) |
| guasti | 104 guasti, 104 presi, 2.092 + 2.055 + 2.056 s | 104 voci; log dell'autore 35 + 35 + 34 presi, stessi secondi, stessi 104 nomi |
| `/tmp/giro8/` | `test_n1.py` 10/10, guasti 104/104 | uguale ai log |
| giro 7 nella tabella | 0/0/0/3 e 0/0/0/4, PULITO | uguale ai due rapporti del giro 7 |
| correzioni del giro 7 (6 righe) | | tutte vere (tabella sopra); "2 guasti nuovi" (registro 9, ciclo in preparazione) = 104 − 102 |
| contratto r. 56 `avvio`: "con qualsiasi valore scritto", lettura 0 | | vero sul RTL e in `demo.log`; **non provato** (BASSO 2) |
| contratto r. 71, regola 3: "tranne il numero degli XSEND" | | vero sul RTL (`fnx_core.sv` r. 293); provato da `prova_buffer_xsend_pieno` (4.096 dopo due Vcycle: senza azzeramento il numero a 13 bit darebbe 0) e dallo scambio del banco a ogni Vcycle (guasto "buffer XSEND non azzerato" preso) |
| tabella r. 23, regola 1 (frase nuova) | | vera voce per voce, tranne il valore della parola del programma (BASSO 1) |
| `P3-P7` r. 60 (N1, frase nuova) | rimanda a `CL-bozza.md` | come sopra |

## Rilievi (provati)

### BASSO 1. Regola 1: "senza effetto" per la parola del programma di un core in preparazione non guarda la parola

- Dove: `CL-bozza.md` r. 23: "scritture con il bit 0 e senza effetto (stessa durata del Vcycle di una sola lettura,
  un Vcycle contato, valore giusto riletto dove il contratto lo dà) ... per il registro 15 e una parola del programma
  di un core in preparazione"; contratto, regola 1: "A motore non fermo ... una scrittura non fa niente".
- Codice: in `test_n1.py` la voce `(ind(1, 2, 5), 1, QUALSIASI)` del giro `casi` controlla `e`, durata e Vcycle
  fatti; il valore `y` che `comando_in_corsa` rilegge a motore fermo (`banco.cpp`, `*dopo`), dove il contratto dà la
  parola (64 bit), non lo guarda nessuno. Nessun'altra prova scrive il programma a motore non fermo. I programmi di
  quella macchina hanno lunghezza 0, quindi una parola cambiata non cambia neanche la durata.
- Prova 1 (guasto `y1`, `fnx_macchina.sv`: `.h_v((cmd_core || (h_req && !macch && h_we && h_addr[19:18] == 2'd2)) &&
  hc == 11'(n))`, cioè la scrittura del programma passa anche a motore non fermo; il bit 0 resta):
  `test_n1.py` **NON PRESO** (`n1_extra.log`), `prove` intera **NON PRESO** (`pieno_a.log`, 487 s). Controllo: lo
  stesso guasto sullo spazio 0 (registri, `c1`) è preso ("quando 1: la scrittura a motore in corsa ha cambiato il
  registro (0x222)").
- Prova 2 (`demo.log`, stessa macchina e stessa voce della prova): commit "parola 5 del programma del core 1: prima
  0x0, scritta 7 in preparazione, dopo 0x0, errori 1"; `y1` "dopo **0x7**, errori 1".
- Perché BASSO: il RTL è giusto (commit 0x0 → 0x0); la frase nomina la parola del programma fra le scritture "senza
  effetto", ma per lei la prova guarda solo durata e conto.
- Come si sistema: nel giro `casi`, per gli indirizzi di un core controllare anche `y` (il valore di prima, letto a
  motore fermo prima del comando), e `y1` nella lista dei guasti; oppure togliere la parola del programma dalla frase.

### BASSO 2. `avvio` "con qualsiasi valore scritto" e "lettura 0": frasi nuove del contratto senza prova a motore fermo

- Dove: `CL-bozza.md` r. 56 (cambiata in questo commit): "| 1 | avvio di un Vcycle (con qualsiasi valore scritto) | 0
  | sì |"; la tabella r. 18 dà "VCPL, avvio, ..." per provata da `prova_scrivi_e_rileggi`,
  `prova_registri_della_macchina_in_corsa`, `prova_porta_della_macchina`.
- Codice: tutte le scritture di `avvio` a motore fermo scrivono 1 (`banco.cpp` r. 178 e 465, `test_n1.py`,
  `test_guasti_rtl.py` r. 222); il valore 7 lo scrive solo il giro `casi`, a motore non fermo, dove non deve partire
  niente. `avvio` si legge solo a motore non fermo (`x` del giro `casi`); la lettura a motore fermo (`y` di
  `comando_in_corsa`) non la guarda nessuno.
- Prova 1 (guasti, `n1_extra.log`, `pieno_a.log`, `pieno_b.log`):

  | Guasto (`fnx_macchina.sv`) | `test_n1.py` | `prove` intera |
  | --- | --- | --- |
  | `y2`: `avvio` solo se `h_wd[0]` (`... h_addr[3:0] == 4'd1 && h_wd[0];`) | NON PRESO | NON PRESO |
  | `y2b`: `avvio` solo con il valore 1 (`&& h_wd == 64'd1`) | NON PRESO | NON PRESO |
  | `y3`: `4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};` (avvio letto VCPL a motore fermo) | NON PRESO | NON PRESO |

  Controllo: `c3` (avvio letto VCPL sempre) è preso, `('scrittura a motore non fermo: valore', '0x80000001', 8, 40)`.
- Prova 2 (`demo.log`, VCPL 40): commit: avvio scritto con 0x1, 0x2, 0x0, 0xFFFF → Vcycle fatti 1→2, 2→3, 3→4, 4→5;
  avvio letto a motore fermo 0. `y2`: 0x2 e 0x0 → **2→2, 2→2** (nessun Vcycle). `y3`: avvio letto **40**.
- Perché BASSO: il RTL fa quello che dice il contratto (commit); l'host della regola 2 scrive 1, quindi nessun uso
  previsto cambia. Ma sono frasi nuove del contratto, e la riga della tabella le dà per provate.
- Come si sistema: in `prova_porta_della_macchina` scrivere `avvio` a motore fermo anche con 0 e con un valore pari
  grande, e controllare Vcycle fatti + 1; leggere `avvio` a motore fermo (0); `y2` e `y3` nella lista dei guasti.

## Note (non rilievi)

- `CL-bozza.md` r. 9: "Verificato (MISURATO, Verilator 5.054, 21/12)": le prove dell'ultima correzione sono del
  22/12 (`/tmp/giro8/`). Solo la data.
- Le frasi "registri 6-15" della riga "regola 1" dicono "in corsa" per 6-15 e "in preparazione" solo per il 15: è
  quello che la prova fa (non un errore).

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 2 | 1: parola del programma scritta in preparazione, "senza effetto" senza rileggere la parola (`y1` non preso); 2: `avvio` "con qualsiasi valore" e "lettura 0" senza prova a motore fermo (`y2`, `y2b`, `y3` non presi). Il RTL è giusto in tutti e due |

Divisione dei punti:
- **Confermati:** la porta fa quello che dice `CL-bozza.md` (anche le due frasi nuove: regola 3, `avvio`);
  `test_n1` 10/10; 104 voci in `GUASTI` e 104 presi nei log, con i tempi del documento; i 7 rilievi del giro 7
  chiusi (x2, x4-x8 presi; i 2 guasti nuovi presi dalla riga giusta; `occupato` nei 3 guasti); le righe della tabella
  tranne le parti dei due BASSO; i numeri di `P3-P7-core-rtl.md`.
- **Corretti (con la prova):** "senza effetto" per la parola del programma in preparazione (BASSO 1); `avvio` con
  qualsiasi valore e letto 0 a motore fermo, dati per provati (BASSO 2).
- **Aperti:** i 2 BASSO; la nota sulla data; quello che è in "NON verificato" (corsa intera dei 104 guasti non rifatta
  da me).
