# Revisione gstack `review` (completa) di lr10-fnxir, giro 3 (22/12/2026, commit c824278c)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO. `@@GIRO3@@` non è giudicata: è la riga di questo giro.
Sola lettura: nessun file del repo cambiato, a parte questo rapporto. Prove in `/tmp/rev3-gstack` (cartella temporanea).

## Da correggere

**1. BASSO: "bastano circa 104 MHz a 266 core" vale solo per il seme 1** (`RISULTATI-LR10.md` §4, sotto la tabella). Con la formula del
documento e i t_x dei due file `otto-*-coppie.txt`:

    seme 1: 3074 / (35,96 - 6,380) = 103,9 MHz
    seme 2: 3164 / (35,96 - 6,288) = 106,6 MHz; a 104 MHz il margine è 0,975, sotto 1

Lo stesso vale per l'host con la barriera attiva: la frase dà 2,45-2,64, il seme 2 dà 2,40-2,57 (`otto-senza-morti-s2-k266-coppie.txt`).
La conclusione non cambia. *Correzione:* "circa 104-107 MHz (due divisioni)" e "2,40-2,64 (266, due divisioni)".

**2. BASSO: non è scritto che Verilator e il convertitore leggono il Verilog con definizioni diverse** (`RISULTATI-LR10.md`, "La conversione
è giusta sul 3x3"). È la seconda metà del rilievo 2 del revisore esterno del giro 2: la prima (togliere `SYNTHESIS` da `prepara.sh`) è fatta,
questa no. `grep -n SYNTHESIS` su programmi e documento trova solo `prova_verilator.py:108`, cioè solo il lato Verilator.
Il risultato resta giusto: nei file del 3x3, dentro `ifndef SYNTHESIS` ci sono valori iniziali a caso, `$error`, `$fatal` e `$fwrite`, e 0 `assign`.
*Correzione:* "Verilator con `SYNTHESIS` definita, il convertitore no: cambia solo stampe, controlli e valori iniziali a caso".

**3. BASSO: la nota nuova di `matrice_otto.sh` (r. 16-17) può essere falsa.** Scrive "stesso VCPL di quelle senza" ogni volta che c'è
`spostamento_non_fatto`. Ma `riassumi` scrive quella riga anche quando la FPGA più lenta è stata spostata e la seconda no, che è l'uso descritto in
`pezzi_lr10.py` r. 9-10. Prova con i JSON veri e uno spostamento finto sulla FPGA 6 (3.074 → 2.800):

    spostamento_non_fatto FPGA 5 / vcpl 2823 / vcpl_senza_sposta 3074
    # lo spostamento non è stato fatto: le righe 'con lo spostamento' hanno lo stesso VCPL di quelle senza
    con lo spostamento (VCPL 2823) ... senza spostamento (VCPL 3074)

I 5 file salvati sono giusti (lì i due VCPL sono uguali). *Correzione:* scrivere la nota solo se `vcpl` e `vcpl_senza_sposta` sono uguali.

## Rilievi del giro 2

| Rilievo | Stato |
| --- | --- |
| gstack 1 / esterno 1: piano B dall'host | Corretto: 2,45-2,64 e 2,89-3,11 come nei file, e detto che la barriera attiva non è misurata |
| gstack 2: 14.650 parole | Corretto: "ne leggono circa 11.200", le altre nessuno |
| gstack 3 / esterno 2: `SYNTHESIS` | Corretto in "Limiti"; manca la differenza con Verilator (rilievo 2) |
| gstack 4 / esterno 4: 5,78 GB | Corretto nel documento e in `compila_coda.sh`; è il numero di `coda6.log` |
| gstack 5: 2.187 e 3.889 | Corretto al §6 punto 5 ("il 3.889 è del chip intero e resta") |
| gstack 6 / esterno 5: limiti della prova nel motore | Corretto: senza stato morto, memorie da 0, 20-41%, guasto nell'interprete |
| gstack 7: solo 2 FPGA per lr10 com'è | Corretto in tutti e due i punti |
| gstack 8: tre scritte vecchie | Corretto; la nota di `matrice_otto.sh` va stretta (rilievo 3) |
| esterno 3: 833 e 437 somme | Corretto |

## Confermati (rifatti da me)

- **Seme 2:** `riassumi` sugli 8 JSON ridà `compila-10x10-senza-morti-s2-k266.txt` identico; `matrice_otto.sh` ridà identico il suo `otto-*`:
  VCPL 3.164, t_x 2,70-6,29, margine 2,34-2,63 e 3,52-3,94. `pacchi.awk` ridà 2.827 parole.
- **Parole in un terzo modo, dagli ingressi `x:` dei pezzi compilati:** per FPGA 310 301 512 227 743 217 290 227, uguali alle colonne della matrice (seme 2,
  2.827 in tutto); lo stesso con il seme 1 (3.239). Anche le operazioni dei pezzi sono quelle della divisione.
- **`riassumi` con i pezzi del seme 2 e la matrice del seme 1** si ferma, uscita 1.
- **Seme 1:** i 2 file `compila-10x10-senza-morti-k*` e i 4 `otto-*` rifatti identici; `conti_lr10.py` e `.awk` uguali al file salvato.
- **64 core:** la matrice 8 × 8 è uguale, casella per casella, a quella dei file `oggi-k*` di A2; stesso FNX-IR (sha cc58e734), 34.865 e 15.694.
- **Somme in fila**, contate da me su `p0.fnx`: 437 (`va`) e 833 (`sa`).
- **`togli_morti.py`** sul 3x3: stesso file e stessa stampa.
- **Prova nel motore a 128 core** rifatta: VCPL 1.664, 2.653.400 confronti, 0 diversi, 2.839 su 13.247, come nel file salvato.
- I conti della riga del motore tornano: 700 cicli, 9.286.900 confronti, 20-41%. I conteggi del §7 sono quelli dei quattro rapporti.
- `PIANO-v4.md` r. 69-71 e `corsia-calendario/registri/RISULTATI.md` r. 107 dicono ancora quello che il documento cita.
- Nessun segreto nel diff (ricerca di chiavi e token).

## Aperti

- Divisioni, conversioni e compilazioni di lr10 non rifatte: superano i 3 GB di questa revisione. Letti i JSON e i file salvati.
- Il 3x3 a 266 core nel motore è stato provato e fermato dal tetto di memoria (scritto in `esegui-motore-3x3.txt`; il documento dice solo "non 266 o 320").
  Si chiude rifacendolo a macchina libera.
- La barriera attiva sulla F2 e le 8 FPGA insieme: servono le FPGA, il documento lo dice.

## Passi della skill

| Passo | Fatto o saltato |
| --- | --- |
| Avvio, telemetria, registri, impostazioni, apprendimenti | Saltati (impostazioni e telemetria) |
| 0-1 Base e diff | Fatto: `057b2e53~1..HEAD`, 67 file, 2.551 righe; correzioni da `feb4fcfe`, 18 file |
| 1.5 Piano e scope | Fatto a mano su A3 di `N4-MEMORIA.md` e sui rilievi del giro 2: niente fuori tema |
| 2 Lista di controllo; 2.5 commenti di bot | Lista applicata (tipo: application); 2.5 saltato (niente PR) |
| 3.4 Coda versioni, slop scan, ricerca sul web | Saltati (niente PR; nessun fatto esterno da controllare) |
| 3.5 Gate e termini vietati | Fatto: 19 elencati sul ramo, 19 ispezionati dallo strumento; gli 8 di questo lavoro sono `# noqa: E402` in file nuovi. Termini: nessuna lista. Lo strumento scrive il suo elenco in `~/.gstack` |
| 4 Revisione critica | Fatta |
| 4.5 Specialisti (`--all-specialists`) | Liste applicate da me, senza sottoagenti: reliability e cross-cutting (1, 3), maintainability (2); testing, simplification, performance, security: niente. State-machines, api-contract, data-migration, targeted, design: non c'è materia |
| 4.7 Prove | Fatte da riga di comando (sopra); browser: non serve |
| 4.8 Casi limite | Fatto da me: divisione scambiata, spostamento fatto a metà. Revisore esterno: lo lancia un'altra sessione |
| 5 Correzioni, 5.0 codice condiviso, 5.8 registro | Saltati (sola lettura); codice condiviso: nessuna proposta |

Gate edits: none detected (nessun gate allentato nei file di questo lavoro)
