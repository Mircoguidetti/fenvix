## Cosa ha verificato / cosa NON ha verificato
Revisore esterno indipendente, commit `67727681` (`git show HEAD`), file `lab/rtl-fpga/g1-g2/list_binds.py`. Non ho letto gli altri rapporti di questa cartella.

**Verificato, eseguendo i comandi:**
- 63 banchi scritti da me, ognuno letto con la versione di `90be074d` e con quella di adesso, sempre con il guscio (`--wrapper`). I banchi sono in `/tmp/rev-ext-c21/b/NOME/tb.sv`, gli script che li fanno sono `/tmp/rev-ext-c21/{a,c,d,e,f,g,h}.py`.
- `prova_binds.py --quick` del repo: `0 wrong`.

**NON verificato:**
- `prova_faults.py` non l'ho eseguito (macchina occupata, un solo processo leggero ammesso): ho solo letto le due righe cambiate.
- Le simulazioni di `prova_binds.py` senza `--quick`: non eseguite.
- Un banco UVM vero scritto da me: no. C'è solo quello già dentro `prova_binds.py`.

## Risposte alle domande
**Un `bind` può mancare dall'elenco senza messaggio?** Nei miei banchi no. Con `90be074d` mancava: di una macro su più righe con due `bind` restava solo l'ultimo. Adesso ci sono tutti.

| Banco | `90be074d` | adesso |
|---|---|---|
| `lines2sizes` (macro su più righe, due misure del chip) | `one_d two_d` | `one_c one_d two_c two_d` |
| `nested` (macro dentro macro, tre `bind`) | `one_3 two_3` | tutti e sei |
| `inc_twice_ok` (file incluso due volte) | `n` | `m n` |
| `iface`, `checker`, `lib` (interfacce, checker, modulo trovato con `-y`) | uno solo per macro | tutti |
| `line_name` (nome fatto con `` `__LINE__ ``) | due, con le asserzioni mescolate | quattro, ognuno con le sue |

**Può restare un `bind` che guarda dentro il chip?** Nei miei banchi no. In questi casi lo strumento si ferma con un messaggio:
- il secondo `bind` della macro legge un registro (`second_reg`);
- il primo legge una costante (`const_in_first`, `nested_const`, `call2_const`). Con `90be074d` quel `bind` non era nell'elenco e si vedeva solo un `DOES NOT BUILD`;
- stesso nome su `chip` e su `sub` (`same_name_two_targets`, `sub_and_chip`);
- file incluso due volte con un segnale diverso (`inc_twice_diff`, `inc_twice_xonly`, `inc_twice_plain`);
- `.*` su una costante (`star`), nome gerarchico (`ifdef_macro`, `hier_in`), array di istanze in una macro (`arr_macro_reg`).

**Può sparire dalla copia un `bind` insieme a uno che resta?** Nei miei banchi no. In `macro_plus_removed`, con un `bind` da togliere e uno buono sulla stessa riga, va via solo il primo. In `array_mixed` e `mixed_plain` due istanze della stessa istruzione vanno via insieme, e tutte e due sono nell'elenco come `REMOVED` con il motivo.

**Un banco normale che prima andava bene adesso si ferma o dà un elenco sbagliato?** Non ne ho trovati. Dove la versione vecchia dava l'elenco giusto, la nuova dà lo stesso. In più adesso passano gli array a più dimensioni e con indici negativi (`arrays`, `array_mixed`, `reads_gone_arr`, `esc_arr`), che prima si fermavano. I nomi con `\` e con `__` restano giusti (`escaped_ok`, `esc_lines`, `esc_arr`).

## Rilievi
Nessuno provato.

Un caso che ho controllato e che **non** è un errore: in `h2`, `h3` e `two_lines_call` gli argomenti della macro sono scritti su due righe nella sua definizione, e lo strumento si ferma, in tutte e due le versioni. Il motivo è giusto: Verilator non sostituisce l'argomento della seconda riga e nel testo dopo le macro resta `.x(X)`, che non è una porta. Con gli argomenti su due righe nella chiamata, invece, funziona (`g1`, `g2`, `g3`, `h4`).

## Conteggio
0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI.

**PULITO**
