# K1, giro 4: revisore esterno (commit 5d2945c3, contro 1a405848 e 653ecef1)

**Esito: PULITO.** Critici 0, alti 0, medi 2, bassi 0.

Le correzioni del giro 3 funzionano. Restano due buchi: la pulizia degli spazi in `regola.py` vale solo per le righe della taglia, e in `space_large.py` i "due modi" per la memoria in 1 core su 4 sono in parte lo stesso conto.

## Rilievi

### 1. MEDIO: uno spazio in più nella riga dell'instradamento fa dire "V4" a un circuito non collegato
**Dove:** `lab/rtl-fpga/core-v4-shell/regola.py:201` e `:224` (`read_run`).
`as_printed` è usata solo in `from_run`, riga 253, per la taglia. `read_run` legge ancora il testo com'è, mentre l'impronta lascia passare spazi doppi, tabulazioni e caratteri non ASCII. È lo stesso difetto del medio del giro 3, corretto in un punto solo. C'era già in 653ecef1.

**Prova** (`/tmp/rev10b/ex.py`, comando vero `regola.py --corsa FILE 1`): 8 × 8 core, `post_route`, `collegato tutto=0`, riga finale che dice "NON COLLEGATO TUTTO".

| Riga nel file | Risposta |
| --- | --- |
| intatta | NON RIESCE: strada B |
| `collegato  tutto=0` (spazio doppio) | **V4: si tiene il core v4** |
| tabulazione al posto dello spazio | **V4: si tiene il core v4** |
| un carattere invisibile (U+200B) prima di `instradamento` | **V4: si tiene il core v4** |

Mettendo un carattere in ogni punto di 7 corse (`/tmp/rev10b/t.py`), cambia anche altro:
- `ERROR: [Place` o `build|tempo_scaduto` rovinati: "SENZA NUMERI: si rilancia, non conta come tentativo" invece di "NON RIESCE";
- tempo massimo con il circuito già instradato: "V4" invece di "NON SI DECIDE NIENTE";
- `INIZIO` o `errori=` rovinati: il programma si ferma con un errore di Python (qui non decide niente, quindi non fa danno).

**Perché non è alto:** serve un file rovinato proprio in quella riga. Con il file intatto la risposta è giusta.
**Correzione, provata in una copia** (`/tmp/rev10b/regola_fix.py`): l'impronta resta sul testo originale, tutto il resto si legge da `as_printed(text)`: alla riga 201 `re.finditer(..., as_printed(text), re.M)`, e in `from_run`, dopo `read_run`, `text = as_printed(text)`. Risultato: in tutte le corse rovinate la risposta è la stessa del file intatto, o "NON SI DECIDE NIENTE"; `--prova` passa, e 133.407 risposte su file intatti non cambiano. Pulire il testo prima dell'impronta invece non va bene: una lettera accentata da sola fra due spazi cambierebbe l'impronta. In `check_runs` conviene mettere un carattere in ogni punto di ogni corsa, non in tre punti scelti.

### 2. MEDIO: `space_large.py` dice "the two ways agree: same memories" anche con numeri sbagliati per la memoria in 1 core su 4
**Dove:** `lab/rtl-fpga/cl-v4-merge/space_large.py:101-102` (e la frase alle righe 6-8 e 119).
Le righe con la memoria in 1 core su 4 sono 6 su 9. Lì la differenza dalla memoria in ogni core (`change`) è calcolata una volta sola, dai pezzi `core without memory` e `core, 32,768 words`, e sommata uguale ai due modi. Il confronto quindi non la può controllare. Il commento dice "Second way: only whole CLs", e per quelle righe non è vero.

**Prova** (`/tmp/rev10b/sl.py`: il programma vero, con numeri finti al posto di Yosys), 324 core, 16.384 parole in 1 core su 4:

| Pezzo rovinato apposta | Che cosa stampa | Esito |
| --- | --- | --- |
| nessuno | Block RAM 92,9 %, URAM 50,6 %, nei due modi | agree, rc 0 |
| `core without memory` senza Block RAM e senza URAM | **Block RAM 27,8 %, URAM 20,2 %, nei due modi** | **"the two ways agree: same memories", rc 0** |
| `core, 32,768 words` con 9 URAM e 9.000 LUT | URAM 121,5 % e LUT 102,9 % nella riga da 32.768, nei due modi | **"the two ways agree: same memories", rc 0** |
| `core` con 5 Block RAM (controllo) | i due modi sono diversi | NOT PASSED, rc 1 |

Lo stesso vale per lo scambio, che però il commento dichiara ("added to both").
**Perché non è alto:** non ho trovato un numero sbagliato oggi. Le URAM con la maschera sono già contate a 8 × 8 da un'altra prova (80 e 96). Le Block RAM e le LUT di quelle righe invece non hanno un secondo conto.
**Correzione:** aggiungere due CL intere piccole con la maschera, per esempio 2 × 2 con memoria in 1 core, a 16.384 e a 32.768 parole (parametri `W` e `MEM_MASK` di `fnx_cl`), e controllare che la CL 2 × 2 più `change` le ridia: stesse memorie, LUT entro il 5 %. Se non si fa, la riga finale e il commento devono dire che per quelle 6 righe il secondo modo non è indipendente.

## Che cosa ho provato, senza problemi
- **`regola.py --corsa`, 133.407 risposte** (`/tmp/rev10b/eq.py`): 3 modi di finire la build, 5 DCP, 3 stati dei fili, 3 errori, 3 clock, con e senza memoria, `rifatte` 0-2, 7 taglie, core contati uguali o diversi da quelli chiesti.
  - Righe nel formato del 24/12, e 64 core giusti: 0 risposte diverse da quelle di 653ecef1.
  - Taglia diversa da 64, o chiesta e contata diverse: 89.667 risposte, nessuna con un verdetto della tabella o "strada B".
- **Medio e basso 4 del giro 3:** chiusi. Spazi doppi, tabulazioni e caratteri invisibili nella riga della taglia danno "ne ha 324"; 64 core con la maschera sbagliata danno "NON SI DECIDE NIENTE".
- **`fino_opt`:** passa a 4 × 2 e a 8 × 8. Con il `regola.py` di 187ee8ad, quello con l'errore, **fallisce** come deve. `fai_aws.py --controlla` passa.
- **`prova_design.py`:** se una delle due taglie non si prepara, la prima o la seconda, l'errore esce e la cartella dell'altra non resta (preparazione finta).
- **`space_large.py`, raccolta e consegna:** letto il circuito, nessuna loro memoria dipende dal numero di core; con N crescono solo registri e scelte. Quindi andare avanti con la retta oltre 128 non può nascondere un salto di Block RAM. Un errore del 20 % sulla consegna da 128, o una Block RAM in più nella raccolta da 256, si vedono (rc 1).
- **Workflow:** con una cartella di cache nuova, `yowasp-yosys -V` compila e scrive davvero il file (1 minuto e 24 secondi qui). Il codice di `yowasp_runtime` lo scrive senza protezione, quindi il passo prima delle prove serve.
- `regola.py --prova` e `make_rtl.py --check` passano.

## Che cosa non ho provato
- `space_large.py` con Yosys vero: gira altrove. Il suo risultato non l'ho visto, quindi questo "pulito" riguarda il metodo e non i numeri finali.
- Tutti gli altri casi di `test_macchina.sh`, `prova_design.py` intera con Yosys, `test_aws_finto.sh`, `prova_rapporti.py`.
- Il file vero della sintesi del 24/12: nel repository non c'è; ho usato righe nello stesso formato.
- Vivado vero: non si può gratis.

Copie e prove in `/tmp/rev10b`. In `/tmp/rk3` non ho cambiato niente. Nessuna spesa, nessuna macchina accesa.
