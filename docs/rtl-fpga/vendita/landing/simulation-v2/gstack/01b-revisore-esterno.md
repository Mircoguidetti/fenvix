# Revisore esterno: piano della pagina Simulation v2 (23/12/2026)

**Verdetto: PUÒ PARTIRE.** Nessuna collisione. I rilievi 1 e 2 (ALTO) toccano il significato della figura: si correggono nel
piano prima di disegnarla. Menu, stile, testi di apertura e cartella possono partire subito.
Conteggio: 0 CRITICO, 2 ALTO, 4 MEDIO, 1 BASSO.

## Collisioni e affermazioni: controllate, vere
- `git fetch origin claude/agenti`: punta remota `06f84c77`, uguale alla copia locale. `git ls-tree -r --name-only
  origin/claude/agenti` su `vendita/landing`: nessun file in `simulation-v2/`; `git status --short`: solo quella cartella.
- `2a69735a` esiste ("Home Opus: da 4x a 5.5x...", 23/12 16:29 UTC). `git log 2a69735a..origin/claude/agenti -- vendita`: dopo
  sono cambiati solo i file di `simulation/`, non la home. La copia dal commit è quindi ancora la home di oggi.
- Workflow: i due filtri `paths` elencano solo file sotto `lab/rtl-fpga/`. Un push di questa cartella non li fa partire.
- "Diverso dalla home": chip con 8 FPGA, giornata, diff CI e forma d'onda ci sono davvero in `home-v3-opus/index.html`.
- Memoria della macchina come unica via fra le FPGA: vero (`PIANO-v4.md` r. 98).

## Rilievi
1. **ALTO. La figura mostra il caso lento e la pagina lo spiega come quello veloce.** Il piano (§1.2) mette il testbench sulla
   CPU all'inizio e alla fine di **ogni** ciclo. `PIANO-v4.md` r. 58: la velocità vale se "il banco di prova non interviene a ogni
   ciclo"; r. 537-538: con il banco a ogni ciclo 1,25-2,3× (cocotb) e 1,4-2,1× (UVM), stimati, non 5.5x. Un ingegnere Verilator
   chiede subito quanto costa quel viaggio CPU-FPGA. **Correzione:** il testbench parte una volta, poi molti cicli di fila
   sulle FPGA, poi il testbench rilegge (N cicli o finché un segnale cambia, r. 534). La figura ingrandisce un ciclo di quella corsa.
2. **ALTO. L'ordine "calcolo, poi scambio, poi lettura delle uscite" non è quello del motore.** Core v4, scelto da Mirco il 23/12:
   "manda e riceve mentre calcola" (`PIANO-v4.md` r. 400; anche la strada B di riserva manda mentre calcola, r. 463); i lotti prendono il posto "dello scambio in un blocco solo a fine
   Vcycle" (`isa-v4/ISA-v4.md` r. 198). Anche con il contratto v2 le uscite si leggono a fine Vcycle **prima** dello scambio
   (`contratti/ISA.md` §6). **Correzione:** valori che partono dalle righe durante il calcolo e arrivano alle altre fasce; le uscite
   vanno al testbench in parallelo, non dopo lo scambio.
3. **MEDIO. §1.4, "pochi thread contro centinaia di processori, in scala di numero", fa dedurre un numero falso.** 266 core × 8
   FPGA = 2.128 (`PIANO-v4.md` r. 49); contro 32 thread (esempio) sono 66 volte, contro il 5.5x dichiarato. I processori sono a
   16 bit (`ISA.md` §1) e il clock conta al massimo 250 MHz (r. 471). **Correzione:** scrivere accanto che ogni processore è
   piccolo e più lento di un core di CPU, e che il guadagno viene dal lavorare insieme con poco scambio.
4. **MEDIO. Righe della figura.** "Decine di righe, una riga è un processore", ma sono 266 per FPGA e il §1.4 dice "centinaia": la
   pagina si contraddice. **Correzione:** etichetta "a sample of the processors on each FPGA", o tutte le righe.
5. **MEDIO. La tabella "uguale / cambia" (§1.5) non ha righe nel piano e nessuna prova ne controlla la verità.** Manca un
   cambio vero: lo stato morto si toglie e "quei registri non si possono più guardare nel debug" (`PIANO-v4.md` r. 52-54).
   **Correzione:** scrivere le righe nel piano, ognuna con la fonte, compresa questa; prova: ogni riga ha la sua fonte.
6. **MEDIO. Destinazioni del menu non definite.** Le voci Product, Security, Pricing e Docs della home sono ancore interne
   (`href="#compiler"`, `#debug`, `#ci`, `#security`, `#pricing`); copiate qui non trovano la sezione, e le altre pagine non
   esistono (`git ls-tree`: nessuna cartella compiler, debug, ci, security, pricing, docs). La prova §4 lo prende, ma il piano
   non dice dove mandarle. **Correzione:** decidere l'indirizzo (home + ancora) e provare che l'id esista davvero.
7. **BASSO. Prova '"4x" o "5x" da soli: 0' ambigua.** `grep -P '\b[45]x\b'` trova anche "5.5x faster" (falso allarme) e non
   trova "3x faster" né "5×". **Correzione:** estrarre ogni `[\d.]+\s*(x|×|&times;)` e accettare solo `5.5x`.

## Le prove possono fallire?
Sì per scorrimento, etichette, prima schermata, senza JavaScript, menu e console. No per la verità dei testi: nessuna prova
copre i rilievi 1-5. A 360 px, 4 parti affiancate avrebbero circa 82 px l'una: il piano deve dire come si impila la figura.

## Non verificato
Se un altro thread stia lavorando adesso fuori da git (si vede solo ciò che è stato inviato). Nessuna pagina provata: non esiste ancora.
