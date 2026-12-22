# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 1 (22/12/2026)

**Bersaglio:** tutti i 24 file di `lab/rtl-fpga/g1-g2/` del commit `28fe850f` (ramo `claude/agenti`), letti per intero.
Contesto letto: `docs/rtl-fpga/PIANO-v4.md` r. 465-485, `docs/rtl-fpga/testbench-clienti/STIMA.md` §3-4,
`fase2/modello/motore.cpp` (tutto il caricamento, `fine()`, `stato()`, `extern "C"`), `fase2/modello/esporta.py`,
`fase2/modello/veloce.py`, `docs/rtl-fpga/contratti/FNX-IR.md` §2, `fase1/fnxir/fnx.py` (regole dei nomi), le corse
`/home/claude/agw/g12r`, `/home/claude/agw/g12r2`, `/home/claude/agw/vel`. Nessun file del repository cambiato tranne
questo rapporto. Prove del revisore in `/home/claude/agw/rev-g12-gstack1/` (catture in `qa/.qa-evidence/001-014`).

**Domande:** (1) `nomi.cpp`, `guscio_comune.cpp`, `genera.py` sono corretti? (2) le prove provano quello che dicono, e
i numeri di `RISULTATI.md` tornano? (3) cosa manca rispetto al piano, e la dipendenza "scrittura delle memorie nel
motore" è vera? (4) errori nuovi?

## Esito: NON PULITO

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 2 (M1, M2) |
| BASSO | 5 (B1-B5) |

Il codice che c'è fa bene quello che dice sulle porte senza segno e sui nomi normali (sotto, "Confermati"). Il rilievo
ALTO è una cosa che il guscio non copia dal chip (il segno delle porte) e che dà valori sbagliati in silenzio.

## Rilievi (con la prova)

### A1 (ALTO). Il segno delle porte non è copiato: valori sbagliati in silenzio

- **Dove:** `genera.py:87-88` (e `:89-90` per gli argomenti DPI): `f'  output {"reg" if r is not None else "wire"}
  {_decl(w)}{n}'` e `f'  input wire {_decl(w)}{n}'`, mai `signed`. Il commento del modulo generato dice "stessi nomi e
  larghezze", e `RISULTATI.md` r. 56 "le stesse porte con le stesse larghezze": il segno non è scritto come limite.
- **Prova (catture 009, 010, 013, 014):** chip `sg2.v` del revisore, `output signed [3:0] q` (un registro dietro un
  `assign`), ingresso `d = 4'b1000`, un fronte, Verilator 5.054.
  - banco con filo più largo (`wire [7:0] y; .q(y)`): chip `y = f8`, guscio `y = 08`;
  - banco con la stessa larghezza, senza nessun avviso di Verilator (`wire signed [3:0] y`, poi
    `$display("%0d", dut.q)` e `dut.q < 0`): chip `dut.q = -8, dut.q < 0: 1`, guscio `dut.q = 8, dut.q < 0: 0`.
- **Perché ALTO:** è un chip e un banco legali e comuni (porte `signed` nei chip di calcolo, lettura `dut.porta` nei
  banchi); il guscio non si ferma e non avvisa; è proprio la "parte dove si sbaglia in silenzio". Vale anche per gli
  ingressi `signed` letti come `dut.ingresso` dal banco (stessa riga di codice).
- **Correzione proposta:** portare il segno delle porte fino a `genera.py` (dal sorgente o dal convertitore) e scriverlo
  nel modulo; finché non c'è, fermarsi su un chip con porte `signed` (o scriverlo come limite e dire al banco di non
  usare il segno). Il FNX-IR v0 non ha il segno (`in %ID NOME LARGHEZZA`), quindi la parte che dice "signed" va presa
  dal Verilog. Da provare con lo stesso `sg2.v` (rotto oggi, giusto dopo).

### M1 (MEDIO). I nomi dei registri vanno nel C++ generato senza escape

- **Dove:** `genera.py:152`: `tabella('char *const', 'NOMI_OUT', [f'"{rr}"' for _n, _w, rr in reg_out])`. I nomi delle
  porte sono controllati (`NOME_OK`, r. 65-67), i nomi dei registri no; il FNX-IR permette ogni carattere che non sia
  uno spazio (`fnx.py:49`, `FNX-IR.md` r. 59).
- **Prove:**
  1. uscita legata al registro sbagliato in silenzio (cattura 005): `.fnx` con `reg a\x62` (o = d) e `reg ab`
     (contatore); il C++ dice `"a\x62"`, che il compilatore legge come `"ab"`; dopo 3 fronti con `d = 0x55` il guscio
     dà `o = 01, 02, 03` invece di `55`;
  2. chip Verilog legale rifiutato (cattura 006): `reg [7:0] \r\x41 = 0;` passa dal convertitore come `r\\x41`; il
     letterale C `"r\\x41"` diventa `r\x41`; il guscio si ferma all'apertura: `porta r\x41: nome sconosciuto: r\x41`;
  3. codice estraneo nel C++ (cattura 007): un nome di registro `x"};static/**/int/**/k=__builtin_puts("INIETTATO");...`
     in un `.fnx` scritto a mano compila e stampa `INIETTATO` al caricamento della libreria.
- **Perché MEDIO e non di più:** il caso silenzioso vuole un nome con `\` scritto a mano nel `.fnx`; dalla strada
  Verilog il guasto si vede (il guscio non si apre). Il codice estraneo non dà nulla in più a chi lo scrive: chip e banco
  vengono dallo stesso cliente e girano nella stessa macchina, e il banco può già chiamare `$system` o la sua DPI.
- **Stessa radice, altri posti:** `"{top}"` nel C++ (`genera.py:159`) e il nome del chip nei nomi delle funzioni C e
  DPI (`fnxg_{top}_...`), mai controllato; il percorso del `.fnxm` nel letterale SV (`genera.py:118`).
- **Correzione:** scrivere ogni testo nel C++ con un escape completo (per esempio ogni byte fuori da `[A-Za-z0-9_/.]` come
  `\ooo` ottale) e controllare `top` con `NOME_OK`; prova con i tre casi sopra.

### M2 (MEDIO). Due cose scritte "NON verificato / non si può fare qui" si potevano verificare qui

- **Dove:** `RISULTATI.md` r. 15-18 ("il ramo dei valori X e Z (`fnxg_ciclo`) non è mai stato eseguito"; "i nomi
  ambigui ... nessun chip di prova li ha") e r. 153-155 ("due pezzi della stima non ci sono perché non si possono fare
  qui: ... il ramo X/Z provato in un simulatore a 4 stati").
- **Prova che si potevano fare (e vanno):**
  - X/Z, catture 002-003 (`t_x.cpp`, 30 righe): chiamate dirette a `fnxg_largo_ciclo` con `bval` acceso in 10.479 pezzi e
    bit a caso sopra la larghezza in `aval` e `bval`, contro un secondo guscio con i valori puliti: 3.000 cicli, 0
    uscite diverse; il guscio conta gli X per ingresso; con `fnxg_largo_x_ferma` si ferma al Vcycle 0 con il messaggio
    giusto. Questo prova anche la maschera dell'ultima parola, che Verilator non può provare (passa sempre zeri sopra).
  - nomi ambigui, cattura 004 (`amb.fnx`, registri `a.b` e `a/b`): `fnxn_trova("a.b")` = -1, "nome ambiguo: a.b e a/b
    sono due nomi diversi"; `fnxn_trova("a/b")` = la sua voce.
- **Regola:** `CLAUDE.md`, "Non l'ho verificato non si scrive mai quando la verifica si poteva fare". Resta vero che
  il lato del simulatore a 4 stati (come passa `svLogicVecVal`) non si prova qui.
- **Correzione:** aggiungere le due prove alle prove di G1-G2 (i file del revisore si possono copiare) e cambiare le
  due frasi.

### B1 (BASSO). Un solo elenco di nomi per ingressi e stato

- **Dove:** `nomi.cpp:102-106` (`aggiungi`: "nome ripetuto nel file .fnxm"), usato per ingressi (r. 144), registri
  (r. 166) e memorie (r. 179). Il FNX-IR tiene tre insiemi separati (`fnx.py:54-57`: ingressi, uscite, stato), quindi un
  ingresso e un registro con lo stesso nome sono legali.
- **Prova (cattura 008):** `dup.fnx` con `in x` e `reg x`: il motore Python lo carica e lo esegue (`{'x': 7}`), il guscio
  generato non si apre: `nome ripetuto nel file .fnxm: x`. Il guasto si vede; dal Verilog non ho trovato un chip che lo
  faccia (un registro con il nome di una porta dello stesso modulo non si può scrivere).
- **Correzione:** come per le uscite, un prefisso (`in:`) o tre mappe.

### B2 (BASSO). In `prova_pico.sh` due prove rotte possono passare per la ragione sbagliata

- **Dove:** `prova_pico.sh:63` confronta solo le impronte di `rtl-porte` e `rotto-porte`, senza guardare l'uscita della
  corsa rotta; `:62` accetta ogni uscita diversa da 0 per `ritardo-porte`.
- **Prova:** con un `corsa-rotto-porte.log` senza impronte (corsa fallita), le stesse righe 49 e 63 danno `e=0`: la
  prova rotta conta come presa. Nella corsa vera del 22/12 le impronte ci sono (`altre f2db44c126436675`), e
  `ritardo-porte` si ferma per "nessun trap" (`corsa-ritardo-porte.log`), quindi i numeri di oggi sono giusti. In
  `prova_largo.sh` lo stesso caso è chiuso (la corsa fallita mette `esito=1`).
- **Correzione:** `[ "$(rc rotto-porte)" = 0 ] && [ -n "$(imp rotto-porte altre)" ]` prima del confronto, e per
  `ritardo-porte` cercare "nessun trap" o "G0 base: ERRORE" nel log.

### B3 (BASSO). `programma.fnx_da_v2` non funziona e non è usato

- **Dove:** `programma.py:35-41`; il docstring (r. 6-7) lo indica come la strada per un `.fnx2`.
- **Prova:** su un `.fnx2` vero (chip `ar.v` del revisore, reset asincrono, convertito con `converti2`):
  `ImportError: cannot import name 'controlla_clock' from 'calendario' (.../fase2/compilatore/calendario.py)`: due
  moduli `calendario` (fase 2 e N5) nello stesso `sys.path`. `grep` trova `fnx_da_v2` solo nel suo docstring.
- **Correzione:** toglierlo (G1 è solo FNX-IR v0) o farlo girare in un processo a parte.
- Nota: la frase di `RISULTATI.md` r. 128-131 (reset asincrono -> uscite G3) è giusta: abbassato a v0 in un processo a
  parte, `genera.py --fnx` dà "1 uscite non sono registri ... q". Sul chip dell'adder non l'ho rifatta (sorgente non
  sulla macchina).

### B4 (BASSO). Due delle 7 uscite di PicoRV32 lasciate a X sono costanti, non "logica fra registri e porta"

- **Dove:** `RISULTATI.md` r. 34-35 e r. 61-64. Nel FNX-IR di PicoRV32 (`g12r2/pico/gen/picorv32.fnx`) `out pcpi_insn
  %174` e `out eoi %174`, con `%174 = const 32 #0`.
- **Effetto:** una costante non ha i problemi di G3; il guscio potrebbe darla (`assign NOME = costante`) e oggi dà X. Il
  testo va corretto ("5 dipendono da logica, 2 sono costanti"); darle è un lavoro piccolo, da decidere.

### B5 (BASSO). Durata della corsa

- **Dove:** `RISULTATI.md` r. 140: "in 26 minuti (410 + 414 + 70 + 134 + 601 s)". La somma è 1.629 s = 27,2 min (anche
  i file di `g12r2`: dalle 07:46 alle 08:13).

### Consigli (non contano come rilievi)

- `nomi.cpp:277`: ogni lettura dalla fotografia copia tutto lo stato (`fnxm_stato`); per U3 che legge una memoria voce
  per voce il tempo cresce col quadrato. Oggi il guscio legge le uscite dal padrone (diretto), quindi non pesa.
- `nomi.cpp:56-87` copia `Lettore` e `da_hex` di `motore.cpp`: non si possono mettere insieme senza toccare il motore.

## Confermati (provati dal revisore)

- **Parole da 16 bit e pezzi da 32 bit:** `guscio_comune.cpp` `leggi_uscite` (r. 146-151) e `fnxg_ciclo` (r. 202-210) sono giusti per ogni
  larghezza: `np = ceil(w/16) >= 2*ceil(w/32) - 1`, quindi `parole[2c]` c'è sempre, e `in[k][j/2]` non esce dai pezzi.
  Provato da Verilator (1-200 bit, traccia uguale, `g12r2`) e dal revisore con bit a caso sopra la larghezza (cattura 002).
- **Tipi DPI:** 1 bit `svLogic`/`svBit*`, largo `const svLogicVecVal*`/`svBitVecVal*` come IEEE 1800 Annex H; la
  codifica di `svLogic` (0, 1, 2 = Z, 3 = X) in `aval`/`bval` è quella dello standard. Ordine degli argomenti uguale fra
  SV e C (stesse liste `passati` e `reg_out`).
- **sha256:** uguale a `hashlib` su 265 lunghezze (0-259, 1.000, 4.095, 4.096, 65.536, 1 MiB) (cattura 001).
- **Fotografia e offset:** stesso ordine di `motore.cpp` `stato()` (registri, uscite, memorie; memorie vive); il
  confronto con `veloce` su 5 programmi (6.600 / 2.400 / 39.600 letture) li prova.
- **Registri con le copie:** scrittura in padrone e copie con C = 0; la versione rotta è presa con il messaggio giusto
  ai cicli 7-49 (non per l'errore del motore sulle copie, che non scatta).
- **Uscite dal registro e non dalla `OUT` del motore:** la `OUT` è il valore prima del fronte, il registro quello dopo;
  la variante "in ritardo" è proprio l'altra scelta, e le prove la prendono.
- **Più istanze:** un modello per istanza; prova con due istanze e ingressi diversi (`tb_largo2.sv`).
- **Solo `svdpi.h`:** la libreria del guscio non nomina simboli di Verilator (`nm -D --undefined-only`: solo 10 `fnxm_*`,
  cattura 012).
- **Fronte al tempo 0:** `initial clk = 1` nel banco: chip e guscio danno la stessa traccia in Verilator (cattura 011);
  in un simulatore a 4 stati non provato.
- **Numeri di `RISULTATI.md`:** le tabelle G2 e PicoRV32 sono uguali a `risultati/risultato-rifai.txt`, che è uguale
  byte per byte a `/home/claude/agw/g12r2/risultato.txt`; la prima corsa `g12r` dà gli stessi numeri sulle prove comuni;
  velocità rifatta con `analisi_velocita.py` sullo stesso CSV (66,86 / 67,67, +0,81, -0,14, da -6,17 a +9,76); citazioni
  di G0 giuste (`rifai.txt` r. 11 `05a0b1b32028b015`; `RISULTATI.md` r. 106 37,561 µs; ultimo commit di `motore.cpp` e
  `g0-u0/guscio/` il 21/12). Durante le 20 corse di velocità (07:32-07:46) nessun altro file è stato scritto sul disco.
- **Dipendenza "scrittura delle memorie":** vera. `motore.cpp:610-652` ha solo `fnxm_scrivi_v` e `fnxm_scrivi_c`, che
  scrivono `V` e `C`; le memorie sono nel vettore `M` (r. 273) e nessuna funzione C lo scrive. Anche il `.fnxm` non ha
  un valore iniziale delle memorie (r. 283: `M.assign(..., 0)`). La lettura delle memorie va (`stato()` copia `M` vivo).
- **Prima corsa senza ricerca in rete:** non serviva; nessuna fonte esterna.

## Risposte brevi

1. **Corretti?** Sì per conversioni, offset, copie, X/Z, sha256, più istanze, tipi DPI (provato). No per il segno delle
   porte (A1) e per i nomi dei registri nel C++ (M1); un caso legale non si apre (B1).
2. **Le prove provano quello che dicono?** Sì, e le versioni rotte sono prese per la ragione giusta in `prova_nomi.py` e
   `prova_largo*.sh`; in `prova_pico.sh` due controlli possono passare a vuoto (B2). I numeri tornano, tranne i 26 minuti
   (B5). Nessuna prova copre il segno delle porte, i nomi strani, X/Z e i nomi ambigui (M2).
3. **Cosa manca:** G1 fatto; G2 in parte: manca la scrittura delle memorie, e la dipendenza dal motore è vera (sopra).
   Manca anche il segno delle porte (A1), che il piano non nomina ma che "stesse porte" vuole. Le uscite costanti
   potrebbero entrare in G1 (B4).
4. **Errori nuovi:** A1, M1, B1, B3.

## Come ho seguito la skill

`review/SKILL.md` letto per intero, con `sections/preamble.md`, `plan-completion.md`, `full-workflow.md`,
`review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, `checklist.md`, `references/blocker-gate.md`,
`secondary-flows.md`, `specialist-dispatch.md`, tutti i 12 file di `specialists/`, e di QA `sections/exploratory.md`,
`scope.md`, `templates/functional-report-template.md`.

- **Passo 0-1:** base = `28fe850f^` (il commit è il bersaglio). `gstack-skill-start` (la domanda sulla telemetria non
  fatta: sessione senza utente). `gstack-review-precision select --all-specialists`: `DIFF_LINES 1895`, `PR_TYPE mixed`,
  modo multi-agente. `Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting.` Per le regole del compito (nessun altro
  agente) li ho applicati io, uno per uno, sullo stesso diff: data-migration, design e state-machines non applicabili
  (nessuno schema, nessuna interfaccia grafica, nessuna macchina a stati di approvazioni); security: M1 (codice nel C++,
  con il ragionamento sul confine di fiducia); performance e maintainability: i due consigli; api-contract: A1 (il
  contratto "stesse porte"), B1; testing: M2, B2; simplification: B3; cross-cutting ed edge-case (inline, "defensive-security
  and chaos engineer"): A1, M1, B1, fronte al tempo 0.
- **Passo 1.5 (piano):** `PLAN COMPLETION AUDIT`: G1 generatore [DONE] `genera.py`; porte oltre 64 bit [DONE] (largo,
  1-200 bit); DPI-C sopra `libmotore.so` [DONE]; G2 lettura per nome [DONE]; G2 scrittura dello stato [PARTIAL]
  (registri e ingressi sì, memorie no, dipendenza vera); "stesse porte" [PARTIAL] (A1). Scope Check: REQUIREMENTS
  MISSING (memorie, segno), nessuna deriva. Diff read: full (24 file).
- **Passo 3.5:** `gstack-gate-diff`: `listed=3 eligible=3 inspected=3 tagged={RH-13:3}`: sono i `# noqa: E402` degli
  import dopo `sys.path` in `genera.py`, `programma.py`, `prova_nomi.py`; non spengono nessuna prova. `Gate edits: 3
  listed, 3 read, 0 findings`. Parole vietate: nessun elenco. `gstack-approval-classes`: non controllato (manca
  `origin/<base>`). Learnings: 0.
- **Passo 4.7 (QA):** 14 sonde registrate con `gstack-qa-evidence` (`/home/claude/agw/rev-g12-gstack1/qa/`, verdetto
  `fail` per A1, M1, B1); le 12 di fumo più 2 di rilettura di A1. Costruzioni di Verilator lanciate una alla volta;
  `misura_velocita.sh` non lanciato.
- **Passo 4.8:** audit dei casi limite fatto inline. Codex: `CODEX_MODE: not_installed`, voce esterna non disponibile
  (il revisore esterno lo chiede il chiamante a parte).
- **Calibrazione:** la porta di precisione di gstack (`gstack-review-precision gate`) tiene A1 e M1 come `CRITICAL`
  nella scala a due voti di gstack (difetti di comportamento provati). Nella scala del progetto ho messo A1 ALTO (silenzioso,
  codice comune) e M1 MEDIO (silenzioso solo con un nome scritto a mano; dalla strada Verilog si vede).
- **Passo 5.8:** registro scritto con `gstack-review-log` (`issues_found`, 2 critical gstack, 6 informational,
  `completed: true`); un primo registro con 0 critical, scritto prima della porta di precisione, è superato da questo.
- **Passo 5 (correzioni):** nessuna: revisione di sola lettura come chiesto.
