# G1: il guscio porta le direttive del chip così come sono scritte (piano, 24/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054): `` `define FNX_STR(x) `"`"`" x `"`"`" `` scrive il testo di una macro in una
  stringa a tre virgolette, con le macro annidate, gli argomenti e anche le virgolette dentro (`{"AB",8'h01}`); un `ifdef nel
  corpo resta scritto con il nome già sostituito (`` `SEL(FAST) `` dà `` `ifdef FAST ``). Non va con una barra `\` in una
  stringa, un nome con escape, `//` o `/*` in una stringa.
- Verificato: un modulo che manca, dentro un `if` generate, ferma la costruzione con il nostro nome.
- Letto da gstack `plan-eng-review` e da un revisore esterno (versione 1: 1 ALTO uguale per tutti e due, 4 MEDI per uno, BASSI):
  i casi sono in fondo. Questa è la versione 2.
- **Fatto il 24/12** (`directives.py`, `genera.py`). Il codice è diverso dal piano in questi punti, tutti provati da
  `prova_casi.sh`: (1) nessun modulo `fnx_env_CHIP`: un modulo in più cambia la precisione del tempo della simulazione
  (terzo revisore), quindi i confronti stanno nel modulo del guscio e le stringhe fuori dai moduli; (2) la stringa è
  scritta con `` `"`FNX_QUOTES x `FNX_QUOTES`" ``, che Verilator legge in un pezzo solo (MISURATO, e letto in
  `V3PreLex.l`): vanno anche `\`, `//` e `/*` nelle stringhe, e il controllo su chi ha definito la macro resta solo per i
  nomi con escape e le tre virgolette; (3) `__LINE__` e `__FILE__` si confrontano con `` `line 1 "chip" 0 `` davanti;
  (4) un header con la guardia che ha solo dei package può essere già letto da un altro guscio, se il package è lo stesso.
- Le revisioni del piano sono in `gstack/73-piano-direttive-revisioni.md`. NON verificato qui: i numeri delle prove sono in
  `lab/rtl-fpga/g1-g2/RISULTATI.md`, sezione "Giro 35". Le ore scritte sotto erano STIMATE.

## Problema

Dal giro 20 al 35 i revisori trovano quasi a ogni giro un difetto dello stesso tipo: il banco ha uno stato del
preprocessore diverso da quello con cui è stato fatto il guscio (macro, guardie di header, `timescale`), il chip vero cambia
e il guscio no, oppure il guscio si ferma senza motivo. Oggi `genera.py` misura il chip da solo e scrive nel guscio
l'**effetto** delle direttive (le macro finali, l'ultimo `timescale`), più controlli scritti caso per caso. Ogni contesto
non previsto è un difetto nuovo (giro 35: A, B, D, E, F del revisore delle macro; M2 dell'esterno).

## Soluzione

Il guscio contiene le direttive del chip, non il loro effetto. Un file nuovo, `directives.py`, legge i file del chip a pezzi
(commenti, stringhe, nomi con escape, direttive, usi di macro con argomenti, resto), mette al loro posto gli `include` e
scrive il guscio nello stesso ordine. Dove comincia e finisce ogni modulo o package non lo decide il lettore: lo dice
`verilator -E` sul testo con dei segnaposto fra un pezzo e l'altro (così vanno anche i `module` scritti da una macro).

1. **Direttiva**: copiata uguale, dentro gli stessi `ifdef`. `begin_keywords` anche, e ogni modulo scritto da noi sta fra
   `begin_keywords "1800-2017"` e `end_keywords`. Fra un file del chip e l'altro: a capo, `default_nettype wire` e gli
   `end_keywords` mancanti, come fa Verilator. `line` non si copia.
2. **Uso di una macro nel testo del chip:** nel punto dove è scritto, `localparam string FNX_... = `FNX_STR(uso)`; il
   testo si confronta con quello del giorno in cui il guscio è stato fatto, in un modulo `fnx_env_CHIP` che il guscio istanzia.
   I nomi provati da un `ifdef si leggono da **questo testo** (non dal corpo) e nel punto dell'uso si controlla che siano
   definiti o no come allora. Una macro fatta solo di direttive si copia, per il suo effetto.
   Se il testo non si può confrontare (barre, nomi con escape, `//` in una stringa, `__FILE__`), si controlla **chi** ha
   definito la macro e quelle che usa: dopo ogni loro `define del chip il guscio definisce un segno, e all'uso il segno
   deve esserci; prima di quel `define un valore di prova fa vedere se `-D` vince.
3. **Ramo di un `ifdef`:** se un ramo della catena contiene testo del chip, un uso di macro o un `include` che manca, i rami
   non presi (anche l'`else` che manca) hanno una riga che ferma la costruzione. Se ci sono solo direttive, nessuna fermata.
4. **Modulo, package, interfaccia:** un modulo va dove **si apre** quello del chip, e le direttive scritte dentro vengono
   dopo. Un package si copia dai file del chip con le macro **non sostituite**, così è giusto anche se il chip non è
   istanziato; i controlli delle sue macro stanno prima o dopo, dove nessuna direttiva del package le cambia. Il segno di
   un modulo contiene un'impronta del testo.

**Prova dentro `genera.py`, prima di scrivere il file.** Il guscio e il chip passano dal preprocessore in ogni contesto:
niente; ogni nome che conta (provato, definito, usato, o scritto in un testo di macro) definito prima, e con `-D`; tutti;
tutti meno uno; coppie a caso; tutte le altre parole dei file insieme (se cambia qualcosa, il lettore ha perso un nome);
senza le macro di Verilator; ogni header letto prima, tutti, e poi una macro cambiata o tolta; un altro `timescale` dopo.
I confronti fra stringhe si valutano leggendo l'uscita di `-E`. Se il guscio non si ferma, testo del chip, direttive di
tempo intorno a ogni modulo e macro finali devono essere uguali; se no `genera.py` si ferma. Alla fine un `--lint-only`.

## Cosa si toglie

`macro_controllate`, `_measured_macros`, `_override_checks`, `_kept_checks`, `_header_checks`, `_measured_undefs`,
`_guardia_del_file` e `direttive_da_verilog`: circa 650 righe. Restano `_toglie_tutte`, `_unit_items` (elementi del chip, dichiarazioni fuori dai moduli), `controlla_stato` (sonde del tempo) e i segnaposto.

## Fermate che restano (scritte, mai valori sbagliati)

- Una macro cambiata dal banco che cambia il testo del chip (è lo scopo), anche solo in un commento o negli spazi.
- Un header con codice (package, funzioni) già letto dal banco.
- Una macro che non si può confrontare (punto 2) letta dal banco con lo stesso header prima del chip.
- Un uso di macro che mescola direttive e testo; un package con dentro una macro non confrontabile, o ridefinita fra due usi.

## Prove

1. I casi di `prova_vecchio.sh` sulle macro: gli stessi esiti, a parte le fermate senza motivo che diventano "uguale" (ogni
   attesa cambiata si elenca con il motivo).
2. I casi dei revisori del giro 35 (`ts`, `s`, `c`, `e1`, `e2`, `e3`, `i`, `w`, `g1`-`g3`, `k1`, `k3`, `cfh`).
3. `fuzz_env.py` corretto (generatore a caso vero, `genera.py` che si rompe conta come errore): 500 chip nuovi su GitHub
   Actions, 0 sbagliati; con il `genera.py` di prima (6f507447) la stessa prova deve trovare difetti. Forme nuove: valori con
   stringhe, `ifdef` negli argomenti, moduli scritti da una macro, `begin_keywords`, due o tre file (anche senza l'ultimo a
   capo), `include` che manca in un ramo non preso, `timescale` in un header con la guardia. Si contano anche le fermate
   senza motivo, prima e dopo, sugli stessi semi.
4. Il lettore rotto apposta (un nome o una direttiva saltati): `genera.py` si deve fermare.
5. I casi dei due revisori di questo piano (`/tmp/rev35/plan1`, `plan2`): stringhe (`str`, `key`), package con il chip non
   istanziato (`pkw`), `SEL(FAST)` e `PICK`, `timescale` nel corpo (`tin`), `begin_keywords`, `MOD(PFX(top))`.
6. PicoRV32 e UVM come in `rifai_g12.sh`.

STIMATO: 2-4 ore con le prove. Alternativa B se la prova 1 o 3 non riesce: tenere il codice di oggi e fermare il guscio ogni
volta che una guardia di un header del chip è già definita (il guscio va compilato prima di quel file).
