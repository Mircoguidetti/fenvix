# G1-G2, revisore esterno del giro 16 (23/12/2026)

Chi scrive è un revisore indipendente: un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit 6b5f067c, soprattutto `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`,
`prova_vecchio.sh` e `RISULTATI.md`. La domanda era questa: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g15-est16/`:
- i chip e i banchi sono in `c/`;
- `riproduci.sh` rifà il rilievo in circa 1 minuto e mezzo;
- `fuzz.py` e `corri_fz.sh` fanno chip a caso.

Non ho cambiato nessun file del repository, tranne questo rapporto. Ho cancellato le cartelle `obj-*`. Non ho rifatto
`rifai_g12.sh` intero. Ho solo letto la corsa in `/home/claude/agw/g15r2`: 8 passi su 8, 1.708 s, gli stessi numeri
di `RISULTATI.md`.

Strumenti: Verilator 5.054 `--binary`, con le opzioni dei banchi di `prova_vecchio.sh`
(`-Wno-fatal -Wno-lint -Wno-style --x-initial 0 --x-assign 0`). Il guscio esce da `genera.py` di serie, quindi con il
confronto a ingressi a caso da 8000 cicli.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO)

## Rilievi

### ALTO 1: con `always @(* )` nel file, prima del `full_case`, il guscio dà valori diversi dal chip senza dirlo, e può perdere righe di codice

**Dove sta l'errore.** In `programma.py` r. 34, l'espressione `PEZZI` riconosce l'inizio di un attributo con
`\(\*(?!\))`. Questo esclude solo `(*)`. Ma `@(* )`, con uno spazio, è legale, e lo è anche `@ (*` con la `)` sulla
riga dopo. Verilator ha una prova apposta per queste due forme
(`/home/claude/strumenti/src-verilator/test_regress/t/t_attr_parenstar.v` r. 16 e 31).

Con queste forme, `PEZZI` prende per attributo tutto il testo che va da `@(*` al primo `*)` del file. Quel primo `*)`
è la fine del vero `(* ... full_case ... *)`. Poi `_senza_attributi_case` fa due cose:
- spezza quel pezzo di codice sulle virgole e toglie gli spazi in testa e in coda a ogni parte (r. 46);
- riscrive il pezzo unendo le parti con `", "` (r. 51).

Ci sono tre effetti.

1. **`(* full_case *)` da solo non viene tolto** e il resoconto scrive "0 tolti". È di nuovo il MEDIO del giro 15, ma
   ora `RISULTATI.md` (r. 190-195) dice che è risolto.
2. **`(* full_case, parallel_case *)` perde solo `parallel_case`.** Il `full_case` resta, e il resoconto scrive
   "1 tolti".
3. **Il codice in mezzo cambia.** Una riga di commento che finisce con una virgola perde il suo a capo, quindi la riga
   dopo entra nel commento. Il codice che il convertitore riceve non è più quello del chip.

Il controllo di sicurezza `_ancora_attributi` (r. 65) usa la stessa `PEZZI`, quindi non vede nessuno dei tre casi.

Questo è falso in `RISULTATI.md` r. 192-195:
- "stesse righe e colonne";
- "il resoconto dice quanti nomi sono stati tolti";
- "`chip/registro_fisso.v` ora dà la traccia del chip": è vero solo per la forma `@*`.

**Prova** (`bash riproduci.sh`, risultato copiato così com'è). `c/rb4.v` è `chip/registro_fisso.v` con
`(* full_case, parallel_case *)`. `c/rb5.v` e `c/rb3.v` sono lo stesso chip con `always @(* )` al posto di
`always @*`. Il banco scrive 01, 03 e 04 all'indirizzo `4000_0010`:

```
== rb4: genera.py uscita 0; ignora: 2 tolti; a caso: 8000 cicli uguali
   chip:   ... scritto 04 q 00      guscio: ... scritto 04 q 00        (forma @*: giusto)
== rb5: genera.py uscita 0; ignora: 0 tolti; a caso: 8000 cicli uguali     ((* full_case *))
   chip:   ... scritto 04 q 00      guscio: ... scritto 04 q 22
== rb3: genera.py uscita 0; ignora: 1 tolti; a caso: 8000 cicli uguali     ((* full_case, parallel_case *))
   chip:   ... scritto 04 q 00      guscio: ... scritto 04 q 22
== rc:  genera.py uscita 0; ignora: 1 tolti; a caso: 8000 cicli uguali
   chip:   tb_rc: q 5a p 3c         guscio: tb_rc: q 00 p 00
```

`c/rc.v` è un blocco con due registri a indirizzi fissi:
- c'è un `always @(* ) w = wdata;`;
- ogni scrittura ha sopra un commento che finisce con una virgola (`// registro dei dati,`);
- più sotto, un registro interno usa `(* full_case, parallel_case *)`.

`_senza_attributi_case` dà al convertitore queste righe (stampate con `programma._senza_attributi_case`):

```
      // registro dei dati, if (we && addr == 32'h4000_0010) q <= w;
      // registro di controllo, if (we && addr == 32'h4000_0014) p <= w;
```

Le due scritture dei registri sono sparite. Il confronto a ingressi a caso non arriva mai a quei due indirizzi a 32
bit, quindi passa ("8000 cicli uguali"). Nel resoconto c'è anche "niente che vada diverso". Il chip dà `q 5a p 3c`, il
guscio `q 00 p 00`, e nessun messaggio.

**Perché ALTO e non MEDIO.**
- Ci sono valori diversi in silenzio su un chip legale. È proprio il caso che il giro 15 dice di avere chiuso.
- Nel caso `rc` non c'entra nessuna traduzione diversa del convertitore: è G1 stesso che cambia il codice del chip.
- La forma `@(* )` è meno comune di `@*` e di `@(*)`, ma è legale e Verilator la prova apposta.
- Basta che nello stesso file, prima dell'attributo, ci sia un solo `@(* )`.
- Quando invece il confronto arriva alla differenza, `genera.py` si ferma su un chip che con `@(*)` passa.

**Correzioni possibili.**
- Riconoscere un attributo solo se dopo `(*` non c'è uno spazio seguito da `)`. Per esempio
  `\(\*(?!\s*\))`. Poi fermarsi se il pezzo preso contiene `;`, `begin` o un a capo seguito da codice.
- Oppure prendere gli attributi dall'albero di Verilator invece che dal testo.
- In tutti e due i casi:
  - non toccare il testo fuori dall'attributo;
  - controllare che le righe del file restino le stesse;
  - aggiungere a `prova_vecchio.sh` un chip con `always @(* )` prima di un `full_case`.

## Confermati (provati, nessun rilievo)

- **Chip a caso, motore contro chip.** Ho fatto 61 chip a caso con `fuzz.py`. Hanno porte da 1 a 100 bit e usano
  `+ - * & | ^`, spostamenti `<< >> >>>` anche di più della larghezza, confronti con e senza segno, `?:`, `{}`,
  ripetizioni, riduzioni, pezzi e registri che si leggono fra loro. 21 chip sono passati dal convertitore; gli altri il
  convertitore li ferma con un messaggio, quasi tutti per l'estensione del segno.
  - Con F = 1, tutti i 21 danno 3000 righe uguali fra il chip in Verilator e il guscio (`fz-batch1.txt`; i semi 6 e 12
    sono in `fz/`).
  - Con F = 2, da 0 a 15 scambi, gli stessi 21 danno 3000 righe uguali (`fz-batch2.txt`).
  - Quindi non ho trovato differenze fra il motore e il chip.
- **Parametri.** `#(.K(5))`, `#(5)` e `defparam dut.K = 5` sul guscio non si costruiscono ("Parameter not found").
  `RISULTATI.md` dice il vero.
- **Chip che il convertitore ferma con un messaggio**, quindi fuori dal guscio:
  - `negedge` ("clock generato");
  - `q <= #3 d` e `#3 q <= d` (llhd.prb);
  - un `for` dentro un `always` con l'indice nel ciclo (H6-bis).
- **Un registro con un valore iniziale e un solo valore scritto** (`c/kc.v`) resta un registro e non diventa una
  costante. Il confronto passa.
- **`(* full_case *)` che arriva da un `include`** (`inc/ic.v`): `genera.py` si ferma con il messaggio, come dice
  `RISULTATI.md`.
- **Le prove prendono i guasti che dicono.** Le ho provate con copie rotte di `programma.py` e `genera.py` in
  `mut/g1-g2`:
  - senza togliere `full_case` (`SOLO_SINTESI` vuoto), il guscio di `chip/registro_fisso.v` dà `04 q 22`, mentre il
    chip dà `00`, e `prima registro_fisso` lo prende;
  - senza `` `unconnected_drive `` in testa, il guscio di `chip/spinta.v` dà `d 41 q 00`, mentre il chip dà `q 41`, e
    `prima spinta` lo prende.
- **La corsa di `/home/claude/agw/g15r2/risultato.txt`** torna con `RISULTATI.md`: 8 su 8 e i tempi
  218 + 216 + 55 + 96 + 42 + 45 + 481 + 555.

## Aperti (non contati)

- Non ho provato altri simulatori: per esempio, se `@(* )` è letto allo stesso modo dal convertitore CIRCT. Il
  rilievo però è in `programma.py`, prima del convertitore.
- Non ho cercato quanto è comune `@(* )` nel codice pubblico. Ho trovato solo la prova di Verilator.
