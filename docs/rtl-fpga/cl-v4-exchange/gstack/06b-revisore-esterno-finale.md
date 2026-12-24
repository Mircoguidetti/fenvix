# Revisore esterno, giro finale: `RISULTATI.md`, l'elenco dei cambi (§3) e i programmi di prova (24/12/2026)

**Critici 0, alti 1, medi 5, bassi 2. NON PULITO.**
Istanza di Claude separata: ha ricevuto solo i file e la domanda. Commit letto: 126a10d9. Lavoro fatto in copie sotto `/tmp/review-e4`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato eseguendo:** i programmi di prova quando non gira niente; i cambi del §3 rifatti in una copia del repository (core, macchina, `fai_ponte.py`, `sorgenti.txt`, `fai_aws.py`, `rapporti.tcl`, copia del top), e poi i programmi che ci sono già.
- **Verificato leggendo e ricontando:** i numeri di `RISULTATI.md` contro `/tmp/runs/run3.txt` e `results/space.txt`; la sequenza per l'host contro `SCAMBIO.md` §4, regola 7; la tabella del §4 contro i rapporti in `gstack/`.
- **NON verificato:** i segni @MODEL@ @PAIR@ @RANDOM@ @FAULTS@ @FINAL@ (corse non finite); Vivado; il numero 2,0 ns della tabella AMD; `space.py` non rifatto; `prova_rapporti.py` oltre il primo errore, `test_macchina.sh` e `test_aws_finto.sh` dopo i cambi.
- **Non rifatte:** le corse lunghe. I 12 "UNSEEN" di `run3.txt` sono tutti del gruppo `core` e aspettano la corsa 4.

## Rilievi

### 1. ALTO: seguendo il §3, la prossima sintesi pagata usa il top vecchio, senza lo scambio, e nessun controllo lo dice
`RISULTATI.md` §3, righe "`fase3/f2/fnx_cl_f2.sv`" e "comandi AWS".
- La prima dice "meglio una copia per la v4". La seconda dice di aggiungere ai comandi AWS solo "i file dello scambio". Ma il top è scritto a parte in `core-v4-shell/aws/fai_aws.py:18` (`F2 = ['lab/rtl-fpga/fase3/f2/fnx_cl_f2.sv', ...]`), e il §3 non lo nomina.
- **Prova:** fatti i cambi in una copia, `fai_aws.py --controlla` dà `7 file controllati, 21 file della corsa`, rc 0. In `lancia.sh:27` c'è ancora `lab/rtl-fpga/fase3/f2/fnx_cl_f2.sv`, insieme ai file dello scambio.
- **Prova:** il top vecchio con il ponte nuovo si legge senza errori: Verilator rc 0, 0 `%Error`, 24 righe `PINMISSING` (la prima: `missing pin: 'tx_v'`). `lint_f2.sh` nasconde gli avvisi del top; `lint.sh` di qui legge `sources.txt`, non l'elenco dei comandi AWS.
- **Effetto:** si paga una sintesi in cui lo scambio non c'è e i suoi fili non sono collegati. Che Vivado dia solo un avviso, come Verilator, non l'ho verificato.
- **Cura:** nella riga dei comandi AWS scrivere che `F2` deve puntare alla copia v4. Aggiungere un controllo: il top nell'elenco AWS deve contenere `exchange_shell`, oppure `lint.sh` deve leggere lo stesso elenco che va ad AWS.

### 2. MEDIO: dopo il riporto, le prove "di qui" non partono più
`RISULTATI.md` §3 dice che le prove vecchie "si sostituiscono con quelle di qui" e che "si usa `lint.sh` di qui".
- Tutte partono da `make_rtl.py --check`, che rifà i file dai testi di prima (`make_rtl.py:187-192`). Riportati i cambi, quei testi non ci sono più.
- **Prova:** con il core riportato, `make_rtl.py --check`, `run_tests.py mirror:0` e `lint.sh` si fermano tutti con `core-v4/rtl/fnx4_core.sv: this text is there 0 times, not once`.
- In più `sources.txt` ha l'impronta di `fnx4_anello.sv`, che il §3 toglie.
- **Cura:** una riga nel §3: che cosa diventa `make_rtl.py` dopo il riporto (via `GENERATED`, `sources.txt` che punta ai file veri, impronte rifatte).

### 3. MEDIO: mancano dall'elenco quattro programmi che si rompono
Provati nella stessa copia:

| File | Che cosa succede |
| --- | --- |
| `core-v4/guasti4.py:164` | il guasto "memoria: 6 bit di indirizzo" cerca un testo che non c'è più: `c'è 0 volte in fnx4_core.sv`. Il programma controlla i testi scelti prima di partire, quindi la corsa intera non parte |
| `core-v4-shell/prove_ponte.py`, `banco/macchina_finta.sv` | il banco non compila: `Parameter not found: 'NAG'`, `'NRAC'`... I cambi giusti ci sono già in `bench/bridge.py` (`FAKE`, `SCRIPT`), ma il §3 non lo dice |
| `core-v4-shell/aws/prova_rapporti.py` | la sua tabella scritta a mano non conosce i registri nuovi: `KeyError: 'mem_oltre'` (anche `mem_riga`, `mem_quarto`). Alla riga 282 pretende anche il pezzo `anello` |
| `core-v4-shell/stima_yosys.py` | il §3 dice solo "deve conoscere le URAM". Ma copia solo i file dell'elenco: con lo scambio ogni pezzo si ferma con `'fnxs_crc.svh': No such file or directory`. E ha ancora il pezzo `anello` (riga 41) |

Anche `fai_aws.py:141`, `198` e `234` cercano `u_anello` per nome: il rapporto non direbbe quanto spazio prende `u_exchange`.
**Cura:** aggiungere queste righe al §3.

### 4. MEDIO: la sequenza per l'host può ricaricare all'infinito
`RISULTATI.md`, fine del §3: "Se dopo il caricamento il bit 4 di 0x08 è acceso [...] si ricarica."
- Il bit 4 resta acceso finché l'host non ci scrive 1 (`rtl/fnx4_cl.sv:161` e `334`). Né il reset dei core né una ricarica lo spengono. La sequenza non dice di spegnerlo.
- **Controesempio:** una scrittura PCIS è ancora aperta quando l'host scrive 1 in 0x30. Il bit 4 si accende (`fnx4_cl.sv:337`), ed è giusto. L'host carica bene, legge il bit 4 acceso, ricarica, lo rilegge acceso, e così via.
- In più `fnxh_scrivi_bar4` torna `FNXH_ECL` con qualunque bit acceso (`fnx_host.c:108-109`).
- Le prove non lo vedono: lì il bit 4 è sempre spento prima (`cl_patches.py:114`).
- **Cura:** dopo lo 0 riletto in 0x30 e prima di caricare, scrivere 0x10 in 0x08 e rileggerlo. Se poi è acceso, spegnerlo e ricaricare.

Il resto della sequenza è giusto contro la regola 7: spento e `fermo` (1), `rst` (2), 1 ms (3), anelli azzerati (4), sessione e accensione (5-6), poi il caricamento.

### 5. MEDIO: il guadagno in testa alla pagina non torna con la sintesi vera
`RISULTATI.md:4`: "ogni core passa da 21 a 5 Block RAM".
- Il numero è di Yosys, ed è scritto. Ma il numero di Vivado c'è già: `SINTESI-V4-24-12.md` dà per un core 11 RAMB36 + 3 RAMB18, cioè **12,5**, e 1 URAM (RIPORTATO).
- **Conto:** 16 Block RAM in meno per 64 core fanno 1.024, ma tutta la CL ne usa 833. Con i numeri di Vivado sono circa 7,5 per core, cioè 480 in tutto, e una URAM in più per core, non due (STIMATO).
- **Cura:** mettere in testa i due numeri, e dire che quello utile per decidere è il secondo.

### 6. MEDIO: un banco che non parte può ancora contare come "guasto visto"
`run_faults.py:123`: si accetta ogni errore che non contiene `%Error`, `does not build` o `error:`.
- **Prova:** con una cartella impossibile per il modello, `FNX4_CARTELLA=/dev/null/x python3 run_faults.py 162` finisce in 0,4 s e scrive `seen 162 ... 1 wrong (0 because the circuit differs), 0 cycles ... NotADirectoryError`, poi `1 faults as they should be of 1`, rc 0. Non ha girato nessun ciclo.
- Il guasto di controllo "nothing changed" lo scoprirebbe, ma con la divisione della corsa 4 sta solo nella parte 0/4: le altre tre macchine non lo hanno.
- **Gli esiti di `run3.txt` non sono toccati:** ho guardato tutte le 162 righe "seen". Dicono una differenza del circuito, un avviso del lint o perché il guasto non cambia niente. Solo la 127 è tagliata prima del motivo, ma il banco a caso prima dell'errore è girato (9.755.547 accessi OCL).
- È la quarta volta che esce questo tipo di errore (rapporti 03b n. 1, 04 M1, 05 M1). **Cura:** cambiare metodo. Un guasto è visto solo se il testo dice che il circuito è diverso (per il core: "N because the circuit differs" con N maggiore di 0). Tutto il resto vale "non girato". Il controllo "nothing changed" va in ogni parte.

### 7. BASSO: "tutto passato" con zero prove
Tutti con rc 0:

| Comando | Che cosa scrive |
| --- | --- |
| `run_tests.py --part 1/2 bridge whole` | `ALL PASSED`, solo il controllo dei file |
| `run_tests.py --part 3/2 mirror:0` | `ALL PASSED` |
| `run_faults.py nosuchgroup` | `0 faults as they should be of 0` |
| `core_alone.py model --only quarter` (nome sbagliato) | `0 programs, 0 wrong` |

Le righe di `github/run.txt` non cadono in questi casi. **Cura:** errore se il numero delle prove è 0, e nomi dei gruppi controllati.

### 8. BASSO: aggiungere un pezzo per `u_exchange` nella tabella non basta
`aws/rapporti.tcl:91`: ogni nome che non sta sotto `u_fnx/u_m/` torna `ponte` prima di guardare la tabella dei pezzi. `u_exchange` sta nel top, quindi una riga nuova in `PEZZI` non viene mai letta (provata l'espressione regolare su `WRAPPER/CL/u_exchange/...`: nessuna corrispondenza). La riga 166 poi salta le celle del `ponte` che non stanno sotto `u_fnx/`.
**Cura:** dire nel §3 che vanno cambiati anche `pezzo`, `per_pezzi` e `classe`.

## Provato senza trovare errori
- **271 programmi:** sommati da `run3.txt`: 271 giusti, 29 saltati, 13.818.842 cicli, 31.026 lotti. Come scritto.
- **Gruppi del §2 e prova 4:** 24, 24, 12, 6 + 2, 2, 4 semi, 32 + 32, e 16 su 16 senza `rst`. Come scritto.
- **Registro 0x30:** 24 semi, 0 errori. **Riga intera a caso:** 20 su 20 sbagliano, per differenza del circuito.
- **Spazio:** 5 e 2, 21 e 0, 13 e 1, 0,92-0,94 e 1,00-1,01 sono quelli di `space.txt`.
- **"Nessun file degli altri cambiato":** nei 6 commit del lavoro ci sono solo file di `cl-v4-exchange`.
- **Ponte:** l'elenco `BRIDGE` messo in `fai_ponte.py` dà un file uguale, byte per byte, a quello di qui.
- **Fra la corsa 3 e adesso** il circuito e `cl_cores.py` non sono cambiati: non rifare quelle prove è giusto.
- **2.022 programmi:** contati, sono 2.022. **`fai_aws.py`:** il numero dei file attesi si aggiorna da solo (21). **0x200-0x3FF:** giusto.
- **Tabella del §4:** uguale ai rapporti, giro per giro.

Voti: CRITICO 0, ALTO 1, MEDIO 5, BASSO 2.

NON PULITO
