# Revisione gstack `review` (completa) di lr10-fnxir, giro 2 (22/12/2026, commit aae9b10c)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 1 MEDIO, 7 BASSO. Non giudicati, perché in corso: `@@C64B@@`, `@@REVISIONI@@`, seme 2.
Sola lettura: nessun file del repo cambiato, a parte questo rapporto. Prove in `/tmp/rev2-gstack` (cartella temporanea).

## Da correggere

**1. MEDIO: "lo scambio diretto serve davvero" non segue dai dati** (`RISULTATI-LR10.md` r. 148-150). Il testo guarda solo lo scambio
dall'host con la barriera che dorme (22,8 µs). Gli stessi file di risultati danno anche la barriera ad attesa attiva
(`otto-senza-morti-k266-coppie.txt`, 250 MHz):

    PCIM diretto:                          2.41-2.70
    con l'host BAR4, barriera attiva 1 µs: 2.53-2.64
    con l'host BAR4, barriera attiva 2 µs: 2.45-2.55

A 320 core: 2,98-3,11 e 2,89-3,01, contro 2,84-3,19 diretto. Cioè con lr10 il piano B arriva al 3× quasi come lo scambio diretto. La
barriera attiva è STIMATA, non misurata sulla F2 (`lab/rtl-fpga/fase3a/RISULTATI.md` r. 104-112; sulla macchina di sviluppo 0,57-1,28 µs con 4 thread).
*Correzione:* "con la barriera misurata non si arriva; con una barriera attiva di 1-2 µs (STIMATO, da misurare sulla F2) anche il
piano B dall'host arriva, a 2,45-2,64 (266) e 2,89-3,11 (320)".

**2. BASSO: 14.650 parole non vanno tutte ai due contatori** (r. 112-113; la frase viene dal giro 1, che contava registri interi). Rifatto
parola per parola su `p0.fnx`, seguendo chi legge ogni bit:

    tutte 18806, lette da altro 4148, lette solo dai contatori 11160, lette da nessuno 3498
    registri letti solo dai contatori: 14650 parole, di cui lette davvero 11158

Quindi i contatori leggono circa 11.200 parole (50% di 22.233). Le altre circa 3.500 arrivano insieme ai loro registri `anticipa/...` e non le legge
nessuno: sono quelle del §4 (lì 3.206, contate dopo `legalizza`; io conto prima, sul FNX-IR del pezzo: da dove venga la differenza di 292 non l'ho cercato). La causa resta giusta:
senza i contatori spariscono tutte e 14.650. *Correzione:* "14.650 parole ci sono solo per i due contatori; ne leggono circa 11.200, le
altre le aggiunge il nostro compilatore e non le legge nessuno (§4)".

**3. BASSO: `SYNTHESIS` non è in `prepara.sh`** (r. 44). `grep -n SYNTHESIS prepara.sh converti_lr10.py prova_verilator.py` trova solo
`prova_verilator.py:108`. La conversione (`prepara.sh` r. 17) passa solo i tre `..._COND=0`, come il Makefile di Parendi. La conclusione (stampe e
controlli spenti) resta giusta. *Correzione:* togliere `SYNTHESIS` da quella riga, o dire che è solo nella prova contro Verilator.

**4. BASSO: il picco di una compilazione è 5,78 GB, non 5,68** (r. 164). `/tmp/lr/10x10m/coda6.log` r. 1: "310 s, picco della memoria di
tutti i processi insieme 5.78 GB" (FPGA 6 a k 320; il suo `picco_mib` è 5.504, cioè 5,77 GB, già in `compila-10x10-senza-morti-k320.txt`).
5,68 è il picco delle altre corse. Anche `compila_coda.sh` r. 4 va aggiornato: dice "5,1-5,6 GB" e "due insieme [...] tre prove fermate", mentre
il documento ora dice una prova con 3 insieme e due con 2.

**5. BASSO: "2.187, non 3.889"** (r. 183, e r. 89). Il 3.889 di `luce-giro4` non è sbagliato: è il 6 core intero con il compilatore di oggi. La
catena di 204 istruzioni c'è anche nella conversione nuova (tabella in `01b`), e 2.187 si ha solo togliendo lo stato morto, cosa che il
compilatore non fa ancora (§6 punto 1). *Correzione:* "accanto a 3.889 (chip intero) scrivere 2.187 (senza stato morto)".

**6. BASSO: limiti della prova nel motore non scritti** (r. 23-25). Da `esegui_motore.py` r. 5-8 e dal suo file di risultati:
- è il 3x3 **senza stato morto**, a k 64 e 32;
- negli "stati a caso" le memorie partono da 0;
- cambiano almeno una volta 5.180 e 5.381 elementi su 13.247 (circa 40%), 2.672 (20%) nella corsa con reset;
- il guasto è un registro cambiato nell'interprete, non nel programma compilato: prova che il confronto funziona, non quanto copre.

*Correzione:* una riga con questi quattro punti.

**7. BASSO: per lr10 com'è sono compilate solo 2 FPGA su 8, e non è scritto** (r. 132-139). `compila-10x10-intero-k320.txt` ha solo le FPGA 0
e 1, a k 320. "Non ci arriva" resta giusto: il VCPL della macchina è almeno 31.918, quindi 0,19-0,25 è il massimo. Anche r. 17 ("il
VCPL di ogni FPGA, 16 compilazioni") vale solo per lr10 senza stato morto. *Correzione:* dirlo in tutti e due i punti.

**8. BASSO: tre scritte nei file rimaste a prima delle correzioni.**
- `togli_morti.py` r. 1: "lo stato che nessuno può vedere" (nel documento corretto in "che non arriva alle uscite").
- `misura_lr10.py` r. 13: "il minimo per qualunque impacchettamento" (nel documento ora "se i registri viaggiano interi").
- `otto-senza-morti-*.txt`: righe "con lo spostamento (VCPL 3074)" e "(VCPL 2607)", ma lo spostamento non è stato fatto (`spostamento_non_fatto FPGA 6` e
  `FPGA 5`). Basta una nota nella prima riga, che scrive `matrice_otto.sh`.

## Rilievi del giro 1

| Rilievo | Stato |
| --- | --- |
| gstack 1 / esterno B1: 85% del traffico | Corretto; la nuova frase va precisata (rilievo 2) |
| gstack 2 / esterno M2: stampe e controlli spenti | Corretto; resta il nome del file (rilievo 3) e `togli_morti.py` r. 1 (rilievo 8) |
| gstack 3: programmi mai eseguiti | Corretto, con la prova del 3x3 nel motore (limiti: rilievo 6) |
| gstack 4: 6-7 minuti | Corretto: 8-9; il più lento è 493 s |
| gstack 5: 9,1 GB | Corretto: 10,22 e 8,60, come nel file |
| gstack 6: due compilazioni insieme | Corretto nel documento, non in `compila_coda.sh` (rilievo 4) |
| gstack 7: `riassumi` non controlla la divisione | Corretto e provato: con la matrice di lr10 com'è si ferma, uscita 1; con quella giusta uscita 0 |
| gstack 8: convertitore di oggi | Corretto: file salvato, "provato sul 3x3" |
| esterno M1: causa del 3.889 | Corretto, con misura nuova (parole: rilievo 5) |
| esterno B2: minimo e 3.206 parole | Corretto nel documento, non in `misura_lr10.py` (rilievo 8) |

## Confermati (rifatti da me)

- **Tabella del §4:** `riassumi` sui 16 JSON ridà i due file `compila-10x10-senza-morti-k*.txt` identici; `matrice_otto.sh` ridà identici i 4 file
  `otto-*`. A mano: 2,41-2,70, 2,84-3,19, 104 MHz. 32-47 minuti = somma dei secondi (1.930 e 2.839).
- **`pezzi_lr10.py` rifatto sul 3x3:** stesse caselle, FPGA 0 a k 32 = 1.398, come nel file salvato.
- **`togli_morti.py` con un altro seme (77):** 30 cicli, 398.010 confronti, 0 diversi.
- **Prova nel motore:** i conti tornano (13.267 × 500 = 6.633.500).
- **Le parole che nessuno legge** vengono tutte da registri `anticipa/...`.
- **6 core:** lo sha del file compilato è quello di `/tmp/lr/3x3m`; k 256, L 14, 1 FPGA, come in `L_brocket6.json`.
- **Verilog:** 3.713 righe con `$fatal`, 933 con `$fwrite`; `debug_tsc` e `util_ctr` stampati in `Router.sv` r. 427-437 e presenti fra i tolti; il Makefile di Parendi per lr10
  include quello con i tre `..._COND=0`.
- **Lo spostamento può solo abbassare il VCPL:** `sposta_piu_lente` lo tiene solo se scende.
- `PIANO-v4.md` r. 69-71 e `corsia-calendario/registri/RISULTATI.md` r. 107 dicono quello che il documento cita.

## Aperti

- 64 core, altri semi: da rivedere a corse finite.
- Non rifatti, letti nei file salvati: conversione, divisioni e compilazioni di lr10, prova contro Verilator, prova nel motore e 6 core a k 256 (memoria e tempo).
- "Con 2 insieme fermate due volte": le uscite non ci sono, il documento lo dice. Non si può controllare.

## Passi della skill

| Passo | Fatto o saltato |
| --- | --- |
| Avvio, telemetria, registri, impostazioni, apprendimenti | Saltati (impostazioni e telemetria) |
| 0-1 Base e diff | Fatto: `057b2e53~1..HEAD`, 59 file, 2.155 righe; correzioni da `131340d4`, 17 file |
| 1.5 Piano e scope | Fatto a mano su A3 di `N4-MEMORIA.md` e sui rilievi del giro 1: niente fuori tema |
| 2 Lista di controllo; 2.5 commenti di bot | Lista applicata (tipo: application); 2.5 saltato (niente PR) |
| 3.4 Coda versioni, slop scan, ricerca sul web | Saltati (niente PR; nessun fatto esterno da controllare) |
| 3.5 Gate e termini vietati | Fatto: 15 elencati sul ramo, 15 ispezionati dallo strumento; gli 8 di questo lavoro sono `# noqa: E402` in file nuovi. Termini: nessuna lista. Lo strumento scrive il suo elenco in `~/.gstack` |
| 4 Revisione critica | Fatta |
| 4.5 Specialisti (`--all-specialists`) | Liste applicate da me, senza sottoagenti: testing (6), maintainability (3, 4, 8), reliability e cross-cutting (1, 2, 5, 7); simplification, performance, security: niente. State-machines, api-contract, data-migration, targeted, design: non c'è materia |
| 4.7 Prove | Fatte da riga di comando (sopra); browser: non serve |
| 4.8 Casi limite | Fatto da me: divisione scambiata in `riassumi`, seme diverso, parole non lette. Revisore esterno: lo lancia un'altra sessione |
| 5 Correzioni, 5.0 codice condiviso, 5.8 registro | Saltati (sola lettura); codice condiviso: nessuna proposta |

Gate edits: none detected (nessun gate allentato nei file di questo lavoro)
