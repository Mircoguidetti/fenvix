# Revisore esterno, giro 7 (A4-A2): righe cambiate in 69b65b8..91e09dc (18/12/2026)

Revisore: altra istanza di Claude, con solo i file e la domanda. Non ho letto gli altri file in `gstack/` né la
tabella "Revisione". Non ho modificato file del repo.

**Esito: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati).

## Cosa ho controllato e come

Diff: `git diff 69b65b8..91e09dc -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md`
(HEAD = 91e09dc, ramo `claude/agenti`). Fuori dalla tabella "Revisione" cambiano due punti:
`N4-MEMORIA.md` r. 29-32 (riga STIMATO in cima) e `RISULTATI-A4-A2.md` r. 109-110 ("-2E" spiegato).

1. **HDK di AWS** (`curl` di `https://raw.githubusercontent.com/aws/aws-fpga/f2/hdk/common/shell_stable/build/scripts/build_all.tcl`,
   `grep -n DEVICE_TYPE`): r. 144 `set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`. Il suffisso `-2-e` = grado -2, temperatura E.
   Giusto.
2. **DS923** (URL di Mouser letto con WebFetch; `curl` diretto rifiutato dal proxy, 403):
   - Tab. 33, FMAX_WF_NC "825 737 645 585 MHz", FMAX_RF "718 637 575 510 MHz", colonne 0,90 V (-3), 0,85 V (-2, -1),
     0,72 V (-2). Quindi 737 MHz in NO_CHANGE e 637 in READ_FIRST per il -2 a 0,85 V: giusto.
   - Tab. 2: VCCINT "0.825 0.850 0.876 V"; "For -2LE (VCCINT = 0.72V) devices: internal supply voltage 0.698 0.720
     0.742 V"; "Junction temperature operating range for all other extended (E) temperature devices" 0-100 °C.
   - Tab. 21 ("Speed Grade Designations by Device"), riga XCVU47P: "-3E (VCCINT = 0.90V)", "-2E (VCCINT = 0.85V)",
     "-1E (VCCINT = 0.85V)", "-2LE (VCCINT = 0.85V), -2LE (VCCINT = 0.72V)".
   - Quindi "-2E: grado -2 a 0,85 V, E = temperatura extended (DS923 tab. 2 e 21; la colonna a 0,72 V vale solo per i
     -2LE)" è vero e le tabelle citate lo dicono (la tab. 33 intesta la colonna solo "-2", ma tab. 2 e 21 danno 0,72 V
     solo ai -2LE: nessuna contraddizione).
3. **Conti:** 737 / 2 = 368,5 → 368; 637 / 2 = 318,5 → 318 (arrotondati per difetto, prudente). Uguali in
   `N4-MEMORIA.md` r. 31 e r. 71 e in `RISULTATI-A4-A2.md` r. 108, 112-113, 129.
4. **Etichette (`CLAUDE.md` del documento, r. 14-15 di `N4-MEMORIA.md`):** il tetto di 368 MHz è un calcolo nostro su
   dati AMD, quindi STIMATO con le due fonti RIPORTATO: giusto. I core per FPGA della variante 4 sono STIMATO anche
   nella tabella di A2 (riga 4): coerente.
5. **Coerenza con il resto:** `grep -n "versione E\|318\|368\|-2E\|0,72\|2-e"` sui due file: non resta nessun
   "versione E"; 318 compare solo come tetto in READ_FIRST, 368 come tetto con letture e scritture in cicli diversi
   (NO_CHANGE), in tutti i punti. "In breve" punto 2 (r. 70-72) dice le stesse cose della sezione A2.

## Rilievi

Nessuno provato.

Nota non bloccante (non è un errore): in `RISULTATI-A4-A2.md` r. 110-112 la parentesi "(DS923 tab. 2 e 21; ...)"
è seguita subito dalla parentesi "(RIPORTATO, HDK di AWS, ...)": si legge un po' a fatica, ma ogni fonte è al suo posto.
