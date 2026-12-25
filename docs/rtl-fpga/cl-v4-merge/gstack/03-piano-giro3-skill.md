# Piano, giro 3: `plan-eng-review` (24/12/2026)

Prove in `/tmp/pr3`, copia del commit cbeade43, con Yosys 0.72 e tclsh 8.6.

## Rilievi

**1. MEDIO (9/10). L'avviso sulla memoria tace proprio quando serve.**
Il piano la confronta con "il più lento degli altri numeri". Prova: `regola.py` più le due righe del piano.

| S | oggi | scambio | host | memoria | Risposta | Avviso |
| --- | --- | --- | --- | --- | --- | --- |
| 230 | 230 | 230 | 168 | 170 | V4, si corregge la porta dell'host | **nessuno** |
| 160 | 240 | 240 | 240 | 165 | SOTTO, si corregge la v4 e si rifà la sintesi | **nessuno** |

Nel secondo caso si paga una sintesi con la memoria ancora a 165.
Correzione: confrontarla con lo stesso C della regola, `min(oggi, scambio)`, al più 250. I due casi vanno in `--prova`.

**2. BASSO (9/10). In `stima_yosys.py` "l'anello diventa lo scambio" non basta.**
Il conto è somma 8 × 8 + (CL intera 2 × 2 − somma 2 × 2), con l'anello contato 1 e 1 (riga 41). Lo scambio sta nel top, non nella CL intera, quindi si cancella: mancano 18.407 LUT (misurate: 16.926 + 1.368 + 113), su 143.038 di oggi.
Correzione: per lo scambio 1 nella 8 × 8 e **0** nella 2 × 2. Via anche la classe `prova`.

**3. BASSO (7/10). Sotto `WRAPPER/CL/` non è tutto nostro.**
C'è `SH_DDR`, di AWS: lo mette il top, e `ddr_io_train.tcl:25` lo chiama `WRAPPER/CL/SH_DDR`. Con il piano va in "altro", cioè in S. Prova con Vivado finto e un percorso lì dentro a 192 MHz: oggi S 238,1 e V4; con il piano S 192,3 e **SOTTO**. Yosys non lo vede, perché legge un modulo vuoto.
**Non verificabile:** se con la DDR spenta restano registri. Il file è cifrato.
Correzione: `SH_DDR/` in classe `host`, con una cella finta nella prova.

**4. BASSO (9/10). Il guasto scelto per `space.py` lo fa cadere, non fallire.**
Tolto `ram_style` da `mem` nel file vero, il controllo "no ram_style on the data" non trova più il testo: `AssertionError (..., 0)`, prima di scrivere i conti.
Correzione: `space.py` controlla prima il core vero, poi i circuiti rotti apposta.

## Il giro 2 è chiuso?
| Rilievo | Esito |
| --- | --- |
| Shell di AWS nel numero della v4 | chiuso: con percorsi della shell a 192 MHz, S resta 238,1 |
| Motivo per togliere `im` | in parte: rilievo 1 |
| Percorso più lungo con K1 | chiuso: due limiti e un guasto |
| Guasto adatto a `space.py` | in parte: rilievo 4 |
| 65.536 parole | chiuso |

## Sezioni della skill
- **Ambito:** accettato (deciso da Claude, da rivedere).
- **Architettura:** 1 e 3. **Codice:** 2. **Prove:** 1 e 4. **Prestazioni:** niente.
- **Guasto silenzioso:** il rilievo 1.
- **In parallelo:** no, stessi file.
- **Seconda opinione:** la lancia chi ha chiesto la revisione.
- Registri della skill: non scritti.

**critici 0 / alti 0 / medi 1 / bassi 3: pulito**
