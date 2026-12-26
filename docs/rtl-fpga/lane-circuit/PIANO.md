# Il circuito della corsia (lavoro C7): piano (26/12/2026)

**Sì di Mirco:** 26/12/2026, 08:25 (chat del progetto: "Si" alla domanda "B può partire subito… La faccio partire?"). Copre il circuito e le prove, 0 €. **Non copre** la sintesi a pagamento, che resta una domanda a parte.
**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
Contratto: `../corsia-v4/CORSIA-v4.md` (`isa` = 5). Qui non si cambia. Le scelte sono "decise da Claude, da rivedere".

## 1. Che cosa deve esserci alla fine
Una macchina `fnx4_macchina` con un parametro in più, `LANE`. Con `LANE` = 0 il circuito è quello di oggi. Con `LANE` = 1 esegue i programmi che il compilatore scrive già per lr10 (`../multi-fpga/RISULTATI.md`), con gli stessi valori e gli stessi cicli dell'interprete.

## 2. Che cosa c'è già
| Pezzo | Dove | Si usa |
| --- | --- | --- |
| percorso dei dati della corsia, 8 posti; da solo regge 250 MHz (MISURATO con Vivado: margine 0,399 ns su 4) | `corsia-calendario/registri/corsia.v` | copia, con tre aggiunte (§3.1) |
| core, passo, raccolta, consegna, porta dell'host | `core-v4/rtl/` | piccole aggiunte dietro `LANE` |
| nodo della rete | `fase3/rtl/fnx_nodo.sv` | com'è |
| interprete, 13 controlli, programmi a caso | `corsia-v4/` | com'è: è il giudice |
| caricatore: `Limiti` conta già la corsia come un core in più nella raccolta | `corsia-v4/modello_v5.py`, `core-v4/modello/carica4.py` | esteso da fuori |
| banco Verilator con più FPGA, trasporto a caso, confronto a ogni ciclo | `core-v4/banco/` | esteso |
| compilatore vero, con la corsia, per 8 FPGA | `multi-fpga/` | com'è: scrive i programmi delle prove |

## 3. Il circuito
File nuovi in `lab/rtl-fpga/lane-circuit/rtl/`.

### 3.1 `fnx5_lane.sv`: la corsia
- **8 posti**, ognuno con la sua URAM da 4.096 parole di 72 bit, una coda di 4 parole e la parola in testa: lo stesso schema del core (periodi attaccati, pausa che ferma solo la testa).
- **Percorso dei dati** da `corsia.v`, con: le maschere dei campi già pronte nel registro della testa (oggi si calcolano nel ciclo della lettura: è logica in meno sul percorso lento); la lettura dell'host; `SEND` e `XSEND` separati. A motore fermo le maschere delle 8 teste sono spente: se no l'indirizzo dell'host si mescola con quello della prima istruzione, che è già in testa.
- **Le 8 lunghezze di programma vanno a 0 con il reset.** Con lunghezza 0 la corsia non fa niente.
- **Errori,** negli stessi bit di oggi: programma vuoto o più lungo del periodo (4), coda degli `XSEND` piena (5) o letta vuota (6), due `SEND` sulla stessa porta della corsia o due `XSEND` nello stesso ciclo (3).
- **`XSEND`:** al più uno per ciclo fra gli 8 posti (K12). Va in una coda come quella di un core. Entra alla fine del ciclo s + Lf, che non è mai dopo s + L − 1: per la raccolta è un core in più, il numero NX · NY.

### 3.2 `fnx5_crossing.sv`: i due incroci
| Verso | Tempo del contratto | Registri |
| --- | --- | --- |
| core → corsia | si legge da t + L + Sc + 1 | il `SEND` esce dal core al ciclo t + L; Sc registri fino alla porta d'arrivo |
| corsia → core | si legge da t + Lf + Sc + 1 | Sc registri dall'ultimo stadio della corsia al core |

- Con Sc = 4: verso la corsia (1) chi manda nel gruppo di 4 core, (2) scelta nel gruppo, (3) e (4) unione dei gruppi. Verso i core (1) uscita con colonna e riga già divise, (2) una copia per riga, (3) ogni core vede se è per lui e da che posto, (4) scelta fra gli 8 posti.
- **Sc può essere solo ≥ 4.** Più di 4 aggiunge registri. È la riserva se i fili sono lunghi.
- Nessun registro della corsia arriva direttamente a tutti i core, e nessuno dipende da tutti (la regola di `core-v4-shell/stima_yosys.py`, `larghi`).

### 3.3 Cambi nei file di oggi, spenti con `LANE` = 0
- `fnx4_core.sv`: il registro d'arrivo di un `SEND` diventa di 11 bit; un `SEND` verso NX · NY esce su un filo suo e non entra nella rete.
- `fnx4_macchina.sv`: la corsia, i due incroci, la raccolta con un core in più, l'arrivo del core che unisce rete e corsia (uno scontro accende l'errore 3 di oggi), il registro 21 con Lf, Sc e Pc, gli indirizzi dell'host per il core NX · NY.
- `fnx4_passo.sv` **non cambia**: la macchina gli dà come `HMAX` la pausa minima di `CORSIA-v4.md` §6, che non è mai più corta di hmax. Lo scolo si allunga da solo. Altri strumenti cercano righe esatte di quel file. La pausa è la stessa su tutte le FPGA costruite con la corsia, anche se il programma di una non la usa: il contratto dà un minimo, i valori non cambiano, e a 5 stadi su lr10 è uguale a quella di oggi (33 cicli).
- Per la CL: `fnx4_per_cl.sv`, `fnx4_cl.sv` (attraverso `fai_ponte.py`), `fnx_cl_f2.sv`, `fnx4_sizes.vh`, `sorgenti.txt`; gli elenchi di file della sintesi li riscrive `aws/fai_aws.py`.
- La macchina rifiuta di costruirsi con Sc < 4, `HR` = 0 o più di 2.047 core quando c'è la corsia.
- **La risposta dell'host resta al ciclo di oggi** (il ponte conta 7 cicli e basta): la corsia usa i registri di andata e ritorno che per i core sono di viaggio. Quindi `LANE` = 1 vuole `HR` = 1.

**Un cambio che c'è anche con `LANE` = 0, apposta:** in `fnx4_raccolta.sv` i contatori `ta`, `rel` e `kw` stanno a zero quando i passi della raccolta sono zero. È la correzione che `../core-v4/PROGETTO-core-v4.md` §5 chiedeva "con il prossimo cambio del core". Con almeno un passo non cambia niente.

**Cambiati anche** il banco e il modello (`core-v4/banco/`, `core-v4/modello/motore4.cpp`), `core-v4/prove4.py` (la prova di quella correzione) e `cl-v4-exchange/bench/core_alone.py`.

### 3.4 Caricatore
`loader5.py` estende `Limiti`: le scritture della corsia (§8 del contratto), il registro 21, il limite prudente dello scambio con la pausa minima nuova. `carica4.py` non cambia.
**Se il circuito ha la corsia, le 8 lunghezze si scrivono sempre,** anche per un programma `isa` = 4 e per una FPGA senza corsia: se no resterebbe attivo il programma di prima e scriverebbe nei core senza nessun errore. Chi carica con il solo `carica4.py` deve prima dare un reset.

## 4. Regole scritte prima di misurare
**Clock (Yosys, STIMATO; il clock vero lo dice solo la sintesi).** Metro: il core v4 a 5 stadi, nella stessa corsa, con i tre valori di filo di `tempi_yosys.py`.
1. Ogni pezzo nuovo (posti, percorso dei dati, incroci, core con l'arrivo unito) ha il percorso più lungo **non più lento del core**: passa.
   Vale con tutti e tre i valori di filo. Il metro stesso è sopra i 4 ns con Yosys: passare vuol dire "non peggiora il core", **non** "fa 250 MHz".
2. Fino al 5% più lento: si aggiunge un registro e si rimisura. Sc = 5 è libero; uno stadio prima della testa vuole anche `NPREP` = 5 e due parole di credito in volo.
3. Più del 5% anche dopo il rimedio: **ci si ferma e si dice a Mirco**, con i numeri.
4. `corsia.v` com'era, nella stessa corsa: è il confronto con l'unico pezzo che Vivado ha già misurato.

**Spazio (Yosys, STIMATO).** 306 core, corsia e incroci: LUT, Block RAM e URAM al più al 90% di quelle libere. Sopra: si contano i core che ci stanno e si rifanno i cicli di lr10 con quelli (0 €).

**Cicli.** Ogni effetto arriva al ciclo che dice l'interprete, contato dall'emissione. Senza lavoro in ritardo non ci sono pause. Un programma senza corsia ci mette gli stessi cicli sul circuito con e senza corsia, quando la pausa minima è la stessa (L = 5). Se il contratto non si può rispettare, prima si misura quanto costa cambiarlo su lr10.

## 5. Prove
| # | Prova | Passa se |
| --- | --- | --- |
| T0 | `LANE` = 0 | la rete di Yosys di macchina e CL è la stessa di prima; passano `prove4.py`, `guasti4.py`, le prove di `cl-v4-exchange` (con le impronte rifatte) e quelle dello scambio di `f2-exchange-prep`, comprese quelle del ramo `claude/project-thread-4odp16` |
| T1 | programmi a caso con la corsia (`genera_v5.py`), 1-3 FPGA, più forme (NX, NY, L, Lf, Sc da 4 in su), trasporto a caso, pause | ogni scrittura di core e corsia, ogni arrivo e ogni lotto uguali al modello, al ciclo giusto; stato finale uguale |
| T2 | programmi fitti: 8 posti e 8 porte pieni, un `XSEND` a ogni ciclo, letture al primo ciclo utile, inoltro | come T1 |
| T3 | programmi del **compilatore vero** (`multi-fpga`, corsia e scadenze), 1-8 FPGA | come T1, e **zero pause** quando lo scambio dura quanto detto |
| T4 | host: caricamento, letture di registri, programma e tabella, deposito, fotografia, reset a metà, registro 21, **un programma con la corsia e poi uno senza, con e senza reset, e FPGA miste,** programma per misure diverse rifiutato | come il contratto |
| T5 | la CL intera con il ponte | un programma con la corsia caricato e letto dal ponte |
| T6 | un guasto alla volta nell'RTL nuovo, almeno uno per ogni regola del §3 e per ogni errore | tutti visti, tranne quelli dichiarati prima senza effetto (lo scolo: ogni effetto arriva già entro il periodo) |
| T7 | una FPGA di lr10 vera, 306 core e corsia, in Verilator; le altre 7 le fa il modello | uguale al modello. **Solo se sta in memoria (sotto 12,9 GB) e in tempo**: se no si dice e si usa Rocket |

Il modello C++ del banco si confronta prima con l'interprete Python su programmi a caso: se sbagliassero insieme circuito e modello, lo vedrebbe l'interprete.

## 6. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| gli incroci costano troppe LUT (circa 40.000 prima di scriverli; 55.000 contate dopo con Yosys, STIMATO) | scelta con codice e azzeramento nel registro, invece di una somma di tutti; poi incroci su misura: solo i core che mandano davvero |
| fili lunghi fra corsia e core lontani: Yosys non li vede | Sc più grande, già permesso dal contratto; quanto costa in cicli su lr10 si misura gratis |
| il lavoro sulle istruzioni più ricche tocca gli stessi file | l'ho detto al coordinatore: modello e compilatore liberi, `fnx4_core.sv` e `fnx4_alu.sv` dopo |
| le Block RAM: 306 core sono esattamente al 90% (1.479 su 1.479,6, STIMATO) | la corsia non ne usa nessuna: solo URAM e LUT |
| chi porta il core verso 250 MHz lavora sugli stessi file, su una copia (`clock-250/`) | innesta dopo di me; gli dico quando ho finito |

## 6b. Revisione
Un revisore esterno sul piano (`gstack/01b`): 0 critici, 1 alto, 6 medi, 6 bassi. Tempi del §3 rifatti da lui dal Verilog: giusti. Tutto corretto qui.
Un secondo revisore esterno sul circuito (`gstack/02b`): 0 critici, 0 alti, 1 medio, 3 bassi, tutti nelle prove o nei documenti. Corretti; ogni guasto nuovo è visto.

## 7. Ordine
1. Circuito e modello del banco. 2. Yosys subito, **prima** delle prove lunghe: se il clock non passa ci si ferma lì. 3. T0-T6, poi T7. 4. Revisore esterno nuovo dopo il circuito e dopo i risultati.
