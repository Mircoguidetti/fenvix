# gstack review (completa, --all-specialists): codice della fase 1

- Skill: gstack `review` 1.111.7.0, modalità "full review" con `--all-specialists` (regola di CLAUDE.md).
  Bersaglio: `git diff 5f5d346 HEAD -- lab/rtl-fpga/fase1 docs/rtl-fpga/contratti` (convertitore, interprete, banco,
  test, contratto FNX-IR). DIFF_LINES 3022 (MISURATO, `gstack-review-precision select`), PR type: application.
- Revisore esterno della skill (Codex): non installato (`CODEX_MODE: not_installed`); per la regola di CLAUDE.md la
  seconda opinione è un'altra istanza di Claude con solo i file e la domanda (vedi sotto).

PR type: application

## Specialisti (11 istanze di Claude, ognuna con la sua lista di controllo, senza le mie conclusioni)

Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting. Più l'audit dei casi limite (defensive-security and chaos engineer).

| specialista | esito | rilievi |
|---|---|---|
| security | NO FINDINGS (test letti in sintesi) | 0 |
| design | NO FINDINGS (niente interfaccia grafica) | 0 |
| state-machines | NO FINDINGS | 0 |
| data-migration | 2 CRITICAL, 3 INFO | lettore del testo: valore iniziale non controllato, %ID ripetuti accettati; intestazione facoltativa, campi in più, completezza |
| api-contract | 1 CRITICAL, 5 INFO | stesso valore iniziale; %ID ripetuti; larghezza degli spostamenti diversa dal contratto; larghezza 0 e concat vuota; CLI (errori fuori dal try, `--top` mancante); riga `clock` |
| maintainability | 4 INFO (consigli) | contatore delle istanze esterne sbagliato; `leggi_testo` senza chiamanti; `hash_stato` morto; ramo morto in `_dato_con_maschera` |
| simplification | 1 INFO (consiglio) | `hash_stato` morto nell'interprete |
| performance | 2 INFO | `riga()` quadratica (80.000 operazioni: 61 s, MISURATO dal revisore); letture di array senza memo: nodi che raddoppiano a ogni livello (profondità 16: 262.205 nodi) |
| testing | 3 INFO | nessun controllo dei bit confrontati davvero (registri sempre X passano senza controllo); nessuna prova "rossa" del banco; andata e ritorno del testo non provata |
| cross-cutting | 3 INFO | memorie in sotto-moduli col nome sbagliato in Verilator; registri senza nome (`name = ""`); lettore: `memr` con indice non definito, interi negativi, ingressi con lo stesso nome |
| audit casi limite | 2 CRITICAL, 2 INFO | memoria FIRRTL con file iniziale convertita a 0 in silenzio; `prop` che legge dentro le stringhe (nome `\x,preset=7,` cambia il valore iniziale); preset di 1 bit (`true`/`false`) che fa cadere il programma; memoria di profondità 1 senza nome |

Giudizio del capo (passo 4.6): nessun rilievo scartato; i CRITICAL sono tutti difetti veri (provati con un
comando). Uno dei rilievi ha mostrato un buco nei test che sembravano verdi: sulla strada Verilog circt-verilog chiama
`mem` tutte le memorie, quindi in `V_DIR` lo stato delle tre memorie finiva sotto lo stesso nome e **solo l'ultima era
confrontata davvero**. Il nuovo controllo dei nomi ripetuti lo ha fermato; ora il nome è quello del sorgente.

## Correzioni (tutte applicate, nessuna rimandata)

1. Lettore del testo FNX-IR stretto (`fnx.leggi_testo`): prima riga `fnxir 0`, %ID unici, ogni %ID definito prima,
   numeri solo cifre, valore iniziale nella larghezza, campi esatti (`interno` solo come sesto campo), ogni registro con
   `next`, `clock` se ci sono stati; larghezze, profondità ≥ 1; concat con almeno un argomento; nomi non vuoti, senza
   spazi, unici; `memr` con indirizzo definito; interi `#N` non negativi. Spostamenti: quantità di qualsiasi larghezza
   (come dice il contratto).
2. `leggi_mlir.prop` e `ha_parola` leggono solo le voci di primo livello, fuori dalle stringhe e dalle parentesi;
   `riga()` in tempo log n (bisect).
3. Convertitore: memoria con `init` → errore; preset `true`/`false`; registri senza nome → `interno` + avviso;
   memorie senza nome → errore; nome della memoria sulla strada Verilog = percorso dell'istanza + nome nel sorgente;
   memo nelle letture di array; costanti mascherate; contatore delle istanze esterne; una sola funzione per le
   maschere di scrittura (porta di scrittura e porta lettura-scrittura).
4. CLI: tutti gli errori (anche Q2, strumenti esterni, ErroreFnx) danno `ERRORE:` e uscita 2; `--top` obbligatorio
   sulla strada Verilog; un solo file sulle strade firrtl/mlir.
5. Banco: conteggio dei bit stretti per nome (stato e uscite); i test falliscono se un nome non è mai confrontato in
   modo stretto, salvo quelli dichiarati (`F_RESET`: registro senza reset, per scelta); due memorie FNX sulla stessa
   memoria Verilator → errore di copertura.
6. Test nuovi: `test_banco.py` (8 guasti messi apposta, tutti visti), andata e ritorno del testo in tutti i test di
   confronto (il modo "tabella" gira sul modello riletto), `V_HIER`, `V_PEZZI`, errore per memoria con file iniziale.
7. Codice morto tolto: `interprete.hash_stato`, import inutile.

## Esito della skill

Pre-Landing Review: 29 issues (5 critical, 24 informational), tutti corretti.
Gate edits: none: nessun test, soglia o controllo è stato allentato; sono stati solo aggiunti controlli.
Risultati dei test dopo le correzioni: vedi `lab/rtl-fpga/fase1/risultati/`.

## Revisore esterno (CLAUDE.md), giro 1: PULITO

Altra istanza di Claude, solo file e domanda; 24 casi suoi in Verilog e FIRRTL contro Verilator (divisioni con segno
a 16/32/40 bit, spostamenti a 70 bit, SInt a 140 bit, memorie con bundle e maschera, read-under-write "old", porte
non-ANSI, ecc.): uguali o fermati con errore chiaro. Rilievi: 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO.

- MEDIO: l'avviso H6 sulle letture fuori misura mancava quando circt-verilog ha già ristretto un indice Verilog più
  largo (`mux(c, extract(x), costante)`): differenza vista dal banco, ma senza avviso prima. Corretto: avviso anche per
  questa forma, letture e scritture, seguendo i registri interni dei ritardi; nuovo test in `test_errori.py`.
- MEDIO: il controllo Q2 si aggirava con `` `include ``. Corretto: si controllano anche i file inclusi (cercati
  accanto al file; se mancano, errore); nuovo test.
- BASSO: la frase del contratto "stretto solo sui bit che non dipendono da X" era troppo forte (un X che Verilator
  risolve sempre allo stesso valore resta stretto: falso allarme possibile, mai errore nascosto). Corretto il testo.

Le correzioni vanno a un revisore nuovo (giro 2).

## Revisore esterno, giro 2 (correzioni del giro 1): PULITO

0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO. Correzioni:
- MEDIO: il lettore dei file inclusi toglieva i commenti `/* */` con un'espressione prima dei `//`: un `/*` dentro un
  `//` cancellava un `` `include `` e la porta con valore passava. Corretto: un solo lettore dei commenti, in ordine
  (lo stesso di Q2), che tiene le stringhe; test `include_dopo_commento_strano`.
- MEDIO: per le scritture fuori misura con indice ristretto, il contratto e l'avviso non dicevano la verità (il
  Verilog ignora la scrittura, CIRCT la porta su un indirizzo valido). Corretti avviso e contratto.
- BASSO: `` `include `MACRO `` non veniva controllato. Ora è un errore; test `include_con_macro`.
Le correzioni vanno a un revisore nuovo (giro 3).
