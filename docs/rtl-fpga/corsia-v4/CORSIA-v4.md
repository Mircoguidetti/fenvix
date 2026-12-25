# Contratto della corsia per il core v4, versione 5.0 (`isa` = 5), 23/12/2026

La **corsia** è un core speciale, al più uno per FPGA: 8 istruzioni per ciclo, risultato pronto dopo 4 cicli invece di 14. Ci vanno le istruzioni che si aspettano una con l'altra.
Questo testo dice solo che cosa si aggiunge o cambia rispetto a `../isa-v4/ISA-v4.md` (e, per quella via, a `../contratti/ISA.md`, qui "v2"). **Tutto quello che non è scritto qui resta com'è là.**
Un programma senza corsia resta `isa` = 4 e non cambia.

- Tabella delle istruzioni, fonte unica della codifica: `corsia-v4.csv`. Lettore, codifica e controlli di riferimento: `prova/corsia_isa.py`. Prove: `prova/prove.py`.
- Passo C1 di `../PIANO-v4.md`. Piano e scelte: `PIANO.md`. **Stato: C1 chiuso, C3 chiuso** (`interprete/RISULTATI.md`; C2 aspetta che si chiuda la prima parte del compilatore v4: è sul ramo dal 23/12, ancora in revisione). Lo usano C2 (compilatore), C3 (interprete) e C7 (circuito).
- Quando il thread del core v4 chiude, questo testo si unisce a `ISA-v4.md`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO** (`prova/risultati.txt`, Verilator 5.054):
  - la codifica va e torna, i campi non si toccano, ogni bit fuori posto è un errore;
  - le parole da 72 bit entrano in `corsia.v`, il circuito che da solo regge 250 MHz (Vivado, `../corsia-calendario/registri/RISULTATI.md` §5), **solo con fili**: 20 programmi a caso, stesse scritture e stessi
    invii del modello, con ciclo, core e registro di arrivo; arrivi su tutte le 8 porte con `SEND` scritti nell'ISA v4;
  - la pausa minima del §6 è quella giusta: con quella nessuno scontro, con un ciclo in meno sì, su 5 tori e in due modi;
  - un riporto spezzato fra corsia e core viene rifiutato, anche se passa da un'altra istruzione;
  - ognuno dei 13 controlli del §9 prende i suoi guasti (87 in tutto). Abbiamo tolto o sbagliato una regola alla volta nei controlli: 73 cambi provati, tutti visti.
- **MISURATO sui due calendari di lr10 salvati** (FPGA 5 e 6, 315 core, seme 1; sono quelli della ricerca vecchia, VCPL 2.027 e 2.541, non quelli finali, 1.578 e 2.194): nella corsia i valori da fuori sono al più 109
  e 27 (contando insieme le costanti), le parole di stato 160 e 223, il programma del posto più lungo 1.751 e 2.181 parole su 4.096
  (`prova/conta_salvati.py`; i calendari stanno nei file del progetto, `corsia-lr10/salvati/`).
- **NON verificato:** un programma vero con la corsia (C2, C3, C5a); il collegamento fra corsia e core normali, che nel Verilog non c'è ancora: i ritardi t + 19 e t + 9 del §5 sono una regola, non una misura (C7); quanto costa sul VCPL far entrare i valori da fuori passando da un core normale (§5, lo misura C5b); la frequenza con incroci e core normali insieme (C7 e
  sintesi); la lettura dei registri della corsia da parte dell'host, che nel Verilog non c'è (§8).

## 1. Macchina

| Nome | Cosa | Valore |
| --- | --- | --- |
| numero | la corsia è il "core" NX · NY della sua FPGA, il primo numero libero. Quindi NX · NY ≤ 2.047 | lr10: 324 |
| posti | programmi che emettono insieme, uno per posto | 8 (0-7) |
| Lf | latenza della corsia: un'istruzione emessa a t ha effetto a t + Lf | 4 (almeno 2, meno di L) |
| Sc | salto: cicli sul collegamento diretto fra la corsia e un core normale, uguale per tutti e nei due versi | 4 (almeno 1) |
| registri | 4.096, ognuno con valore da 16 bit e riporto da 1 bit | 16 banchi da 256 |
| Pc | parole di programma per posto | 4.096 (una URAM da 72 bit per posto) |
| tabella | 32 funzioni per la `LUT`, una tabella sola per gli 8 posti | |

- **V = 1.** Un programma con la corsia ha `voli` = 1, `Rnd` = 0 e `Rd` = 0 in **ogni** core, anche normale. Le zone doppie girano il bit basso di un registro guardando chi manda: un `SEND` verso la corsia finirebbe un Vcycle
  su due nel registro accanto (MISURATO dal revisore sul core v4, `gstack/02`). Cosa servirebbe per V = 2: §10.
- Nella corsia non ci sono memoria locale né cassetta.

## 2. Registri e banchi

| Registri | Banchi | Chi li scrive durante il Vcycle |
| --- | --- | --- |
| 0-2.047 | 0-7, **arrivi** | solo la porta d'arrivo con lo stesso numero (i `SEND` dei core normali) |
| 2.048-4.095 | 8-15, **posti** | solo il posto s, nel banco 8 + s |

Registro = banco · 256 + posizione. L'host, a motore fermo, scrive dappertutto. Costanti e stato iniziale possono stare in ogni banco; uno stato scritto nella corsia sta nel banco del posto che lo scrive, la copia di uno stato
scritto altrove in un banco degli arrivi.

**Regola delle letture.** Ogni banco ha 4 copie, una per campo. In un ciclo, per ogni banco e ogni campo (a, b, c, d), tutti i posti che leggono un registro lì devono leggere **lo stesso registro**. Lo stesso registro letto da più
posti va bene; due campi diversi possono leggere due registri diversi dello stesso banco. Contano solo i campi che per quella istruzione sono registri: una costante nel campo b non conta.
Se la regola è violata il circuito legge un registro sbagliato **senza accorgersene**: la controlla il caricatore (K5).

## 3. Esecuzione
- Ogni posto ha il suo programma. Gli 8 partono insieme al ciclo 0 di ogni periodo, nello stesso ciclo dei core normali, e vanno in ordine senza salti. `NOP #n` ferma **solo il suo posto**, per n cicli. Finito il programma, il posto
  aspetta il periodo dopo.
- Un'istruzione emessa a t scrive a t + Lf: la leggono tutti i posti dal ciclo t + Lf in poi. Al ciclo t si legge ancora il valore vecchio, anche da un altro posto che emette nello stesso ciclo. Leggere o riscrivere un registro con
  una scrittura in volo è un errore, come in v2 §2.
- Ogni effetto arriva entro la fine del periodo: t + Lf ≤ VCPL; per un `SEND` della corsia t + Lf + Sc + 1 ≤ VCPL; per un `SEND` verso la corsia t + L + Sc + 1 ≤ VCPL.

**Istruzioni.** Quelle della v4 con lo stesso codice e lo stesso effetto, tranne `LLD`, `LST` e `XRCV`, che nella corsia non esistono. Restano nel core della memoria o della cassetta.

## 4. Codifica: 72 bit

| Bit | 71-67 | 66-55 | 54-43 | 42-31 | 30-19 | 18-7 | 6-2 | 1 | 0 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Campo | codice | `rd` | `a` | `b` | `c` | `d` | `f` | 0 | `u` = 0 |

- I registri sono da 12 bit. `LUT` è il codice 30, con `f` nel suo campo.
- Le costanti stanno nei campi che l'istruzione non usa come registri: `#k` in b (`FSHR`: in c), `#lo` in b, `#w` in c.
- `#v` di `SET` e `#n` di `NOP`: gli 8 bit alti nella parte bassa di a (50-43), gli 8 bassi nella parte bassa di b (38-31). È il posto dove li prende `corsia.v`.
- `SEND #core, #rd, a`: il core di arrivo in b, il registro di arrivo in `rd`.
- `XSEND #slot, a`: i 16 bit della casella in 42-27, cioè b e i 4 bit alti di c. Il circuito non la usa: la raccolta va per ordine.
- Ogni bit fuori dai campi vale 0, se no è un errore.

I campi sono nell'ordine degli ingressi di `corsia.v`, quindi fra la memoria di programma e il circuito non c'è logica. Una URAM è larga 72 bit: 64 non costerebbero meno memoria.

## 5. Valori fra la corsia e i core normali

| | Istruzione | Si può leggere dal ciclo | Con i valori di oggi |
| --- | --- | --- | --- |
| core normale → corsia | `SEND #(NX·NY), #rd, a` nel core normale (parola v4 da 64 bit), `#rd` 0-2.047 | t + L + Sc + 1 | t + 19 |
| corsia → core normale | `SEND #core, #rd, a` nella corsia, `#rd` nella parte della rete (1.792-2.047) | t + Lf + Sc + 1 | t + 9 |
| corsia → corsia | non serve e non si può: ogni posto legge tutti i banchi | t + Lf | t + 4 |

- Verso la corsia `#rd` dice tutto: i 3 bit alti la porta, gli 8 bassi la posizione nel banco. È un'eccezione a v2 §4, dove `#rd` sta sempre nella parte della rete.
- Questi messaggi **non passano dal toro**: hanno un collegamento diretto e non occupano i suoi fili.
- **Arrivi.** Ogni porta della corsia prende al più un messaggio per ciclo. Ogni core normale prende al più un messaggio per ciclo **in tutto**, contando insieme toro e corsia: la porta di scrittura è una.
- Un valore arrivato con un `SEND` ha riporto 0, nei due versi (v2 §4).
- **Valori da fuori della FPGA** (ingressi e stato di altre FPGA): entrano nella cassetta di un core normale, che fa `XRCV` e poi `SEND` alla corsia. Nella v2 l'host li scriveva direttamente nei registri della corsia fra un Vcycle e
  l'altro; nella v4 quel momento non c'è più. **Costo:** si leggono non prima del ciclo L + L + Sc + 1 = 33, invece che dal ciclo 0 dei calendari misurati finora. Il compilatore deve metterlo nel calendario, se no il guadagno di C5b è troppo buono.
- **Valori che escono dalla FPGA:** la corsia può fare `XSEND`, **al più uno per ciclo in tutti gli 8 posti**. La raccolta la vede come un core in più, il numero NX · NY, con la sua coda. Nelle regole dei lotti (`ISA-v4.md` §5.4,
  §5.5) un `XSEND` della corsia conta s + **L**, non s + Lf: la raccolta aspetta L cicli per tutti.

**Riporti.** Il riporto che un'istruzione legge (`c` di `ADDC` e `SUBB`, `a` di `GETC`) deve essere stato scritto **da un `ADD`, `ADDC`, `SUB` o `SUBB` dello stesso core, o della stessa corsia, nello stesso Vcycle**: conta l'ultima
scrittura di quel registro prima della lettura. Un `SEND` azzera il riporto, e così ogni altra istruzione. Quindi una catena di riporto sta **tutta** nella corsia o tutta in un core. La regola vale per ogni core di un programma con
`isa` = 5 o 105. Se chi legge guarda un registro di arrivo (sotto 2.048 nella corsia, da 1.792 in su in un core) l'errore si vede già dalla parola; negli altri casi si guarda chi ha scritto il registro.

## 6. Pausa
La corsia si ferma e riparte **nello stesso ciclo** dei core normali (`ISA-v4.md` §5.3). Con la corsia però la pausa minima si allunga:

**pausa ≥ max(1, hmax, L + hmax − Lf − Sc, Lf + Sc − L)**, con hmax = NX + NY − 2. Con L 14, Lf 4, Sc 4: **hmax + 6**. Con Sc 5: hmax + 5.

Perché: a un core normale arrivano messaggi con ritardi diversi, da Lf + Sc = 8 cicli (dalla corsia) a L + hmax (dal punto più lontano del toro). Uno lento partito prima della pausa e uno veloce partito dopo possono arrivare insieme. Si
evita se la pausa dura almeno la differenza fra i due ritardi. Alle porte della corsia il ritardo è uno solo, L + Sc, quindi lì non succede: è anche per questo che la corsia non manda a sé stessa.
Fermando il clock invece dell'emissione basta un ciclo, come in v4. Un buco fra due periodi è una pausa e segue la stessa regola: o non c'è, o dura almeno questi cicli.

## 7. File del programma
In `NOME.fnxp.json`, oltre a quello che c'è in v4:
- `isa` = 5, o 105 se il programma ha delle immagini (`ISA.md` §8.1: stesse chiavi, stesse regole); `Lf`, `Sc`, `Pc`; `corsia_sha256`, l'impronta del file qui sotto;
- `corsie`: al più una voce per FPGA, {`fpga`, `init` (registro, valore da 16 bit; riporto 0; un registro una volta sola), `tabella` (32 voci), `posti` (8 coppie [inizio, lunghezza], in parole)}. La corsia **non** compare in `core`.

Le parole stanno in `NOME.fnxc.bin`: 16 byte per parola, little-endian, i 56 bit alti a 0; una corsia dopo l'altra nell'ordine di `corsie`, posto 0-7, senza buchi. `NOME.fnxp.bin` non cambia.
Nella mappa dei nomi un posto nella corsia è [FPGA, NX · NY, registro 0-4.095]. Un'uscita può nascere nella corsia; una cassetta e una memoria no.

## 8. Host
A motore fermo l'host legge e scrive ogni registro della corsia, {riporto, valore}, come dice `ISA-v4.md` §6: serve per leggere lo stato, per il deposito e per la fotografia. Con la porta di oggi (`fnx4_macchina.sv`), numero di core NX · NY:

| Spazio | Posto | Cosa |
| --- | --- | --- |
| 0 | 0-4.095 | registro (bit 16 il riporto, 15-0 il valore) |
| 1 | — | niente: la corsia non ha memoria |
| 2 | posto · 8.192 + parola · 2 + metà | programma. Metà 0: bit 63-0; metà 1: bit 71-64. Si scrive prima la metà 0: la parola entra con la metà 1 |
| 3 | 0-31; 32-39 | tabella delle funzioni; lunghezza del programma dei posti 0-7 |

Le misure si leggono nel **registro 21 della macchina**, sola lettura, dopo i 18-20 di oggi: Lf nei bit 7-0, Sc 15-8, Pc 31-16. Vale 0 se il circuito non ha la corsia; il core di oggi lì rende già 0.

Il caricamento e il ripristino riempiono la corsia come gli altri core: registri a 0, poi `init`.

## 9. Controlli del caricatore
Con V = 1 e senza salti si fanno tutti sul programma, prima di partire. Un programma che ne viola uno si rifiuta. Restano validi tutti quelli della v4.

| | Controllo | § |
| --- | --- | --- |
| K1 | `isa` = 5 o 105, `voli` = 1, `Rnd` = 0, `Rd` = 0 in ogni core; NX · NY ≤ 2.047; 2 ≤ Lf < L, 1 ≤ Sc ≤ 255, Pc ≤ 4.096; 8 posti; le misure sono quelle del circuito costruito (registro 21) | 1, 8 |
| K2 | ogni parola si decodifica: codice permesso, costanti nel loro intervallo, bit fuori dai campi e `u` a 0 | 3, 4 |
| K3 | per posto: parole ≤ Pc, durata ≤ VCPL. Per core normale: come in v4 | 3 |
| K4 | il posto s scrive solo nel banco 8 + s | 2 |
| K5 | per ciclo, banco e campo: un registro solo | 2 |
| K6 | ogni effetto arriva entro VCPL, con la latenza di chi lo fa | 3 |
| K7 | `SEND`: verso la corsia, la FPGA ne ha una e `#rd` < 2.048, mai dalla corsia; verso un core normale, il core c'è e `#rd` è nella parte della rete | 5 |
| K8 | un arrivo per ciclo per ogni porta della corsia, uno per ogni core normale contando toro e corsia insieme | 5 |
| K9 | nessuna lettura e nessuna seconda scrittura di un registro con una scrittura in volo | 3 |
| K10 | l'ultima scrittura del registro di un riporto è `ADD`, `ADDC`, `SUB` o `SUBB`, nello stesso core o corsia e nello stesso Vcycle | 5 |
| K11 | nessuno scrive una costante | v4 §2.5 |
| K12 | al più un `XSEND` per ciclo nella corsia; ogni casella scritta una volta sola nella FPGA | 5 |
| K13 | il file: impronta giusta; al più una corsia per FPGA; `init` senza doppioni; 32 voci di tabella; programmi uno dopo l'altro, senza buchi né parole di nessuno; 56 bit alti a 0; tutti numeri interi | 7 |

`prova/corsia_isa.py` fa K1-K12 su una FPGA (`controlla`, `controlla_circuito`) e K13 (`leggi_corsie`). Non fa quelli già scritti per la v4: fili del toro, stato, lotti, scadenze, temporanei, parole di programma dei core normali e parte
della rete scritta solo dai messaggi. Quelli li fanno `modello_v4.py` e `carica4.py`, e C3 li unisce.

## 10. Cosa cambia per chi viene dopo

| Chi | Cosa deve sapere |
| --- | --- |
| **C2, compilatore** | `Rd` e `Rnd` a 0; catene di riporto intere (`con_catene`); valori da fuori con `XRCV` e `SEND` (33 cicli), non più fissi nei registri della corsia; un `XSEND` per ciclo. Il resto il calendario lo fa già (`calendario_vincolato.py`): posti, porte, banchi, un registro per campo |
| **C3, interprete** | i 13 controlli, con i loro guasti; pausa minima del §6 al posto di hmax, che oggi sta in `modello_v4.py` (quella di `banco4.cpp` passa a C7); mappa dei nomi con registri fino a 4.095 nella corsia |
| **C7, circuito** | (a) `inj_rd` porta 8 bit: verso la corsia ne servono 11; (b) un messaggio per il core NX · NY va deviato **prima** di `fnx_nodo`, se no gira nel toro e non arriva; (c) l'arrivo dalla corsia si unisce a quello del toro sulla stessa porta; (d) pausa minima e scolo in `fnx4_passo.sv` (`PAUSA`, `NSCOLO`), pausa minima in `banco4.cpp` (oggi accetta da max(1, hmax) in su) e il conto di X in `carica4.py`; (e) la raccolta con un core in più: i lotti contano s + L, ma nella coda il valore entra già a s + Lf, e il conto del riempimento in `carica4.py` deve usare quello; (f) la lettura dell'host, che in `corsia.v` non c'è; (g) il registro di arrivo di un `SEND` esce già, su `wa`: è anche quello che distingue un `SEND` (`wa` bit 10-8 = 7) da un `XSEND` (`wa` = 0), che escono dallo stesso `sv`; (h) il registro 21 con le misure |

**V = 2, se un giorno serve:** `u` ha già il suo bit, e nella corsia ce l'ha anche `LUT`. Mancano le zone doppie nei banchi e la parità del periodo nella corsia. È una versione nuova.

**Se si sceglie la strada B** (core di oggi, ISA v2): restano i §2, 3 e 4, i ritardi, gli arrivi e i riporti. Cadono la pausa, `XRCV` e la parte di `XSEND`: lì l'host scrive i valori da fuori fra un Vcycle e l'altro.

## 11. Revisione
Vedi `PIANO.md`, "Revisioni".
