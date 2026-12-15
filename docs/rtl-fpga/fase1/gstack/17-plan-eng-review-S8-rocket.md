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
