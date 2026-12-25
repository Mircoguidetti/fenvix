# K1, giro 5: revisore esterno (commit 9ec866d0, contro 5d2945c3 e 653ecef1)

**Esito: PULITO.** Critici 0, alti 0, medi 1, bassi 2.

I cambi a `regola.py` e `space_large.py` reggono. I numeri di `RISULTATI.md` §2 sono quelli dei file dei risultati e dei registri di GitHub. Il medio riguarda il confronto con il 92 %: usa quante Block RAM ha la FPGA secondo una stima vecchia, mentre nel repository c'è il numero della sintesi vera del 24/12.

## Rilievi

### 1. MEDIO: "il 92 % è confermato" usa 1.680 Block RAM libere, ma la sintesi del 24/12 ne riporta 1.644; e le LUT libere si sanno
**Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` §2, "256, 266 e 324 core" (righe 100, 108, 111); `lab/rtl-fpga/cl-v4-merge/space_large.py:22` e `:131`; `lab/rtl-fpga/core-v4-shell/stima_yosys.py:29`; `aws/lancia.sh:41` (da `aws/fai_aws.py:49`).

**Prova.** `docs/rtl-fpga/lavori-lanciabili/SINTESI-V4-24-12.md:22-25` e `lab/rtl-fpga/lavori-lanciabili/synthesis_numbers.csv` (commit b15845b4, già nel ramo prima di K1) danno le risorse libere per la parte nostra, lette da Vivado: **1.644 Block RAM, 1.034.432 LUT, 800 URAM** (RIPORTATO da screenshot). Il 92 % dell'incarico è calcolato su quelle: `synthesis_speed.txt:54` dice 1.507,5 Block RAM, e 1.507,5 / 1.644 = 91,7 %. K1 conta 1.560 e divide per 1.680.

| Core | Block RAM, come scritto | su 1.644 | LUT, come scritto (di tutto il chip) | su 1.034.432 |
| --- | --- | --- | --- | --- |
| 256 | 74,6 % | 76,3 % | 48,9 / 50,4 % | 61,6 / 63,6 % |
| 266 | 77,3 % | 79,0 % | 53,8 / 52,3 % | 67,8 / 66,0 % |
| 324 | 92,9 % | **94,9 %** | 64,5 / 63,3 % | **81,3 / 79,7 %** |
| 350 | 99,8 % | **102,0 %** | 68,2 % | 85,9 % |

Quindi tre frasi non reggono:
- "Il 92 % dell'incarico è confermato: 92,9 %": numeratore e denominatore sono tutti e due diversi, e si compensano. Sulla stessa base il conto di K1 dà 94,9 %;
- "quante ne tiene la shell qui non si sa": è scritto nel repository;
- "A 350 core [...] per il conto ci stanno": con 1.644 il massimo dello stesso conto è 342. `lancia.sh` vero (`FNX_LOCALE`, `FNX_SOLO_USERDATA=1`) con 7 × 49 = 343 core risponde "taglia: 7 x 49 core [...] circa 1645.5 Block RAM" e va avanti; lo stesso con 14 × 25 = 350 (1.677).

**Perché non è alto.** A 324 core il risultato non cambia: ci sta, le Block RAM restano il limite, ed è sopra la soglia del 90 % in tutti e due i casi. Le taglie fra 343 e 350 non sono previste. E non è provato che lì Vivado non ci riesca: il 24/12 ha messo parte di raccolta e consegna nelle URAM, e con le sue 49,5 Block RAM fisse invece di 102 il conto a 350 dà 1.624,5, il 98,8 %.
**Correzione:** in `stima_yosys.py` 1.644 Block RAM e 1.034.432 LUT libere, con la fonte e "RIPORTATO"; in `space_large.py` le percentuali su quelle; in `lancia.sh` il limite a 1.644 (342 core), con i casi al limite di `test_aws_finto.sh:248-249` rifatti. In `RISULTATI.md`: "94,9 %, contro il 92 % dell'incarico; la differenza è nelle memorie di raccolta e consegna, che Yosys conta tutte come Block RAM e Vivado in parte come URAM". I conteggi non vanno rifatti: cambia solo il denominatore.

### 2. BASSO: "le righe della sintesi del 24/12 danno le stesse frasi di prima", ma quelle righe non le ha lette nessuno
**Dove:** `RISULTATI.md` §2, riga 4 della tabella, e la riga 4 del §1.
**Prova:** `git log --all -S'S=238.4'` non trova niente: la riga vera della regola non è mai stata nel repository. `SINTESI-V4-24-12.md:3` dice che il file è sul computer di Mirco. `regola.py --prova` usa righe finte nello stesso formato (`regola.py:267`, S=130, oggi=200). L'incarico, punto 4, chiede proprio le righe finte adesso "e sul file vero quando c'è": la prova è quella giusta, è la frase che dice di più.
**Correzione:** "righe finte nel formato del 24/12: stesse frasi di prima. Il file vero non è ancora arrivato: si prova quando c'è".

### 3. BASSO: "visti da ogni prova che legge quel file" non è vero per 32.768 parole
**Dove:** `RISULTATI.md` §2, riga "un guasto messo nel file vero del core".
**Prova:** ho messo quel guasto (`RIGHE = W > 16384 ? 4096 : (W + 3) / 4`) in una copia di `fnx4_core.sv`. `run_tests.py --quick sizes:0`, che legge quel file, dice "**ALL PASSED**": con memorie fino a 16.384 parole il circuito è lo stesso. `fault_in_real_file.py:29-30` lancia una prova sola per quel guasto (`wide-memory:0`) e due per la coda (`model`, `pair-e2`). Il registro di GitHub conferma quelle tre, e solo quelle. Il guasto della coda invece `sizes:0` lo vede.
**Correzione:** "la coda sbagliata, vista da `model` e `pair-e2`; 32.768 parole che diventano 16.384, viste da `wide-memory`".

## Domanda 1: i due programmi
- **`regola.py`, 342.880 file rovinati:** 6 modi di finire × 4 taglie, 20 pezzi (spazi, tabulazioni, caratteri invisibili, a capo, cifre) aggiunti o messi al posto di un carattere, in ogni punto. La risposta è quella del file intatto oppure "NON SI DECIDE NIENTE": 0 decisioni diverse, 0 arresti. Senza taglia, le risposte su file intatti sono uguali a quelle di 653ecef1.
- **La sua prova vede la correzione:** tolta la pulizia in `read_run` o in `from_run`, `--prova` fallisce.
- **`space_large.py`:** con i numeri di `space_large.txt` al posto di Yosys ridà il file parola per parola. Rovinando un pezzo alla volta, tutti gli errori sulle Block RAM si vedono. Anche tutti quelli sulle URAM, tranne nello scambio, che entra uguale nei due modi, come è scritto. Le LUT di `core without memory` si vedono dal 20 % in su: il medio del giro 4 è chiuso.

## Domanda 2: i numeri di §2
- **`tests.txt` e `faults.txt` contro i registri della corsa 51701565621:** 321 righe, tutte presenti. 192 guasti: 188 visti e 4 che non cambiano niente. 2.042 programmi per ogni confronto, 13.804.280 cicli, 0 sbagliati. `guasti4.py` 179 su 179.
- Dal commit 9dc83739 nessun file del circuito è cambiato.
- **Tabella delle taglie grandi rifatta** con un programma mio dai pezzi: LUT, Block RAM e URAM uguali. Anche 3,2 % e 3,3 % sono giusti.
- **Percorsi, 248 LUT, 180.127 LUT, 390 Block RAM, 80 e 96 URAM, 3.523 maschere:** uguali ai file.
- **Contati nelle prove:** 51 taglie fermate e 3 che partono, 12 errori in `prova_design.py`, 16 in `prova_rapporti.py`.

## Domanda 3: le prove di chiusura
| Punto | C'è? | Che cosa ho rifatto |
| --- | --- | --- |
| 3 | sì | passano `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh` (tutti i casi), `test_collect.py` (756 situazioni) e `prova_design.py` (2 taglie, 12 errori visti) |
| 4 | sì, con righe finte | `regola.py --prova`; il file vero manca (rilievo 2) |
| 6 | sì | registri di GitHub e `space.txt`: 4,5 Block RAM e 2 URAM per core, percorso confrontato con E2 e spiegato |
| 7 | sì | letti `memory_mask.txt` e i registri di `wide-memory` (6 programmi, e il rifiuto del caricatore) |
| 8 | sì | il conto c'è, per memorie e LUT; il confronto con il 92 % va corretto (rilievo 1) |

## Da sapere, non è un rilievo
"Una CL di 6 × 6 non ci passa" è scritto solo in `RISULTATI.md` e nel commento di `space_large.py`: nei risultati non c'è un registro che lo mostri. Non l'ho provato, perché le CL intere erano escluse.

## Che cosa non ho provato
`space.py`, `stima_yosys.py`, `space_large.py` con Yosys vero, `memory_mask_check.py`, e le parti "core, memory" e "clean" che stanno ancora girando. Il file vero del 24/12. Vivado vero.

Copie e prove in `/tmp/rev11b`. In `/tmp/rk5` non ho cambiato niente. Nessuna spesa, nessuna macchina accesa, nessun processo altrui fermato.
