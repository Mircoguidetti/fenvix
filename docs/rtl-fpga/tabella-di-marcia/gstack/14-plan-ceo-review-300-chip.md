# plan-ceo-review (HOLD SCOPE), prova su 300 chip, 24/12/2026

**Esito: NON PULITO. 0 CRITICO, 3 ALTO, 3 MEDIO, 3 BASSO.** Fuori discussione: la condizione di Mirco, il 5,5× e il 2,45× con UVM.

P3 = `PROVA-300-CHIP.md`, TM = `TABELLA-DI-MARCIA.md`, PT = `../traduttore-radice/PIANO.md`, W = `works.csv`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i file citati; `calendar.py` rifatto, uguale a `calendar.txt` e `calendar-late-use.txt`; `calendar.awk` dà gli stessi inizi e fini; `campaign.py` e `campaign.awk` danno le stesse righe di `campaign.txt`; somme e giorni rifatti a mano.
- **NON verificato:** le fonti web di P3 (nessuna rete in questa revisione); quanti chip si fermeranno davvero; quanti chip stanno in una FPGA.
- **Skill:** gstack non è installato qui, letto e seguito a mano. Saltati: script di avvio, registri, telemetria, domande e voce esterna (vietati altri agenti: il revisore esterno va lanciato a parte). Le correzioni sono raccomandazioni **decise da Claude, da rivedere**, non applicate.

## Risposta alla domanda
- **La condizione di Mirco è rispettata?** Nella struttura sì: chip diversi, correzione alla causa, tutto rifatto, esame su chip mai visti, niente vendita se non passa. Nelle regole non ancora: A2 e A3.
- **È fattibile?** Come lavoro sì, quasi tutto gratis. Oggi c'è un solo chip intero passato dal traduttore nuovo, e P3 lo dice. Le date suppongono però un esame che, con i numeri del piano stesso, di solito non passa (A1).
- **4 mesi:** onesto. 21/04 meno 16/04 = 5 giorni, 06/05 meno 16/04 = 20. `PIANO-v4.md` §8 dice davvero che ci si può fermare solo se bloccati in fase 3 o 4.
- **Totali:** 1.958 + 393 = 2.351 e 4.027 + 630 = 4.657, giusti. Manca il costo del secondo esame (M2).

## Rilievi

### A1. ALTO. Le date danno l'esame per passato, ma con le ipotesi del piano quasi sempre non passa
- P3: il caso "con intoppi" "suppone una causa di errore per ogni chip che si ferma". `campaign.txt`: `fix,trouble,stopped 64,causes 64`.
- Se ogni chip che si ferma ha una causa sua, correggere i 200 non aiuta i 100 nuovi: se ne fermano ancora circa 7 su 22, cioè 32. La probabilità di averne al massimo 2 è 2 × 10^-14, e vale anche per il secondo esame. **Quindi il 21 aprile contraddice la propria ipotesi.**
- Caso senza intoppi (circa 25 cause per 64 fermi). Simulazione: 200 chip, si tolgono tutte le cause viste, poi 100 chip nuovi, 4.000 prove.

| Quanto sono rare le cause | Cause viste nei 200 | Fermi nell'esame | Esame passato |
| --- | --- | --- | --- |
| tutte ugualmente frequenti (il caso migliore) | 25,8 | 3,6 | 40% |
| poche comuni, molte rare (1/i) | 24,5 | 6,3 | 7% |
| come sopra, più rare (1/i^1,3) | 21,9 | 6,5 | 5% |

- Conto diretto: se il prodotto ferma ancora 2 chip su 100 l'esame passa il 68% delle volte, 5 su 100 il 12%. Se ne sbaglia 1 su 100, "zero sbagliati" passa il 37%.
- P3 non ha una condizione per **aprire** l'esame: C5 parte "dopo C4, CU e la tappa 7". Così si può bruciare l'esame, e poi la riserva, con un prodotto non pronto.

**Correzione:** (1) l'esame si apre solo se gli **ultimi 100 chip di lavoro, alla prima corsa**, danno 0 sbagliati e al massimo 1 fermo; se no altri 100 chip di lavoro nuovi, e si riprova. (2) La lista parte da almeno 500 chip. (3) Accanto a 6 marzo e 21 aprile scrivere "**se l'esame passa**, e oggi non sappiamo quanto è probabile", con i giorni per ogni lotto in più; rifare il caso con intoppi con almeno un lotto in più.

### A2. ALTO. Nell'esame non c'è nessun banco UVM mai visto
- P3, tabella dei gruppi: su 300 chip, "Con un banco UVM | 20". Passo CU: "20 chip con un banco UVM", **prima** dell'esame (W: `C5 ... after C4 CU D3`). 20 − 20 = 0 per l'esame. C5 dice solo "100 chip mai visti, sul modello e sulla FPGA".
- La prima condizione di TM chiede zero differenze "su chip veri **e test UVM veri**", e TM riporta che senza UVM per Mirco "si può buttare tutto". P3 stesso dice che dei 3 banchi pubblici provati uno solo passa il convertitore.
- Quindi l'esame può passare senza dire niente di UVM su codice nuovo.

**Correzione:** dividere i banchi: per esempio 20 di lavoro e almeno 10 tenuti chiusi per l'esame, con la stessa regola (0 esiti diversi) e il loro limite scritto (0 su 10 vuol dire solo "meno di 26 su 100"). Se non si trovano, dirlo a Mirco come limite della vendita UVM.

### A3. ALTO. L'esame può passare con poche prove vere
- "Uguale" vuole "almeno metà dei bit si è mossa". Un chip tutto uguale ma con meno di metà dei bit mossi **non ha una riga** nella tabella degli esiti.
- "Non si può dire" "si elenca a parte". Non c'è un minimo di chip conclusi. Controesempio: 60 uguali, 40 senza esito, 0 sbagliati, 0 fermi: l'esame passa, ma il limite vero è 4,87%, non "meno di 3 su 100".
- Non c'è un minimo di cicli, né di corse con ingressi diversi. Il piano dei 22 chip lo aveva (`PIANO-v1-due-lettori.md` §5.3: 3 semi, 2.000 tick, reset anche spento all'inizio, 90% dei bit di stato confrontati, ogni memoria scritta e riletta). P3 è più debole del piano che riusa.

**Correzione:** riprendere quelle regole. Aggiungere l'esito "**poco provato**". L'esame vale solo con **100 chip conclusi** (uguale, sbagliato o fermo): chi non conclude si sostituisce con il prossimo della lista estratta, e si scrive quanti sono stati. Più di 10 senza esito: esame non valido.

### M1. MEDIO. Con il limite di 30 minuti lr10, il nostro chip di riferimento, è "fermo"
- P3: è fermo chi chiede "più di 30 minuti per prepararlo"; fra i grandi mette chip "fino a lr10".
- `RISULTATI-compilatore-v4.md` §3: lr10 compilato in **4.081 s** = 68 minuti, 11,57 GB al massimo (MISURATO, con altre prove accese). Il 64 core: 594 s.
- Con 50 grandi su 300 ce ne sono circa 17 nell'esame: bastano 3 come lr10 per non passare.

**Correzione:** limite per taglia, scritto prima (per esempio 30 minuti per piccoli e medi, 2 ore per i grandi), con macchina e processi fissati; oppure un lavoro per accorciare la compilazione. Il tempo si scrive sempre al cliente.

### M2. MEDIO. Il secondo esame è nelle date, non nei soldi
- `campaign.py`: 393 € coprono 285 + 15 = 300 chip, due corse. P3: se va male "si corregge, si rifà tutto, e si fa un secondo esame".
- Solo i 100 di riserva sulla FPGA: 393 / 3 = 131 €, totale 524 €. Con i 300 rifatti una volta: 720 €. Rifatti due volte: 917 €. **Gli ultimi due superano il tetto di 630 €.**

**Correzione:** scrivere che "si rifà tutto" vale sul modello (gratis) e sulla FPGA si rifanno solo i chip toccati e i 100 nuovi (524 €, dentro il tetto); oppure alzare il tetto e chiederlo a Mirco.

### M3. MEDIO. I primi 25 chip non rispettano la regola di P3 su cosa è un chip
- P3: conta "un progetto intero con una sua funzione, non un pezzo e non una copia con altri parametri".
- Fra i 22 ci sono l'arbitro `cc_rr_arb_tree` e la FIFO `cc_cdc_fifo_gray` (due pezzi della stessa libreria), `axis_fifo`, `axis_async_fifo`, `async_bidir_fifo`. I "3 nostri" (PT 5.4) sono PicoRV32, **due PicoRV32** e `async_fifo`: il secondo è una copia, il terzo un pezzo.

**Correzione:** tenerli tutti come prova, ma contare fra i 300 solo quelli che passano la regola, e sostituire gli altri.

### B1. BASSO. La sicurezza dopo un secondo esame è più bassa
La tabella dice "meno di 3 su 100" senza distinguere. Se si passa al secondo tentativo il limite al 95% è **3,61%** (1 − (1 − 0,95^½)^(1/100)). PT 5.3 questa correzione la fa già. **Correzione:** una riga in tabella.

### B2. BASSO. La preparazione di 75 chip non è scritta
CP prepara "the other 300 chips" (W), C1 ne usa 25, C2 arriva a 100. I primi 100 a 15 minuti l'uno sono 25 ore = 3,1 giorni, dentro i 4 di C0, che nel testo ha solo regole, lista e programma. **Correzione:** scriverlo in C0, o spostarne 75 in CP (12,5 − 9,4 = circa 3 giorni; C4 ha 22 giorni di margine, quindi il lancio non si muove).

### B3. BASSO. Due frasi vecchie in TM
- Riga dell'obiettivo: "Se ci arriva si va live, sotto no". Ora le condizioni sono quattro.
- Quota: usando le 32 tardi "con gli intoppi il prodotto va oltre i 4 mesi". Ora ci va anche con la strada scelta (5 giorni contro 20).

**Correzione:** aggiornare le due frasi.

## Le sezioni della skill
**0A, premessa.** Il problema è giusto: il cliente non compra una cosa che può sbagliare. Senza la prova si venderebbe con un solo chip intero provato.
**0B, cosa c'è già.** Banco di confronto e 22 chip (traduttore), compilatore e modello, guscio UVM, regole di §5.3. Da riusare, non da rifare.
**0C.** Oggi: 1 chip → questo piano: 300 e un esame → fra 12 mesi: chip nuovi ogni mese e tutti rifatti a ogni versione. La direzione è giusta.
**0D-0E.** Modo HOLD SCOPE, chiesto da chi ha lanciato la revisione. Nessun taglio e nessuna aggiunta: le correzioni servono a mantenere la condizione già scritta.
**0I, prime ore.** Prima di scaricare il primo chip servono: esiti completi (A3), limite per taglia (M1), divisione dei banchi UVM (A2).

Righe di realtà, fatte a mano (lo script non è installato):
- REALITY: premise-table pass, stato di oggi dichiarato, `CONSEGNA.md` riga 3
- REALITY: already-done pass, nessuna campagna su chip interi, `CONSEGNA.md` "Chip interi"
- REALITY: surface-check finding, lr10 oltre 30 minuti, `RISULTATI-compilatore-v4.md:88`
- REALITY: binding-decisions finding, UVM fuori dall'esame, TM §1
- REALITY: numbers finding, date e tetto, `campaign.txt`
- REALITY: deferred-asks pass, niente issue collegate
- REALITY: pr-count n/a, nessuna pull request

**1, architettura.**
```
lista salvata -> Verilator -> estrazione a sorte -+-> 200 lavoro -> C1 C2 C3 -> [MANCA: porta A1] -> C4 -+
                                                  +-> 20 UVM (CU) --------------------------------------+-> C5 esame -> lancio
                                                  +-> 100 esame, chiusi --------------------------------+     | no
                                                  +-> 100 riserva, chiusi <------- causa corretta, tutto rifatto
```
**2 e failure modes.**

| Cosa può andare male | Coperto? | Che cosa si vede |
| --- | --- | --- |
| valore diverso senza avviso | sì, zero ammessi | esame non passato |
| rifiutato, bloccato, troppo lento | sì, ma vedi M1 | fermo |
| uguale ma pochi bit mossi | **no** (A3) | nessuna riga |
| Verilator con due risposte | in parte (A3) | elenco a parte, senza tetto |
| esame aperto troppo presto | **no** (A1) | 100 chip bruciati |
| UVM nuovo che non passa | **no** (A2) | niente: non è nell'esame |

**3, sicurezza.** Codice di sconosciuti fatto girare da noi: §5.4 di `PIANO-v1-due-lettori.md` ha già i limiti (niente `$system` e DPI, tetti di tempo e memoria). Vanno richiamati in C0. I file non entrano nel ramo: giusto.
**4, casi limite.** Vedi A3. **5, qualità.** Due programmi per ogni conto, uguali; ma tutti e due hanno le stesse ipotesi, quindi non vedono A1.
**6, prove.** Il test ostile è un chip con UVM e più clock mai visto: oggi manca (A2). **7, tempi.** Vedi M1; a 11,57 GB i chip come lr10 si compilano uno alla volta su questa macchina da 16 GB.
**8, cosa si vede.** Manca la **prima corsa** di ogni lotto: va riportata sempre, è il numero che dice se si migliora (serve ad A1).
**9, lancio.** L'esame viene prima del lancio: giusto. Dopo la correzione dei 2 fermi si rifà tutto: già scritto.
**10, lungo periodo.** Reversibilità 5 su 5. I chip d'esame già aperti diventano prove fisse: bene. **11.** SKIPPED (no UI scope).

**Non in ambito:** soglie di Mirco, le 200 versioni passate (idea del coordinatore, dichiarata), licenze di altri simulatori.
**Scelte aperte:** nessuna per questa revisione. Se si sceglie di alzare il tetto (M2) o vendere senza UVM nell'esame (A2), decide Mirco.
**Riassunto:** Step 0 fatto; sezioni 1-10 fatte; 11 saltata; 3 vuoti gravi (A1, A2, A3); voce esterna non lanciata qui.

## Come rifare la simulazione di A1
```python
import random
random.seed(1)
def sim(s, K, T=4000):                       # cause i con peso 1/i^s; si fermano 7 chip su 22
    w = [1 / (i + 1)**s for i in range(K)]; causes = stops = ok = 0
    for _ in range(T):
        seen = {x for x in random.choices(range(K), w, k=200) if random.random() < 7 / 22}
        e = sum(1 for x in random.choices(range(K), w, k=100) if random.random() < 7 / 22 and x not in seen)
        causes += len(seen); stops += e; ok += e <= 2
    return causes / T, stops / T, ok / T
for a in ((0, 29), (1, 45), (1.3, 80), (0, 30000)): print(a, sim(*a))
```
L'ultima riga (cause tutte diverse) dà 63,5 cause, 31,8 fermi nell'esame, 0 passati su 4.000.
