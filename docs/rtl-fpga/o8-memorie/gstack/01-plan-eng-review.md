# plan-eng-review di O8 (piano e codice), giro 1 (22/12/2026)

Bersaglio: `../PIANO-O8.md` e `lab/rtl-fpga/o8-memorie/{o8,misura,prove}.py`. Il piano non è stato toccato.

## Come è stata eseguita la skill
- **Fatto:** SKILL.md, preambolo e `review-sections.md`; Step 0, le 4 sezioni, uscite richieste. `gstack-skill-start` funziona
  (`SKILL_START_PROTO: 1`): niente modo degradato. Meno di 8 file, quindi niente domanda sulla complessità.
- **Saltato o non disponibile:** domande a Mirco (vietate: ogni scelta è "deciso da Claude, da rivedere"); **voce esterna: non
  eseguita** (`codex` non installato e strumento Agent assente), quindi manca un secondo parere; messaggi di benvenuto di gstack;
  /office-hours; copia del piano in questo file; Test Plan e lista JSONL (il secondo scriverebbe nel repository);
  ricerca web (nessuna dipendenza nuova); impostazione "learnings" fra progetti (non cambiata).
- **Prove:** in `/tmp/rev1/`, un processo alla volta, al più 58 s l'uno; Gemmini, FNX-IR 028ab908, **senza spostamento di
  alberi** (`sposta=False`) per stare nel minuto. Sul 64 core nessuna corsa mia: leggo solo l'uscita di quella in corso.

## Verdetto: NON PULITO. 0 CRITICO, 3 ALTO, 4 MEDIO, 3 BASSO

La struttura è giusta: `base` dà lo stesso VCPL di `oggi` (3.969), i posti fissi sono rispettati e controllati sul programma
finito, e a k 126 nessun core supera i limiti dell'ISA v2 nelle forme provate. Il modo `dopo` è credibile. Il modo `vicini`
oggi non misura quello che dichiara, e con un seme solo la differenza non si distingue dal rumore.

### ALTO
**A1. `vicini` butta via le zone e sparge le memorie.** `o8.py` r. 163-176: le memorie grandi (32.768 parole) chiedono un pezzo
vuoto; se non c'è, `_sistema` esce e chiama `_impacca`, che rifà **tutto** da zero senza guardare i legami, e non lo scrive
da nessuna parte. Prova (`sis.py`, k 80, N 4): 4 memorie da 32.768 nella zona 19 (131.072 parole); alla fine solo **9
memorie su 161** restano nella loro zona. Ripiego scattato in tutti e 3 i casi finiti: 4:80, 8:80, 8:126 (`ripiego.py`; 4:126
e 2:80 non finiti nel tempo).
Correzione provata (`corr.py`: prima le grandi, ognuna nella sua zona se ci sta, se no nella più legata):

| seme (N 4, k 80) | VCPL ora | VCPL corretto | invii ora | invii corretti |
| --- | --- | --- | --- | --- |
| 1 | 4.074 | **3.880** | 3.540 | 3.358 |
| 2 | 4.583 | **4.068** | 3.477 | 3.022 |

Da fare: mettere prima le grandi, tenere le altre al loro posto, scrivere nel JSON se scatta il ripiego e quante memorie
restano nella loro zona. I numeri `vicini` già fatti si rifanno.

**A2. Un seme solo non decide.** Il piano (punto 5) dice "altri semi" ma non quanti, né la regola. Gemmini, k 80:

| seme | 1 | 2 | 3 | 4 | media |
| --- | --- | --- | --- | --- | --- |
| base | 3.969 | 3.956 | 3.942 | 4.162 | 4.007 |
| vicini:4 | 4.074 | 4.583 | 3.942 | 4.052 | 4.163 |
| differenza | +2,6% | +15,9% | 0 | −2,6% | +3,9% |

Il seme cambia perfino il segno. In più il seme della divisione **fra** FPGA resta 1 (`dividi_fpga.py` r. 58): sul 64 core il
rumore misurato è solo quello dentro la FPGA. Da fare: scrivere prima delle corse numero di semi (proposta: 8 per Gemmini, 3
per il 64 core), stessi semi e stesso numero per ogni forma, si confrontano le mediane, e una differenza dentro la
variazione di `base` si scrive "non distinguibile".

**A3. Se la memoria finisce, `misura.py` perde configurazioni e resta appeso.** `misura.py` r. 203: `mp.Pool` non si accorge di
un processo ucciso dal kernel. Prova generale: `pool.py`, 4 compiti, uno ucciso: gli altri 3 finiscono e il programma non
esce più. Prova vera, sulla corsa del 64 core in corso (PID 9668, 6 configurazioni, limite 14 GB, circa 5 GB per processo):
`dmesg` mostra **4 processi uccisi** (10545, 10628, 10548, 10656); i sostituti 10657 e 10664 sono fermi a 0 s di CPU. Sono finite
solo `dopo:4` (2.958) e `dopo:8` (2.942); `base`, `vicini:4`, `vicini:8` e `dopo:2` non hanno lasciato uscite e la corsa, senza più nessuno
che calcola, è ancora aperta. Da fare: al più 2 processi sul 64 core, `concurrent.futures.ProcessPoolExecutor` (dà `BrokenProcessPool`) e controllo
finale che ci sia un JSON per ogni configurazione.
**Parte mia:** la prima uccisione è avvenuta senza processi miei; nelle altre tre era vivo un mio processo (0,36-0,63 GB), che
ha tolto spazio. Dopo averlo visto ho reso i miei processi i primi da uccidere; da lì nessun'altra uccisione.

### MEDIO
**M1. `libero` va in errore dopo un riparto o uno spostamento tenuto.** `registri.py` r. 218 e `sposta.py` r. 142 e 159 creano una
`Divisione` nuova senza `core_memoria`; `misura.py` r. 100 fa `set(None)`: TypeError, salvato come "forma che non sta". Prova:
`vicini:4:libero:64:1`: riparto True, `core_memoria None`. Sul 64 core a k 256 la FPGA 3 tiene lo spostamento (3.414 → 2.958), quindi
lì `libero` fallisce. Correzione: ricavare i core da `mem_core`, o ricopiare l'attributo.

**M2. Effetto totale: per N 2 i core sono altri.** 126 e 151 vengono da 420 e 504, che valgono per N 4 e 8. "1 su 2" dà 400 / 480
(N4 §3): k 120 e 144. A 126 / 151 il piano B sembrerebbe più veloce del vero. Correzione: scriverlo per ogni N.

**M3. "La stessa FPGA con più core" non è vero per i chip provati.** Gemmini a k 80 e a k 126, e il 64 core a k 256, stanno già nei
266 core di oggi, senza O8. Il passaggio 80 → 126 vale solo come modello del **carico per core** di un chip grande come lr10.
Il toro provato (12×11) è anche più piccolo di quello di 420 core (21×20). Correzione: dirlo accanto ai numeri.

**M4. `prove.py` non prova la scelta delle memorie.** Copre solo `posti`; `_dopo`, `_vicini`, `_sistema`, `_impacca` e `numeri` non hanno
prove, e così A1 è passato. La riga 3 promette "un errore messo apposta si vede", ma nel file non c'è. Correzione: un caso con
4 memorie da 32.768 nella stessa zona, che fallisca con il codice di oggi, e un guasto vero.

### BASSO
- **B1.** `km1` nel JSON di `dopo` è quello di prima di muovere le memorie: 2.749 per `base`, `dopo:4` e `dopo:8`, mentre gli invii sono
  2.266, 2.342 e 2.998. Ricalcolarlo o chiamarlo `km1_kahypar`.
- **B2.** `oggi` ignora il seme (`o8.py` r. 289-291): `oggi:0:-:80:2` dà 3.969, `base:0:-:80:2` 3.956. Rifiutare un seme diverso da 1.
- **B3.** N4 §5 chiede di rifare la prova su lr10 quando ci sarà il suo FNX-IR; nel piano non c'è scritto.

## Numeri utili (Gemmini, seme 1, senza spostamento: indicativi, vedi A2)

| forma | VCPL k 80 | VCPL k 126 | registri di rete, massimo (k 80 / k 126), limite 256 |
| --- | --- | --- | --- |
| base | 3.969 | 3.700 | 85 / 78 |
| dopo:4 | 3.963 | 3.704 | 103 / 81 |
| dopo:8 | 3.961 | non provato | 194 / non provato |
| vicini:4 (con il difetto A1) | 4.074 | 3.947 | 118 / 230 |
| vicini:8 (con il difetto A1) | 4.145 | 4.291 | 223 / 141 |

- Con `dopo:4` il costo di O8 su Gemmini è circa zero; ma da k 80 a k 126 il VCPL scende solo del 7% (3.969 → 3.704), contro il 58% di
  core in più. Il guadagno di core non diventa velocità da solo: è il numero più importante da portare a Mirco.
- 64 core, k 256 (dalla corsa in corso): `dopo:4` 2.958 contro 2.927, +1,1%; `dopo:8` 2.942, +0,5% (un seme, vedi A2).
- La versione corretta di `vicini` arriva a 247 registri di rete su 256: guardare questa colonna per ogni seme.
- Tenere fissi i posti non costa niente nel caso provato: `vicini:4` fisso 4.074, libero 4.084.

## Uscite richieste dalla skill
- **Step 0:** scope accettato com'è. **Realtà:** VCPL di confronto, sha di Gemmini, D5 (`PIANO-v4.md` r. 829) e 420 / 504 ricontrollati nei
  file; 80 × 420/266 = 126,3 e 96 × 504/320 = 151,2 rifatti. `gstack-plan-reality check` non eseguito.
- **Architettura:** A1, M1, M2, M3. **Qualità del codice:** B1, B2. **Prove:** M4. **Prestazioni:** A3. **Metodo:** A2, B3.
- **Copertura:**
  `posti` [provato, uguale a `_posti` in 60 casi, vincolo in 180] · `posti_memoria` [provato] · regola "memorie solo nei core con
  memoria" [controllata a ogni corsa in `numeri`] · `_dopo`, `_vicini`, `_sistema`, `_impacca` [MANCA] · `libero` dopo riparto [MANCA] ·
  processo ucciso [MANCA].
- **Guasti silenziosi senza prova né avviso:** 2 (ripiego di A1, configurazioni perse di A3).
- **Cosa esiste già:** calendario, registri, spostamento e unione sono quelli della fase 2, non copiati: giusto.
- **Fuori:** compilatore v4, core per FPGA dalla sintesi, frequenza con O8: il piano li dichiara STIMATI o mancanti.
- **Lavori, in ordine:** T1 fermare e rilanciare il 64 core con 2 processi (A3); T2 correggere `_sistema` con la sua prova (A1, M4); T3 fissare
  semi e regola (A2); T4 `libero` (M1); T5 testo del piano (M2, M3, B3); T6 B1 e B2. In fila, niente da fare in parallelo.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 10 issues, 2 critical gaps |
| Outside Review | codex | Independent 2nd opinion | 0 | unavailable | non eseguita |

- **OUTSIDE COVERAGE:** codex non installato, riserva interna non disponibile: nessuna copertura.
- **VERDICT:** eng review required: si ripassa dopo le correzioni.

**UNRESOLVED DECISIONS:**
- Numero di semi e regola di confronto (A2): proposta 8 e 3 semi, mediane; deciso da Claude, da rivedere
- Quale modo portare a Mirco, `dopo` o `vicini` corretto (A1): proposta tutti e due, si tiene il migliore per mediana; deciso da Claude, da rivedere
