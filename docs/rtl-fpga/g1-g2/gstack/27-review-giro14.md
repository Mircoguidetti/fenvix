# G1-G2, revisione gstack, giro 14 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill, router gstack → `review`).
Bersaglio: `git diff 9bb44c28 44ebef1d -- lab/rtl-fpga/g1-g2` (6 file: `confronto_casuale.py`, `chip/reset_lungo.v`,
`prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`). Ho controllato che il diff letto
sia questo (`git diff --stat`: 96 righe in più, 39 in meno).
Prove in `/home/claude/agw/rev-g13-gstack14/`: chip in `c/`, banchi in `b/`, script in `s/`, uscite in `p/`. In
`vecchio_codice/` c'è il codice di `9bb44c28` (`git archive`), in `copia/` quello di `44ebef1d` con una correzione
provata (sotto). Non ho cambiato nessun file del repository, tranne questo. Alla fine ho cancellato le cartelle `obj-*`.

Come è andata la skill:
- Gate scan (`gstack-gate-diff 9bb44c28`): `listed=0`, nessuna prova indebolita. `prova_vecchio.sh` aggiunge solo un
  controllo nuovo (`reset_lungo`), non ne toglie.
- `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting."
  **Qui non c'è lo strumento Agent, quindi gli specialisti non sono partiti come agenti separati.** Ho fatto i loro
  controlli io, uno per uno, e anche l'edge-case audit (sotto, "Specialisti").
- Voce esterna della skill (`gstack-outside-voice`, `gstack-codex-probe`): `CODEX_MODE: not_installed`, nessun runner
  disponibile. Il revisore esterno lo lancia a parte chi mi ha lanciato (regola del progetto).

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 0 |
| BASSO | 1 (B1) |

In breve:
- I rilievi del giro 13 erano corretti. Con il codice di `9bb44c28` i loro chip passano in silenzio. Con il codice di
  oggi si fermano tutti.
- **A1.** La correzione ha tolto una cosa che prima c'era. Prima un chip ripartiva dal reset circa 46 volte per corsa,
  ora circa 10. Un processore che va in trap con un'istruzione non valida (come PicoRV32) resta in trap per quasi
  tutti i 1.500 cicli senza reset, quindi quei cicli non provano niente. Su un chip di questo tipo il guasto si prende
  il 28% delle volte, prima il 68%. Un chip così (`c/tr2.v`) ora passa, e con un banco normale il guscio dà `22`
  dove il chip dà `00`.
- **B1.** La correzione delle combinazioni con 4 reset (rilievo B1 del giro 13) non ha una prova in `prova_vecchio.sh`.
- Le correzioni non fermano chip normali: 13 chip normali e PicoRV32 passano.
- I numeri di `RISULTATI.md` tornano con i file dei risultati.

## 1. I rilievi del giro 13 erano corretti? (rifatti)

Ho usato `s/gen.sh`, che lancia `genera.py` sul chip. Con `G=vecchio_codice/...` usa il codice di `9bb44c28`. Le uscite
sono in `p/rilievi13-vecchio.txt` e `p/rilievi13-nuovo.txt`.

| Rilievo del giro 13 | Chip | Codice `9bb44c28` | Codice `44ebef1d` |
|---|---|---|---|
| ALTO esterno: contatore a 300 | `rn300.v` (del revisore esterno) | rc 0, tre corse "2000 cicli uguali" | rc 1, corsa "reset attivi bassi", seme 9, ciclo 762 |
| ALTO esterno: prescaler (`rst` attivo alto) | `tm.v` | rc 0 | rc 1, corsa "reset attivi alti", seme 8, ciclo 793 |
| ALTO esterno: soglia 180 | `rn180.v` | rc 0 | rc 1, corsa "reset attivi bassi", seme 9, ciclo 645 |
| chip nuovo del repository | `chip/reset_lungo.v` | rc 0 (`p/log-vecchio-reset_lungo.v-rl`) | rc 1, "reset attivi bassi", ciclo 762 (`risultato-rifai.txt`) |
| B1 gstack: 4 reset, tre bassi e uno alto | `r4.v` (del revisore gstack del giro 13) | rc 0, nove corse uguali | rc 1, corsa "rst_ni basso, rst_aon_ni basso, trst_ni basso, sw_rst_i alto", seme 22, ciclo 36 |
| B2 gstack: commenti vecchi | `confronto_casuale.py` r. 38-41 e 158-160 | — | ora dicono il codice nuovo |

Il seme 22 torna con il codice. `itertools.product((1, 0), repeat=4)` mette (0,0,0,1) al posto 14, quindi corsa
`j` = 15 e seme 7 + 15 = 22.

## 2. Rilievi nuovi (con la prova)

### A1 (ALTO). Con i reset rari solo nel primo quarto, un chip che si blocca (trap) ripartisce dal reset circa 10 volte per corsa invece di 46: un guasto che si prendeva il 68% delle volte ora si prende il 28%, e un guasto che prima fermava `genera.py` ora passa

La riga cambiata è `confronto_casuale.py` r. 67, con `fine_rari = cicli // 4` (r. 190):

```
                d[n] = a if (k < 3 or (k < self.fine_rari and self.r.random() < 0.02)) else 1 - a
```

Prima il 2% valeva in tutta la corsa (`9bb44c28` r. 60). Ora vale solo fino al ciclo 500. Dopo, il chip resta fuori
dal reset per 1.500 cicli di fila. Per un contatore va bene: è il rilievo del giro 13. Ma molti chip, con ingressi a
caso, finiscono presto in uno stato da cui escono solo con il reset. Un processore con un'istruzione non valida va
in trap, una macchina a stati di protocollo va in errore. Per questi chip conta quante volte ripartono dal reset, non
quanto è lungo il tratto senza reset. E le ripartenze sono scese di circa 4-5 volte.

**Misura su PicoRV32, il chip di riferimento** (`s/pico_vita.py`, `p/obj-pico`, poi cancellata). Ho usato il
Verilator del confronto con x-assign 0, lo stesso `BancoCasuale` e lo stesso prefisso, nella corsa "reset attivi
bassi", seme 9 (quella con il verso giusto):

```
giro 12 (2% in tutta la corsa):  ripartenze 46, tratto più lungo fuori 210,  fuori e trap=1 1662, fuori e trap=0 289 (dal ciclo 500: 228)
giro 13 (2% fino al ciclo 500):  ripartenze 10, tratto più lungo fuori 1504, fuori e trap=1 1924, fuori e trap=0 63  (dal ciclo 500: 2)
```

Il processore lavora davvero (fuori dal reset e non in trap) per 63 cicli invece di 289, cioè il 78% in meno. Dei
1.500 cicli senza reset ne lavora 2: gli altri sono in trap. Lo si vede anche nel resoconto di `g13r1`. Nella corsa
"reset attivi bassi" i nomi mai confrontati in modo stretto passano da 11 a 15 (si aggiungono `cpuregs`, `reg_op1`,
`reg_out`), e `cpuregs`, il banco dei registri, non è più confrontato in modo stretto in nessuna delle tre corse.
`RISULTATI.md` r. 224-225 riporta questi numeri ma non dice perché sono scesi né che il chip è quasi sempre in trap.

**Controesempio** (`c/tr0.v` … `c/tr7.v`). Un processore in miniatura, fatto come PicoRV32. Dopo il reset aspetta 10
cicli, poi legge un'istruzione da `d`. Se `d[7:5]` vale K la esegue: `q` prende il mux `(* parallel_case, full_case *)`
di `chip/reset_ni.v`, cioè lo stesso guasto che i giri 11-13 hanno fermato. Se no va in trap fino al reset. Gli otto
chip cambiano solo K. Uscite in `p/trap.txt`:

| chip | codice `9bb44c28` | codice `44ebef1d` |
|---|---|---|
| tr0, tr3, tr6 | rc 0 | rc 0 |
| tr1 | rc 1, ciclo 14 | rc 1, ciclo 14 |
| **tr2** | **rc 1, "reset attivi bassi", seme 9, ciclo 1445** | **rc 0, tre corse "2000 cicli uguali"** |
| **tr4** | **rc 1, ciclo 1497** | **rc 0** |
| tr5 | rc 1, ciclo 303 | rc 1, ciclo 303 |
| tr7 | rc 1, ciclo 265 | rc 1, ciclo 265 |

Prima si fermavano 5 chip su 8, ora 3. Nessun chip si ferma con il codice nuovo e passa con quello vecchio. tr2 e
tr4 erano presi dopo il ciclo 500, dove ora i reset non ci sono più.

**Il guscio di `tr2` dà valori diversi dal chip senza fermarsi.** Comandi: `genera.py --top tr --verilog c/tr2.v -o
p/gen-tr2` dà rc 0. Poi `s/corri.sh tr2 tr b/tb_tr.sv c/tr2.v` costruisce chip e guscio con `--x-initial 0
--x-assign 0`, come `prova_vecchio.sh`, e li fa girare con lo stesso banco. Il banco è normale: reset per 3 cicli, poi
istruzioni valide (`d = {3'd2, 3'd0, k[2:1]}`). Chip e guscio escono tutti e due con 0 (`guscio tr: 60 Vcycle`), ma
le tracce sono diverse:

```
< ciclo 18 rst_ni=1 d=40 q=00     (chip)
> ciclo 18 rst_ni=1 d=40 q=22     (guscio)
```

**Non è un caso di semi scelti.** `s/modello_tr.py` rifà i chip `tr` e `rn300` in Python, guidati dal `BancoCasuale`
vero, con gli stessi semi, le stesse corse e lo stesso prefisso. Con il seme 7 dà gli stessi esiti e gli stessi cicli
delle corse vere: 14, 1445, 1497, 303 e 265 con il codice vecchio, 762 per `rn300` con quello nuovo, e anche i
cicli della copia sotto. Poi l'ho fatto girare su 200 semi per chip (`p/modello_tr.txt`):

```
tr (8 chip x 200 semi): giro 12 preso 68%, giro 13 preso 28%, copia (sotto) 74%
rn300 (200 semi):       giro 12 preso  9%, giro 13 preso 100%, copia 100%
```

**Perché ALTO e non un limite scritto.**
- Il guscio dà valori sbagliati in silenzio, con un banco normale (il guasto si vede al ciclo 18).
- È un passo indietro portato da questo diff. Con il codice di prima `tr2` e `tr4` fermavano `genera.py`.
- È un caso comune: un processore che va in trap con un'istruzione non valida. PicoRV32, il chip di riferimento,
  passa così il 97% dei cicli fuori dal reset (1924 su 1987).
- `RISULTATI.md` scrive il limite nuovo ("un guasto che si vede solo più di 3/4 dei cicli dopo l'ultimo reset"), ma
  non questo. Le ripartenze dal reset sono scese da circa 46 a circa 10 per corsa.
- Il revisore esterno del giro 13 aveva consigliato di aggiungere una corsa con il reset solo all'inizio, non di
  togliere il 2% in tutta la corsa ("Il 2% resta utile per provare il reset nel mezzo della corsa").

**Come si sistema (provato su una copia).** In `copia/lab/rtl-fpga/g1-g2/confronto_casuale.py` ho fatto due corse per
ogni combinazione dei versi: una con i reset rari in tutta la corsa (come al giro 12) e una con i reset rari solo nel
primo quarto (come ora). Sono 3 righe cambiate (`p/copia-diff.txt`; uscite in `p/copia.txt`). Risultati:
- si fermano tr0 … tr7 (8 su 8), `rn300`, `rn180`, `reset_lungo` e `reset_ni`;
- `tm.v` passa, ma solo per il seme: la corsa con il primo quarto ora ha il seme 9 invece di 8. Su 200 semi il modello
  dà il 100% per `rn300`;
- non si fermano per sbaglio `sync3`, `fsm_ni`, `r3n` e PicoRV32 (rc 0, 5 corse, 112 s per `genera.py`, contro le 3
  corse di oggi).

Il resoconto della copia dice ancora "reset rari fino al ciclo 500, poi mai": il testo va cambiato insieme al codice.
Un'altra strada possibile, che non ho provato: tenere una corsa sola per verso, con il 2% nella prima metà e niente
reset nella seconda.

### B1 (BASSO). La correzione delle combinazioni con 4 reset non ha una prova nel repository

`grep -n 'r4\|4 reset' lab/rtl-fpga/g1-g2/prova_vecchio.sh` non trova niente. La correzione di `confronto_casuale.py`
r. 177-183 (tutte le 16 combinazioni con 4 reset; con di più, tutti uguali e uno diverso) l'ho provata solo io, con
`r4.v` (rc 1, seme 22, sopra). Se un giro futuro la rompe, `rifai_g12.sh` dà lo stesso 8 su 8. Oggi non cambia nessun
numero né il comportamento. Come si sistema: mettere `r4.v` (tre reset attivi bassi e uno alto) fra i chip di
`prova_vecchio.sh`, come `reset_axi.v`.

## 3. Le correzioni fermano chip normali?

No. `p/normali-nuovo.txt` (codice `44ebef1d`):
- rc 0, nessuna fermata per sbaglio: `it`, `mm`, `un`, `sm`, `op`, `nu`, `ud`, `sub` (senza reset) e `r3n` (3 reset),
  `me` (`rst`), `sync3` (`rst_n`), `fsm_ni` (`rst_ni`);
- PicoRV32 nella corsa da zero `g13r1`;
- `dl`, `lt` e `ng` si fermano nel convertitore, con il suo messaggio (`llhd.prb`, J2; clock generato): non è il
  guscio, ed era così anche prima;
- `fb.v` e `r4s.v` hanno un guasto messo apposta, e si fermano come devono.

Il tempo per chip resta di circa 20-45 s (`r4.v`, 17 corse: 38 s).

## 4. I numeri di `RISULTATI.md` tornano?

Sì.
- `risultati/risultato-rifai.txt` è identico a `/home/claude/agw/g13r1/risultato.txt` (`diff`: nessuna differenza).
- 228 + 237 + 68 + 111 + 55 + 50 + 410 + 579 = 1.738 s. `risultato.txt` è delle 03:54:00, quindi la corsa è partita
  alle 03:25: torna con "03:25-03:54 UTC".
- `reset_lungo`: rc 1, "reset attivi bassi", seme 9, ciclo 762. È nel file e torna con il mio modello.
- PicoRV32 in `g13r1/pico/gen/guscio_picorv32.txt`: 39% e 9 nomi, 22% e 72 nomi, 39% e 15 nomi con `cpuregs`. In
  `g12r15`: 41% e 11 nomi, senza `cpuregs`. Tornano.
- Ore: 897 + 40 = 937 min. 937 / 660 = 142%. 937 min sono 15 h 37 min ("circa 15 h 35 min"). La somma delle voci fra
  parentesi fa 937.
- Tabella dei giri, riga 13: gstack 0/0/0/2, esterno 0/1/0/0. Torna con `25-` e `26-`.

## 5. Specialisti (fatti da me, senza agenti separati) ed edge-case audit

- **security, data-migration, api-contract, design**: niente. Nessun ingresso da fuori nuovo, nessun dato salvato,
  nessuna opzione nuova. `--cicli-confronto` resta come prima.
- **state-machines / testing**: A1 e B1.
- **performance**: con 4 reset le corse sono 17 (prima 9). `r4.v` ci mette 38 s. Su un chip grande sono circa 17 corse
  da 2000 cicli: va bene, e non è un errore.
- **maintainability / simplification**: niente di serio. Il commento delle r. 38-41 e la docstring di `confronta` ora
  dicono il codice.
- **cross-cutting**: `BancoCasuale` si usa solo in `confronto_casuale.py` (r. 190). Il `BancoCasuale` di
  `n5-clock/fnxir2/banco2.py` è un'altra classe. `fine_rari=0` di serie non tocca la corsa "a caso" (`attivo` vuoto).
- **Edge-case, non contati (nessun numero cambia):**
  - Con `--cicli-confronto` sotto 12, `fine_rari` è sotto 3. La docstring di `BancoCasuale` ("fuori almeno per gli
    ultimi 3/4") è falsa: con 4 cicli il chip è in reset 3 cicli su 4.
  - Il "264 cicli" di `RISULTATI.md` r. 204 vale per il chip del revisore esterno, non per tutti: in PicoRV32, seme 8,
    il tratto più lungo era 345.
  - Gli ingressi `burst`/`first`, presi per reset, dopo il ciclo 500 restano fissi. `fb.v` si ferma lo stesso.

## Confermati, corretti, aperti

- Confermati: ALTO esterno del giro 13 (`rn300`, `tm`, `rn180`) e B1/B2 gstack del giro 13.
- Corretti: tutti e tre. Con il codice di oggi i loro chip si fermano e i commenti dicono il codice.
- Aperti: A1 (ALTO), cioè le ripartenze dal reset scese da circa 46 a circa 10, e B1 (BASSO), la prova delle 4
  combinazioni che manca nel repository.
