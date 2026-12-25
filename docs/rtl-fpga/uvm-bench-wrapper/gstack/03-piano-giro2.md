**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.**

# Secondo giro sul piano del banco UVM sul guscio (25/12/2026)

- **Piano guardato:** `docs/rtl-fpga/uvm-bench-wrapper/PIANO.md` delle 10:57 (md5 `5ac345f4…`). Incarico: paragrafo 3 e testo 3 di `CONTROLLO-25-12-prossimi-lavori.md`.
- **Metodo:** gstack `plan-eng-review`, modo ridotto (clonato, non installato; niente telemetria, niente altri revisori). Le scelte sono "deciso da Claude, da rivedere".

## Le tre domande
1. **I rilievi del primo giro sono risolti nel piano?** Sì, tutti gli 11. Due lasciano una coda piccola (rilievi 2 e 3).
2. **Una correzione ha portato un errore nuovo?** Sì, uno MEDIO: che cosa si pubblica del rapporto del convertitore (rilievo 1).
3. **Se tutte le prove passano come sono scritte, l'incarico è provato?** Sì, i punti da 1 a 7. Le prove che contano sono la 3 e la 4c, con il banco vero. La 2 e la 2b da sole provano poco (rilievo 3).

## Cosa ho verificato / cosa NON ho verificato
**Verificato, con un comando:**
- `z_readers.py` sul chip: 6 fili, 6 moduli di soli fili, 102 uscite, 0 lette;
- `zero` cambia solo `DCache.sv`; nei file di `fault` non c'è nessun nome `fnx_`;
- `confronto_casuale.py` fa davvero 5 corse, perché vede un solo reset. Con 1.000 cicli il tratto più lungo fuori dal reset è 8, 169, 798, 3 e 3 cicli: la L2, che vuole 128 cicli, si apre in 2 corse su 5;
- le ore del piano: 7.655.425 cicli, 24,2 ore a 88 cicli al secondo e 30,4 a 70;
- le corse a caso su `orig`, con il programma già costruito.

**NON verificato:** nessun guscio esisteva ancora (`genera.py` stava girando), quindi niente sulle prove da 2 a 5 dal vivo. Il codice non è stato rivisto: sta ancora cambiando.

## I rilievi del primo giro
| Rilievo | Risolto? | Dove |
| --- | --- | --- |
| gstack 1, ALTO: nomi `fnx_` | sì | §1: porta `fault_sel`, controllo in `chips.sh` |
| gstack 2 ed esterno 1: cicli a caso senza minimo | sì, con due code | §2 e prove 1b, 2, 2b. Code: rilievi 2 e 3 |
| gstack 3 ed esterno 3: avvisi del convertitore persi | sì, ma nasce il rilievo 1 | §2, `convert.py` |
| gstack 4 ed esterno 2: limite di 3.600 s | sì | §6: 14.400 s, ripresa della lista; prova 6 a 20.000 cicli |
| gstack 5: fili `z` letti da nessuno | sì, rifatto il conto | prova 1c |
| gstack 6: manca il punto 7 | sì | riga 7 |
| esterno 4: agenti e ciclo della prova 5 | sì | 8 agenti, `valid` e `ready` a 1 |
| esterno 5: "uguali" non vuol dire "giusti" | sì | prova 1a: `orig` uguale alle righe salvate |

## Rilievi

### 1. MEDIO: gli avvisi del convertitore finirebbero nel repository pubblico, con i nomi interni del chip
Sicurezza 9/10. Errore nuovo, nato dalla correzione. Due frasi del piano si contraddicono:

> §2: "Il rapporto del convertitore (che cosa ha buttato, e gli avvisi) si salva con `convert.py`, e quello che si accetta va in `RISULTATI.md`."

> §5: "Il chip non ha licenza: lui, i gusci (che ne copiano i nomi), i `.fnx` e i log interi restano fuori dal repository. Nel repository vanno solo righe di esito, impronte e conteggi."

**Prova:** il rapporto vero, `/tmp/w/work/zero.wrapper/report.json`, ha 313 avvisi e 0 voci buttate. Tutti e 313 portano il percorso interno del chip (`dut/…`), cioè proprio i nomi per cui §5 tiene fuori i gusci. Seguendo §2 si pubblicano; dal repository poi non si cancella niente.
**Perché non è ALTO:** alcuni nomi di moduli sono già pubblici in `faults.py`, e nessuna prova cambia.
**Correzione:** in `RISULTATI.md` solo conteggi: quanti avvisi, di che tipo e con quali misure (per esempio "indice a 2 bit su 3 elementi: N volte"). L'elenco intero resta fuori con i log.

### 2. BASSO: il paragrafo 6 permette ancora di scendere sotto il minimo
Sicurezza 9/10. Coda del rilievo gstack 2.

> §2: "meno di 1.000 non basta, la L2 si apre solo 128 cicli dopo il reset"

> §6: "Confronto a ingressi a caso troppo lento […]: si riducono i cicli e si aggiunge la prova 2b"

**Controesempio:** con 100 cicli la L2 non si apre in nessuna corsa. È BASSO perché la riga 2 chiede 1.000 cicli, quindi la prova non passerebbe.
**Correzione:** in §6: "i cicli sono già ridotti a 1.000 e non scendono; se non basta il tempo, si scrive e si chiede".

### 3. BASSO: le corse a caso non usano mai il bus `mmio`, e il piano non lo dice
Sicurezza 9/10. Il primo giro chiedeva: "Se `mmio` resta a zero, si scrive". Nel piano non c'è.
**Prova:** corse del programma già costruito su `orig`, richieste accettate (`FP end`):

| Modo | Semi | Cicli | Memoria | `mmio` | Core 0 |
| --- | --- | --- | --- | --- | --- |
| tutto a caso | 1 | 20.000 | 2 | 0 | 456 |
| reset solo all'inizio | 1 | 1.000 | 1 | 0 | 3 |
| reset solo all'inizio | 1 | 20.000 | 1 | 0 | 3 |
| istruzioni a caso | 1, 2, 3 | 20.000 | 241, 234, 231 | 0, 0, 0 | 129, 126, 122 |

- La soglia di 100 richieste del terzo modo è giusta: passa con margine.
- Con `mmio` a zero, il guasto 4 nella prova 2b non agisce mai: lì "uguali" non dice niente su di lui. Lo prova la 4c.
- Con il reset solo all'inizio il chip si blocca: da 1.000 a 20.000 cicli i conti sono gli stessi. Quindi 1.000 cicli per il confronto sono una scelta ragionevole, ma quel confronto vede poco lavoro del chip. `genera.py` usa un altro generatore, con lo stesso tipo di ingressi: lì non l'ho misurato.

**Correzione:** scrivere questi limiti accanto alle prove 1b, 2 e 2b, e dire che `mmio` è provato dalle prove 3 e 4c.

### 4. BASSO: le ore contate non comprendono la prova 2b, che non è veloce
Sicurezza 7/10: la velocità del guscio è ancora un calcolo. §6 dice che la 2b "è veloce". Il piano conta solo le 44 corse del banco.
**Conto:** 9 coppie (una `wrap`, otto `wrapf`) × 3 modi × 3 semi × 20.000 cicli = 1.620.000 cicli sul guscio. A 70-88 cicli al secondo sono **5,1-6,4 ore** di un processore. Le 4 corse intere della prova 5 ne aggiungono 2,2-2,7, se arrivano in fondo. In tutto circa 31-40 ore, non 24-30.
**Correzione:** scrivere il totale, e che la 2b vuole 81 corse uguali su 81. Per i guasti da 1 a 7 può bastare il terzo modo.

## Nota fuori conteggio, per la revisione del codice
Il piano dice che l'impronta "si legge 1 ps prima del fronte". `fingerprint.sv` di adesso legge dentro `always @(posedge clock)`, cioè sul fronte. Non è un difetto del piano e non ho visto un errore: chi rivede il codice controlli che valga anche per il guscio, o si corregga la frase.

## Le quattro parti della revisione
Misura del lavoro: accettata. Architettura: rilievo 1. Codice: non rivisto. Prove: rilievi 2 e 3. Velocità: rilievo 4.

## GSTACK REVIEW REPORT
| Review | Runs | Status | Findings |
| --- | --- | --- | --- |
| Eng Review, giro 2 (`plan-eng-review`) | 1 | CLEAR (registro non salvato, modo ridotto) | 4: 0 critici, 0 alti |

**VERDICT:** PULITO. I quattro ritocchi sono di testo e non chiedono di rifare prove. Il rilievo 1 va corretto prima di scrivere `RISULTATI.md`.
