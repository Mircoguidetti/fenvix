# Revisore esterno, P3-P7 (porta dell'host, prove, documenti), giro 6 (22/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.

Commit rivisto: 02f4dd1a (ramo `claude/agenti`). Ho ricevuto solo i file e la domanda. Nessun file del repo cambiato
tranne questo rapporto; niente commit né push. Copia del commit, programmi e log miei in `/tmp/rev-est-p8-giro6/`
(fuori dal repo): `repo/` (`git archive 02f4dd1a`), `costruito/` (librerie mie, non in `banco/costruito/`),
`prog/guasti_miei.py` (10 guasti miei), `prog/prova_piccola.py` (valori del contratto letti con la porta), e i log
`n1.log`, `guasti-0.log`, `guasti-1.log`, `guasti-2.log`, `miei-0.log`, `miei-1.log`, `piccola-commit.log`,
`piccola-guasti.log`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 di questa macchina, 21-22/12, sulla copia del commit):
  - letti `git show 02f4dd1a`, `fnx_macchina.sv` per intero, la porta dell'host di `fnx_core.sv` (r. 255-330),
    `banco.cpp` (`tick`, `scrivi`, `leggi`, `corri_rtl`, `br_comando_in_corsa`, `br_leggi`, `br_scrivi`), `rtl.py`
    (tipi di `ctypes`), `test_n1.py`, `test_guasti_rtl.py`, `CL-bozza.md`, `P3-P7-core-rtl.md`, i due rapporti del giro 5;
  - rifatte: `test_n1.py` (**10 prove passate**, 65 s); `test_guasti_rtl.py` intero in 3 parti (**31 + 31 + 31 = 93
    presi, 0 non presi**, nessuno preso per `RuntimeError`, stessi nomi ed esiti dei log dell'autore `/tmp/giro6/`,
    controllati con `diff`; bit 4 acceso dal guasto "coda del programma corta": "errori 0b10000");
  - i 7 guasti nuovi: ognuno preso dall'asserzione della riga che nomina (tabella sotto);
  - 10 guasti miei (`prog/guasti_miei.py`, stesso meccanismo di `test_guasti_rtl.py`: le sue `prepara` e `prove`, cioè
    40 programmi 3 × 3, i 4 larghi e tutte le 10 prove di `test_n1.py`; prima riga "senza guasti: tutte le prove
    passano" in tutti e due i processi): 2 presi (controlli), 8 non presi;
  - per gli 8 non presi, una prova piccola (`prog/prova_piccola.py`) che sul commit dà il valore del contratto e su
    ogni guasto no;
  - i numeri e le frasi cambiate nei documenti (tabella sotto).
- NON verificato: `test_dirette.py`, `test_caso.py`, PicoRV32 e Rocket non li ho rifatti (il commit non tocca RTL,
  `banco.cpp`, `rtl.py`, `genera.py`, `test_caso.py`, `test_dirette.py`: `git show --stat 02f4dd1a` dà solo
  `test_n1.py`, `test_guasti_rtl.py` e 4 documenti; il giro 5 li ha rifatti); sintesi e frequenza (fuori da questo
  lavoro). I tempi della mia corsa dei guasti (4.513 + 4.561 + 4.672 s) non dicono niente sui tempi del documento: la
  macchina era carica (un altro revisore in parallelo, carico fino a 16).

## Risposte alle domande

**La porta dell'host fa quello che dice `CL-bozza.md`?** Sì, su tutto quello che ho letto e provato. Il commit non
cambia il RTL. Le frasi nuove del contratto sono vere sul RTL: scrittura nei posti "—" a motore fermo senza effetto e
senza errore (`fnx_macchina.sv` r. 85-87 scrive solo VCPL ed errori; `fnx_core.sv` r. 307-311 scrive solo tabella e
lunghezza); il ciclo fuori dalla corsa (r. 69-80: tiene il valore fino a `prep_fine`, lì 0; con VCPL 0 resta 0; a fine
corsa resta VCPL − 1; 0 al reset). Misurato (`piccola-commit.log`): ciclo dopo il reset 0, dopo un Vcycle con VCPL 40
39, dopo uno con VCPL 0 0; scritture in corsa e in preparazione nei registri 2, 4, 5 e di `avvio`: bit 0, un Vcycle
solo, 47 cicli come la lettura di riferimento. Il bit 63 del programma: scritto e riletto giusto (mascherato in
Python perché `br_leggi` dà un `long long`; `br_scrivi` prende un `c_ulonglong`, `rtl.py` r. 130).

**Ogni riga della tabella "riga per riga" è controllata dalla prova che nomina?** Quasi. Giuste, con almeno un guasto
preso: registri, memoria e programma con i 64 bit, buffer degli XSEND, posti senza scrittura (anche i miei controlli
G6 e G7 sul buffer sono presi), errori bit 0-3, spegnimento, regole 2-5. Non tutte vere:
- riga "VCPL, avvio, stato, ciclo, Vcycle fatti ... (anche VCPL 0)": i due valori del ciclo aggiunti da questo commit
  nel contratto ("0 se quel VCPL era 0; 0 dopo il reset") non li legge nessuna prova (BASSO 1);
- riga "regola 1": "registri 2 e 4-15 senza effetto e con il bit 0", aggiunta da questo commit: la prova guarda solo il
  bit 0, non l'effetto, e solo per i registri 2, 4 e 15 (BASSO 2);
- stessa riga, `avvio` "senza effetto": la prova guarda solo il numero dei Vcycle, non la durata (BASSO 3).

**I rilievi del giro precedente sono chiusi?** Sì.

| Rilievo del giro 5 | Correzione nel commit | Guasto | Preso da (mia corsa) |
| --- | --- | --- | --- |
| esterno e gstack BASSO 1: errori letti in preparazione | `assert x == 0b00011` (`test_n1.py` r. 257) | errori letti 0 in preparazione | `errori letti in preparazione: 0b00000, attesi 0b00011` |
| gstack BASSO 1: Vcycle fatti letti in preparazione | r. 277-278 | Vcycle fatti letti 0 in preparazione | `('Vcycle fatti in preparazione', 0, 6, 0, 5)` |
| tutti e due: ciclo in preparazione senza valore nel contratto | valore scritto nel contratto (r. 59) e r. 280-281 | ciclo azzerato all'avvio | `('ciclo in preparazione', 0, 39, 0, 40)` |
| gstack BASSO 1: `avvio` scritto in preparazione | r. 282-283 | avvio scritto in preparazione senza errore | `('avvio scritto in preparazione', 0)` |
| gstack BASSO 1: registri 4-15 scritti in corsa | r. 286-289 | registri 4-15 scritti in corsa senza errore | `('scrittura in corsa nel registro della macchina', '0x80000004', 8, 0)` |
| esterno nota: scritture nei posti "—" | frase nel contratto, r. 290-294 e 318-322 | Vcycle fatti scritti a motore fermo; miei G6 (numero degli XSEND azzerato) e G7 (voce del buffer scritta) | `AssertionError` (r. 294); G6 e G7 presi (`miei-*.log`) |
| gstack BASSO 2: bit 63 del programma | r. 63-65 | programma letto senza il bit 63 | `(0, 0, '0x99999e3fa46d6753')` |

Il valore del ciclo in preparazione nel contratto è giusto sul RTL e provato (r. 280-281, guasto preso); i valori
nuovi accanto (VCPL 0, reset) no: BASSO 1.

**Le frasi e i numeri cambiati nei documenti sono veri?**

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove | 10 funzioni `prova_` (`ast`), 10 passate |
| guasti | 93 guasti, 93 presi, 1.658 + 1.697 + 1.805 s | 93 voci in `GUASTI` (`ast`; 86 nel commit prima, `grep -c`); mia corsa 31 + 31 + 31 presi, 0 non presi; i tempi sono quelli dei log dell'autore (`/tmp/giro6/guasti_*.log`: 1658, 1697, 1805 s) |
| "7 guasti nuovi" | 6 per la preparazione e i posti "—", 1 per il bit 63 | 7 voci aggiunte nel diff, tutte prese |
| "Lo stesso dopo il giro 5 (`/tmp/giro6/`: `test_n1.py` 10/10, guasti 93/93)" | | `/tmp/giro6/n1.log`: "test_n1: 10 prove passate"; i 3 log dei guasti: 31/31 ciascuno; il commit cambia solo quei due file di codice (`git show --stat`) |
| giro 5 nella tabella | 0/0/0/2 e 0/0/0/1, PULITO | uguale ai due rapporti del giro 5 |
| riga N1 di `P3-P7`: "VCPL, errori, avvio e registri 2 e 4-15 scritti senza effetto e con il bit 0" | | **non vero per l'effetto dei registri 2, 4-15 e per la durata dopo `avvio`**: BASSO 2 e 3 |
| `CL-bozza` r. 59: ciclo "o 0 se quel VCPL era 0; 0 dopo il reset" | | vero sul RTL (`piccola-commit.log`), **non provato** come dice la tabella: BASSO 1 |

## Rilievi (provati)

### BASSO 1. Ciclo dopo un Vcycle con VCPL 0 e dopo il reset: scritto nel contratto da questo commit, la tabella lo dice provato, nessuna prova lo legge

- Dove: `CL-bozza.md` r. 59, contratto: "ciclo nel Vcycle (in preparazione e a motore fermo: l'ultimo del Vcycle
  prima, cioè il suo VCPL − 1, **o 0 se quel VCPL era 0; 0 dopo il reset**)"; r. 18, tabella: "VCPL, avvio, stato,
  ciclo, Vcycle fatti | ... `prova_porta_della_macchina` (anche VCPL 0)"; r. 9-11: "verificato riga per riga ... per
  ogni riga c'è anche almeno un guasto ... che la rompe ed è preso".
- Codice delle prove: `A_CICLO` si legge solo in `test_n1.py` r. 213 (in corsa), r. 280 (in preparazione dopo un
  Vcycle con VCPL 40) e r. 291-294 (a motore fermo dopo un Vcycle con VCPL 40). Dopo il Vcycle con VCPL 0 (r. 303-308)
  si leggono solo Vcycle fatti ed errori; dopo il reset (r. 73-76) solo VCPL, stato e Vcycle fatti. Il banco usa
  `o_ciclo` solo in corsa (`banco.cpp` r. 184).
- Prova 1 (guasti non presi, `miei-0.log` e `miei-1.log`):

  | Guasto (`fnx_macchina.sv`) | Comportamento scritto | Esito |
  | --- | --- | --- |
  | G1: r. 75 `... nvc <= nvc + 1; end` → `... nvc <= nvc + 1; ciclo <= ciclo; end` (con VCPL 0 il ciclo resta quello di prima) | 0 se quel VCPL era 0 | NON PRESO |
  | G2: reset `ciclo <= '0;` → `ciclo <= 32'd7;` | 0 dopo il reset | NON PRESO |

- Prova 2 (`prova_piccola.py`): commit `ciclo dopo il reset 0`, `dopo un Vcycle con VCPL 0: 0`; G1 `dopo un Vcycle con
  VCPL 0: 39`; G2 `ciclo dopo il reset: 7` (`piccola-commit.log`, `piccola-guasti.log`).
- Perché BASSO: il RTL è giusto; nessun programma valido dà un risultato diverso (il banco non usa questo registro).
  Stesso tipo dei BASSO dei giri 3-5.
- Come si sistema: in `prova_porta_della_macchina` una lettura di `A_CICLO` dopo il Vcycle con VCPL 0 (attesa 0) e in
  `prova_scrivi_e_rileggi` una dopo il reset (attesa 0), con G1 e G2 nella lista; oppure le due parti nella lista
  "NON provato".

### BASSO 2. Regola 1, "registri 2 e 4-15 senza effetto e con il bit 0": la prova guarda solo il bit 0, e solo per 2, 4 e 15

- Dove: `CL-bozza.md` r. 23: "regola 1, in preparazione e in corsa: scritture di core e macchina (VCPL, errori,
  avvio, **registri 2 e 4-15**) **senza effetto** e con il bit 0"; `P3-P7-core-rtl.md` r. 60: "VCPL, errori, avvio e
  registri 2 e 4-15 scritti senza effetto e con il bit 0". Le due frasi le aggiunge questo commit.
- Codice della prova: `test_n1.py` r. 286-289 scrive 7 nei registri 4 e 2 (`quando` 8, in corsa) e 15 (`quando` 1) e
  controlla solo `e == 1`; `x` e `y` non li guarda, il numero dei Vcycle e la durata nemmeno. Il registro 5 (e 6-14)
  non lo scrive nessuna prova a motore non fermo.
- Prova 1 (guasti non presi, `miei-*.log`; ogni guasto aggiunge una riga dopo la scrittura di VCPL, r. 85, e lascia il
  bit 0 acceso come sul commit, tranne G10):

  | Guasto | Esito |
  | --- | --- |
  | G3: registro 4 scritto a motore non fermo cambia il ciclo (`ciclo <= h_wd[31:0]`) | NON PRESO |
  | G4: registro 2 scritto a motore non fermo cambia lo stato (`stato <= h_wd[1:0]`) | NON PRESO |
  | G5: registro 5 scritto a motore non fermo cambia i Vcycle fatti (`nvc <= h_wd[31:0]`) | NON PRESO |
  | G10: `cmd_vietato` senza il registro 5 (`h_we && h_addr[3:0] != 4'd5`): scrittura del registro 5 senza bit 0 | NON PRESO |

- Prova 2 (`prova_piccola.py`, scrittura di 7 con `comando_in_corsa`; tupla = x, y, errori, Vcycle contati, cicli):

  | Caso | Commit | Guasto |
  | --- | --- | --- |
  | registro 4 in corsa (`quando` 8) | `(5, 39, 1, 1, 47)` | G3 `(7, 39, 1, 1, 45)`: ciclo saltato a 7, Vcycle di 2 cicli più corto |
  | registro 2 in corsa (`quando` 8) | `(2, 0, 1, 1, 47)` | G4 `(3, 0, 1, 0, 13)`: Vcycle fermato dopo 13 cicli e non contato |
  | registro 5 in corsa (`quando` 8) | `(5, 6, 1, 1, 47)` | G5 `(7, 8, 1, 3, 47)`: Vcycle fatti diventati 7 |
  | registro 5 in corsa / in preparazione | errori 1 / 1 | G10 errori 0 / 0 |

- Perché BASSO: il RTL è giusto (prova 2, commit); il banco non usa questi registri per le prove dei programmi. Ma
  G4 è il tipo di errore che un host vero vedrebbe (un Vcycle fermato a metà e non contato), e la frase è nuova in
  questo commit.
- Come si sistema: per le scritture già fatte a r. 286-289 controllare anche l'effetto (per il 4 `x` uguale alla
  lettura senza scrittura; per il 2 un Vcycle contato e la durata, per esempio con `cicli_rtl`), aggiungere il
  registro 5 in corsa (`y == n0 + 1`), e G3, G4, G5, G10 nella lista; oppure scrivere nella tabella che per i registri
  2 e 4-15 è provato solo il bit 0, su 2, 4 e 15.

### BASSO 3. Regola 1, `avvio` "senza effetto" in preparazione e in corsa: la prova guarda solo il numero dei Vcycle, non la durata

- Dove: la stessa riga 23 di `CL-bozza.md` ("avvio ... senza effetto") e `P3-P7-core-rtl.md` r. 60; il contratto
  r. 64: "Lo stesso per una scrittura nei registri della macchina (anche `avvio`)".
- Codice della prova: r. 282-283 (preparazione, nuova in questo commit) e r. 299-301 (corsa) controllano `e` e i
  Vcycle fatti (`n0 + 3`, `n0 + 2`), non quanti cicli dura il Vcycle; `br_comando_in_corsa` (`banco.cpp` r. 470-473)
  aspetta la fine senza controllare la durata (che `corri_rtl` invece controlla, r. 214-217).
- Prova 1 (guasti non presi, `miei-*.log`):

  | Guasto (`fnx_macchina.sv`) | Esito |
  | --- | --- |
  | G8: in preparazione `pcnt <= pcnt + 1;` → `pcnt <= (h_req && macch && h_we && h_addr[3:0] == 4'd1) ? '0 : pcnt + 1;` (`avvio` in preparazione riparte la preparazione) | NON PRESO |
  | G9: `avvio` scritto in corsa rimette il ciclo a 0 | NON PRESO |

- Prova 2 (`prova_piccola.py`): commit `avvio` in preparazione `(0, 0, 1, 1, 47)`, in corsa `(0, 0, 1, 1, 47)`; G8 in
  preparazione `(0, 0, 1, 1, 49)` (2 cicli in più); G9 in corsa `(0, 0, 1, 1, 52)` (5 cicli in più).
- Perché BASSO: il RTL è giusto; il numero dei Vcycle (la parte più probabile di un errore vero, un secondo Vcycle) è
  provato. La parte in corsa c'era già al giro 5.
- Come si sistema: controllare la durata dopo la scrittura (`cicli_rtl` prima e dopo, oppure una lettura del ciclo
  subito dopo la scrittura) e G8, G9 nella lista; oppure scrivere nella tabella che per `avvio` è provato il bit 0 e
  il numero dei Vcycle.

## Note (non rilievi)

- La tabella di `CL-bozza.md` r. 19 e 23 nominano il "registro 15" e i "registri 4-15", ma la tabella del
  contratto (r. 48-59) definisce solo i registri 0-5; i registri 6-15 non sono nel contratto (sul RTL leggono 0,
  `default` r. 141, e una scrittura non fa niente). Non è un errore provato; conviene che il contratto li dica.
- Il docstring in cima a `test_n1.py` (r. 8-9) elenca ancora solo letture e scritture in corsa (lo diceva già gstack
  al giro 5): non è falso.

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 3 | BASSO 1: ciclo dopo VCPL 0 e dopo il reset, nuovo nel contratto, non letto da nessuna prova (G1, G2 non presi); BASSO 2: registri 2 e 4-15 "senza effetto" non provato, registro 5 mai scritto in corsa (G3, G4, G5, G10 non presi); BASSO 3: `avvio` in preparazione e in corsa "senza effetto" provato solo sul numero dei Vcycle, non sulla durata (G8, G9 non presi). Il RTL è giusto in tutti e 8 i casi |

Divisione dei punti:
- **Confermati:** la porta del commit fa quello che dice `CL-bozza.md` (letta e misurata); i rilievi del giro 5 chiusi
  (7 guasti nuovi presi dalla riga giusta, più i miei G6 e G7 sui posti "—" del buffer); `test_n1` 10/10; guasti 93/93
  rifatti; i numeri di `P3-P7-core-rtl.md` (10 prove, 93 guasti, tempi dei log dell'autore, giro 5 nella tabella,
  `/tmp/giro6/`); le righe della tabella "riga per riga" tranne le parti dei 3 BASSO.
- **Corretti (con la prova):** "provato" per il ciclo dopo VCPL 0 e dopo il reset (BASSO 1), per l'effetto delle
  scritture nei registri 2 e 4-15 e il bit 0 del registro 5 (BASSO 2), per la durata dopo `avvio` (BASSO 3).
- **Aperti:** i 3 BASSO; le note; quello che è nella sezione "NON verificato".
