# gstack plan-eng-review: S8, come generare Rocket (fase 1)

- Skill: gstack `plan-eng-review` 1.111.7.0 (sezioni architettura, qualità, test, prestazioni), 15/12/2026, scritta
  **prima** di installare qualcosa. Revisore esterno: altra istanza di Claude (registro).
- Domanda (PROGETTO-fase1 S8): Chipyard completo, o rocket-chip da solo con il firtool che abbiamo?

## Fatti (MISURATI su questa macchina, 15/12/2026)
- Macchina: 4 core, 15 GB di RAM, 55 GB liberi su disco. Java: OpenJDK 21.0.13. Niente sbt, niente mill.
- Rete: repo1.maven.org e i rilasci di GitHub rispondono (HTTP 200 dal proxy).
- rocket-chip (`github.com/chipsalliance/rocket-chip`, commit `052ab7b` del 24/11/2026, scaricato senza
  sottomoduli): costruzione con **mill 0.11.1** (versione fissata in `overlay.nix`, file unico scaricabile dai rilasci
  di mill), **Chisel 6.7.0** da Maven (`build.sc`), Scala 2.13.12. Sottomoduli: hardfloat, cde, diplomacy, chisel
  (chisel serve solo per la variante "source", non per 6.7.0).
- Il passo `emulator[TestHarness, CONFIG].generator.elaborate` scrive il FIRRTL (`.fir`) e le annotazioni
  (`.anno.json`); dopo, rocket-chip chiama `firtool` con le sue opzioni. Configurazioni pronte: `TinyConfig`
  (piccola), `DefaultConfig`, `DefaultBufferlessConfig`, `DefaultSmallConfig`.
- Chipyard (RIPORTATO dalla sua documentazione, non provato qui): conda, decine di sottomoduli, catene di
  compilatori RISC-V; l'installazione completa è di ore e decine di GB.

## Decisione S8 (deciso da Claude, da rivedere)
- **rocket-chip da solo**: mill 0.11.1 (file fissato con la sua sha256 di `overlay.nix`), Chisel 6.7.0 da Maven,
  in `/home/claude/strumenti/src-rocket` e `/home/claude/strumenti/mill`; strumenti non modificati. Si usa solo
  l'elaborazione (Chisel → `.fir` + `.anno.json`); il resto lo fa la nostra strada FIRRTL di sempre
  (`firtool 1.165 --ir-hw --lowering-options=disallowPackedArrays`, `circt-opt --hw-flatten-modules`, converti.py),
  e Verilator riceve il Verilog dello stesso firtool (come in S9 per i casi `F_*`).
- Rocket piccolo = `TinyConfig`; Rocket grande = `DefaultConfig` (o la più grande che entra in 15 GB, misurata).
- Cosa si confronta: il modulo del chip senza il banco di rocket-chip (`ExampleRocketSystem`, le porte sono il bus
  verso la memoria e le interruzioni), con ingressi casuali ciclo per ciclo, come il banco generico. Un programma
  vero che gira su Rocket (come il firmware di PicoRV32) è il passo dopo, con un modello di memoria sul bus.

## Rischi e cosa si fa (piano B, dal meno caro)
1. Chisel 6.7.0 scrive un FIRRTL che firtool 1.165 non legge → B: provare la variante "source" (Chisel dal
   sottomodulo); C: un rocket-chip più vecchio con la stessa versione di FIRRTL; D: Chipyard.
2. Registri con reset asincrono (rocket-chip ha `AsyncResetReg` nelle parti di debug e interruzioni): oggi il
   convertitore si ferma. B: una configurazione senza quelle parti; C: estendere FNX-IR (reset asincrono che cambia solo
   ai fronti del clock nel banco), con una decisione gstack sua.
3. Più clock (domini) nel chip: oggi errore. B: configurazione a un solo clock (TinyConfig ne ha uno, da misurare).
4. Moduli esterni (`extmodule`, per esempio `plusarg_reader`, `EICG_wrapper`): oggi errore. B: lasciare fuori il
   banco di rocket-chip (si prende `ExampleRocketSystem`); C: un modello nostro per il modulo esterno, dichiarato.
5. Memoria o tempo: elaborazione Scala lenta (STIMATO: 10-30 min la prima volta); se un design non entra in 15 GB
   scatta la voce E del piano (con il sì di Mirco).

## Test e misure
- Si registrano: versioni, tempi e memoria massima (MISURATI) di mill, elaborazione, firtool, conversione, Verilator.
- Rocket piccolo: confronto FNX-IR (generato e tabella) contro i due Verilator per N cicli con ingressi casuali,
  stessi controlli di `test_memorie` (copertura dei nomi 100%, `mai_stretti` dichiarati).

## Aggiunta dopo il revisore (giro 1: NON PULITO, 2 ALTO, 1 BASSO): decisione S8b

Fatti del revisore (provati sui sorgenti di rocket-chip):
- `plusarg_reader` (modulo esterno) è dentro il chip, non solo nel banco: nel timeout del core
  (`RocketCore.scala:1300`, `haveSimTimeout = true`) e nei monitor TileLink, accesi per difetto (`Monitor.scala`).
- `ExampleRocketSystem` da solo ha più ingressi di clock (`io_clocks`, un clock per gruppo, legati a un clock solo
  dal `TestHarness`) e il clock DMI del debug (TinyConfig eredita `DebugModuleKey`).
- Reset asincroni: sincronizzazione delle interruzioni (`AsyncResetReg`) e debug.
- TinyConfig non ha porta di memoria (`WithNoMemPort`): restano MMIO, porta slave, interruzioni, debug.

Fatti miei (letti nei sorgenti, MISURATI con grep): esistono i frammenti `WithoutTLMonitors`
(`subsystem/Configs.scala:239`) e `WithNoSimulationTimeout` (`rocket/Configs.scala:286`); non esiste un frammento che
toglie il debug (solo dentro le configurazioni `groundtest`). Il `TestHarness` di rocket-chip collega il debug a
`SimDTM` (modulo esterno con DPI) e usa `AsyncResetReg` per il reset del chip.

- **S8b (scelta):** un nostro file Scala, `lab/rtl-fpga/fase1/rocket/FnxRocket.scala`, compilato **contro** rocket-chip
  come libreria (i file di rocket-chip non si toccano):
  - `WithNoDebugFnx` (`DebugModuleKey => None`), più `WithoutTLMonitors` e `WithNoSimulationTimeout`: niente
    `plusarg_reader`, niente `SimDTM`, niente clock e reset del debug;
  - `FnxTinyConfig` e `FnxDefaultConfig`: TinyConfig e DefaultConfig con queste tre modifiche;
  - `FnxRocketTop`: modulo principale nostro con un solo clock e un solo reset sincrono, che lega tutti i gruppi di
    `io_clocks`, azzera le interruzioni e mette le memorie simulate di rocket-chip (`SimAXIMem`, scritte in Chisel,
    non esterne) su MMIO e memoria. È questo il modulo confrontato con Verilator (niente ingressi: il core parte
    dalla ROM di avvio e gira da solo).
- Come si compila: `mill rocketchip[6.7.0].assembly` (un solo jar), poi il compilatore Scala 2.13.12 (dalla cache di
  mill) compila `FnxRocket.scala` con quel jar, e il `Generator` di rocket-chip gira con `--top fenvix.FnxRocketTop
  --config fenvix.FnxTinyConfig`.
- Cosa resta da misurare dopo l'elaborazione (non si sa dai sorgenti): se restano `AsyncResetReg` (sincronizzazione
  delle interruzioni anche con le interruzioni a zero) e altri moduli esterni. Se restano: piano B del rischio 2
  (decisione gstack separata), non un giro intorno.
- Alternative scartate: modificare `Configs.scala` di rocket-chip (vietato: strumento esterno); usare il
  `TestHarness` (ha `SimDTM` e `AsyncResetReg`); Chipyard (stessi moduli, più pesante).
- Deciso da Claude, da rivedere.

## Aggiunta dopo il revisore (giro 2: NON PULITO, 1 ALTO): decisione S8c, reset asincrono

Fatto del revisore (provato sui sorgenti): in Rocket restano sempre registri con reset asincrono, qualunque
configurazione: le interruzioni da CLINT e PLIC verso il core passano per `IntSyncCrossingSource`, che usa
`AsyncResetReg` (`interrupts/Crossing.scala:45`, `util/AsyncResetReg.scala:43`), anche con attraversamento sincrono;
le interruzioni esterne (2 in BaseConfig) passano per `AsynchronousCrossing`. Il piano B del rischio 2 quindi va
deciso adesso.

Fatto mio (letto in `banco/confronto.py`): a ogni ciclo il banco mette gli ingressi, valuta e confronta le uscite,
poi fa il fronte del clock e confronta lo stato. Fatto noto di Verilog: un registro con reset asincrono prende il
valore di reset appena il reset sale, senza aspettare il fronte, e lo tiene finché il reset resta alto.

- **S8c (scelta):** il convertitore accetta `seq.firreg ... reset async %r, %v` solo se il segnale di reset dipende
  **solo da ingressi del modulo** attraverso logica combinatoria (niente registri né memorie nel suo cono): così il
  reset cambia solo quando il banco cambia gli ingressi, prima della valutazione. Lo traduce senza operazioni nuove
  in FNX-IR:
  - stato: `reg q` con `next q = mux(r, v, d)` (al fronte, con il reset alto, prende `v`: come Verilog);
  - ogni lettura di `q` dentro il circuito diventa `mux(r, v, q)`: con il reset alto il valore si vede subito, come
    il reset asincrono di Verilog, già nella valutazione prima del fronte.
  Con il reset solo da ingressi, il valore visibile e lo stato dopo il fronte sono uguali a Verilator in ogni ciclo
  (il caso in cui il reset sale fra due fronti è proprio la valutazione dopo `imposta`). Se il reset viene da un
  registro (reset generato dentro il chip), la conversione si ferma: lì il reset cambia al fronte e Verilog aggiorna
  il registro nello stesso istante, cosa che questo schema non copia.
- Reset attivo basso: CIRCT lo dà già come `comb.xor ... true` sul segnale, quindi la stessa regola vale.
- `FnxRocketTop`: il reset dei registri asincroni è il reset del modulo principale (ingresso), quindi rientra.
- Test (prima di Rocket): Verilog con `always @(posedge clk or posedge rst)` e con reset attivo basso, reset dato dal
  banco anche a metà della prova; un caso con reset che viene da un registro deve fermare la conversione; contratto
  FNX-IR aggiornato (tolto "reset asincrono" dalla lista del §5, aggiunta la condizione).
- Alternative scartate: operazione nuova `areg` in FNX-IR (cambia il contratto per tutte le fasi, senza bisogno);
  togliere le interruzioni da Rocket (non si può, revisore).
- Deciso da Claude, da rivedere.

## Aggiunta dopo il revisore (giro 3: NON PULITO, 1 ALTO, 1 MEDIO): decisioni S8c-bis e S8d

Rilievi del giro 3 (provati dal revisore): **ALTO**, con un valore di reset `v` non costante (per esempio un altro
segnale) lo schema `mux(r, v, q)` sbaglia, perché Verilog prende `v` solo al momento del reset, mentre il mux lo
segue sempre; **MEDIO**, con il reset attivo basso, al ciclo 0 Verilator vede un fronte del reset che il banco non
copia e i valori non tornano.

Fatti nuovi su Rocket piccolo (MISURATI il 15/12 su questa macchina, `FnxTinyConfig`, `gen-tiny/`):
- elaborazione Chisel: uscita 0, 4 s, 0,40 GB al massimo; `.fir` di 8,06 MB, 178 annotazioni;
- `firtool --ir-hw` (con l'opzione di S8d qui sotto): 1 s, 0,12 GB; poi `circt-opt --hw-flatten-modules`: meno di
  1 s, 0,07 GB; resta 1 modulo;
- registri con reset asincrono dopo l'appiattimento: **3** (`ldut/ibus_intsource/reg/reg`,
  `ldut/clint_domain/intsource/reg/reg`, `ldut/plic_domain/intsource/reg/reg`); in tutti e 3 il reset è
  **direttamente la porta `%reset`** del modulo e il valore è una costante (`%c0_i2`, `%false`);
- moduli esterni (`hw.module.extern`): 0; 635 `seq.firreg` in tutto (prima dell'appiattimento).

- **S8c-bis (scelta, restringe S8c):** il convertitore accetta `seq.firreg ... reset async %r, %v` solo se
  1. `%v` è il risultato di un `hw.constant` (altrimenti errore: "valore di reset asincrono non costante");
  2. `%r` è **direttamente una porta di ingresso** del modulo appiattito, attiva alta (niente `comb.xor`, niente
     altra logica: altrimenti errore "reset asincrono non preso direttamente da un ingresso").
  Il resto di S8c resta uguale (`next q = mux(r, v, d)`, ogni lettura di `q` diventa `mux(r, v, q)`). Con queste due
  condizioni il reset cambia solo quando il banco mette gli ingressi e il valore è sempre lo stesso: lo schema copia
  Verilog in ogni ciclo. Rocket rientra tutto (fatti sopra).
- Ciclo 0: i ingressi di Verilator partono da 0; se il banco mette il reset alto già al ciclo 0, Verilator vede un
  fronte 0→1 e il registro prende `v`, come il nostro mux. Il test lo prova con il reset alto al ciclo 0 e anche con
  il reset che sale e scende a metà prova. **Piano B** se al ciclo 0 non torna: il banco tiene il reset basso al
  ciclo 0 (scelta del banco, non del convertitore), scritto nel contratto.
- Reset attivo basso: si ferma la conversione (prima S8c lo accettava). Non serve a Rocket; se servirà, si decide
  con un passo nuovo.
- **S8d (scelta):** firtool 1.165 si ferma su 3 classi di annotazioni che non conosce (MISURATO: 9
  `EnumVecAnnotation`, 1 `EnumDefAnnotation` di Chisel, 1 `firrtl.options.TargetDirAnnotation`: nomi degli enum per
  il debug e la cartella di uscita, non cambiano l'hardware). rocket-chip stesso chiama firtool con `--disable-annotation-unknown` (`build.sc` righe
  193 e 222, letto). Il convertitore aggiunge un'opzione **esplicita** `--ignora-annotazioni-sconosciute` che passa
  quella stessa opzione a firtool (strumento non modificato) e stampa nel rapporto il conteggio delle annotazioni per
  classe; senza l'opzione resta tutto come prima (errore). Verilator riceve il Verilog dallo stesso firtool con le
  stesse opzioni.
  Alternative scartate: togliere noi le annotazioni dal file (un filtro nostro che può sbagliare più dell'opzione di
  firtool); passare l'opzione sempre (toglierebbe l'errore anche dove serve).
- Test: casi Verilog e FIRRTL con reset asincrono attivo alto da porta e valore costante (devono essere uguali a
  Verilator, reset alto al ciclo 0 e a metà); valore non costante, reset da registro, reset attivo basso: la
  conversione si ferma con il messaggio giusto; FIRRTL con un'annotazione sconosciuta: errore senza l'opzione,
  conversione con l'opzione.
- Deciso da Claude, da rivedere.

Revisore giro 4: **PULITO**, 0 rilievi. Ha provato lo schema contro le due Verilator del banco (x-assign 0 e 1) con
reset alto al ciclo 0, a metà prova e 200 sequenze casuali da 30 cicli: 0 errori (MISURATO dal revisore); togliendo
il mux sulla lettura la prova si ferma al ciclo 0, quindi Verilator vede il fronte 0→1 e il piano B del ciclo 0 non
serve. S8d: uscita di firtool con l'opzione identica byte per byte a quella con le 3 classi tolte a mano.

## Aggiunta durante la conversione di Rocket piccolo: decisione S8e, tabelle costanti

Fatto (MISURATO il 15/12): con S8c-bis e S8d il convertitore si ferma su Rocket piccolo a `hw.aggregate_constant`
(5 nel modulo appiattito: tabelle costanti, per esempio una di 32 elementi da 2 bit). Prova minima: un FIRRTL con
`wire t : UInt<3>[4]` di costanti 1, 2, 4, 7 letto con `t[a]` dà `hw.aggregate_constant [-1 : i3, -4 : i3, 2 : i3,
1 : i3]`: il **primo** campo è l'elemento più alto (3) e i valori possono essere scritti negativi (−1 = 7, −4 = 4),
come per `hw.array_create` che il convertitore già tratta (l'ultimo operando è l'elemento 0).

- **S8e (scelta):** `hw.aggregate_constant` di tipo `!hw.array<N x iW>` (array piatto di interi) diventa la stessa
  forma di `hw.array_create`: N `const` di W bit (valore preso modulo 2^W), in ordine rovesciato. Ogni altro tipo
  (array di array, struct) o un numero di campi diverso da N ferma la conversione. Nessuna operazione nuova in FNX-IR.
- Test: un caso FIRRTL con tabella costante letta con indice variabile e una con valori "negativi", contro le due
  Verilator (test_memorie, `F_TABELLA`); un caso di errore con una tabella di array (se firtool la produce, altrimenti
  test sul testo MLIR scritto a mano).
- Alternative scartate: far scomporre la tabella a firtool con altre opzioni (nessuna opzione di firtool 1.165 lo
  garantisce senza cambiare il resto della strada).
- Deciso da Claude, da rivedere.

Revisore S8e (giro 5): **PULITO**, 1 BASSO: i campi si scrivono anche come `true`/`false` (tabelle di 1 bit) e senza
`: iW` (in Rocket, tabella `!hw.array<512xi64>`). Corretto nel piano: ogni campo si legge come `_costante` (true,
false, oppure il numero prima di `:`), poi modulo 2^W; test in più: tabella `UInt<1>[4]` non simmetrica e tabella
`UInt<64>[4]` con 0xFFFFFFFFFFFFFFFF.

## Aggiunta: decisione S8f, porte di lettura non usate

Fatto (MISURATO il 15/12, prova con una copia del convertitore in `/tmp` che conta invece di fermarsi): dopo S8e,
Rocket piccolo si ferma solo su **2** `seq.firmem.read_port` il cui risultato va solo in logica già scartata
(`comb.extract` che nessuno usa: per esempio `io_deq_bits_extra_id` di una coda). Il resto si converte: 14.252
operazioni, 719 registri, 41 memorie, 1 ingresso (`reset`), 1 uscita (`vivo`), 0 s e 0,05 GB per la sola conversione
(MISURATO).

- **S8f (scelta):** una `seq.firmem.read_port` che, finita la conversione, non è servita a nessuno stato né uscita si
  scarta come la logica combinatoria morta, e si conta nel rapporto (`scartate`). Motivo: in FIRRTL e in CIRCT la
  porta di lettura non ha effetti (non scrive la memoria né altro stato); i suoi eventuali registri di latenza nel
  Verilog di firtool non hanno una copia FNX-IR e non vengono confrontati. `seq.firmem.read_write_port` e
  `seq.firmem.write_port` restano sempre convertite (scrivono).
- Test: un FIRRTL con una porta di lettura (latenza 0 e latenza 1) il cui dato non arriva a uscite né registri:
  converte, il rapporto conta la porta scartata, confronto con le due Verilator uguale (`F_LETTURA_MORTA` in
  test_memorie).
- Alternativa scartata: chiedere a firtool di togliere la porta (non c'è un'opzione che lo garantisca; dipende dalle
  sue ottimizzazioni).
- Deciso da Claude, da rivedere.

Revisore S8f (giro 6): **PULITO**, 1 MEDIO: il test pensato (una sola memoria con la lettura morta) non prova niente,
perché firtool toglie tutta la memoria. Corretto: `F_LETTURA_MORTA` e `F_LETTURA_MORTA0` usano un modulo con la
memoria istanziato due volte, e il test controlla che il rapporto conti 1 porta scartata e che le 2 memorie restino
confrontate (MISURATO: 3000 cicli uguali, latenza 1 e 0).

## Aggiunta: decisione S8g, nomi che firtool cambia nel Verilog

Fatto (MISURATO il 15/12, `prova_rocket.py` su Rocket piccolo, 2000 cicli chiesti): il confronto si ferma prima del
ciclo 0 per copertura dei nomi (H5): 6 registri FNX-IR non si trovano in Verilator. Motivo letto nel Verilog e
nell'uscita `firtool --ir-verilog`: firtool cambia i nomi che sono parole riservate di SystemVerilog aggiungendo
`_0` (o il primo numero libero), sia ai registri sia alle istanze:
- `csr/small`, `csr/large` → `small_0`, `large_0` (in Verilog `small` e `large` sono parole riservate; il secondo
  contatore era già `small_1`, quindi aggiungere `_0` "a occhio" non basta);
- `clint/time` → `time_0`;
- `ibus_intsource/reg/reg` → istanza `reg_0`, registro `reg_0` (anche il nome dell'istanza cambia).
firtool scrive il nome finale nell'attributo `hw.verilogName` (4.129 volte in Rocket piccolo), accanto al nome
originale (`instanceName` per le istanze, `name` per le `sv.var`), nell'uscita `--ir-verilog --mlir-print-op-generic`.

- **S8g (scelta):** per la strada firtool il banco legge i nomi finali da firtool stesso (strumento non modificato, una
  chiamata in più con le stesse opzioni e `--ir-verilog --mlir-print-op-generic`) in un file nostro
  (`banco/nomi_firtool.py`): per ogni modulo, istanza → (nome Verilog, modulo figlio) e variabile → nome Verilog.
  Il nome FNX-IR `a/b/c` si traduce passo per passo dal modulo principale: `a` e `b` come istanze, `c` come variabile
  (registri) o come istanza della memoria `c_ext` (memorie). `confronta` riceve la traduzione come argomento in più;
  senza, tutto resta come prima. Un nome che non si traduce resta com'è: se manca anche in Verilator, la copertura H5
  ferma la prova come oggi (nessun nome confrontato con l'oggetto sbagliato in silenzio).
- Test: un FIRRTL con registri e un'istanza chiamati come parole riservate (`reg`, `time`, `small`, più un `small_1`
  già esistente) e una memoria dentro un'istanza chiamata `reg`: copertura 100% e cicli uguali con le due Verilator
  (`F_PAROLE` in test_memorie); poi Rocket piccolo.
- Alternative scartate: aggiungere `_0` nel banco quando il nome è una parola riservata (sbaglia con `small_1`, come
  visto); cambiare i nomi nel FIRRTL prima di firtool (filtro nostro sul sorgente, più fragile e cambia i nomi FNX-IR).
- Deciso da Claude, da rivedere.

Revisore S8g (giro 7): **PULITO**, 1 MEDIO e 1 BASSO, corretti:
- MEDIO: nello stesso modulo più `sv.var` possono avere lo stesso `name` (in Rocket piccolo 18 moduli, con
  `casez_tmp` e nomi vuoti, nessuno un registro): con una tabella semplice un registro `casez_tmp` finiva su
  `casez_tmp_1`, un temporaneo che in Verilator esiste, e si confrontava l'oggetto sbagliato. Corretto: un nome che
  compare più volte nello stesso modulo (variabile o istanza) **non si traduce** e conta come mancante (H5 ferma la
  prova); nessuna ricaduta sul nome originale. Test `F_DOPPIO_VAR`: la prova si ferma su `casez_tmp` (MISURATO).
- BASSO: un'istanza dell'utente chiamata `m_ext` accanto alla memoria `m`: per la memoria si sceglie solo l'istanza
  il cui modulo contiene la variabile `Memory`; il registro dentro l'istanza dell'utente resta ambiguo e ferma la
  prova (fermata a torto ma non silenziosa, accettata). Test `F_DOPPIA_ISTANZA` (MISURATO: si ferma su `m_ext/r`).
- Tutte le prove FIRRTL di test_memorie ora usano la traduzione S8g. `F_PAROLE`: 3000 cicli uguali con `reg_0`,
  `time_0`, `small_0` e `small_1` (MISURATO).

## Aggiunta: decisione S8h, un programma vero dentro Rocket piccolo

Fatto (MISURATO il 15/12): su Rocket piccolo solo l'1,5% dei bit-ciclo è confrontato in modo stretto (revisore giro
8). Motivo letto nei sorgenti di rocket-chip: il vettore di reset è `hang = 0x10040` della ROM di avvio
(`devices/tilelink/BootROM.scala:24`), e lì `bootrom.S` esegue `wfi` per sempre (aspetta il modulo di debug, che
noi togliamo). Il core quindi non fa niente e la memoria resta X. Fatti di `FnxTinyConfig` (letti nel `.dts` e nel
`memmap.json` generati): `rv32imac`, DTIM (memoria interna del core) a 0x80000000 di 16 KB, ROM a 0x10000, porta
MMIO verso la `SimAXIMem` a 0x60000000.

- **S8h (scelta):** una ROM di avvio **nostra** con un programma di prova, messa con la configurazione di
  rocket-chip già prevista per questo (`WithBootROMFile`, `subsystem/Configs.scala:209`) e il vettore di reset
  all'inizio della ROM (`hang = 0x10000`, copia dei parametri): nessun file di rocket-chip cambia. Nuova
  configurazione `FnxTinyProvaConfig` in `rocket/FnxRocket.scala`; il percorso dell'immagine arriva dalla variabile
  d'ambiente `FNX_BOOTROM` (il generatore vuole classi senza argomenti).
- Il programma (`rocket/prova/`, C e assembly compilati con il clang 18 di sistema per `rv32imac`, come il
  firmware di PicoRV32): scrive prima di leggere (la memoria parte X), usa ALU, moltiplicazione e divisione, salti,
  istruzioni compresse, CSR (`mcycle`, `minstret`), load/store sulla DTIM e scritture sulla memoria MMIO; alla fine
  scrive un valore di controllo noto in MMIO e si ferma in `wfi`. Il banco legge quel valore dallo stato
  dell'interprete e lo confronta con quello calcolato in Python dallo stesso algoritmo: così si sa che il programma
  è girato davvero, oltre all'uguaglianza con Verilator.
- Misura: quota di bit-ciclo stretti, cicli per finire, tempo e memoria (MISURATI).
- Piano B se l'elaborazione non accetta la ROM (dimensione, allineamento): ROM a 0x10040 con il programma dopo 64
  byte di riempimento e `hang` lasciato com'è.
- Alternative scartate: scrivere il programma nella memoria dal banco prima del ciclo 0 (serve scrivere nello stato
  dei due Verilator e dell'interprete: codice nuovo nel banco solo per questo); usare il modulo di debug (riporta
  clock e reset asincroni che S8b ha tolto).
- Deciso da Claude, da rivedere.

Revisore S8h (giro 9): **PULITO**, 2 BASSO, corretti nel piano:
- la memoria MMIO è di soli 4 KB (`SimAXIMem.scala:39-40`, "capped to 4KB"; nel `.fir` `smem mem : UInt<8>[8] [512]`):
  il programma scrive solo tra 0x60000000 e 0x60000FFF;
- il piano B con `hang = 0x10040` non difende da niente di diverso (l'unico controllo è `require(wrapSize <= size)`,
  `BootROM.scala:49`). Piano B nuovo: se l'immagine con il DTB supera 64 KB, si accorcia il programma; se il
  programma non arriva alla fine, si legge in quale ciclo si ferma dall'hash e dal contatore di programma nello stato.
- Vincoli per il programma (nota del revisore): finire prima di metà prova (il banco rialza il reset a `cicli // 2`)
  e un valore di controllo che non dipende da `mcycle`.

## Aggiunta: decisione S8i, memorie con più porte che scrivono (Rocket grande)

Fatto (MISURATO il 15/12): `FnxDefaultConfig` si elabora in 7 s e 0,50 GB (`.fir` di 15,1 MB); la conversione si
ferma su `fpuOpt/regfile` con "più porte che scrivono" (regola L1, rapporto 07: in v0 si rifiutavano perché l'ordine
delle porte in Verilator era stato dedotto male due volte).

Fatti dal sorgente di CIRCT `firtool-1.165.0` (scaricato da GitHub, letto il 15/12):
- `lib/Conversion/SeqToSV/FirMemLowering.cpp`, `lowerMemoriesInModule`: le porte del modulo `_ext` si numerano
  seguendo `memOp->getUsers()`, cioè l'ordine della lista degli usi in memoria, che il testo MLIR non garantisce;
- `lib/Dialect/Seq/Transforms/HWMemSimImpl.cpp` righe 463-470: con `writeUnderWrite` indefinito (il valore di FIRRTL)
  **ogni porta che scrive ha il suo blocco `always`**; ogni blocco scrive solo le corsie con il bit di maschera a 1
  (`sv.passign` su una parte della parola, righe 431-447).
Quindi: due porte che scrivono **bit diversi** della stessa parola nello stesso ciclo danno un risultato definito
(tutte e due le scritture); due porte che scrivono **gli stessi bit** nello stesso ciclo sono indefinite in FIRRTL e
in Verilog (ordine dei blocchi `always`), anche Verilator sceglie a modo suo.

- **S8i (scelta):** il convertitore accetta più porte che scrivono (`write_port` e `read_write_port`) sulla stessa
  `seq.firmem`. Le `memw` escono nell'ordine delle porte nel testo MLIR. Per non perdere le corsie scritte da una
  porta precedente nello stesso ciclo, la parola di base di ogni porta j (le corsie con maschera 0) non è più il
  valore di inizio ciclo ma il valore dopo le porte prima di lei:
  `base_j = memr(ind_j)`, poi per ogni porta i < j: `base_j = mux(en_i and ind_i == ind_j, parola_i, base_j)`.
  Così le scritture su corsie diverse della stessa parola danno lo stesso risultato del Verilog; le scritture sugli
  stessi bit nello stesso ciclo danno "vince l'ultima nel testo" (scelta nostra per un caso indefinito, dichiarata nel
  contratto). Con una sola porta tutto resta com'è.
- Il caso indefinito non passa in silenzio nella prova: il banco confronta con Verilator e si ferma alla prima
  differenza. Si misura su Rocket grande se capita.
- Test: memoria FIRRTL con due porte di scrittura (indirizzi casuali, con maschera a 2 corsie: corsie diverse sulla
  stessa parola nello stesso ciclo) e una lettura-scrittura più una scrittura, contro le due Verilator; il caso degli
  stessi bit non si prova (indefinito). Il test di errore "più porte che scrivono" diventa un caso valido.
- Alternative scartate: tenere L1 (Rocket grande non si converte); leggere l'ordine dal Verilog di firtool (il caso
  conta solo quando è indefinito).
- Deciso da Claude, da rivedere.

Revisore S8i (giro 11): **NON PULITO**, 1 ALTO, 1 MEDIO, provati con firtool e Verilator (`/tmp/rev11/`):
- ALTO: firtool non lascia `writeUnderWrite` indefinito: scrive `seq.firmem ..., undefined, port_order` (tutte le 52
  memorie di Rocket viste). Con `port_order` (`HWMemSimImpl.cpp` righe 471-476) le `write_port` dello stesso clock
  vanno in **un solo** blocco `always`, nell'ordine delle porte `W0, W1, …` del modulo `_ext`: vince l'ultima, ed è
  definito. L'ordine `W0, W1, …` è l'inverso del testo `--ir-hw` (W0 = la porta scritta per ultima nel testo,
  `getUsers()` di `FirMemLowering.cpp`); con stessi bit e stesso indirizzo Verilator dà il dato della porta che nel
  testo è la **prima**. S8i ("vince l'ultima nel testo") dava il contrario. Difesa cercata: nessuna; accettato.
- MEDIO: va provato proprio lo scontro sugli stessi bit; resta indefinito solo lo scontro fra una `read_write_port`
  e un'altra porta (ogni corsia della lettura-scrittura ha il suo blocco `always`, righe 377-396).

- **S8i-bis (scelta, sostituisce S8i):** per una `seq.firmem` con `port_order` le scritture si mettono nell'ordine del
  modulo `_ext`: prima le `read_write_port` (blocchi separati, scontro indefinito: scelta nostra, dichiarata), poi le
  `write_port` dall'**ultima alla prima nel testo** (W0, W1, …). La catena `base_j` (corsie con maschera 0) segue
  lo stesso ordine; `en_i` è l'abilitazione vera (con la maschera a una corsia dentro). Con stessi bit nello stesso
  ciclo vince quindi la prima porta del testo, come Verilator. Con `writeUnderWrite` diverso da `port_order` (non
  visto in firtool 1.165) e più di una porta che scrive, la conversione si ferma.
- Rischio dichiarato: l'ordine `getUsers()` è l'inverso del testo nelle prove (questa e quella del rapporto 07), non
  una garanzia di MLIR. Rete: ogni prova confronta con il Verilog di firtool in Verilator e si ferma alla prima
  differenza; il test qui sotto lo controlla a ogni giro dei test.
- Test: due `write_port` sugli stessi bit e lo stesso indirizzo con dati diversi (vince la prima del testo) e su corsie
  diverse; tre `write_port`; una `read_write_port` più una `write_port` con ingressi che non le fanno scontrare
  (indefinito); tutto contro le due Verilator.

Revisore S8i-bis (giro 12): **PULITO**, 1 MEDIO, corretto. Ha provato la regola su Rocket grande (una sola memoria con
più scrittori, `fpuOpt/regfile`, 2 `write_port`, W inversi al testo), su 3 porte con maschera a 4 corsie in un
modulo istanziato due volte e su CHIRRTL con `when` annidati: 0 differenze con Verilator in 20.000 cicli per caso,
contro 4.723 con l'ordine del testo (MISURATO dal revisore). MEDIO: firtool raggruppa le porte per **valore di clock
nel modulo**, prima dell'appiattimento; due porte con clock diversi nel sottomodulo (uguali solo nel padre) vanno in
due blocchi `always` (ordine non definito) e il convertitore non se ne accorgeva. Correzione: `mlir_da_firrtl` legge
il testo `--ir-hw` di firtool prima dell'appiattimento e si ferma se le porte che scrivono una memoria hanno valori
di clock diversi nel modulo (`memorie_con_clock_diversi`); test `firrtl_scrittori_con_clock_diversi` (al posto del
vecchio errore L1). Test nuovi: `F_TRE_SCRITTORI` (il file del revisore) e `F_RW_E_W`, 3000 cicli uguali alle due
Verilator; con l'ordine del testo `F_TRE_SCRITTORI` si ferma al ciclo 7 (MISURATO: il test vede l'ordine).
Rocket grande ora si converte: 35.296 operazioni, 1.917 registri, 87 memorie, 4 s, 0,19 GB (MISURATO).

Dopo la review completa (doc 20, CRITICAL dell'audit dei casi limite): una `read_write_port` insieme ad altre porte
che scrivono **ferma** la conversione (blocchi `always` separati nel modulo `_ext`, ordine non definito; prova del
revisore: due `readwriter`, differenza al ciclo 29). La parte "prima le `read_write_port`" qui sopra resta solo per
la memoria con una sola porta RW. Nessuna memoria di Rocket (piccolo e grande) è in questo caso (MISURATO).

## Aggiunta: decisione S8j, Rocket grande con il programma di prova

Fatti (MISURATI il 15/12): in `FnxDefaultConfig` la memoria principale (`SimAXIMem.connectMem`) prende la
dimensione di `ExtMem`, 256 MB: nel FNX-IR è `mem/srams/mem` di 33.554.432 parole da 64 bit. Il banco legge tutte
le memorie a ogni ciclo (`stato_grezzo` di Verilator e lo stato dell'interprete): con 32 milioni di parole il
confronto ciclo per ciclo non si può fare. ISA `rv64imafdc`; ROM a 0x10000 come in Rocket piccolo; memoria a
0x80000000 (con cache dati e istruzioni), MMIO a 0x60000000 (4 KB).

- **S8j (scelta):** `FnxDefaultProvaConfig` = `WithFnxBootROM` (S8h) + `WithExtMemSize(0x10000)` (64 KB, frammento
  di rocket-chip già pronto, `subsystem/Configs.scala:251`) + `FnxDefaultConfig`. Lo stesso programma di prova
  compilato per `rv64imac` (`-mabi=lp64`), pila in cima ai 64 KB della memoria (0x80010000) invece della DTIM;
  risultato in MMIO come in Rocket piccolo. Il programma passa così dalla cache istruzioni (anche la ROM non
  cacheable si riempie in cache in Rocket 052ab7b: `rocket/ICache.scala` righe 378, 452, 766; corretto dopo il
  revisore giro 13) e dalla cache dati (la pila sta in memoria cacheable).
- `FnxDefaultConfig` (256 MB) resta per le misure di dimensione (conversione, divisore), non per il confronto.
- Test: confronto con Verilator fino alla fine del programma (cicli misurati prima con Verilator da solo), valore di
  controllo uguale a Python.
- Deciso da Claude, da rivedere.

Revisore S8i-bis corretto + S8j (giro 13): **PULITO**, 1 MEDIO (la frase sulla cache istruzioni, corretta sopra). Ha
provato anche una `read_write_port` e una `write_port` con clock diversi nel sottomodulo (presa dal controllo) e
clock che escono da un'istanza (`%k.x`, accettati).

## Aggiunta: decisione S8k, il Rocket più grande che sta in 15 GB (misura)

Perché: il piano v4 (fase 1) chiede "il Rocket più grande che sta in 15 GB" e S8 dice "`DefaultConfig` (o la più
grande che entra in 15 GB, misurata)". `DefaultConfig` usa 0,51 GB per l'elaborazione e 0,19 GB per la conversione
(MISURATO; Rocket piccolo usa 0,49 GB per tutto il confronto con Verilator): c'è spazio per chip più grandi, e il numero serve alla fase 2 (dimensione dei chip da compilare).

- **S8k (scelta):** una sola variabile, il numero di core grandi. `FnxMultiProvaConfig` = `WithFnxBootROM` +
  `WithExtMemSize(0x10000)` + le tre modifiche di `FnxDefaultConfig` + `WithNBigCores(N)` (N dalla variabile
  d'ambiente `FNX_CORE`, perché il generatore vuole classi senza argomenti, come per `FNX_BOOTROM`) +
  `WithCoherentBusTopology` + `BaseConfig` (cioè `DefaultConfig` con N core). Stessa ROM a 64 bit di S8j: tutti i core
  eseguono il programma con la stessa pila (nessun controllo di marcatore per N > 1: il programma condiviso è solo un
  carico deterministico per cache e bus coerenti; il confronto con Verilator ciclo per ciclo resta la prova).
- Misura, N = 2, 4, 8, 16, 32, ... (raddoppia finché un passo non si ferma; se si ferma per un altro motivo, si
  scrive il motivo e la N resta un limite inferiore): elaborazione, conversione, compilazione
  Verilator e confronto di 300 cicli (tempi e memoria, MISURATO). La memoria si misura con `rocket/misura_albero.py`, che somma l'RSS di tutto
l'albero dei processi ogni 0,2 s: `misura.py` usa `RUSAGE_CHILDREN`, che dà solo il processo più grande, e la
compilazione di Verilator accende più compilatori insieme (prova: due processi da 0,3 e 0,2 GB insieme, vedi
risultati). Tetto: 10,7 GB (80% del
  tetto vero della sessione, 14,34 GB, cioè 11,47 GB, meno 0,7 GB di margine per lo sforamento di un campione misurato
  dal revisore giro 18: `memory.limit_in_bytes` del cgroup dei comandi, MISURATO dal revisore giro 17;
  regola di CLAUDE.md). Il "Rocket più grande" è la N più alta con tutto il flusso sotto il
  tetto; per quella N si fa anche il divisore con k = 2, 4, 8 (numeri per la fase 2).
- Correzioni dopo il revisore (giro 16): (1) il tetto è imposto, non solo misurato: ogni passo gira sotto
  `misura_albero.py --tetto 10.7`, che controlla la memoria usata da tutta la macchina (anche gli altri lavori) ogni
  0,2 s e chiude l'albero appena la supera (uscita 99, "N fallita per tetto"); il limite del cgroup (14,34 GB, dove
  scatterebbe l'OOM del kernel anche senza swap) resta 3,6 GB sopra il tetto di 10,7 GB. (2) L'elaborazione Java parte con `-Xmx` esplicito (8g, vedi giro 18) (il valore automatico del
  JDK 17 è 3,59 GB, MISURATO dal revisore): un `OutOfMemoryError` con l'heap automatico non vale come "non sta";
  la regola valida è quella del giro 18 qui sotto. (3) La scala non si ferma a 16: raddoppia finché un passo non si ferma.
- Piano B, dal meno caro: (B) se Verilator è il pezzo che non entra, la N si sceglie sul nostro flusso e si confronta
  con Verilator con `--x-assign` uno solo (P1 scritto come limite); (C) `WithNMedCores` invece dei core grandi;
  (D) voce G della fase 1 (r7i.8xlarge, 23,79 €, sì di Mirco), solo se serve un chip più grande per la fase 2.
- Rischio: 300 cicli contro Verilator su più core sono pochi, ma la correttezza è già provata su 1 core con 26.000
  cicli e il programma; qui si misura la dimensione.
- Revisore giro 16: NON PULITO (1 ALTO: tetto non imposto; 1 MEDIO: heap Java automatico 3,59 GB; 1 BASSO: scala
  ferma a 16), corretti sopra. Revisore giro 17: NON PULITO (1 ALTO: il tetto vero della sessione è 14,34 GB, non
  15, quindi l'80% è 11,47 GB e non 12; 1 BASSO: frase sull'OOM sbagliata), corretti sopra.
- Correzioni dopo il revisore giro 18 (NON PULITO: 1 ALTO, 2 MEDIO, 1 BASSO):
  (1, ALTO) la JVM usa memoria fino al tetto dell'heap, non quella che serve: l'elaborazione parte con `-Xmx8g` e
  `-Xlog:gc:file=...`; il numero dell'elaborazione è l'heap vivo dopo la GC più grande (dal log), accanto al picco
  dell'albero. Esiti: finisce con `-Xmx8g` → sta (per l'elaborazione); `OutOfMemoryError` con `-Xmx8g` → si scrive
  "non sta con heap fino a 8 GB" (limite dichiarato: un heap vivo fra 8,6 e circa 9,5 GB entrerebbe ancora sotto il
  tetto, revisore giro 19; l'errore possibile è al massimo un passo della ricerca a metà); fermata dal tetto con
  `-Xmx8g` → si rifà una volta con `-Xmx4g`: se finisce, sta (si scrive l'heap vivo); se finisce con
  `OutOfMemoryError` (heap vivo fra 4 e 8 GB) o si ferma di nuovo, non sta. (2, MEDIO) tetto a 10,7 GB invece di 11,4: lo sforamento di un
  campione misurato dal revisore arriva a 0,67 GB. (3, MEDIO) i passi si misurano separati: elaborazione (Java),
  conversione (`converti.py firrtl`), poi `prova_rocket.py`, che ora stampa `PASSO: ...` prima di firtool e
  conversione, compilazione Verilator e confronto: se il tetto la ferma, l'ultima riga `PASSO` dice dove (per il
  piano B). (4, BASSO) dopo la prima N che non sta, una ricerca a metà fra l'ultima che sta e quella (al massimo 2
  passi in più); se non si fa, il risultato si scrive come limite inferiore.
- Revisore giro 19: NON PULITO (1 ALTO, 1 BASSO). ALTO, provato dal revisore: con N ≥ 2 la conversione si ferma
  ("atteso un solo hw.module dopo l'appiattimento, trovati 3": `RocketTile`, `TilePRCIDomain`, `FnxRocketTop`), perché
  `circt-opt --hw-flatten-modules` non copia un modulo istanziato più volte quando dentro ha simboli interni (`sym @...`)
  usati da `hw.hierpath`. Senza rimedio la misura darebbe N = 1. Rimedio: decisione S8l qui sotto. BASSO (heap vivo
  fra 8,6 e 9,5 GB): scritto sopra come limite dichiarato.

## Aggiunta: decisione S8l, moduli istanziati più volte (Rocket con più core)

Fatti (MISURATI il 15/12 su Rocket con 2 core, `FnxMultiProvaConfig` del revisore giro 19, elaborazione in
`/tmp/rev19/el2`): nel testo `--ir-hw` di firtool ci sono 6 `hw.hierpath` (percorsi non locali delle annotazioni
`DontTouch` dentro `TilePRCIDomain` e `RocketTile`, istanziati 2 volte) e 8 simboli interni ` sym @...` (su
`hw.instance` e `hw.wire`). Ogni riferimento ai simboli sta dentro quei `hw.hierpath`; i `hw.hierpath` non sono
usati da nessun'altra operazione (0 riferimenti a `@nla_...` fuori dalle loro righe). Questi simboli servono solo a
firtool per tenere i nomi nel Verilog; il Verilog per Verilator lo scrive firtool a parte, non toccato.

- **S8l (scelta):** in `mlir_da_firrtl`, sul testo `--ir-hw` prima di `circt-opt --hw-flatten-modules` (passo di
  pulizia nostro sul formato fra due strumenti, come S2 sulla strada Verilog; gli strumenti restano non modificati):
  si tolgono le righe `hw.hierpath` e i simboli interni nella forma ` sym @nome`. Condizioni, altrimenti la conversione
  si ferma con un errore (mai un risultato sbagliato in silenzio): (a) dopo la pulizia nessun nome tolto (simbolo o
  `hw.hierpath`) compare più nel testo; (b) l'appiattimento lascia un solo `hw.module` (controllo che esiste già).
  Il rapporto conta i simboli e i percorsi tolti. Un simbolo in un'altra forma (per esempio ` sym [<@x,0,public>]`)
  non si tocca: se blocca l'appiattimento, scatta (b).
- Prova già fatta (MISURATO, con questa pulizia messa a mano davanti a `prova_rocket.py`): Rocket con 2 core si
  converte (58.155 operazioni, 3.125 registri, 103 memorie, 12 s) e 200 cicli sono uguali alle due Verilator, con 3.091
  registri e 103 memorie confrontati e copertura dei nomi al 100% (H5).
- Test: caso FIRRTL con un modulo istanziato 2 volte e un `dontTouch` su un filo interno (fa nascere `hw.hierpath` e
  simboli) contro Verilator; caso rosso: testo `--ir-hw` cambiato a mano con un riferimento a un simbolo fuori da
  `hw.hierpath` → si ferma; tutti i test di prima e Rocket 1 core con FNX-IR identico byte per byte.
- Alternative scartate: togliere le annotazioni `DontTouch` dal file `.anno.json` (cambia anche il Verilog di
  Verilator e i nomi confrontati); scrivere un nostro appiattitore (molto più codice per lo stesso risultato).
- Poi si fa la misura S8k con S8l.

Revisore S8k + S8l (giro 20): **PULITO**, 0 rilievi. Ha rifatto la prova a 2 core (stessi numeri), ha convertito
Rocket a 1 core senza e con la pulizia (FNX-IR identico, 1.264.568 byte), ha rifatto test_errori (65/65) e
test_memorie con la pulizia attiva (0 simboli tolti nei test), ha controllato che ogni forma di riferimento a un
simbolo in MLIR (`#hw.innerNameRef`, `sv.verbatim`, `sv.bind`, `sv.xmr.ref`) contiene `@nome` e quindi è vista dal
controllo (a). Giri S8k: 16, 17, 18, 19 NON PULITI (corretti), 20 PULITO.

## Risultati S8k (MISURATI il 15/12, `lab/rtl-fpga/fase1/risultati/misura-core.txt`) e correzione S8m

| core | operazioni | registri | memorie | elaborazione: picco albero / heap vivo | conversione | confronto 300 cicli: picco albero (macchina) | cicli uguali |
|---|---|---|---|---|---|---|---|
| 2 | 58.155 | 3.125 | 103 | 0,73 GB / 197 MB, 10 s | 0,26 GB, 7 s | 2,31 GB (2,87), 103 s | 300 |
| 4 | 105.725 | 5.529 | 135 | 1,20 GB / 338 MB, 8 s | 0,34 GB, 10 s | 2,54 GB (2,78), 127 s | 300 |
| 8 | 198.449 | 10.401 | 205 | 1,83 GB / 613 MB, 11 s | 0,54 GB, 16 s | 2,72 GB (2,97), 201 s | 300 |
| 16 | 387.231 | 20.093 | 321 | 2,79 GB / 1.261 MB, 19 s | 0,99 GB, 33 s | 3,57 GB (4,12), 368 s | 300 |
| 32 | 764.068 | 39.453 | 529 | 5,64 GB / 3.171 MB, 27 s | 1,82 GB, 65 s | 5,67 GB (5,88), 686 s | 300 |
| 64 (prima di S8m) | 1.517.711 | 78.173 | 945 | heap vivo 6.273 MB | 3,53 GB, 145 s | fermato: `ValueError` nell'interprete generato, picco 9,49 GB (9,70) | - |
| 64 (con S8m) | 1.517.711 | 78.173 | 945 | heap vivo come sopra | 3,55 GB, 144 s | **9,69 GB (10,23)**, 1.630 s; 77.209 registri e 945 memorie confrontati | **300** |
| 128 | - | - | - | fermata da rocket-chip: `require` in `TLROM` (`BootROM.scala:49`, la ROM da 64 KB non contiene il DTB di 128 core), picco 6,90 GB | - | - | - |
| 96 | - | - | - | `OutOfMemoryError` della JVM con `-Xmx8g` (picco 9,22 GB): "non sta con heap fino a 8 GB" | - | - | - |

- N = 64 non si è fermato per la memoria: Python 3.11+ rifiuta la conversione fra interi e testo decimale oltre
  4.300 cifre (circa 14.280 bit) e l'interprete generato scrive in decimale le maschere dei valori larghi.
- **S8m (correzione, deciso da Claude, da rivedere nella revisione di chiusura della fase 1):** `ops.py`, importato
  da tutti i moduli di `fnxir` e da `banco/confronto.py`, toglie quel limite (`sys.set_int_max_str_digits(0)`):
  FNX-IR non ha limite di larghezza (contratto §1). Test nuovo `F_LARGO` (registro da 20.000 bit con somma,
  concatenazione, costante larga e `xorr`): 300 cicli uguali alle due Verilator nei due modi; senza la correzione si
  ferma con lo stesso `ValueError` (MISURATO). N = 64 si rifà con la correzione.

**Esito S8k (MISURATO):** il Rocket più grande che sta nella memoria della sessione è quello a **64 core grandi**
(1.517.711 operazioni, 78.173 registri, 945 memorie): elaborazione, conversione e confronto con le due Verilator
(300 cicli uguali, copertura dei nomi al 100%) tutti sotto il tetto di 10,7 GB, con picco della macchina 10,23 GB.
Nota (revisore esterno giro 25, rifatto sul codice di chiusura, `risultati/rocket-64core-300cicli.txt`): i 300 cicli
sono reset e avvio, senza programma; il confronto stretto copre 143.831.557 bit-ciclo su 5.804.529.300 (2,5%), il
resto dipende da X; 46.455 nomi non sono mai confrontati in modo stretto, tutti registri senza reset (45.906) o
memorie (549), controllati sul .fir e dichiarati in `rocket/mai-stretti-64core.txt`. Il programma vero gira sul
Rocket grande a 1 core (26.000 cicli); a 64 core tutti i core partirebbero insieme dalla stessa ROM con la stessa pila.
96 core non stanno (la JVM finisce l'heap da 8 GB); 128 core si fermano prima, per la ROM di rocket-chip. Fra 64 e 96
non si è provato 80: il confronto a 64 core usa già 10,23 GB, e con la crescita misurata da 32 a 64 core (5,88 →
10,23 GB) 80 core servirebbero circa 12,4 GB (STIMATO, lineare), sopra il tetto. Quindi 64 è il risultato, con il
limite vero fra 64 e 80 core (STIMATO). Aggiornamento 16/12 (MISURATO, `risultati/misura-core-80.txt`, chiesto dal revisore esterno del riepilogo):
80 core si elaborano e si convertono, ma il confronto si ferma per il tetto di 10,7 GB durante la compilazione di
Verilator (picco della macchina 10,81 GB): 80 non sta, il limite vero è fra 64 e 80 core. Chi consuma la memoria a 64 core: il confronto (Verilator × 2 e interprete
generato insieme), non la conversione (3,55 GB).

**Divisore sul Rocket più grande (MISURATO, `risultati/divisore-rocket-64core.txt` e `-32core.txt`, 80 cicli con
un solo reset nei primi 10 cicli, `prova_divisore.py rocket --cicli 80 --reset 10`; il testo di prima diceva "e dal
ciclo 40", sbagliato: revisore esterno giro 26):**
- 64 core, k = 2: uguale all'interprete; km1 461, squilibrio 0,013, 10 giri, 24.891 bit scambiati per ciclo, KaHyPar
  94 s. k = 4: uguale; km1 790, squilibrio 0,023, 13 giri, 30.805 bit per ciclo, KaHyPar 113 s. k = 8: **fermato dal
  tetto** (picco della macchina 10,83 GB: KaHyPar più interprete e copie per pezzo), non un errore del divisore.
- 32 core, k = 2: km1 287, 10 giri, 12.733 bit per ciclo; k = 8: uguale, km1 584, squilibrio 0,016, 7 giri, 12.674
  bit per ciclo, KaHyPar 40 s; picco della macchina 6,28 GB.
- Per la fase 2 (STIMATO, da questi numeri): con il divisore v0 lo scambio per ciclo resta sotto i 31.000 bit
  (circa 3,9 KB) fino a 64 core e 4 pezzi; il numero di giri (10-13) conta più dei bit per il tempo dello scambio.
