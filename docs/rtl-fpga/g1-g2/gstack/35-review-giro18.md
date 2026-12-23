# G1-G2, revisione gstack, giro 18 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill: router `gstack`, poi `review`).
Bersaglio: `git diff a17a73bb c3837698 -- lab/rtl-fpga/g1-g2` (8 file, 115 righe in più e 33 in meno: `programma.py`,
`genera.py`, `prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`, i chip nuovi
`attributo_tre.v` e `unico_tutti.sv`). Ho controllato che il diff letto sia questo (`git diff --stat`).

Prove in `/home/claude/agw/rev-g17-gstack18/`: script in `script/`, chip miei in `uc/`, `c/`, `sigterm/`, chip dei
revisori del giro 17 copiati in `r17/`, codice di `a17a73bb` in `vecchio/` (`git archive` di `g1-g2`; `fase1` e
`fase2` sono collegamenti, perché il diff non li cambia), uscite in `p/prove.txt`. Non ho cambiato nessun file del
repository tranne questo. Le cartelle `obj-*` e il file da 150 MB della prova di SIGTERM sono cancellati (si rifà con
`script/fai_grande.py`). Non ho rifatto `rifai_g12.sh` intero: ho letto la corsa in `/home/claude/agw/g17r1`.
PicoRV32 l'ho provato su una copia nella mia cartella (`pico/picorv32.v`), per non scrivere in `/home/claude/strumenti`.

Come è andata la skill:
- La skill `review` è partita come esecuzione separata (forked) e ha dato un solo rilievo: la finestra di SIGTERM
  (sotto, B1). L'ho rifatto e confermato con una prova.
- Gli specialisti (security, performance, testing, maintainability, state-machines, ecc.) non sono partiti come agenti
  separati: qui non c'è lo strumento Agent. Ho fatto io i loro controlli (sezione 5).
- Voce esterna della skill: Codex non c'è; il revisore esterno lo lancia a parte chi mi ha lanciato (regola del progetto).

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 17 erano veri (rifatti con il codice di `a17a73bb`) e con il codice di oggi sono sistemati tutti
  (sezione 1).
- **B1 (BASSO).** Un SIGTERM che arriva mentre la copia si sta scrivendo (fra `open(copia, 'x')` e `copie[copia] = ...`)
  lascia la copia nella cartella del chip. Provato 3 volte su 3 con un chip da 150 MB; con un chip normale la finestra
  è di microsecondi (5 su 5 senza copie). `RISULTATI.md` dice "cancellata alla fine, anche con SIGTERM".
- **B2 (BASSO).** Il testo (e il commento in `genera.py`) dice che un `unique case` senza `default` non ferma con
  "tutti gli stati di un enum". Non è vero per un enum che non riempie i bit (3 stati su 2 bit, 5 su 3: la forma
  comune di una macchina a stati) e nemmeno per `0: 1: 2: 3:` senza larghezza: `genera.py` si ferma con il messaggio.
  La fermata è prudente (con 3 stati su 2 bit il valore 3 fa fallire l'asserzione in Verilator); sbagliato è il testo.
- Le correzioni non lasciano passare un `case` che può fallire (sezione 3). I chip normali provati non si fermano
  (sezione 3). I numeri di `RISULTATI.md` tornano con i file dei risultati (sezione 4).

## 1. I rilievi del giro 17 erano corretti? (rifatti)

| rilievo | prova | codice `a17a73bb` | codice di oggi (`c3837698`) |
|---|---|---|---|
| M1 gstack: virgola in coda | `_senza_attributi_case('(* keep, parallel_case, full_case = 1 *)')` (`script/vecchia_virgola.py`) | `(* keep,  ... *)` (virgola in coda) | `(* keep ... *)` |
| stesso, chip intero | `r17/rb_keep.v` + `r17/b/tb_rb.sv` (chip del giro 17), `genera.py` di serie | (giro 17: "0 tolti", guscio `q 22`) | uscita 0, "2 tolti", nessuna ATTENZIONE; chip `04 q 00`, guscio `5 Vcycle`, `04 q 00` |
| B1 gstack: messaggio con la copia | `r17/latch.v`, `--senza-confronto` | (giro 17: `"c/.fnx_senza_case_31132_0_latch.v":8:3`) | `("r17/latch.v":8:3)`; nessun `fnx_senza_case` nei file generati |
| stesso, PicoRV32 | `risultati/risultato-rifai.txt` | `.../src-picorv32/.fnx_senza_case_24634_0_picorv32.v":401:2` | `.../src-picorv32/picorv32.v":401:2` |
| B2 gstack: SIGTERM | `script/spara.py` (SIGTERM appena la copia c'è) su `sigterm/piccolo/rb_keep.v`, 5 volte | (giro 17: copia rimasta) | uscita 143, nessuna copia, 5 su 5 |
| stesso, PicoRV32 | `script/tempo_term.py`, SIGTERM a 3, 4, 5, 6, 7 s | - | uscita 143 subito (0,0 s), nessuna copia, 5 su 5 |
| BASSO 1 esterno: `unique case` con tutti i valori | `r17/unico_tutti.sv` | uscita 1, "case unique ... asserzione implicita" | uscita 0, "a caso: 8000 cicli uguali" |
| stesso, enum di 4 stati | `r17/unico_enum_tutti.sv` | (giro 17: uscita 1) | uscita 0, 8000 cicli uguali |
| BASSO 2 esterno: X in Verilator | `x/vu.sv` (`assign k = 4'bx01x`) | - | `--x-assign 0`: `0010`, `fast`: `0010`, `1`: `1011`, `unique`: `0010` con il seme di serie, `1010` con `+verilator+seed+7` |

La frase nuova sulle X ("con `--x-assign 1` o `unique` dà altri valori") è giusta in sostanza: con `unique` il valore
dipende dal seme (con quello di serie viene `0010`, come il guscio). Non è un rilievo: sono bit X, già fuori dalla regola P1.

## 2. Rilievi nuovi (con la prova)

### B1 (BASSO). Un SIGTERM durante la scrittura della copia la lascia nella cartella del chip

`programma.py` r. 131-144: la copia nasce con `open(copia, 'x')` e si scrive, ma entra in `copie` solo dopo
(`copie[copia] = os.path.abspath(x)`, r. 144). Il `finally` (r. 168-174) cancella solo i file in `copie`. Un SIGTERM
in mezzo alza `SystemExit(143)` prima che la copia sia in `copie`. Lo stesso se il SIGTERM arriva durante il ciclo di
cancellazione (con più file, il ciclo si interrompe).

Prova (`script/fai_grande.py` fa un chip da 150 MB con un `(* full_case *)`; `script/spara.py` lancia
`programma.fnx_e_rapporto` e manda SIGTERM appena vede la copia):

```
copia vista dopo 12.52 s (dimensione allora 0 byte), SIGTERM mandato; uscita 143; copie rimaste: ['.../sigterm/src/.fnx_senza_case_4366_0_grande.v']
copia vista dopo 12.95 s (dimensione allora 0 byte), SIGTERM mandato; uscita 143; copie rimaste: ['.../.fnx_senza_case_4505_0_grande.v']
copia vista dopo 13.87 s (dimensione allora 0 byte), SIGTERM mandato; uscita 143; copie rimaste: ['.../.fnx_senza_case_4614_0_grande.v']
```

Con un chip normale (810 byte, 5 prove) e con PicoRV32 (5 prove) la copia non resta mai: la finestra è troppo corta.

Perché BASSO: serve un SIGTERM in una finestra di microsecondi per un chip normale; la copia è un file nascosto con lo
stesso modulo e gli stessi valori, e una corsa dopo non la usa (il nome ha il PID e `open(..., 'x')` non sovrascrive).
Nessun numero cambia. Ma "cancellata alla fine, anche con SIGTERM" (`RISULTATI.md` r. 198) è più forte del vero.
Come si sistema: mettere `copie[copia] = ...` prima di `open(copia, 'x')` (e togliere la voce se `open` fallisce), e
ignorare SIGTERM durante il ciclo di cancellazione; oppure scriverlo nel testo.

### B2 (BASSO). "o tutti gli stati di un enum": un enum che non riempie i bit, e le costanti senza larghezza, fermano ancora

`genera.py` r. 218-223 salta il `case` solo se i valori costanti e diversi sono `2 ** w`, con `w` la larghezza del
selettore nell'albero di Verilator. `RISULTATI.md` r. 189-191 dice: "e nemmeno senza `default` se i rami costanti e
diversi sono tutti i valori del selettore (... `chip/unico_tutti.sv`, 4 valori su 2 bit, o tutti gli stati di un
enum)". Il commento in `genera.py` r. 218-219 dice lo stesso.

Prova (`script/albero.py` chiama `genera.porte_da_verilog`, che chiama `controlla_albero`; `p/prove.txt`):

| chip (`uc/`) | `unique case` senza `default` | esito |
|---|---|---|
| `enum.sv` | enum di 4 stati su 2 bit, tutti | passa |
| `enum3.sv` | `typedef enum logic [1:0] {IDLE, RUN, DONE}`, tutti e 3 gli stati | **si ferma**: "case unique ... asserzione implicita" |
| `enum8.sv` | enum di 5 stati su 3 bit, tutti | **si ferma** |
| `unsized.sv` | `unique case (s)` su 2 bit con `0: 1: 2: 3:` | **si ferma** (Verilator allarga il selettore a 32 bit) |

Perché BASSO: è una fermata con un messaggio, e per gli enum è giusta (con `IDLE, RUN, DONE` su 2 bit il valore 3 fa
fallire l'asserzione in Verilator e il motore non lo controlla). Ma il testo dice che "tutti gli stati di un enum" non
ferma, e la forma più comune di macchina a stati (stati che non riempiono i bit) ferma. Come si sistema: scrivere "tutti
i 2^n valori del selettore (anche un enum che usa tutti i valori dei suoi bit)"; per le costanti senza larghezza si
potrebbe guardare sotto l'`EXTEND` del selettore (vedi sotto: con `3'd4`-`3'd7` su 2 bit deve continuare a fermarsi).

## 3. Le correzioni rompono qualcosa? Fermano chip normali?

Il caso nuovo di `unique case` non lascia passare un `case` che può fallire (`uc/`, `p/prove.txt`):

| chip | cosa | esito |
|---|---|---|
| `largo.sv` | selettore di 2 bit, rami `3'd4`-`3'd7` (4 valori diversi, nessuno può valere) | si ferma (Verilator allarga il selettore a 3 bit: servono 8 valori) |
| `largo2.sv` | selettore di 2 bit, rami `3'd0, 3'd1, 3'd6, 3'd7` | si ferma |
| `neg.sv` | `-2'sd1, 2'd0, 2'd1, 2'd2` | passa: `-1` su 2 bit è 3, i 4 valori ci sono tutti (giusto) |
| `espr.sv`, `sel3.sv` | selettore `s ^ 2'd1`, `s3[1:0]`, tutti e 4 i valori | passa (giusto) |
| `param.sv`, `param3.sv` | più valori in un ramo (`2'd0, 2'd1:`; 8 valori su 3 bit in due rami) | passa (giusto) |
| `priority.sv` | `priority case` con tutti i valori | passa (giusto) |

`casez`/`casex` non entrano (`caseType == 'CASE'`), i rami con X o Z non sono costanti per `_costante` (la regola non li
salta). `unico_tutti.sv` e `unico_enum_tutti.sv` passano anche il confronto a ingressi a caso (8000 cicli uguali).

La virgola: prova a tappeto (`script/fuzz_virgole.py`) su tutte le liste da 1 a 5 voci fatte con `keep`, `full_case`,
`parallel_case`, `mark_debug = "true"`, `full_case = 1`, ` parallel_case `, `keep="a,b"`, `x=1`, con tre separatori
(`, `, `,`, una virgola con a capo): **112.344 liste, 0 sbagliate** (voci tenute uguali, numero di tolti giusto, stessa
lunghezza). Un attributo senza `full_case`/`parallel_case` esce uguale (non si tocca).

Il gestore di SIGTERM: si mette solo nel thread principale e si rimette quello di prima alla fine. `genera.py` non ha
gestori suoi né `except BaseException`. Il convertitore (`converti_testo`) lavora in un thread e ha `except BaseException`
solo dentro quel thread; il thread principale aspetta nel `join`, che un segnale interrompe. Con PicoRV32 l'uscita
dopo SIGTERM è immediata (5 prove a 3-7 s, 0,0 s di attesa); `converti_testo` di PicoRV32 dura 0,04 s
(`script/misura_ct.py`). Per una shell il codice d'uscita resta 143 come prima.

Il messaggio: il secondo `replace` cambia solo il nome della copia (`.fnx_senza_case_PID_i_nome`) con il nome vero;
due corse dello stesso chip (`gen-at1`, `gen-at2`, `attributo_tre.v`) danno lo stesso `.fnxm` (sha256 `d92b4157...`)
e nessun file generato nomina la copia.

Chip normali: la corsa da zero `g17r1` (tutti i chip di prova del repository e PicoRV32) dà 8 su 8.

## 4. I numeri di `RISULTATI.md` tornano?

- `risultati/risultato-rifai.txt` è uguale a `/home/claude/agw/g17r1/risultato.txt` (`diff` vuoto, 135 righe).
- 400 + 377 + 84 + 141 + 60 + 68 + 838 + 823 = 2.791 s. Ore dei file: `nomi.log` alle 09:08:19 (400 s, quindi
  partenza 09:01:39), `pico.log` e `risultato.txt` alle 09:48:10: torna con "09:02-09:48 UTC".
- Righe nuove di `risultato-rifai.txt`: `unico_tutti: genera.py uscita 0` e `attributo_tre: ... 04 q 00` per chip e
  guscio, come le prove di `prova_vecchio.sh` chiedono.
- Ore di lavoro: 1.122 + 55 = 1.177 min (19 h 37 min, "circa 19 h 35"), 1.177 / 660 = 178%, 1.177 - 1.020 = 157 min
  (2 h 37, "circa 2 h 35"). Tornano.
- Riga del giro 17 nella tabella: 0/0/1/2 e 0/0/0/2, come i rapporti 33 e 34.
- PicoRV32: sha256 `924658ef...`, uguale al giro 16.
- "0 sbagliate su 2.340 liste provate": non ho trovato lo script nel repository; la mia prova (112.344 liste) dice lo
  stesso. Il carico della macchina ("1,4-1,6 a metà corsa") non lo posso rifare ora (`uptime` adesso: 1,2).

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: `prova_vecchio.sh` prende il ritorno indietro di M1 (chiede "2 tolti" e `04 q 00` nel guscio di
  `attributo_tre`: con il codice di `a17a73bb` la copia ha `(* keep, *)`) e del BASSO 1 esterno (`rc_ut` deve essere 0:
  con `a17a73bb` è 1, provato). SIGTERM non ha una prova nello script (solo la prova a mano scritta nel testo).
- **security**: niente di nuovo; la copia resta aperta con `'x'`.
- **performance**: niente di nuovo (una lista `tenute` per attributo).
- **maintainability/simplification**: `k in via_` su una lista dentro un ciclo: va bene per attributi di poche voci.
- **state-machines**: B2 (gli enum delle macchine a stati).
- **api-contract, data-migration, design**: non c'entrano.
- **cross-cutting**: B1 viene dalla copia accanto al file vero (giro 16).

## 6. Aperti (non contati)

- `full_case = "a,b"` (una virgola dentro il valore di una voce da togliere) lascerebbe `b"` nella copia e il
  convertitore tornerebbe al file vero con l'ATTENZIONE: solo letto nel codice, forma molto rara.
- Se la cartella del chip non si può scrivere, la copia sta nella cartella temporanea e il messaggio nomina quella
  cartella: solo letto, non provato.
- Non ho provato altri simulatori.
