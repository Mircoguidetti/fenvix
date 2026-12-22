# Revisione gstack `plan-eng-review` del piano P9 (shell F2), giro 2 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md` al commit `cb49956b` (ramo `claude/agenti`), nominato da
chi ha chiesto la revisione; il file nel ramo è identico al commit (`diff` vuoto). Domande: i rilievi del giro 1 sono
chiusi? Le correzioni sono vere e non rompono altro? Il piano regge sulla shell come la descrivono le fonti?
Revisore: Claude (istanza separata, riceve file e domande). Nessun file del repo cambiato tranne questo; niente commit
né push; lavoro in `/tmp/gstack-p9-piano2/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo le fonti** (aws-fpga `c0671419010779e0ebcc136987ba2c8fd167b063`, controllato con `git log -1`):
  spec r. 124, 128, 167, 177, 199, 205, 210, 212-243, 299-302, 318, 339-356; `How_To_Detect_Shell_Timeout.md` r. 1-18;
  `AWS_Shell_ERRATA.md` r. 5-16 e 27-28; `cl_ports.vh` r. 52-53, 174-204, 234; `CL_TEMPLATE_defines.vh`. Nel repo:
  il diff `0eb40d59..cb49956b` del piano, i due rapporti del giro 1 (`17-plan-eng-review-P9.md`,
  `revisore-esterno-P9-piano.md`), `fnx_macchina.sv` (tutto), `CL-bozza.md` (tutto), `fase3a/misura/piattaforma.h`,
  `piattaforma_vera.c` r. 19-84, `fase3a/RISULTATI.md` r. 45-77.
- **Verificato con comandi eseguiti:**
  1. lint del template con i 5 file del nuovo script (`cl_ports.vh`, `CL_TEMPLATE.sv`, `CL_TEMPLATE_defines.vh`,
     `cl_id_defines.vh`, `sh_ddr.stub.sv`, presi con `git cat-file` dal commit fissato) in Verilator 5.054:
     `verilator --lint-only -I. --top-module CL_TEMPLATE CL_TEMPLATE.sv sh_ddr.stub.sv` → **rc 0**;
  2. `python3 -I /tmp/gstack-p9-piano2/conti.py`: tempo di ogni transazione XDMA come lo conta la shell vera e come lo
     conta la finta del piano, in due modi (simulazione a eventi e formula chiusa, con `assert` che siano uguali); tutti
     i numeri del piano (2,06 µs, 66 µs, 4,1 µs, 1.408 chiamate, 43 ms, 12,5 ms, 1,7 ms) e il costo di `fnxh_xsend`;
  3. `gstack-plan-reality rows`, `gstack-decision-search`, `gstack-learnings-search`, `git log` dei file citati,
     `git fetch` + `git log HEAD..origin/claude/agenti` (niente di nuovo).
  4. Una ricerca web (senza nomi del progetto) sul momento in cui il DMA XDMA dà la fine di un trasferimento H2C
     rispetto alla risposta B: i risultati (PG195 di AMD) non lo dicono in modo che si possa citare; resta aperto.
- **NON verificato (non si può qui):** come si comporta la shell vera (quale tempo massimo vale per XDMA, 5 s o 8 µs;
  l'ordine fra scrittura e lettura sull'OCL; se `pwrite` sul driver XDMA torna solo dopo l'ultima risposta B; come il
  driver spezza le pagine in burst). Nessun codice di P9 esiste ancora (`lab/rtl-fpga/fase3/host/`, `fnx_cl.sv`,
  `CL.md` non ci sono): le prove proposte non sono state eseguite. I tempi per transazione di `conti.py` usano 1 ciclo
  di indirizzo e 2 di risposta per transazione (STIMATO, come il piano: 515 cicli per 4 KB).

## Skill ed esito

- Skill: gstack `plan-eng-review` **versione 1.0.0** (preambolo condiviso `45dd687aefbf`), eseguita per intero: scope
  gate (bersaglio nominato), preambolo (`SKILL_START_PROTO: 1`), contesto del brain (vuoto), ricerca (Aside non
  installato → WebSearch), design doc (nessuno), offerta di `/office-hours` (saltata: deciso da Claude, da rivedere),
  learnings (3, uno applicato), storia git, Scope Challenge con le righe di realtà, sezioni 1-4 con il diagramma delle
  prove e il Test Plan, voce esterna, decisioni, uscite richieste, registro della revisione.
- Voce esterna: Codex non installato (`CODEX_MODE: not_installed`); la riserva nativa della skill (agente `Plan` in
  background con timer) **non è disponibile**: in questa istanza non c'è lo strumento Agent. Esito registrato:
  `unavailable`. Per la regola del progetto il revisore esterno indipendente lo lancia il chiamante.
- **Esito: NON PULITO** — **CRITICO 0, ALTO 1, MEDIO 2, BASSO 3** (tutti provati sotto).

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| G1 | ALTO | Il controllo degli 8 µs della finta (correzione di A1) non può scattare: conta da quando la finta alza AxVALID sulla porta della CL, senza la coda della shell, e l'unica prova usa chiamate da 8 KB. Una chiamata da 16 KB dura 8,24 µs dall'invio sulla shell vera e 4,12 µs per la finta; 128 KB: 65,9 µs contro 4,12. Nessuna prova o guasto con una chiamata sopra 8 KB, e il piano non dice dove l'host spezza i blocchi (il `pf_dma` della 3a fa un solo `pwrite`) |
| G2 | MEDIO | Con `fnxh_xsend` "numero e voci con un DMA" e la regola degli 8 KB, leggere gli XSEND costa almeno 4 chiamate per core, non una: con 64 core almeno 6,76 ms (8,45 ms con 1.024 voci), non "circa 1,7 ms" |
| G3 | MEDIO | Le prove accettate al giro 1 per R3 (`avvio` rifiutato → `fnxh_vcycle` torna errore) e R8 (corsia parziale durante l'attesa di 0x0C) non sono nella §4, e i guasti sono solo in `fnx_cl.sv`: se `fnxh_vcycle` torna a guardare solo lo stato, nessuna prova lo vede |
| G4 | BASSO | Due scelte accettate al giro 1 non sono nel piano: estrarre `confronta_traccia/stato` in un file comune ai due banchi (S2) e la mappa dei registri OCL da un solo file (la "lista sincronizzata a mano", T7) |
| G5 | BASSO | Fonti e intestazione: §8 dice "8 µs anche per XDMA confermato con ERRATA r. 15", ma r. 15 non dà un tempo (gli 8 µs del DMA sono `How_To` r. 3); in cima il piano cita solo la spec; "`pwrite`/`pread` bloccano, fra due chiamate non c'è coda" non è fra i NON verificati; 7,45 GB/s è calcolato, non riportato |
| G6 | BASSO | §7 r. 168: "il contatore 0x0C e il bit 2 lo rendono visibile": per la spec r. 237 una scrittura già inviata può stare nella coda da 16 fra la shell e la CL, che non la vede; il bit 2 vede solo una scrittura già accettata dalla CL |

## Punti confermati e rilievi del giro 1 chiusi (con la prova)

### Rilievi del giro 1

| Rilievo | Stato a `cb49956b` | Prova |
| --- | --- | --- |
| gstack R1 / esterno M1 (banda, caricamento) | **chiuso** | piano r. 86-90: 7,45 GB/s a 1 MiB, la CL è il collo; `conti.py`: 1.408 chiamate (due modi), 43,0 ms con chiamate da 8 KB, 12,5 ms con chiamate grandi. Nota: con tabella e lunghezza (1 chiamata in più per core) 44,7 ms, 4% sopra "circa 43": trascurabile |
| gstack R2 (`avvio` per strada) | **chiuso**, con una regola diversa dalla raccomandazione | piano r. 75-79: bit 2 solo per `avvio` dall'OCL (0x44 e indiretto); via PCIS parte e le corsie dopo cadono nella regola 1. Coerente con il core: `fnx_macchina.sv` r. 57 (`cmd_vietato` a motore non fermo) e r. 86-87 (bit 0); prove a r. 135 ("ultima corsia e a metà transazione", "indiretto con una scrittura PCIS a metà") |
| gstack R3 (`fnxh_vcycle`) | **testo chiuso, prova mancante** → G3 | piano r. 109-111 aspetta "Vcycle fatti" +1: giusto, `nvc` sale nello stesso ciclo in cui lo stato torna fermo (`fnx_macchina.sv` r. 75, 80) ed è il registro 5 = 0x54 (r. 16, 140) |
| gstack R4 (più FPGA) | **chiuso** | piano r. 104-106; `piattaforma.h` r. 19-35 e `piattaforma_vera.c` r. 19-21 (un `SLOT`, maniglie globali) confermano il motivo; la copia cambiata è dichiarata NON verificata |
| gstack R5 (costo per Vcycle) | **testo chiuso, numero sbagliato** → G2 | piano r. 92-96; 8 MiB fra due core giusto (core in `h_addr[30:20]`, `fnx_macchina.sv` r. 11: 2^20 parole × 8 B) |
| gstack R6 / esterno B1 (righe) | **chiuso** | spec r. 318 (errori AXI non portati al PCIe) e r. 243 (ricaricare la shell) letti |
| gstack R7 / esterno B2, B3 (lint) | **chiuso** | lint rifatto con i 5 file: rc 0 |
| gstack R8 (attesa di 0x0C) | **testo chiuso, prova mancante** → G3 | piano r. 112-113 |
| gstack R9 (finta della 3a) | **chiuso** | piano r. 115-116 |
| gstack R10 (stima) | **chiuso** | piano r. 123-125 e r. 150-160: 0,75+0,25+0,75+1+0,25+0,5 = 3,5 g |
| esterno A1 (8 µs anche per XDMA) | **disegno chiuso, controllo no** → G1 | la regola degli 8 KB è giusta: `conti.py` 8 KB → 1.030 cicli < 2.000 dall'invio, anche se tutte le transazioni partono insieme; con un indirizzo non allineato a 4 KB sono 3 burst ma gli stessi byte, quindi circa lo stesso tempo. Il controllo che la dovrebbe proteggere non funziona (G1) |
| esterno B4 (spazi non contigui) | **chiuso** | piano r. 69-71; `CL-bozza.md` r. 48-54 |
| esterno B5 (terza strada di `avvio`) | **chiuso** | piano r. 75, prova a r. 135 |
| esterno aperto 1 (ordine OCL) | **chiuso per `avvio`**, aperto per la lettura indiretta | `fnxh_vcycle` aspetta il +1, quindi una lettura passata avanti si ripete; la lettura indiretta 0x1C → 0x20 resta senza controllo (non provato che la shell riordini) |
| esterno aperto 2 (`AxSIZE`) | **chiuso** | piano r. 44 e bit 3 (r. 58); ERRATA r. 16 letto |
| esterno aperto 3 (bit 2 e la coda) | **ora provato** → G6 | spec r. 237 |
| esterno aperto 4 (`avvio` dentro un DMA) | **chiuso** | regola dell'ultima corsia, r. 77-79 e §5 |

### Altri fatti della shell, controllati

| Affermazione del piano | Fonte | Esito |
| --- | --- | --- |
| 5 s XDMA, 8 µs PCIS (spec) | spec r. 232-235 | giusto |
| 8 µs per ogni transazione del DMA_PCIS | `How_To_Detect_Shell_Timeout.md` r. 1, 3 | giusto |
| DMA entro il tempo massimo | `AWS_Shell_ERRATA.md` r. 15 | giusto (non dice quale tempo: G5) |
| il tempo parte all'AxVALID del blocco dei timeout, coda da 16, 32 in volo | spec r. 237 | giusto |
| `AxSIZE` solo 6 | ERRATA r. 16 | giusto |
| porte `awsize`, `awburst`, `arsize`, `arburst` esistono (bit 3 fattibile) | `cl_ports.vh` r. 177-178, 203-204 | giusto |
| 2,06 µs per 4 KB, ~66 µs con 32 in coda, ~4,1 µs per 8 KB | `conti.py` | 2,06; 65,9; 4,12: giusti |
| 26,4 µs per chiamata XDMA, 0,97 µs per lettura OCL | `fase3a/RISULTATI.md` r. 55-56 | giusti |
| "Vcycle fatti" a 0x54, stato a 0x48 | `fnx_macchina.sv` r. 14-16, 137-140 | giusti (0x40 + 4·5, 0x40 + 4·2) |
| il template passa il lint con lo stub | lint rifatto | rc 0 |

Prior learning applied: [xdma-costo-fisso-vs-banda] (confidence 9/10, from 2026-12-22) — il piano ora non confronta
più i 1,99 GB/s con i 2 GB/s della CL e conta le chiamate nella stima: corretto.

## Rilievi (con la prova e come si sistema)

Formato della skill: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga — descrizione`, più il voto del progetto.

### G1 — ALTO — `[CRITICAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:84, 120-121, 135`

Testo del piano: r. 42-43 "Il tempo parte quando la shell alza AxVALID, prima di una coda da 16"; r. 83-84 "La shell
finta controlla gli 8 µs per ogni transazione, XDMA compreso, contando da quando alza AxVALID"; r. 120-121 "ogni
transazione finita entro 8 µs (2.000 cicli) da quando la finta alza AxVALID, per BAR4 e per XDMA"; r. 135 (prova)
"tempo di ogni transazione sotto 8 µs con chiamate XDMA da 8 KB"; r. 136: i guasti sono "in `fnx_cl.sv`".

Prova:
1. La spec (r. 237) conta da quando la transazione è "issued" dal blocco dei timeout, che sta **prima** della coda da
   16; AxREADY della CL non serve. Una CL con "una transazione alla volta" (piano r. 71) tiene basso AWREADY mentre
   lavora: le transazioni dopo aspettano nella coda della shell, con il tempo che corre. La finta del piano (r. 115-121)
   non ha né la coda né le 32 in volo: è un maestro AXI con un solo canale AW, quindi alza l'AWVALID della transazione k
   solo dopo l'handshake della k-1, e da lì conta.
2. `python3 -I /tmp/gstack-p9-piano2/conti.py` (simulazione e formula danno gli stessi numeri):

   ```
     chiamata trans.    vera   finta  vera>8us  finta>8us
          8 KB      2    1030    1029     False      False
         16 KB      4    2060    1029      True      False   (8.24 us / 4.12 us)
         32 KB      8    4120    1029      True      False   (16.48 us / 4.12 us)
        128 KB     32   16480    1029      True      False   (65.92 us / 4.12 us)
   ```

   La finta misura al più 1.029 cicli qualunque sia la grandezza della chiamata: il controllo non scatta mai.
3. La regola la deve far valere codice nuovo: `pf_dma` della 3a (`piattaforma_vera.c` r. 72-84) fa **un solo**
   `pwrite`/`pread` di tutti gli `n` byte, e il piano lo copia "cambiato solo per avere più FPGA" (r. 104-105), mentre
   `fnxh_carica` fa "un DMA per spazio e per core" (r. 108), cioè 128 KB per la memoria. Il piano non dice chi spezza
   a 8 KB (r. 82 è solo "regola per l'host"). Un `fnxh_scrivi_blocco` che passa i 128 KB a `pf_dma` è un errore facile,
   e nessuna prova del piano lo vede: la prova di r. 135 usa solo chiamate da 8 KB, `test_guasti_cl.py` mette guasti
   solo nella CL.
4. Conseguenza sulla shell vera nel caso peggiore che il piano stesso adotta (r. 41-42): la quarta transazione di una
   chiamata da 16 KB va oltre 8 µs, la shell butta i dati e va ricaricata (spec r. 239, 243): il guasto arriva alla F2 a
   pagamento invece di essere preso gratis. È la correzione di un rilievo ALTO (A1) che dichiara un controllo che non
   può fallire.

Come si sistema (tutto gratis, nel piano):
- §3.4: la finta modella il blocco dei timeout: segna il ciclo d'invio di ogni transazione appena la chiamata la mette in
  coda (fino a 32 per tipo, coda da 16 verso la CL) e controlla fine − invio ≤ 2.000 cicli;
- §3.3: scrivere che `fnxh_scrivi_blocco`/`fnxh_leggi_blocco` spezzano in chiamate a `pf_dma` da ≤ 8 KB (la
  piattaforma resta com'è), e che il `pf_dma` della finta segnala una chiamata sopra 8 KB;
- §4: prova diretta "chiamata da 16 KB → la finta segnala il tempo superato" e "8 KB non allineata a 4 KB → sotto 8 µs";
  guasto nuovo "host che non spezza i blocchi" (preso).

### G2 — MEDIO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:92-94, 111-112`

Testo: r. 92-94 "leggerli costa una chiamata XDMA per core (almeno 26,4 µs, circa 1,7 ms con 64 core)"; r. 111-112
"`fnxh_xsend` (numero e voci del buffer con un DMA)"; r. 82 "ogni chiamata XDMA al più 8 KB".

Prova: il numero è al posto 33 dello spazio 3, la voce i al posto 4.096 + i (`CL-bozza.md` r. 53-54); ogni posto è una
parola da 8 B nella finestra (piano r. 68-69). Un DMA che prende numero e voci copre (4.096 + n − 33) × 8 B.
`conti.py`:

```
n=0:    32504 B -> 4 chiamate da 8 KB, >= 105.6 us per core, >= 6.76 ms con 64 core
n=1024: 40696 B -> 5 chiamate,         >= 132.0 us per core, >= 8.45 ms con 64 core
n=4096: 65272 B -> 8 chiamate,         >= 211.2 us per core, >= 13.52 ms con 64 core
```

Con il disegno del piano "una chiamata per core" non è possibile: il costo è da 4 a 8 volte quello scritto. Non rompe
P9 (r. 94: in Verilator non conta), ma è il numero su cui si decide il piano B (finestra di raccolta) e il limite
scritto in `CL.md`. È il seguito di R5 del giro 1, che già chiedeva di leggere solo le voci.

Come si sistema: `fnxh_xsend` legge il numero con l'OCL indiretto (0x10, 0x1C, 0x20: una lettura OCL da 0,97 µs più
due scritture, STIMATO circa 1-2 µs) e poi solo le n voci (n × 8 B: una chiamata fino a 1.024 voci, 4 con il buffer
pieno); il paragrafo scrive "almeno una chiamata per core più una lettura OCL, circa 1,8 ms con 64 core e fino a 1.024
voci (STIMATO)". Oppure si tiene il DMA unico e si scrive il numero giusto (≥ 6,8 ms).

### G3 — MEDIO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:135-136`

Prova: il giro 1 ha accettato R3 con "funzione + prova + guasto" e R8 con "regola + prova"
(`17-plan-eng-review-P9.md`, ledger R3 e R8; prove proposte nella sua sezione 3: "avvio rifiutato → `fnxh_vcycle`
torna errore", "corsia parziale durante l'attesa di 0x0C", guasto "`fnxh_vcycle` senza controllo di Vcycle fatti").
La §4 del piano a `cb49956b` ha "`avvio` indiretto con una scrittura PCIS a metà" e "scritture BAR4 e contatore 0x0C",
che provano la CL (bit 2, contatore), non che l'host **se ne accorga**; e r. 136 mette guasti solo "in `fnx_cl.sv`".
Le prove a caso non producono mai un `avvio` rifiutato (l'host segue le regole), quindi se `fnxh_vcycle` torna a
guardare solo lo stato 0 nessuna prova cade: è il buco segnato "critico" nei modi di guasto del giro 1.

Come si sistema: in §4, prova diretta "`avvio` rifiutato (la finta mette una scrittura PCIS a metà) → `fnxh_vcycle`
torna errore" e "corsia parziale con BAR4 → l'attesa di 0x0C torna errore entro il tempo massimo"; in
`test_guasti_cl.py`, guasti anche in `fnx_host.c` ("solo stato 0", "attesa senza tempo massimo"), presi.

### G4 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:123-127`

Prova: `17-plan-eng-review-P9.md`, sezione 2 ("estrarre solo `confronta_traccia` e `confronta_stato` in un file comune
... Dispositions: estrazione dei confronti accettata"; ledger S2 approved) e sezione 1 ("lista sincronizzata a mano —
la mappa dei registri OCL vivrà in `fnx_cl.sv`, `fnx_host.c`, `piattaforma_cl.cpp` e `CL.md`: generare le costanti
da un solo file (o una prova che confronti) — parte di T7"). `grep -n -i "confront\|costant\|un solo file\|comune"`
sul piano trova solo r. 126 ("confronto ciclo per ciclo resta"): nessuna delle due scelte è scritta. Il piano dice "tutti
i rilievi corretti" (r. 176).

Come si sistema: una riga in §3.5 (i due confronti in un file comune a `banco.cpp` e `banco_cl.cpp`) e una in §3.1 o §5
(la mappa dei registri OCL in un solo file da cui `fnx_cl.sv`, `fnx_host.c` e la finta prendono le costanti, o una
prova che le confronta con `CL.md`).

### G5 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:14-18, 82-83, 86, 176`

Prova:
- r. 176: "A1 (8 µs anche per XDMA) confermato con `AWS_Shell_ERRATA.md` r. 15". ERRATA r. 15: "DMA transactions from
  the Shell to CL must complete within the timeout period" — nessun numero. Gli 8 µs per il DMA_PCIS sono in
  `How_To_Detect_Shell_Timeout.md` r. 3 (il piano lo dice giusto a r. 40-41).
- r. 14-15: "I fatti sulla shell vengono da `AWS_Shell_Interface_Specification.md`": ora vengono anche da `How_To` ed
  ERRATA (r. 40-44). La regola del progetto vuole che la sezione in cima copra quello che il piano usa.
- r. 82-83: "`pwrite`/`pread` bloccano, quindi fra due chiamate non c'è coda": dipende da quando il driver dà la fine
  rispetto all'ultima risposta B, che il giro 1 ha lasciato aperto come non verificabile qui; non è fra i NON
  verificati (r. 16-18). C'è un argomento di margine (ogni chiamata costa 26,4 µs fissi, M7, contro i 4,1 µs di CL), ma
  va scritto come STIMATO.
- r. 86: "7,45 GB/s a 1 MiB (RIPORTATO, ... r. 56)": r. 56 riporta 140,7 µs per 1 MiB; 7,45 GB/s è il conto
  1.048.576 B / 140,7 µs (giusto, ma calcolato).

Come si sistema: r. 176 → "`How_To_Detect_Shell_Timeout.md` r. 3 (e ERRATA r. 15)"; aggiungere `How_To` ed ERRATA in
cima; aggiungere fra i NON verificati "se `pwrite` torna dopo l'ultima risposta B" con l'argomento di margine; "7,45 GB/s
(calcolato da M7, r. 56)".

### G6 — BASSO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:168`

Testo: rischio "Ordine fra OCL e PCIS diverso da quello del banco | il contatore 0x0C e il bit 2 lo rendono visibile".

Prova: spec r. 237: "there is a 16 deep clock crossing FIFO between the Timeout Detection block and the CL logic. So
if the CL is asserting backpressure ... there can still be 16 transactions issued". Una scrittura BAR4 ferma lì non è
"accettata" dalla CL, e il bit 2 (piano r. 58, 75: `avvio` con una scrittura PCIS **accettata** e non finita) non
la vede: `avvio` parte e la scrittura arriva dopo, a motore in corsa. Lo rendono visibile solo il contatore 0x0C
(prima) e il bit 0 della macchina (dopo, che `fnxh_vcycle` legge, r. 110-111). Era l'aperto 3 del revisore esterno
del giro 1, non corretto.

Come si sistema: "il contatore 0x0C (prima dell'`avvio`) e il bit 0 della macchina (dopo) lo rendono visibile; il bit 2
vede solo una scrittura già accettata dalla CL".

## Punti aperti (non provati, da tenere)

- Lettura indiretta sull'OCL: scrivere 0 a 0x1C e poi leggere 0x20. Se la shell mandasse la lettura prima della
  scrittura (in AXI-Lite i due canali non hanno ordine; la spec non lo dice), l'host leggerebbe un dato vecchio senza
  saperlo. Non provato che succeda; rimedio gratis se serve: un numero di sequenza a 0x1C che si rilegge con il dato.
- Quale tempo massimo vale davvero per XDMA (5 s o 8 µs): lo dice solo la simulazione AWS o la F2
  (`dma-pcis-timeout-count` di `fpga-describe-local-image -M`, `How_To` r. 7).
- Come il driver XDMA spezza un `pwrite` in burst (pagine dell'host, 4 KB della scheda): la regola degli 8 KB regge
  comunque perché il tempo dipende dai byte in volo, non dal numero di burst (`conti.py`), ma con burst piccoli si
  aggiunge il costo di indirizzo e risposta di ognuno (3 cicli STIMATI ciascuno).
- Cosa fa l'OCL con `wstrb` parziale (`cl_ports.vh` r. 234): ancora non scritto; l'host usa solo accessi allineati da 32
  bit. Una riga in `CL.md`.
- §4 r. 135 ripete due volte "`avvio` con una scrittura PCIS a metà": solo testo.

## Scope Challenge

A. Cosa esiste già: tabella §1 del piano, ricontrollata (sopra); in più: `pf_dma` della 3a non spezza i blocchi (G1).
Minimo che porta il risultato: i 5 pezzi del piano; nessuno è di troppo. Conto: circa 11 file proposti (STIMATO, come
il giro 1), 2 moduli nuovi (`fnx_cl`, `fnx_cl_f2`). Search check: precedente nel repo e nel kit AWS [Layer 1]; una
ricerca web sul DMA XDMA (nessuna risposta citabile). TODOS.md: non esiste. Distribuzione: niente da pubblicare.

B. 8+ file e 2 moduli nuovi: domanda `plan-eng-review-structure`. Disposizione più piccola che tiene tutto: nessuna
(come al giro 1). Scelta: **Original arrangement** — deciso da Claude, da rivedere. Record: `feature answers: nessun
taglio; structure: A (Original arrangement, deciso da Claude); accepted scope: piano P9 a cb49956b; pending remedies:
G1-G6`.

C. Rilievi dello Scope Challenge: G1 (parte "chi spezza i blocchi"), G5. Risultato: **scope accepted as-is** (MODE
FULL_REVIEW).

Righe di realtà:

```
REALITY: premise-table pass 31 affermazioni con riga (tabelle "rilievi del giro 1" e "altri fatti" + G1-G6); unverified=4 (tempo XDMA vero, pwrite dopo B, ordine OCL, burst del driver) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:16
REALITY: already-done pass nessun fnx_cl.sv, host/ né CL.md; origin/claude/agenti = cb49956b lab/rtl-fpga/fase3/rtl/fnx_macchina.sv:1
REALITY: surface-check pass verilator --lint-only presente in --help e provato (rc 0); pwrite/pread su /dev/xdma usati dalla 3a lab/rtl-fpga/fase3a/misura/piattaforma_vera.c:72
REALITY: binding-decisions pass gstack-decision-search: decisione del giro 1 (finestra identica per P9, piano B scritto) rispettata docs/rtl-fpga/fase3/P9-shell-F2-piano.md:92
REALITY: numbers finding 2,06/66/4,1 us, 1.408 chiamate, 43 e 12,5 ms giusti [measured: /tmp/gstack-p9-piano2/conti.py] docs/rtl-fpga/fase3/P9-shell-F2-piano.md:80; 1,7 ms sbagliato col disegno di fnxh_xsend (G2) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:93
REALITY: deferred-asks pass nessuna issue collegata; fuori in modo scritto: simulazione AWS, sintesi, PCIM N3 docs/rtl-fpga/fase3/P9-shell-F2-piano.md:5
REALITY: pr-count pass nessuna PR (manca .gstack/ship-policy.json: una sola onda, commit sul ramo) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:7
```

`gstack-plan-reality check --phase eng` su questo file: `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=4 verdict=complete`.

## 1. Architettura

```
 host: fnx_host.c ──(spezza a 8 KB? non scritto: G1)──► piattaforma (OCL poke/peek, XDMA pwrite/pread, BAR4 burst)
                                                                      │
 shell F2: blocco dei timeout (conta da qui) ─ coda da 16 ─┐          │
   OCL AXI-Lite 32b (BAR0) ─────────────► [ponte OCL] ─────┤          │
   PCIS AXI4 512b (BAR4 + XDMA) ─────────► [ponte PCIS, 1 trans.] ────┤
                                                                      ▼
                                            [arbitro: OCL prima, 1 rich./ciclo]
                                                                      ▼
                                            fnx_macchina (h_req/h_ack, risposta a q+1)
 shell finta (P9): conta da AWVALID sulla porta della CL, senza coda  ← G1
```

- Confini: giusti; il core non cambia.
- Guasto realistico per strada nuova: chiamata XDMA sopra 8 KB → timeout sulla shell vera, non visto gratis (G1);
  lettura degli XSEND → costo 4-8 volte quello scritto (G2); `avvio` rifiutato → host che non lo vede, senza prova (G3);
  BAR4 ferma nella coda della shell → bit 2 cieco (G6, coperto dal contatore e dal bit 0).
- Due forme (design-twice): come al giro 1 (A: finestra identica; B: più una finestra di raccolta). Scelta A per P9,
  B scritta come piano — invariata, deciso da Claude, da rivedere. G2 rende B più interessante, non la rende
  necessaria in P9.
- Bandierine rosse: "lista sincronizzata a mano" (mappa dei registri in 4 posti) ancora non risolta nel piano (G4).
  Nuova: "due modi di fare una cosa" — la regola degli 8 KB vive come frase per l'host (r. 82) e in `CL.md` (r. 145),
  non in un punto del codice: G1 la mette in `fnxh_*_blocco` e nel `pf_dma` della finta.
- Sicurezza: nessun dato esce; niente segreti. Nessun rilievo.

Dispositions: G1, G2, G6 accettati (auto, deciso da Claude, da rivedere).

## 2. Qualità

- Errori non gestiti: nessuno nuovo nel disegno della CL; nell'host, la divisione in chiamate da 8 KB non ha un
  padrone (G1).
- Condivisione del codice: la scelta S2 del giro 1 (estrarre i confronti) resta valida (due chiamanti veri:
  `banco.cpp` esistente e `banco_cl.cpp` proposto) ma non è nel piano (G4).
- Diagrammi: il piano non ne ha; nessun diagramma sbagliato.

Dispositions: G4 accettato (auto).

## 3. Prove

Framework: nessuna sezione Testing in `CLAUDE.md`; il progetto usa script Python con Verilator (`test_*.py`).

```
PERCORSI DEL CODICE (proposti)                        FLUSSI DELL'HOST
[+] fnx_cl.sv                                         [+] carica → Vcycle → scambi → lettura completa
  ├── ponte OCL, ogni registro     [★★ prova dir.]      ├── [★★★ PROPOSTA] prove a caso + chip, 2 FPGA
  ├── ponte PCIS corsie/finestra   [★★★ dir. + guasto]  ├── [GAP] avvio rifiutato → fnxh_vcycle errore (G3)
  ├── AxSIZE ≠ 6, non INCR         [★★ prova dir.]      └── [GAP] corsia parziale → attesa 0x0C errore (G3)
  ├── avvio via PCIS ultima/metà   [★★ prova dir.]    [+] tempi della shell
  ├── avvio OCL/indiretto + PCIS   [★★★ dir. + guasto]  ├── [★ PROPOSTA] 8 KB sotto 8 µs (non può fallire: G1)
  └── arbitro, reset               [★★ dir. + guasto]   ├── [GAP] chiamata 16 KB → timeout segnalato (G1)
[+] fnx_host.c                                          └── [GAP] guasto "host non spezza" (G1)
  ├── fnxh_*_blocco: spezza a 8 KB [GAP] (G1)
  ├── fnxh_vcycle: +1 di 0x54      [GAP] (G3)
  └── fnxh_xsend: ≤ 8 KB           [GAP] (G2)
[+] fnx_cl_f2.sv                   [★ lint, rc 0 rifatto]

COPERTURA proposta: 11/17 percorsi (65%) | GAP: 6 (G1 ×3, G2, G3 ×2)
```

Prove da aggiungere (schede di valore nel Test Plan): quelle dei "Come si sistema" di G1, G2, G3. Regressione: il core
non cambia, il banco vecchio resta: nessun contratto da rifare.

Test Plan salvato: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261222-072906.md`.

Dispositions: G3 accettato (auto).

## 4. Prestazioni

G2 (sopra, con i numeri). Caricamento con chiamate da 8 KB: 43 ms (44,7 con tabella e lunghezza), una volta per prova:
nessun rilievo. In Verilator le chiamate da 8 KB non costano di più (nessun costo fisso nella finta).

## Voce esterna

Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`.
Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`); agente `Plan` non offerto (lo strumento
Agent manca in questa istanza). Fix: installare Codex o lanciare il revisore esterno dal chiamante. Continuing to
planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

## Fuori dallo scopo (NOT in scope)

- Simulazione con il kit AWS e sintesi: si pagano (piano r. 5).
- PCIM (N3): thread A2.
- Finestra di raccolta per gli XSEND (piano B): solo scritta.
- Numero di sequenza per la lettura indiretta sull'OCL: aperto, non provato che serva.

## Cosa esiste già

Tabella §1 del piano, confermata; in più: `pf_dma` della 3a fa un solo `pwrite` per tutti i byte (G1); lo stub di
`sh_ddr` e i 4 file del template passano il lint.

## Modi di guasto

| Strada | Guasto realistico | Prova / errore | Silenzioso? |
| --- | --- | --- | --- |
| XDMA, chiamata > 8 KB | timeout della shell vera | oggi nessuna prova che scatti (G1) | sì in Verilator → **gap critico** finché G1 non entra nel piano |
| `avvio` rifiutato | host che dà successo | errore gestito nel disegno (r. 109-111), senza prova (G3) | no (gestito), ma regressione non vista |
| BAR4 nella coda della shell | `avvio` prima della scrittura | contatore 0x0C, bit 0 della macchina | no |
| lettura XSEND | costo sbagliato | solo un numero (G2) | — |

Gap critici: 1 (G1).

## Parallelizzazione

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| correzioni del piano (G1-G6) | `docs/rtl-fpga/fase3/` | — |
| CL e top | `lab/rtl-fpga/fase3/rtl/` | piano |
| host e finta | `lab/rtl-fpga/fase3/host/`, `banco/` | mappa dei registri |

Sequential implementation, no parallelization opportunity (un solo lavoratore; le correzioni sono tutte nel piano).

## Decision ledger

Tutte le scelte: domanda D-numerata, raccomandazione A, **deciso da Claude, da rivedere** (istanza lanciata senza
domande). Nessuna rientra nei casi 1-5 di "Autorizzazione" di `CLAUDE.md` (niente spese, niente fuori dal repo).

| ID | Rilievo | Domanda | Opzioni | Stato | Risposta | Scopo accettato |
| --- | --- | --- | --- | --- | --- | --- |
| S1 | struttura | D1 `plan-eng-review-structure` | A) Original arrangement (recommended); B) Smaller | approved | A, deciso da Claude | — |
| G1 | ALTO, conf. 9, :84 | D2 controllo vero degli 8 µs? | A) coda d'invio nella finta + `pf_dma` finta che rifiuta > 8 KB + split in `fnxh_*_blocco` + prova 16 KB + guasto (recommended); B) lasciare la prova da 8 KB | approved | A, deciso da Claude | §3.3, §3.4, §4 |
| G2 | MEDIO, conf. 9, :93 | D3 `fnxh_xsend` e costo? | A) numero via OCL, solo le voci, numero riscritto (recommended); B) DMA unico e numero ≥ 6,8 ms | approved | A, deciso da Claude | §3.1 (limite), §3.3 |
| G3 | MEDIO, conf. 8, :135 | D4 prove di R3 e R8? | A) 2 prove dirette + 2 guasti nell'host (recommended); B) lasciare | approved | A, deciso da Claude | §4 |
| G4 | BASSO, conf. 9, :123 | D5 scelte S2 e T7 nel piano? | A) scriverle (recommended); B) toglierle dal giro 1 | approved | A, deciso da Claude | §3.5, §3.1/§5 |
| G5 | BASSO, conf. 9, :176 | correzione di fatto | — | approved | correzione di righe e intestazione | r. 14-18, 86, 176 |
| G6 | BASSO, conf. 8, :168 | correzione di fatto | — | approved | correzione del testo | §7 r. 168 |

Approval readiness: PASS (S1, G1-G6: risposte "deciso da Claude, da rivedere" sopra).

## Implementation Tasks

Dai rilievi di questo giro; i compiti di codice del giro 1 (T2, T3, T4, T7, T8) restano e si portano avanti.

- [ ] **T1 (P1, human: ~1h / CC: ~10min)** — piano §3.3-§3.4, §4 — controllo vero degli 8 µs (G1)
  - Surfaced by: Architettura — G1, piano r. 84, 120-121, 135
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: nuovo giro di revisione; poi `conti.py` come riferimento per la prova da 16 KB
- [ ] **T2 (P2, human: ~30min / CC: ~5min)** — piano §3.1, §3.3 — `fnxh_xsend` e costo per Vcycle (G2)
  - Surfaced by: Prestazioni — G2, r. 93, 111
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: `python3 -I /tmp/gstack-p9-piano2/conti.py`
- [ ] **T3 (P1, human: ~30min / CC: ~5min)** — piano §4 — prove e guasti dell'host per R3 e R8 (G3)
  - Surfaced by: Prove — G3, r. 135-136
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: nuovo giro di revisione
- [ ] **T4 (P3, human: ~15min / CC: ~2min)** — piano — S2 e costanti da un solo file (G4)
  - Surfaced by: Qualità — G4
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: lettura
- [ ] **T5 (P3, human: ~15min / CC: ~2min)** — piano — fonti, intestazione, NON verificati (G5) e rischio dell'ordine (G6)
  - Surfaced by: Scope Challenge e Architettura — G5, G6
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: righe della spec e di `How_To` citate

_No new tasks from Code Quality oltre a T4._

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=4 verdict=complete`), 4 unverified premises
- Architecture Review: 2 issues found (G1, G6)
- Code Quality Review: 1 issue found (G4)
- Test Review: diagram produced, 6 gaps identified (G1 ×3, G2, G3 ×2)
- Performance Review: 1 issue found (G2)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None (il file non esiste)
- Failure modes: 1 critical gap flagged (G1)
- Unresolved decisions: 0 in this review (tutte decise da Claude, da rivedere)
- Outside voice: codex, unavailable (non installato; agente Plan non offerto)
- Parallelization: 1 lane, 0 parallel / 3 sequential
- Lake Score: 4/4

Numero di giri del piano P9: questo è il giro 2. Giro 1: gstack 0/0/5/5, esterno 0/1/1/5. Giro 2 (questo, gstack):
0/1/2/3, non pulito. Il revisore esterno del giro 2 lo lancia il chiamante.

## Appendice A — copia del piano rivisto

Nota sull'ordine (deciso da Claude, da rivedere): la skill vuole la copia del piano subito dopo l'intestazione; qui sta
in fondo, perché in cima restano le sezioni chieste da chi ha chiesto la revisione. Il piano non è cambiato da questa
revisione: è `git show cb49956b:docs/rtl-fpga/fase3/P9-shell-F2-piano.md` (15.438 byte; numeri di riga usati sopra:
quelli di quel file).

## Suppressed findings

- (confidence 4/10) Con burst XDMA da 64 B il costo di indirizzo e risposta di 128 transazioni allunga una chiamata da
  8 KB a circa 5,6 µs: resta sotto 8 µs per ogni transazione (al più 32 davanti); nessun rilievo.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`), riserva nativa | Independent 2nd opinion | 3 | unavailable | nessuna voce esterna completata |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 5 | issues_open | 10 issues (4 sezioni: architettura 2 G1 G6, qualità 1 G4, prestazioni 1 G2, gap delle prove 6) + G5 dallo Scope Challenge, 1 critical gap (G1) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto); il revisore esterno
  indipendente lo lancia il chiamante (regola del progetto).
- **VERDICT:** nessuna revisione CLEAR; per la regola del progetto l'esito è NON PULITO (0 CRITICO, 1 ALTO, 2 MEDIO,
  3 BASSO). eng review required

NO UNRESOLVED DECISIONS
