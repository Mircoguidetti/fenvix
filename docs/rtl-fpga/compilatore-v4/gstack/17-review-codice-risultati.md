# Review delle correzioni dopo il giro 6 e del controllo nuovo (compilatore v4, giro 7, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su `git diff 09e0b357 3e218e8e` di
`lab/rtl-fpga/compilatore-v4` e `docs/rtl-fpga/compilatore-v4`. PR type: application. I file `*b-revisore-esterno.md` non li ho letti.

**Esito: 0 critici, 1 alto, 3 medi, 3 bassi. NON PULITO.**

In breve: **nessun programma sbagliato, e il compilatore di oggi rispetta il piano.** I rilievi del giro 6 sono chiusi. I tre controlli nuovi di `controlla4.py` sono giusti.
L'alto è ancora una regola del §3 che si può rompere con tutte le prove verdi: i nomi delle memorie tolte in `NOME.tolti.txt`. Il controllo automatico è utile, ma 4 motivi di `mutants.txt` sono falsi.
Il compilatore non va toccato: servono poche prove e qualche frase.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo in `/tmp/rv-c7gs` (2 processi, `ulimit -v 4000000`):**
  - `coverage_check.py rules` ed `errors` sul codice di oggi: stessi numeri dei log, riga per riga. I conti di `mutants` (918 + 441 = 1.359, 230 in lista, nomi tutti presenti) tornano.
  - In una copia con due guasti miei (A1 e M2): tutte le parti di `prove.py`, e i 164 guasti con i semi 0-299: tutti presi. `divisione`, `uguale`, `rules` ed `errors` li ho corsi con in più il primo guasto di M1, verdi anche così; per 30 dei 164 guasti M2 era scritto in un'altra forma equivalente, perché uno di loro cambia la stessa riga.
  - Motivi di `mutants.txt`: 100 mutanti del compilatore confrontati con l'originale su 150 circuiti, anche più strani di quelli di `caso`; i 37 di `controlla4` su 5.046 programmi, quasi tutti rovinati. Gli altri 93 solo letti.
  - Guasti miei: 12 scelti a mano, e una serie fatta a macchina con cambi che `coverage_check.py` non fa (righe di assegnazione tolte, `not` tolti, ultimo elemento saltato, ordine rovesciato...).
  - 2.000 circuiti miei per la domanda 4.
- **NON verificato:**
  - `mutants` intero non rifatto (dura un'ora): i 1.129 "visti" li ho letti nel log. I guasti da 5.000 solo letti nel log.
  - La mia serie a macchina è su sei moduli, fermata prima della fine per il tempo; `registri4` (155 cambi) non l'ho fatta.
  - lr10, 64 core e 3x3 non ricompilati: il compilatore non è cambiato in questo diff.
- Nel repo ho scritto solo questo file; alla fine il codice è uguale alla copia dell'inizio (`diff -r`).

## Le 5 domande
1. **I rilievi del giro 6 sono chiusi? Sì.** I guasti di allora sono in P6 e vengono presi: divisione a caso (96 prove su 300), `alfa=0` (29 su 300), 8 core (36 su 36), giri del solo rimedio (a) (3 su 3), `--processi` (3 su 3). La frase su P7 è corretta.
2. **Il controllo fa quello che dice? In parte.** `rules` controlla che ogni pezzo del §3 nomini un guasto che esiste, non che il guasto rompa tutta quella regola: con A1 resta verde. I 9 pezzi "not a rule" sono giusti.
   Gli abbinamenti sono giusti tranne A1 (regola coperta a metà) e B2. In `mutants.txt` 4 motivi sono falsi (M1). `errors` fa uscire davvero tutti i 42 tipi.
3. **Regole del §3 che si possono ancora togliere? Sì, una:** A1. In più M2, che non cambia nessun programma uscito.
4. **I tre controlli nuovi sono giusti? Sì.** Su 2.000 circuiti miei, 1.797 programmi giusti e nessuno rifiutato dal controllo (gli altri: 176 fuori dai limiti, 27 senza stato vivo). Il modello della ISA rifiuta tutti e tre i casi in `scrivi_file`, come dice `RISULTATI`.
5. **Numeri e frasi tornano con i log?** Sì, tranne M1, M3, B1 e B3.

## ALTO

### A1. Le memorie tolte possono sparire da `NOME.tolti.txt` e tutte le prove restano verdi (`compila4.py`, `_fronte`; `prove.py`, `disco_uno` e `opzioni`)
Regola del §3.1: "I nomi tolti si scrivono in `NOME.tolti.txt`: il debug deve poter dire 'tolto', non 'non esiste'".

**Guasto:** in `_fronte`, dopo `morti.togli`, `tolti = [n for n in tolti if n not in memorie]`: nel file vanno solo i registri.

**Prova**, dalla riga di comando vera, chip con un registro morto e una memoria morta:

| Codice | Che cosa toglie | `tolti.txt` |
| --- | --- | --- |
| di oggi | registri 2 -> 1, memorie 1 -> 0 | `dead_reg dead_mem` |
| con il guasto | uguale | `dead_reg` |

Con il guasto: `prove.py` mano, comando, divisione, morti, uguale, caso (2.400), riparto, disco "TUTTO BENE"; guasti 164 su 164 presi; `coverage_check.py rules` ed `errors` "ALL GOOD".

- **Perché non si vede:** il file lo legge solo `opzioni`, con un chip che ha tre registri morti e nessuna memoria. `disco_uno` non lo confronta. Il guasto in `rules.txt` ("i nomi tolti non sono tutti scritti") tiene solo il primo nome: rompe la regola in un altro modo.
- **Conseguenza:** su lr10 si tolgono 12.631 fra registri e memorie; chi cerca una memoria tolta leggerebbe "non esiste". Il programma resta giusto, e oggi il file è giusto.
- **Correzione, provata:** in `disco_uno` confrontare `tolti.txt` con `a[2]['tolti']`. Semi 0-99: col codice di oggi 88 uguali su 88, col guasto 21 diversi. Più il guasto in P6 e in `rules.txt`.

## MEDIO

### M1. Quattro motivi di `mutants.txt` sono falsi
`RISULTATI` (P6) dice "230 senza effetto, ognuno con il motivo". `mutants` di serie non riprova quelli in lista, quindi un motivo falso resta verde.

| Mutante in lista | Motivo scritto | Che cosa succede davvero |
| --- | --- | --- |
| `dividi4 _pezzi`, senza `or not archi_u` | "KaHyPar or `_a_mano` give the same partition" | KaHyPar cade (segmentation fault) quando il lavoro urgente non ha legami. Un chip valido di 14 registri, 2 FPGA, toro 2 × 1, passa da VCPL 61 a "NON COMPILATO: il processo ... è morto (codice -11)", anche con la divisione di serie |
| `dividi4 _pezzi`, senza `if len(p) >= 2` | "a net with a single vertex weighs nothing" | cade allo stesso modo |
| `controlla4`, senza `posto[0] != p` | "this damage always gives another error too" | uscita di due parole con la seconda messa in una FPGA che non c'è: il controllo di oggi dice "uscita sbagliata", il mutante niente. Il modello della ISA la rifiuta |
| `registri4 sistema`, `False` negato | "defaults of internal arguments" | non è un valore di serie: è `nuovi = False`. L'effetto è innocuo (stesso rifiuto, più tardi), il motivo no |

- I primi due riguardano la regola del §3.4 "o nessun iperarco, dove KaHyPar si ferma". **Non è un alto** perché `prove.py` se ne accorge, ma per caso: cadono il seme 587 di `caso` e il 146 di `riparto`. `mutants` si ferma ai semi 299 e 99, e in P6 non c'è un guasto per questo caso.
- Il terzo vuol dire che questo controllo di P5 si può togliere con `errors` verde: `damage` cambia il registro di un posto, mai la FPGA o il core di una parola sola.
- **Correzione:** in `limiti` un chip con lavoro urgente senza legami, e il guasto in P6; in `damage` un tipo che cambia FPGA o core di una parola sola; togliere i primi tre dalla lista e correggere il quarto. Per i motivi "Same result", confrontare a macchina i programmi con l'originale, come ho fatto qui.

### M2. "Chi va a quale rimedio" è controllato solo al primo giro (`prove.py`, `riparto_uno`)
§3.6: con la rete piena di copie "ritardarla non serve": si spostano istruzioni. **Guasto:** dal secondo giro in poi quei core vanno lo stesso al rimedio (a). Tutte le prove e i 164 guasti restano verdi.
- `riparto_uno` guarda solo quando `calendari[0] == 1`. `RISULTATI` (P2, prove mirate) non lo dice.
- **Perché medio:** su 4.000 circuiti cambiano 4 risultati, tutti rifiuti che restano rifiuti con un altro motivo. Nessun programma uscito cambia, nessun chip si perde.
- **Correzione:** fare lo stesso controllo a ogni giro (dal secondo si sa quali margini sono finiti), oppure scrivere "al primo giro".

### M3. `coverage_check.py` promette più di quello che fa
- `RISULTATI` §4: "fallisce se una regola, un errore del controllo **o una riga del codice** restano senza prova". `PIANO` P6: "ogni riga del compilatore cambiata a macchina". Cambia condizioni, confini, costanti, segni e chiamate: **295 istruzioni semplici su 564** degli otto moduli (assegnazioni, `return`, chiamate con risultato) non le tocca mai. A1 mostra che una regola può restare scoperta.
- Il commento in testa dice che una riga di `mutants.txt` che non corrisponde più al codice fa fallire. Non sempre: i nomi hanno un numero d'ordine. Aggiungendo `tentativi = 0` in cima a `registri4.sistema`, nessun nome risulta mancante, ma `constant + 1 | 0 #9` passa da `testa[z.n] = max(0, ...` a `info['massimi'] = ...`, che da lì in poi non si prova più.
- **Correzione:** scrivere "ogni condizione, confine, costante, segno e chiamata"; dire che `rules` controlla l'abbinamento, non che il guasto copra tutta la regola; mettere nel nome del mutante il testo della riga intera.

## BASSO
- **B1. "`prove.py` circa 7 minuti"** (`PIANO` §4, frase nuova; `LEGGIMI.md`): ora i soli guasti prendono 543 s (`prove-guasti.txt`), e con caso, divisione, disco, riparto e uguale si arriva a 666 s. **Correzione:** "circa 12 minuti".
- **B2. Un abbinamento di `rules.txt` non rompe la sua regola:** "con le regole nuove (memorie ferme, due parti)" nomina tre guasti sul riparto e sulla partenza dello spostamento, nessuno sulle memorie. La regola però è coperta: se lo spostamento muove le memorie, `caso` diventa rosso (seme 142). **Correzione:** aggiungere quel guasto.
- **B3. `coverage-mutants.txt` non è una corsa sola che passa:** la prima parte ha 32 "NOT SEEN"; poi 28 sono finiti in lista e 4 riprovati a parte. Il log lo dice, `RISULTATI` scrive solo "passa". **Correzione:** una riga in `RISULTATI`, o la corsa intera dopo M1.

Nota, non un rilievo: P1 confronta la divisione di serie fra le FPGA con 2-4 FPGA; lr10 e il 64 core ne usano 8. Aggiungere 8 alla scelta di F in `uguale_uno` costa poco.

## Specialisti e regole della skill
- **Prove:** A1, M1, M2. **Manutenzione:** M3. **Prestazioni, affidabilità, sicurezza, interfaccia, semplificazione, trasversale:** niente di serio. **Migrazioni e macchine a stati:** non c'entrano.
- **Gate edits:** none, nessun controllo allentato in `prove.py`.
- La versione installata della skill dice di non fare checklist e specialisti; li ho fatti lo stesso, come chiede `CLAUDE.md`. Non ho lanciato altri agenti, la telemetria, né i programmi della skill che scrivono fuori dal repo. L'altra voce è il revisore esterno del giro. Nessuna scelta ha avuto bisogno di Mirco.

`Pre-Landing Review: 7 issues (1 alto, 3 medi, 3 bassi)`
