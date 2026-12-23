# Revisore esterno: piano e programmi della rimisura (23/12/2026)

Letti: `PIANO-RIMISURA.md`, `rimisura.py`, `rimisura.sh` e i programmi che usano. Non letti gli altri rapporti di `gstack/`. Non lanciati: sr1, br1, br6 e `rimisura.sh` vero. Prove in `/tmp/rip-rim-e`.

## Rilievi provati
1. **MEDIO. Il piano B non si può fare come è scritto.** Dice: se un VCPL peggiora oltre il 4% "si rifà con più giri (`--migliora` 30, come la corsa lunga)". Rocket piccolo e grande girano **già** con 30 (`rifai.sh` r. 10, `PIENO`; `argv` in `vincolo-br1_k128_Lf4_s4-gruppo-n4.json`):
   si rifarebbe la stessa corsa. Solo il 6 core parte da 10 (r. 14), e la sua corsa lunga ha anche `--migliora-affina 10` (r. 12). In più `rimisura.py ... --migliora 30` risponde "unrecognized arguments".
   *Correzione:* limitare il piano B al 6 core con le opzioni `LUNGO` (r. 12) e dare a `rimisura.py` un modo per passarle; per gli altri due scrivere valori più alti di 30 / 150 / 15 oppure "si usa il numero nuovo".
2. **BASSO. "Si salva il calendario" non succede.** All'errore `rimisura.py` esce con `SystemExit` prima di `scrivi_tsv` e di `ora['cap']`: provato su PicoRV32 k 4 senza correzione, resta solo la riga d'errore, nessun `.tsv`.
   *Correzione:* salvare `d` con `corsia_lr10.salva` prima di fermarsi, o togliere la frase.
3. **BASSO. Il Rocket grande è già alla soglia.** 1,057 × 747 = 789,6 e il numero di oggi è 789: basta **1 ciclo** in più, non "tanto". Per il 6 core la soglia confronta Lf 4 corto con Lf 2 lungo (corto contro corto: 1,057 × 1.902 = 2.010).
   *Correzione:* scriverlo nel piano, così un 790 non sembra una sorpresa (`registri/RISULTATI.md` r. 255 lo dice già).
4. **BASSO. "Con `con_catene` ci sono solo lr10 e PicoRV32 k 4" è impreciso.** `risultati/primo.txt` ha già la divisione con `con_catene` dei tre Rocket (0 spezzati nel primo calendario). Manca il VCPL, quindi la misura non è doppia. *Correzione:* "con un VCPL ci sono solo...".
5. **BASSO. `rimisura.sh`, se una corsa si rompe.** Provato con un Python finto: esce con 1 ma non stampa niente (l'errore è solo in `$T.sr1.log`) e le altre due corse continuano da sole. Una cartella relativa finisce dentro il repo, perché `cd` viene prima di `T=$1`.
   *Correzione:* aspettare tutte e tre, stampare la coda dei log rotti, chiedere un percorso assoluto.

## Cosa ho provato e tiene
- **Stessa corsa:** PicoRV32 k 16 rifatto: 200 / 200 / 160, "uguale", Verilator 2.774 letture e 1.232 uscite, 0 diverse, 48 s. Le opzioni vengono da `corse()` e `vincolo.py`, come nella corsa pubblicata. Le impronte dei tre chip in `/tmp` sono quelle dei `.json`.
- **La correzione agisce:** su PicoRV32 k 4 i tre calendari passano da 1 a 0 spezzati su 16 (anche in awk) e passano tutti i controlli. Il programma poi si ferma alla fine perché manca il numero pubblicato: k 4 non è fra le tre corse.
- **I controlli vedono l'errore:** senza correzione si ferma con "riporto"; tolto anche il conto dei legami, `ricontrolla.py` lo ferma da solo. Un guasto nei registri (`--guasto 6`) fa fallire la prova in Verilator e il programma esce con 1.
- **Il secondo conto ferma lo script:** con legami spezzati finti stampa "il secondo conto non torna" ed esce con 1.
- **`con_catene` non unisce catene estranee:** nei tre Rocket nessun riporto viene da una `SET`; ogni `LLD` sta prima delle `LST`, come chiede `ricontrolla.py`.
- **Numeri del piano:** 674, 789, 1.851, 10.427, 704 / 789 / 1.935, 6 / 9 / 21 minuti e circa 4 GB (232 + 442 + 3.386 MB) tornano con i file.

I programmi sono pronti da lanciare; va corretto il piano B prima di doverlo usare.
NON PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO
