# Contratto ISA del motore, versione 2 (19/12/2026; versione 1 del 16/12/2026, dopo la plan-eng-review: rapporto `fase2/gstack/02-plan-eng-review-isa.md`)

Cambi dalla versione 1: §9 in fondo (v2 del 19/12: banco dei registri diviso).

- Padrone: thread della fase 2 (PROGETTO-fase2, T1). La versione 1 è rimasta aperta finché nessun altro la usava
  (chiusa il 19/12 con la versione 2, §9): fino a quel momento si correggeva sul posto (nessun file `.fnxp` esiste fuori dalle prove: controllato con `git ls-files`).
  Dal primo utilizzatore (fase 3: core vero su FPGA) ogni cambio alza la versione (`isa` nel JSON del programma) e
  il padrone avvisa i thread che la usano. *Deciso da Claude, da revisionare* (review del modello, giro 3).
- Tabella unica delle istruzioni: `contratti/isa.csv`. Questo testo, l'assemblatore del compilatore e il decodificatore
  dei modelli (Python di riferimento e C++) si fanno da quella tabella.
- Codice di riferimento: `lab/rtl-fpga/fase2/motore/isa.py` (lettura della tabella, codifica e decodifica) e
  `lab/rtl-fpga/fase2/motore/modello_rif.py` (modello Python di riferimento, ciclo del core per ciclo del core).

## Cosa ha verificato / cosa NON ha verificato
- Verificato con prove del codice (MISURATO, 16/12, `lab/rtl-fpga/fase2/motore/test/`): codifica e decodifica di ogni
  istruzione, campi e intervalli, tabelle rotte (`test_isa.py`, 7 prove); semantica di ogni istruzione contro formule
  scritte nelle prove, catene a 64 bit, tempi, rete, memoria, scambio, ingressi, mappa dei nomi e le regole
  strette del modello di riferimento che hanno un guasto in `test_guasti.py` (`test_modello.py`, 27 prove); 67 guasti messi apposta nel modello, tutti presi
  (`test_guasti.py`). Velocità del modello Python: circa 578.000 istruzioni al secondo (`ADD`) e 305.000 (`LUT`) su
  32 core × 1.000 istruzioni (MISURATO, programma in `/tmp`, non salvato: solo un ordine di grandezza).
- RIPORTATO (Manticore, arXiv 2301.09413, letto il 16/12): parola di 16 bit con riporto, 2.048 registri, pipeline di
  14 stadi senza blocchi, 32 funzioni a 4 ingressi da tabella, 4.096 istruzioni per core, rete a toro 2D, modello
  BSP statico (PROGETTO-fase2, sezione in cima). Anche Manticore ha istruzioni da 64 bit (memoria
  delle istruzioni 4096 × 64 in URAM, RIPORTATO); la codifica dei campi è nostra (§7). Le differenze da Manticore sono scritte in ogni punto.
- MISURATO (conteggio con `awk` delle righe di FNX-IR, 16/12): nei chip delle prove non ci sono divisioni
  (`divu`/`divs`/`modu`/`mods`); spostamenti di quantità variabile 165 (Rocket piccolo), 253 (grande), 2 (PicoRV32);
  operazioni più larghe di 64 bit 68 e 336 nei due Rocket. Rocket piccolo ha 14.252 operazioni: con P = 4.096
  istruzioni per core non sta in 1 core; il numero di core minimo lo dà il compilatore (le prove piccole della fase 1
  usano k = 1, 2, 4, 8, i Rocket il k che serve).
- MISURATO per la versione 2 (19/12, `n4-memoria/BANCO-DIVISO.md`): nei programmi della fase 2 (64 core a k 256 e
  Gemmini 16×16 a k 80) al più 1.187 valori della pipeline e 133 della rete vivi insieme in un core; con Rn = 1.024
  (metà) 3 core di Gemmini su 80 hanno più valori vivi della pipeline che registri. Che con Rn = 256 tutti i core
  stiano è STIMATO dai valori vivi; lo hanno confermato i revisori del 19/12 con un'allocazione vera
  (RIPORTATO dai loro rapporti in `n4-memoria/gstack/`: riallocazione e modello di riferimento, stesse uscite). Banco con Rn = 256: 4 RAMB36 e la parte della rete in LUTRAM (Yosys 0.72,
  UltraScale+).
- NON verificato: che questo core stia nella VU47P alle frequenze del piano (lo misura la fase 3).

## 1. Macchina

- **Macchina** = F FPGA (parametro, 1-8). **FPGA** = NX × NY core su un toro 2D (parametri). **Core** = registri,
  memoria locale, tabella delle funzioni, programma.
- **Registri:** R = 2.048 (parametro) per core, ognuno con un valore di 16 bit `V[r]` e un riporto di 1 bit `C[r]`.
  Divisi in due parti (v2): **parte della pipeline** = registri 0 ... R − Rn − 1, **parte della rete** = registri
  R − Rn ... R − 1, con Rn = 256 (parametro, potenza di 2, 1 ≤ Rn ≤ R / 2). Durante il Vcycle la pipeline scrive solo
  la sua parte e la rete solo la sua (§2 punto 5, §4); tutte e due si leggono sempre.
- **Memoria locale:** W parole di 16 bit (parametro; 16.384 parole = 1 URAM da 32 KiB; v1: 1 o 2 URAM).
- **Tabella delle funzioni:** 32 voci di 16 bit (tabelle di verità a 4 ingressi), scritte al caricamento.
- **Programma:** al più P = 4.096 istruzioni da 64 bit (parametro).
- R, Rn, W, P, L, NX, NY, F sono parametri del modello e del compilatore, ma la codifica (§7) mette dei tetti: R ≤ 2.048
  (registri da 11 bit), W ≤ 32.768 parole (`#base` da 15 bit), core per FPGA ≤ 2.048 (`#core` da 11 bit). Passare
  questi tetti vuol dire una nuova versione dell'ISA, non solo un parametro. P, L e Rn non hanno campi nell'istruzione.
- **Latenza** L (parametro, la stessa per tutte le istruzioni, come Manticore; default 14): un'istruzione emessa al
  ciclo del core t ha effetto (registro, memoria, invio) al ciclo t + L.

## 2. Esecuzione (un ciclo RTL = un "Vcycle")

1. **Caricamento (una volta):** registri `V`, `C` = 0; poi i valori iniziali del programma (costanti e stato
   iniziale dei registri RTL); tabella delle funzioni; memoria locale a 0,
   tranne le parole delle immagini (§8.1).
2. **Ogni Vcycle** dura VCPL cicli del core (cicli 0 ... VCPL − 1; numero scritto nel programma, uguale per tutta
   la macchina). Ogni core esegue il suo programma dall'inizio, in ordine, senza salti: la prima istruzione è emessa
   al ciclo 0 e ogni istruzione è emessa al ciclo dopo la fine della precedente (`NOP #n` dura n cicli, tutte le
   altre 1). La durata totale del programma deve essere ≤ VCPL.
3. **Effetti:** un'istruzione emessa al ciclo t scrive il suo registro (o la memoria, o la casella di `XSEND`) al ciclo
   t + L; il nuovo valore è letto dalle istruzioni emesse dal ciclo t + L in poi. Un invio arriva più tardi (§4).
   Tutti gli effetti di un Vcycle devono arrivare entro il ciclo VCPL compreso (cioè t + L ≤ VCPL per le scritture,
   t + L + h + 1 ≤ VCPL per gli invii, §4): al Vcycle dopo non resta niente in volo.
4. **Fra due Vcycle** (nell'ordine): l'host consegna i valori degli `XSEND` (§5); poi scrive gli ingressi del chip
   del ciclo dopo nei registri indicati dalla mappa degli ingressi (§6); poi parte il Vcycle dopo dal ciclo 0.
5. **Regole strette** (il modello di riferimento si ferma con un errore, mai un risultato sbagliato in silenzio; dopo
   un errore lo stato è a metà e la macchina non riparte):
   - leggere un registro che ha una scrittura in volo è un errore: per un'istruzione emessa al ciclo t i cicli in volo
     sono t + 1 ... t + L − 1 (al ciclo t l'istruzione stessa legge ancora il valore vecchio); per un invio vanno
     dal ciclo dopo l'emissione del `SEND` all'arrivo compreso (§4; al ciclo di emissione nessun core vede l'invio,
     come per la pipeline). La v1 del compilatore non usa mai il valore vecchio di un
     registro mentre il nuovo è in viaggio;
   - un registro ha al più un effetto in volo alla volta: emettere un'istruzione (o un `SEND` da qualsiasi core) che
     scrive un registro mentre un altro effetto sullo stesso registro è ancora in volo è un errore. Così non serve una
     regola su quale valore vince (rilievo del revisore esterno, giro 1);
   - `LLD` di un indirizzo con un `LST` in volo (emesso a t, letto a t + 1 ... t + L − 1) è un errore. Il compilatore,
     che non conosce gli indirizzi prima della corsa, non emette `LLD` di una memoria RTL in quella finestra di un
     `LST` della stessa memoria;
   - indirizzo di memoria locale ≥ W, registro ≥ R, voce di tabella ≥ 32, core inesistente: errore (le letture FNX-IR
     fuori misura danno 0: il compilatore riporta l'indirizzo nella memoria prima di `LLD` e sceglie 0 con `MUX`);
   - una costante fuori dal suo intervallo (`#k` > 15, `#lo + #w` > 16, `#w` = 0, `#n` = 0) è un errore
     dell'assemblatore e del decodificatore;
   - un programma più lungo di VCPL o di P: errore;
   - (v2) un'istruzione che scrive `rd` (tutte tranne `SEND`, `XSEND`, `LST`, `NOP`) con rd ≥ R − Rn, o un `SEND` con
     `#rd` < R − Rn: errore. L'host invece scrive fra due Vcycle (valori iniziali, ingressi, scambi) in una parte
     qualsiasi.

## 3. Istruzioni (tabella completa in `isa.csv`)

Notazione: `a`, `b`, `c`, `d` registri sorgente, `rd` registro destinazione, `#k` costante nell'istruzione.
Ogni istruzione che scrive `rd` scrive anche `C[rd]`: il riporto delle somme e il prestito delle sottrazioni, 0 per
tutte le altre.

| Gruppo | Istruzioni | Effetto |
|---|---|---|
| costante | `SET rd, #v` | V[rd] = v (16 bit) |
| somme | `ADD rd, a, b`; `ADDC rd, a, b, c` | V[rd] = (a + b [+ C[c]]) mod 2^16; C[rd] = riporto |
| sottrazioni | `SUB rd, a, b`; `SUBB rd, a, b, c` | V[rd] = (a − b [− C[c]]) mod 2^16; C[rd] = 1 se c'è prestito |
| riporto | `GETC rd, a` | V[rd] = C[a] |
| prodotto | `MUL rd, a, b`; `MULH rd, a, b` | 16 bit bassi / alti del prodotto senza segno |
| logica | `AND`, `OR`, `XOR` `rd, a, b` | bit per bit |
| spostamenti | `SHL`, `SHR`, `SRA` `rd, a, #k` (0 ≤ k ≤ 15) | spostamento di k; `SRA` con segno a 16 bit |
| spostamento doppio | `FSHR rd, a, b, #k` | V[rd] = ((b · 2^16 + a) >> k) mod 2^16 (b parola alta) |
| fetta | `SLICE rd, a, #lo, #w` (lo + w ≤ 16, w ≥ 1) | V[rd] = (a >> lo) mod 2^w |
| confronti | `SEQ`, `SLTU`, `SLTS` `rd, a, b` | V[rd] = 1 se uguali / minore senza segno / minore con segno (16 bit), altrimenti 0 |
| scelta | `MUX rd, c, a, b` | V[rd] = a se il bit 0 di c è 1, altrimenti b |
| funzione | `LUT rd, a, b, c, d, #f` | per ogni bit i: V[rd]_i = bit (a_i + 2 b_i + 4 c_i + 8 d_i) della voce f della tabella |
| memoria | `LLD rd, a, #base` | V[rd] = M[base + a] (letta al ciclo di emissione) |
| memoria | `LST a, #base, b, c` | se il bit 0 di c è 1: M[base + a] = b (valore b, predicato c), al ciclo t + L |
| invio | `SEND #core, #rd, a` | manda V[a] al registro rd del core `core` della stessa FPGA (§4) |
| invio fra FPGA | `XSEND #slot, a` | mette V[a] nella casella `slot` dello scambio di fine Vcycle (§5) |
| attesa | `NOP #n` (1 ≤ n) | non fa niente per n cicli |

Differenze da Manticore, e perché:
- `FSHR` e `SLICE`: le operazioni FNX-IR `extract`, `concat`, `shl`/`shru` di quantità costante su valori larghi
  diventano una istruzione per parola invece di due o tre (spostamento, maschera, or).
- `GETC`: i confronti larghi senza segno (`ult` a 64 bit) si fanno con la catena `SUB`/`SUBB` e il prestito finale.
- Il predicato di `LST` è un operando, non un registro speciale come `PRED` di Manticore: una istruzione in meno per
  ogni scrittura con abilitazione (tutte le `memw` di FNX-IR hanno un'abilitazione).
- `NOP #n`: un'attesa lunga occupa una sola parola di programma (il limite è 4.096 parole).
- `XSEND`: lo scambio fra FPGA passa dall'host (vincolo F2 del piano v3), una volta per Vcycle (T2).
- Niente cache della DRAM e niente core privilegiato (T1).

## 4. Rete dentro la FPGA (`SEND`)

- Toro 2D NX × NY, collegamenti a senso unico verso x+1 e verso y+1 (modulo NX, NY), instradamento prima in x poi in y
  (come Manticore). Core (x, y) ha numero `y · NX + x`.
- `SEND` emesso al ciclo t: il messaggio parte dal core al ciclo t + L, fa un salto per ciclo, arriva al ciclo
  t + L + h, con h = (dx mod NX) + (dy mod NY) salti; lì scrive V[rd] (e C[rd] = 0) del core di arrivo, visibile dal
  ciclo t + L + h + 1. h = 0 (invio a sé stesso) è permesso.
- Un messaggio che al ciclo c sta nel core n e deve ancora muoversi occupa al ciclo c il collegamento che esce da n
  (prima x, poi y). Un collegamento porta un messaggio per ciclo: due messaggi sullo stesso collegamento nello stesso
  ciclo sono un errore (il compilatore, T3 passo 6, sceglie i cicli di partenza in modo che non succeda).
- Un core riceve al più un messaggio per ciclo (una porta di scrittura dalla rete, oltre a quella della pipeline):
  due arrivi nello stesso core nello stesso ciclo sono un errore. Un invio e una scrittura della pipeline sullo
  stesso registro non possono essere in volo insieme (§2).
- (v2) Un `SEND` scrive solo nella parte della rete del core di arrivo: `#rd` ≥ R − Rn (§1, §2 punto 5). Le due porte
  di scrittura vanno così in due memorie diverse, ognuna con una sola scrittura per ciclo: il banco usa 4 BRAM per core
  (con 2 scritture nello stesso banco e un clock solo, nelle forme provate, ne servirebbero 8, `n4-memoria/RISULTATI-A4-A2.md`).
- Differenza da Manticore: lì ogni messaggio arrivato diventa un'istruzione `SET` scritta nella memoria di programma
  (RIPORTATO, arXiv 2301.09413, app. A.2), quindi il banco ha una sola porta di scrittura; qui il messaggio scrive
  direttamente nella parte della rete, senza istruzioni in più. Il numero di cicli per salto (1) e il modo di entrare
  nella rete sono parametri da rivedere in fase 3 con il circuito vero.

## 5. Scambio fra FPGA (`XSEND`)

- Ogni FPGA ha caselle di uscita numerate. `XSEND #slot, a` emesso al ciclo t mette V[a] nella casella al ciclo t + L.
  Le caselle di una FPGA sono quelle che compaiono nella tabella `scambi` (§8). Ogni casella si scrive esattamente una
  volta per Vcycle (zero o due volte: errore); un `XSEND` verso una casella che non è nella tabella è un errore.
- La **tabella degli scambi** (nel programma) dice, per ogni (FPGA, casella), dove va il valore: una lista di
  (FPGA, core, registro). L'host consegna tutti i valori fra due Vcycle (§2 passo 4), con C = 0.
- Un registro che riceve uno scambio contiene un valore del ciclo RTL prima (registro RTL o lettura anticipata, T2).

## 6. Ingressi, uscite, stato (mappa dei nomi)

- **Ingressi:** per ogni ingresso FNX-IR e ogni sua parola di 16 bit (la parola 0 è quella bassa): lista di
  (FPGA, core, registro). L'host li scrive **tutti** fra due Vcycle (§2 passo 4), con C = 0; prima del primo Vcycle
  scrive quelli del ciclo 0. Un ingresso non scritto per un ciclo è un errore.
- **Posti dell'host:** ogni registro scritto dall'host (una parola di un ingresso o una destinazione di uno scambio)
  ha un solo valore da scrivere: due valori sullo stesso registro sono un errore, e un posto padrone (sotto) non è
  mai scritto dall'host.
- **Forma dei valori:** un valore FNX-IR largo w bit occupa ⌈w / 16⌉ parole, la parola 0 è quella bassa, e i bit
  sopra w nell'ultima parola valgono 0. Il modello lo controlla quando legge un nome: un bit acceso sopra w è un errore
  (vuol dire che il compilatore ha dimenticato una maschera).
- **Registri RTL e uscite:** per ogni nome, larghezza e lista delle parole (FPGA, core, registro). Il valore si legge
  a fine Vcycle (dopo che tutti gli effetti sono arrivati e prima dello scambio): per un registro RTL è il valore
  dopo il fronte del clock (R_{k+1} di FNX-IR §1), per un'uscita è O_k.
- **Memorie RTL:** per ogni nome: (FPGA, core, base, parole per voce, profondità, larghezza). La voce j occupa le
  parole base + j · parole_per_voce ... (parola 0 bassa). Il valore si legge a fine Vcycle (M_{k+1}).
- **Memorie divise fra più core** (più di 32.768 parole): al posto di `fpga`, `core` e `base` ci sono `banco` (voci per banco, una potenza di 2) e
  `pezzi`, la lista di {`fpga`, `core`, `base`}: banco per banco, e in ogni banco una fetta per ogni parola della voce, dalla più bassa. Un pezzo ha
  una parola per voce. La parola q della voce j sta nel pezzo ⌊j / banco⌋ · parole_per_voce + q, alla parola base + (j mod banco). I pezzi sono
  almeno due e proprio quelli che servono; l'ultimo banco ha le voci che restano. Per chi guarda da fuori la memoria è **una**: nome, larghezza,
  profondità, immagine, `loadable` e `derivati` parlano di quella intera. Chi non conosce `pezzi` non trova `core` e si ferma. Nel testo dei modelli C++
  (`.fnxm`) la riga ha -1 al posto del core, poi larghezza, profondità, parole per voce, banco, numero dei pezzi e, per ognuno, core e base.
- Un registro RTL usato in più FPGA ha un posto **padrone** (la FPGA dove si calcola il suo `next`: T3 passo 3 mette
  il cono di ogni registro in una sola FPGA) e posti **copia** nelle altre, riempiti dallo scambio (§5). Il valore del
  nome si legge dal padrone a fine Vcycle, prima dello scambio; le copie si controllano dopo lo scambio: devono
  valere come il padrone (il modello lo controlla). Prima dello scambio una copia vale ancora R_k, ed è giusto.

## 7. Codifica (64 bit per istruzione)

I bit di ogni campo stanno in `isa.csv` (colonne `codice` e `campi`, `nome:alto:basso`; un campo in più pezzi si
scrive `alto1:basso1+alto2:basso2`, il primo pezzo è la parte alta). Regole comuni:
- codice operativo nei bit 63-59 (5 bit); `LUT` usa i codici 30 e 31 (bit 63-60 = 1111) e il bit 59 è il bit alto
  del numero della funzione `f` (5 bit: 32 voci), perché `rd` e quattro sorgenti da 11 bit più `f` da 5 non stanno
  in 59 bit; i codici 25-29 sono liberi;
- registri da 11 bit (2.048): `rd` 58-48, `a` 47-37, `b` 36-26, `c` 25-15, `d` 14-4;
- costanti nei posti dei registri che l'istruzione non ha: `#v` e `#n` 47-32 (16 bit), `#k`, `#lo`, `#w`, `#core`
  11 bit, `#slot` 36-21 (16 bit), `#base` 14-0 (15 bit: al più 32.768 parole, cioè 2 URAM, il massimo della v1);
- ogni bit non coperto da un campo vale 0 (il decodificatore lo controlla: un'istruzione con un bit acceso fuori dai
  campi è un errore).

## 8. File del programma

Due file con lo stesso nome:
- `NOME.fnxp.json`: `isa` (= 2; un programma con `isa` = 1 segue la versione 1, senza parti e senza `Rn`), parametri
  della macchina (F, NX, NY, R, Rn, W, P, L), `vcpl`, la lista `core` con ogni
  core che compare nel programma (con istruzioni, come destinazione o nella mappa dei nomi; un core non elencato è
  un errore), e per ognuno `init` (lista di registro, valore; un registro al più una volta), `tabella` (32 voci,
  obbligatoria), `inizio` e `lunghezza` del suo programma nel file binario; `bin_sha256`, lo sha256 del file
  binario (se uno dei due file resta di una scrittura vecchia, il caricamento si ferma); nessuna chiave ripetuta;
  `scambi` (FPGA, casella → lista di destinazioni); `ingressi`, `registri`, `uscite`, `memorie` (§6). JSON perché è
  un documento che si scrive e si legge intero;
- `NOME.fnxp.bin`: tutte le istruzioni di tutti i core, una dopo l'altra nell'ordine della lista `core`, senza buchi
  né parole in più (ogni `inizio` è la fine del core prima), 8 byte ciascuna in ordine little-endian.
  Binario perché sul Rocket a 64 core le istruzioni sono milioni (STIMATO: 1,5 milioni di operazioni FNX-IR,
  MISURATO in fase 1) e in JSON come testo occuperebbero decine di MB; è anche quello che la fase 3 carica nella FPGA.

### 8.1 Programmi con immagini (`isa` + 100)
Un programma in cui almeno una memoria RTL ha un contenuto iniziale ha `isa` + 100: 101, 102, 104, 105. **Senza immagini il numero e il file
restano quelli di prima.** Le regole sono quelle della versione senza immagini; in più il documento ha tre chiavi, tutte obbligatorie:
- `immagini`: per nome della memoria (almeno una): `format` (`"hex"`, `"bin"` o null), `lsb`, `start`, `end`, `path`, `sha256` (come in
  `FNX-IR.md` §6, null al posto di `-`) e `words`, lista di [voce, valore esadecimale] con le sole voci diverse da 0;
- `loadable`: i nomi delle memorie che si possono riscrivere. È una garanzia di chi scrive il programma: **ogni valore calcolato prima della
  corsa dal contenuto di quelle memorie è in `derivati`**;
- `derivati`: tutte le letture anticipate, nel formato di `ISA-v4.md` §8, con le operazioni di FNX-IR.

I registri dei `derivati` partono già dalla parola giusta (`init` e, nella v4, `cassetta`). Le parole delle immagini **non** sono nelle istruzioni né in
`init`: le scrive nella memoria locale chi carica, prima del ciclo 0. Chi carica un'immagine da fuori: controlla che il nome sia in `loadable`,
mette a 0 tutta la memoria, scrive le parole nuove, poi rifà **tutti** i `derivati`, nell'ordine e in ogni copia. Se no si ferma. Se un'altra
memoria ha lo stesso `path`, quella tiene il contenuto di prima: chi carica lo dice in un avviso (l'host in `fnxrt_warnings`, già all'apertura).

**Per chi usa il codice.** `Programma(...)` e `da_file(...)` rifiutano da 100 in su se non ricevono `images=True`, e sull'oggetto `p.memorie` è un errore:
chi conosce le immagini usa `p.memories_with_images()`. Nel testo dei modelli C++ (`.fnxm`) la prima riga è `FNXM 101` o `FNXM 102`, e in fondo
ci sono le sezioni `IMAGES`, `LOADABLE` e `DERIVED`; `fnxm_carica` rifiuta quei numeri, `fnxm_carica_images` li accetta.

## 9. Cambi di versione

**Memorie divise (25/12/2026).** `banco` e `pezzi` in `memorie`, §6. Il numero di versione non cambia: un programma senza memorie divise è uguale a prima.

**Immagini (24/12/2026).** `isa` + 100, §8.1. Per i programmi senza immagini i valori non cambiano. Cambiano due cose, solo nelle versioni 4 e 5
(`ISA-v4.md` §6): per depositare in una memoria il programma deve dire che si può (`loadable`), e il ripristino vuole tutti i registri.

**Versione 2 (19/12/2026).** Decisione di Mirco (19/12, banco dei registri diviso): i registri di un core
sono divisi in due parti. I registri 0 ... R − Rn − 1 li scrive solo la pipeline, i registri R − Rn ... R − 1 solo la
rete (`SEND`) (§1, §2 punto 5, §4, §8). Rn = 256 l'ha proposto Claude e l'ha confermato Mirco il 19/12 (prima aveva
scelto le due metà, ma a metà 3 core di Gemmini non stanno, e la rete usa al più 133 registri: `BANCO-DIVISO.md`). Così il banco dei registri ha una sola porta di scrittura per parte e
usa 4 BRAM per core invece di 8 (con un clock solo, nelle forme provate) (prova A2, `n4-memoria/RISULTATI-A4-A2.md`; misura di Rn in
`n4-memoria/BANCO-DIVISO.md`). Il cambio l'ha fatto il thread N4 (non il padrone) con il sì di Mirco del 19/12.
**Non ancora alla versione 2:** il compilatore, il modello di riferimento e il modello C++ della fase 2 (scrivono
`isa` = 1 e non controllano la regola nuova; il compilatore di oggi la viola in quasi tutti i core): aggiornarli è un
lavoro a parte.
Numero di versione: `PIANO-v4.md` (r. 396 prima del 19/12, ora r. 406) dava `isa` = 2 alla regola degli ingressi nel
giro di N Vcycle (non ancora scritta qui) e "il numero dopo" allo scambio sovrapposto, che `PIANO-v4.md` e
`controllo-piano/CONTROLLO.md` (D4) chiamavano "ISA v2". Ora `isa` = 2 è il banco diviso: la regola degli ingressi prende
`isa` = 3 e lo scambio sovrapposto il numero dopo, che dal 19/12 i due file chiamano "ISA v4" (commit a096980 e f70c6dd).
Avviso ai thread che usano l'ISA (regola dei contratti, `PIANO-v4.md`): passato al coordinatore, perché nel progetto
nessun thread scrive a un altro senza il sì di Mirco.
