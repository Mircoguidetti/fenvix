# Contratto FNX-IR, versione 2 (più clock e reset asincrono)

- Padrone: thread N5 (`docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, D2). La v2 vive **solo dentro convertitore e
  interprete**: verso il compilatore esce sempre una v0 (`abbassa.py`, D3). La v0 (`FNX-IR.md`) non cambia.
- Codice di riferimento: `lab/rtl-fpga/n5-clock/fnxir2/` (`fnx2.py` modello, scrittura e lettore stretto;
  `calendario.py` calendario dei clock; le operazioni sono quelle di `lab/rtl-fpga/fase1/fnxir/ops.py`).
- Cosa è provato (MISURATO, 18/12/2026): andata e ritorno del testo, 24 casi di testo sbagliato e 3 di modello sbagliato fermati con errore
  (`lab/rtl-fpga/n5-clock/fnxir2/test_fnx2.py`); calendario contro un calcolo dei livelli scritto a parte nello
  stesso test. Semantica contro Verilator (copia 0, confronto stretto a ogni tick attivo, nei modi v2 e v0
  abbassato): 4 chip più 2×PicoRV32, 0 differenze; 17 guasti messi apposta tutti visti. Numeri e file in
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` §2; regole del guscio in §5 qui sotto.

## 1. Modello

Il tempo è contato in **tick base**. Ogni clock ha periodo P (pari, ≥ 2) e fase F (0 ≤ F < P/2), in tick base.
Livello al tick t: 1 se `(t - F) mod P < P/2`, altrimenti 0; **prima del tick 0 ogni clock vale 0** (come le porte
di Verilator all'avvio). Fronte di salita al tick t (dominio `NOME`): livello 0 a t-1 e 1 a t; discesa (dominio
`NOME~`): da 1 a 0. Con F < P/2 il primo fronte di ogni clock è una salita e il calendario è periodico dal tick 0
con periodo H = mcm dei periodi.

Un **tick attivo** è un tick con almeno un fronte di un dominio usato da un registro o da una scrittura di memoria.
Il modello avanza solo di tick attivi (fra due tick attivi niente cambia). A ogni tick attivo k:

1. gli ingressi sono dati dal banco (un ingresso di reset asincrono cambia solo a inizio di un tick attivo, D6);
2. tutte le operazioni si calcolano dai valori di inizio tick: ingressi, registri, memorie;
3. le uscite sono i valori di `out`;
4. ogni registro: se ha `areset` ed E = 1, prende V; altrimenti, se il suo dominio ha un fronte in questo tick e la
   sua porta di clock (se c'è) vale 1, prende V se ha `areset` e R = 1, altrimenti il suo `next`; altrimenti resta.
   Il dominio `*` ha un fronte a ogni tick attivo;
5. poi le `memw` il cui dominio ha un fronte (e la cui porta, se c'è, vale 1) si applicano nell'ordine del testo,
   come nella v0.

Le letture di un registro con reset asincrono **non** sono speciali: il convertitore scrive nelle operazioni
`mux(E, V, q)`, come la v0 scrive oggi `mux(R, V, q)`.

**Reset asincrono (D6).** R è il livello del reset, attivo alto (per un reset attivo basso R = `xor(porta, 1)`).
E dice "il reset è arrivato con un fronte in questo tick": per un reset attivo alto da porta E = R; per un reset
attivo basso (forma `negedge porta`) E = `and(R, xor(Rp, 1))`, dove `Rp` è un registro `interno` di dominio `*`
con `next = R` e valore iniziale 1 (R del tick attivo prima; prima del tick 0 la porta vale 0, quindi R = 1). Così
`rst_n = 0` all'avvio non resetta finché non arriva un fronte di clock, come Verilator. V è una costante.

**Porta di clock con abilitazione (D12).** Un registro o una `memw` può avere una porta: un valore di 1 bit letto a
inizio tick (`en or test_en` della cella `EICG_wrapper` di rocket-chip). Si aggiorna solo se dominio e porta
dicono sì.

## 2. Testo

Come la v0 (`FNX-IR.md` §2), con queste differenze:

```
fnxir 2
modulo NOME
clock NOME PERIODO FASE                 (una o più righe; al posto della riga `clock NOME` della v0)
in / reg / mem                          (come la v0)
%ID = OP ...                            (come la v0)
next %REG %DATO                         (con areset: il dato senza il reset)
dom %REG DOMINIO [%PORTA]               (una riga per ogni registro; DOMINIO = NOME, NOME~ o *)
areset %REG %R %V %E                    (al più una per registro)
memw %MEM %EN %IND %DATO DOMINIO [%PORTA]
out NOME %VALORE
```

Ordine delle sezioni: modulo, clock, dichiarazioni, operazioni, next, dom, areset, memw, out (le righe `dom` e
`areset` stanno dopo le operazioni perché R, V, E e le porte sono operazioni; scostamento da D2, che metteva il
dominio nella riga `reg`: deciso da Claude, da rivedere, perché la riga `reg` viene prima delle operazioni).

**Lettore stretto** (`fnx2.leggi_testo`): la parte uguale alla v0 la legge il lettore stretto della v0, con gli
stessi numeri di riga; si fermano con errore, tra l'altro: intestazione diversa da `fnxir 2`; nessuna riga `clock`;
periodo dispari o < 2; fase ≥ P/2; clock ripetuto o con lo stesso nome di un ingresso; nome di clock fuori da
`[A-Za-z_][A-Za-z0-9_$.]*`; registro senza `dom` o con due; dominio senza clock; porta assente o non di 1 bit;
porta sul dominio `*`; `areset` con R o E non di 1 bit, V non costante o larghezza diversa; `memw` senza dominio;
righe fuori ordine; clock dichiarato e mai usato.

## 3. Da v2 a v0 (`abbassa.py`, D3)

L = numero di tick attivi in H; un registro `interno` `fnx_tick` di `max(1, ⌈log2 L⌉)` bit conta 0..L-1 (nessun
contatore se L = 1); abilitazione del dominio D = OR di `eq(fnx_tick, s)` per i tick attivi s con un fronte di D
(`const 1` se D ha un fronte in ogni tick attivo; il dominio `*` ha sempre `const 1`); registro:
`next = mux(E, V, mux(en, mux(R, V, d), q))` (senza areset `mux(en, d, q)`), con `en = en_D and porta`; `memw`:
abilitazione `and` en_D (e porta). Clock della v0: `fnx_clock_base`. Un tick della v0 = un tick attivo della v2.
Se E e R sono lo stesso valore (reset attivo alto da porta) il registro è `mux(R, V, mux(en, d, q))`. Forma
alternativa delle abilitazioni (`abilitazioni="maschera"`, bit `fnx_tick` di una costante di L bit): tenuta solo per
misura, costa uguale o più istruzioni (`RISULTATI-n5.md` §3).

## 4. Fuori dalla v2 (il convertitore si ferma con un messaggio, D5)

Clock generati da registri o logica; reset asincrono che non viene da una porta; reset attivo basso non nella forma
`negedge porta`; discesa non nella forma `negedge porta`; clock usati come dati; `seq.clock_mux`; porte di clock
con abilitazione diverse dalla cella `EICG_wrapper` di rocket-chip; clock non dichiarati con `--clock` o con
rapporto non intero; più di 65.536 tick attivi in H o H oltre 4.194.304 tick base (questi due li ferma
`abbassa.py`, prima del compilatore: `converti2` scrive ancora il testo v2); registro scritto da più di un blocco `always`; memoria scritta da più di un
blocco `always`, con clock diversi o uguali (circt-verilog la divide in più registri-array con lo stesso nome);
blocchi che circt-verilog lascia come processo (`llhd.process`, per esempio registri con e senza reset nello stesso
`always`) o traduce usando il clock come segnale (variabile temporanea scritta con `=` in un blocco con reset
asincrono). Dal convertitore v0 (Q5, valgono anche per la v1 a più clock): `++` o `--` su un valore di 1 bit
(circt-verilog 1.165 toglie la scrittura); un assegnamento usato come espressione in qualsiasi parte del design
(`a ^ (k += 1)`, `k++` dentro un'espressione, anche in `always @*` e nelle funzioni); una funzione o task che scrive
una variabile non sua (del modulo o con un nome gerarchico); una variabile scritta con `<=` e anche con `=` (o
`++`, `+=`) nello stesso blocco con fronte (circt-verilog 1.165 perde il `<=`). Stato senza valore iniziale (dal
giro 8; metodo cambiato al giro 10, decisione di Mirco del 20/12): circt-verilog toglie un registro senza valore
iniziale che può valere solo una costante o tenere se stesso (`if (c) q <= 4;`, `if (r) q <= 110; else q <= q;` con
reset asincrono, `if (c) t = 4;` con t letta al fronte dopo, `if (c) setv(t, 4)`) e mette la costante anche prima della
prima scrittura, dove Verilator dà X (0 nella copia 0). Per questo il convertitore scrive il valore 0, come la copia 0
di Verilator, in ogni variabile del modulo (anche in un blocco generate, anche porte) di tipo intero o enum senza
valore iniziale scritta solo in blocchi con fronte (ogni scrittura, anche come argomento `output` di una funzione o
task): `initial NOME = 0;` dopo la dichiarazione, o ` = 0` nella dichiarazione se la scrive un `always_ff`, in copie
dei file del design con le stesse righe e lo stesso nome; la dichiarazione si cerca nell'albero di Verilator letto
dai file veri, e deve essere una sola e in uno dei file dati. La fine della dichiarazione si cerca saltando commenti e
stringhe; con una direttiva o una macro (`` ` ``) in mezzo lo 0 non si scrive (giro 11). Dal giro 12 il nome e la
fine della dichiarazione si cercano in una copia del testo in cui commenti, stringhe e identificatori con escape
(`\nome`) sono sostituiti da spazi, con le stesse righe e colonne: la colonna di Verilator (che conta un commento
`/* */` come una colonna sola) si usa solo se prima di lei la riga non ha commenti, stringhe, identificatori con
escape né backtick, e se lì c'è il nome intero; altrimenti lo 0 non si scrive (resta la sonda; giro 13, decisione di
Mirco del 21/12: al giro 12 il nome si cercava sulla riga pulita e con un nome con escape o dato da una macro lo 0
finiva su un'altra variabile). Se circt-verilog rifiuta
le copie, la conversione si rifà con i file veri senza 0 e quei registri tornano alla sonda (giro 12). Le posizioni del MLIR fatto
dalle copie si riportano ai file veri (nome del file, e colonne spostate dallo 0 scritto sulla stessa riga), così
D2/D6 e i nomi leggono il sorgente dell'utente (giro 11); D2/D6 corregge allo stesso modo la colonna di Verilator
(giro 12). Con un valore iniziale circt-verilog tiene il
registro o lo sostituisce con il valore iniziale, 0 (MISURATO). Per i registri a cui il valore 0 non si dà (tipi
packed, porte ed enum scritti da `always_ff`, variabili scritte anche fuori da un blocco con fronte, dichiarazione
non trovata o con una direttiva fra il nome e la sua fine) resta il controllo del giro 9: il registro si cerca nel suo modulo, in ogni hw.module che ne viene (uno
per insieme di parametri), con il nome che gli dà circt-verilog (prefisso del blocco generate, `f[0]` diventa
`f_0.`); se manca, si rifà la conversione con `initial NOME = type(NOME)'(1);` (poi `'(0)`) e si accetta solo se i
valori che il registro può prendere (foglie costanti dei `comb.mux` del suo `next` e del reset) sono tutti 0;
altrimenti si ferma. Su un tipo packed la sonda non risponde (circt-verilog fa un `llhd.sig`, MISURATO): un registro
packed senza valore iniziale che circt-verilog toglie si ferma sempre, anche quando la costante è 0 (fermata di
troppo: si scrive come vettore di bit con un valore iniziale, come dice il messaggio). Memorie (array unpacked) senza
valore iniziale scritte in un blocco con fronte: il valore iniziale non si può dare (circt-verilog lo perde,
MISURATO), quindi si controlla che circt-verilog le tenga in ogni hw.module che viene dal loro modulo, come
`seq.firmem` (contate: il nome si perde), come registro-array con il loro nome, o con un registro per elemento messo
sul nome della memoria nel sorgente; altrimenti si fermano, qualunque sia la forma (elementi costanti, tenuta
scritta a mano, scrittura di tutta la memoria, parametri). Si ferma anche ogni variabile di una interface senza
valore iniziale scritta in un blocco con fronte (circt-verilog la toglie come un registro e non tiene il valore
iniziale di una variabile di interface, Q2d). Storia: limite non fermato fino al giro 8 (revisore esterno del codice,
giro 5); fermato dal giro 8 (prova a caso); la rilettura del giro 8 e il giro 9 hanno trovato ogni volta forme nuove
(nomi uguali in altri moduli, tipi packed, variabili di stato, memorie, interface, funzioni con argomento `output`):
dal giro 10 si dà 0 invece di cercare le forme. Limiti: dentro una memoria che circt-verilog tiene non si controlla
che un elemento non sia sostituito con una costante (nelle prove non succede, non è dimostrato); commenti e
stringhe si riconoscono a mano, non con il preprocessore (provati `//`, `/* */` e identificatori con escape, che servono a non prendere per commento un `//` dentro un
nome con escape; con un nome con escape sulla riga prima della dichiarazione, o come nome dichiarato, lo 0 non si
scrive). Fino
al giro 10 un `;` dentro un commento metteva l'`initial` nel commento (risultato sbagliato) e le colonne spostate
facevano leggere a D2/D6 la forma di un'altra variabile: corretti al giro 11. Fino al giro 11 un commento `/* */`
prima del nome sulla stessa riga spostava la colonna di Verilator, e con il nome dentro il commento lo 0 finiva nel
commento (risultato sbagliato); copie non valide per circt-verilog davano fermate sbagliate: corretti al giro 12.
Al giro 12 la ricerca del nome sulla riga pulita metteva lo 0 su un'altra variabile quando la dichiarazione usa un
identificatore con escape o una macro (risultato sbagliato): tolta al giro 13.
Al giro 13 restavano forme in cui la posizione data da Verilator non è quella del testo che legge circt-verilog
(`` `ifdef VERILATOR ``, `` `line ``, macro su più righe: lo 0 finiva in un ramo saltato o su un'altra variabile;
risultato sbagliato, c'era dal giro 10). Dal giro 14 (decisione di Mirco del 22/12, "Correggo alla radice") il
convertitore controlla nel testo di circt-verilog stesso, prima di llhd-deseq, che ogni valore scritto sia arrivato al
suo registro: in ogni hw.module che viene dal suo modulo un solo segnale con quel nome, con il valore nella
dichiarazione (`llhd.sig %c0`) o con un solo `llhd.assign` costante di quel valore (zeri_arrivati). Le voci il cui 0
non è arrivato tornano alla sonda e le copie si rifanno senza di loro; se un valore è arrivato a una variabile che
non è sua (più valori iniziali, o un valore diverso da quello della dichiarazione) si rifà tutto senza copie. Lo
stesso controllo vale per i valori 1 e 0 della sonda: se non arrivano, il registro si ferma.

## 5. Banco e guscio a più clock (D9, D10; MISURATO in T10, `lab/rtl-fpga/n5-clock/guscio/`)

Il guscio della fase 5 campiona clock, reset e ingressi nel suo `always` e passa al modello solo i tick attivi
(`guscio.tick_da_fronti()`). Regole provate contro Verilator (0 differenze su 3 semi, banco SystemVerilog con
Verilator `--binary --timing`):
- ingressi e reset cambiati con `=` in un istante senza fronti, o con `<=` sul fronte (valgono dal tick dopo);
- fronti di più clock dello stesso istante anche in passi diversi (`#0`);
- clock fatto nel banco con `=` (un clock fatto con `<=` si ferma);
- un reset attivo basso che parte da 1 (valore iniziale della dichiarazione) o che sale (0 -> 1) prima del tick 0,
  se poi non cambia più prima del primo tick attivo;
- un reset attivo alto che parte da 1 (valore iniziale della dichiarazione) e torna a 0 prima del primo
  campionamento;
- ingressi (non reset) con un valore iniziale nella dichiarazione diverso da 0: il guscio lo scrive in una riga `V`
  nello stesso `initial` che apre il suo file (i valori delle dichiarazioni sono messi prima di ogni `initial`,
  IEEE 1800 §6.8). Limite non provato: un ingresso cambiato al tempo 0 da un altro `initial` (l'ordine fra gli
  `initial` non è definito);
- un monitor del banco che legge le uscite dopo `#0` sul fronte legge i valori di prima del fronte.

Il guscio si ferma con un messaggio (fermate provate: senza fermata il modello sbaglia, o la forma è una corsa):
- clock fuori dal calendario di `--clock`;
- due fronti dello stesso istante che vedono valori diversi (clock o ingresso cambiato con `<=` o in un altro passo
  dello stesso istante), o un fronte che arriva dopo le `<=` dello stesso istante (per esempio un clock diviso con
  `<=`: il guscio lo vede con un suo contatore che cresce con `<=` a ogni fronte, anche se le uscite non cambiano);
- un ingresso cambiato con `=` nello stesso istante del fronte (corsa con i blocchi del chip);
- un reset che cambia più di una volta fra due tick attivi (impulso: non esiste nel modello, D6); prima del primo
  tick attivo un valore iniziale 1 conta come un cambio da 0 (quindi un reset attivo basso a 1 dalla dichiarazione
  che scende prima del primo tick attivo si ferma, anche quando il primo tick attivo non è il tick 0);
- un reset attivo alto che sale prima del tick 0, o che vale 1 dal valore iniziale della dichiarazione e vale ancora 1
  al primo campionamento senza un cambio visto (il modello suppone le porte a 0 prima del tick 0 e resetterebbe al
  tick 0, il chip no), o un reset attivo basso che scende prima del
  tick 0 (anche se valeva 1 per il valore iniziale della dichiarazione);
- un clock che vale 1 prima del tick 0 (anche dal valore iniziale: la sua prima discesa non ha una salita prima);
- un reset campionato con un valore diverso dall'ultimo cambio che il guscio ha visto.

Banco C++ (D9): ingressi in un `eval` prima dei fronti, o (solo ingressi che non sono reset) nello stesso `eval` dei
fronti: 0 differenze. Non supportati, con differenze misurate e senza un guscio che li veda: fronti dello stesso
tick in `eval` diversi; reset cambiati nello stesso `eval` dei fronti; impulso di reset a un tick non attivo.
Le forme di banco non in questa lista non sono provate: limite da scrivere nella documentazione per il cliente.
