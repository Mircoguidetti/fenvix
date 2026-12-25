# Piano, giro 2: `plan-eng-review` (24/12/2026)

Prove in una copia in `/tmp/pr2`, con Yosys 0.72, tclsh 8.6 e il kit AWS al commit c0671419.

## Rilievi

**1. ALTO (sicurezza 9/10). La correzione su "altro" manda la shell di AWS nel numero della v4.**
Il piano dice: un nome fuori da `u_fnx` che non è dello scambio né del top va in "altro", non più in `ponte`. Ma "altro" conta come "solo v4": `rapporti.tcl:97-98` (`DA_V4` e `A_V4` contengono `altro`). E fuori da `u_fnx` c'è anche la shell:
- il circuito finale contiene la shell: `build_level_1_cl.tcl:29-37` unisce `cl_bb_routed` e la CL, che sta sotto `WRAPPER/CL`;
- la shell ha nomi come `WRAPPER/IO_SHIM/...` (`aws_clock_properties.tcl:40`);
- `rapporti.tcl:166` lo sa già: "la shell e il top: li guarda l'altra strada".

Prova: Vivado finto di `prova_rapporti.py`, stessi percorsi, più uno dalla shell allo scambio (192 MHz) e uno dentro la shell (200 MHz).

| `rapporti.tcl` | S | host | `regola.py` |
| --- | --- | --- | --- |
| di oggi | 238,1 | 192,3 | V4: si tiene il core v4 |
| come dice il piano | 192,3 | 238,1 | **SOTTO: si corregge la v4 e si rifà la sintesi** |
| con la correzione qui sotto | 238,1 | 192,3 | V4 |

Quindi un filo della shell può far pagare un'altra sintesi, o portare alla strada B. La prova prevista non se ne accorge: legge solo i registri di Yosys, dove la shell non c'è.

Correzione: tutto quello che sta fuori da `WRAPPER/CL/` resta classe `host`, e `per_pezzi` continua a saltarlo. In "altro" vanno solo i nomi sotto `WRAPPER/CL/` non riconosciuti. Anche un percorso fra shell e scambio resta `host`. In `prova_rapporti.py` si aggiungono celle finte `WRAPPER/IO_SHIM/...`: shell verso scambio, scambio verso shell, dentro la shell. S non deve cambiare. Guasto apposta: mandarle in "altro" deve far fallire la prova.

**2. MEDIO (9/10). Il motivo per togliere `im` dal confronto è sbagliato, e l'effetto è al contrario.**
Il piano dice che la memoria del programma in `emissione` "abbasserebbe il numero della strada B". Non è così. Sintesi della CL 1 × 1 di E2: dalla URAM `im` si arriva solo alla fila del programma (`prossima`, 69 fili) e alla risposta all'host (`c_rd`, 64). Con le classi di oggi il primo percorso è `solo_v4`, il secondo `host`: mai `oggi`. Quindi `im` abbassa **S**, il numero della v4.
Toglierla rende la regola più generosa. Se `im` va a 170 MHz e il resto a 230, `regola.py` oggi dice SOTTO; con `im` fuori dice "V4: si tiene il core v4". Resta la riga sulla memoria più lenta, ma il passo consigliato non chiede di correggere niente.
Correzione: riscrivere il motivo. Tenere `im` fuori si può, ma se `memoria=` è sotto il 95 % degli altri numeri il programma deve aggiungere al passo "prima si corregge la memoria", con un caso in `--prova`.

**3. BASSO (8/10). Con K1 il percorso più lungo resta senza un limite.**
Oggi `space.py` si ferma sul percorso peggiore di tutti (`if max(times) > SLOWER`). Nel piano il limite del 2 % resta solo per i percorsi che toccano la coda; quello totale è "scritto nei risultati". Così un peggioramento futuro passa in silenzio.
Correzione: un secondo limite, sul totale, fissato al valore misurato e spiegato con K1.

## Il giro 1 è chiuso?
| Rilievo | Esito |
| --- | --- |
| `fnx_cl` letto al posto del top | chiuso, ma la correzione ha creato il rilievo 1 |
| `im` in `emissione` | chiuso con un motivo sbagliato: rilievo 2 |
| percorso con K1 | chiuso in parte: rilievo 3 |
| parole di memoria, una prova sola che fallisce, `pair`, elenco dei core, 80 e 96 URAM | chiusi |

## Sezioni della skill
- **Ambito:** accettato com'è, è quello dell'incarico (deciso da Claude, da rivedere).
- **Architettura:** rilievi 1 e 2. **Qualità del codice:** niente. **Prove:** rilievi 1 e 3. **Prestazioni:** niente oltre al 3.
- **Guasto silenzioso senza prova:** uno, il rilievo 1.
- **Lavoro in parallelo:** no, sono gli stessi file.
- **Seconda opinione:** la lancia chi ha chiesto questa revisione.

**critici 0 / alti 1 / medi 1 / bassi 1: non pulito**
