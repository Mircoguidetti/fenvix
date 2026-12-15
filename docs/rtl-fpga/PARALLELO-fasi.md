# Quali fasi del piano FPGA partono in parallelo (15/12/2026)

Cosa ha verificato / cosa NON ha verificato:
- **Calcolato (STIMATO, perché parte da durate stimate; il calcolo è controllato in due modi):** il conto dei giorni, fatto da `lab/rtl-fpga/parallelo/parallelo.py` sui lavori di
  `lavori.csv` e rifatto in un secondo modo indipendente (`parallelo_awk.sh`: rilassamento ripetuto e simulazione a passi di 0,1
  giorni): stesso risultato per totali, fine di ogni fase, picchi e conto con 2-3 sessioni. Questa sessione ha una macchina sua (4 core, 15 GB, clone proprio, MISURATO); che le altre sessioni ne abbiano una
  propria non l'ho misurato: è RIPORTATO dalla descrizione dell'ambiente (container isolato per sessione).
- **STIMATO:** tutte le durate (vengono dal `PIANO-v3.md` e da `STIMA-fasi-0-1.md`, divise lavoro per lavoro qui sotto).
- **Non dipende da noi:** quanto ci mette AWS a dare la quota F2 e quando Mirco dice sì alle spese (contati 0 giorni).

## Risposta in breve

**Sì, quasi tutto può andare in parallelo.** Il piano messo in fila dura 145 giorni (STIMATO). Con i lavori a 0 € in
parallelo dura **90,8 giorni: 54 giorni guadagnati** (STIMATO, stesso risultato nei due programmi). Se in più Mirco dice sì ad anticipare
la misura 3a (73,93 € STIMATO, spesa che il piano fa comunque, solo prima), dura **83,8 giorni: 61 giorni
guadagnati**. Il SoC grande su r7i invece resta dov'è: anticiparlo vale 0 giorni (STIMATO, stesso risultato nei due programmi). Bastano **2 sessioni** di lavoro insieme per avere quasi tutto il guadagno (85,0 giorni
con 2, 83,8 con 3: STIMATO, stesso risultato nei due programmi).

**Cosa deve aspettare, sempre:** il cuore della fase 2 (generatore di istruzioni → programma degli scambi → confronto
con Verilator). È il cammino critico: non si accorcia mettendo più persone, solo lavorando meglio lì.

## Fase per fase: cosa parte quando e perché

Tutti i giorni di questa tabella sono STIMATI (durate del piano), con i giorni di calendario calcolati dai due programmi.

| Fase | Può partire | Deve aspettare | Motivo tecnico |
| --- | --- | --- | --- |
| 0 | già fatta | - | resta solo il sì di Mirco per account e domanda di quota: **va dato subito**, perché l'attesa della quota corre in parallelo |
| 1 | subito | - | dentro la fase: Chipyard (2,4 g) non usa il convertitore, quindi va in parallelo a convertitore, interprete e divisore. Fase 1 da 12 a 8,4 giorni |
| 2 | durante la fase 1, dal giorno 4,8 | l'interprete di FNX-IR (il generatore anche il divisore, pronto al giorno 6,0) | le istruzioni del core servono solo le operazioni di FNX-IR, non i Rocket. Il modello C++ (3 g) va in parallelo al generatore. Il confronto finale aspetta il Rocket grande |
| 3a | subito dopo la quota e il sì di Mirco | niente di tecnico | il circuito di misura è nostro e piccolo, non usa il compilatore. Margine: deve finire entro il giorno 29,8, quindi la quota può arrivare fino al giorno 22,8 senza ritardare nulla |
| 3 (parte a 0 €) | dopo le istruzioni del core (giorno 6,8) | - | il core in RTL si scrive e si prova con Verilator appena le istruzioni sono decise |
| 3 (sintesi, a pagamento) | - | fine della fase 2 (primo numero + margine, giorno 29,8) **e** misura 3a | numero di core e frequenza si scelgono con efficienza e scambio misurati (`soglia_fase3.py` del piano v2, citato dal piano v3 ma non presente nel ramo): sintetizzare prima vuol dire spendere alla cieca |
| 4 (runtime a 0 €) | dopo 3a e il primo numero della fase 2 | - | il runtime si scrive e si prova contro il modello software; la prova sulle FPGA vere (3,5 g) resta dopo la fase 3 |
| 4 (SoC grande su r7i) | dopo la fase 3 | il compilatore finito e la fase 3 | tecnicamente basta il compilatore, ma anticiparlo vale 0 giorni e il numero di core si fissa in fase 3: si rischierebbe di compilare due volte |
| 4 (sintesi e misura) | - | fase 3 finita | servono core che funziona su 1 FPGA |
| 5 (primitive a 0 €, 7 g) | dopo la fase 2 | - | il piano stesso dice che le primitive si provano nel modello software |
| 5 (riscv-tests e DPI a 0 €, 7 g) | dopo la fase 3 | SoC grande compilato | il benchmark del piano gira sul SoC grande, che si compila dopo la fase 3 |
| 5 (prova in FPGA, 7 g) | - | fase 4 | serve il SoC grande sulle 8 FPGA |
| 6 (riga di comando e CI, 7 g) | dopo la fase 2 | - | si attaccano al modello software, poi alle FPGA |
| 6 (prova di un estraneo, 7 g) | - | fasi 4 e 5 | serve il prodotto vero |

## Le corsie di lavoro (formato gstack)

Ogni lavoro di `lavori.csv` sta in una sola corsia (35 lavori: 17 + 14 + 4).

- **Corsia A (cammino critico dello scenario con 3a anticipata, stampato da `parallelo.py`):** F1_STRUM → F1_CONV →
  F1_INTERP → F2_ISA → F2_GEN → F2_SCAMBI → F2_CONFR → F2_NUMERI → F2_MARGINE → F3_SINT → F3_FPGA → F3_REV → F4_SINT →
  F4_MISURA → F4_REV → F5_FPGA → F6_DEMO.
- **Corsia B (a 0 €, tranne F4_RT_HW e F4_SOC che usano ore già nel piano):** F1_PICO, F1_DIV, F1_CHIP, F1_ROCKP,
  F1_ROCKG, F2_MODELLO, F3_RTL, F4_RT_CODICE, F4_RT_HW, F4_SOC, F5_PRIM, F5_TEST, F5_DPI, F6_CLI.
- **Corsia C (spesa, con il sì di Mirco):** A3_PREP, A3_SINT, A3_MISURA, A3_REV (misura 3a).
- **Con 2 sessioni** (85,0 giorni, STIMATO, stesso risultato nei due programmi) la corsia C non ha una sessione sua: i suoi lavori
  si infilano nelle due sessioni quando una è libera. Con 3 sessioni (una per corsia) si arriva a 83,8.
- **Punti di incontro:** fine fase 1 (Rocket grande), fine fase 2 (primo numero: da qui si decide la spesa della fase 3).
- **File condivisi tra corsie (da fissare e versionare prima di dividersi):** il formato FNX-IR e il file delle istruzioni
  del core. Una modifica a uno dei due passa da revisione, perché tocca tutte le corsie.

## Rischi del parallelo, con il costo

1. **Core in RTL scritto prima del primo numero (ALTO, 0 €).** Se la fase 2 va sotto 3× e l'alternativa C cambia le
   istruzioni, una parte del core si rifà: al massimo 10,5 giorni (STIMATO), cioè si torna al tempo del piano in fila
   per quel pezzo. Nessun euro perso.
2. **Misura 3a prima del primo numero (MEDIO, 73,93 € STIMATO).** È la stessa spesa del piano, fatta prima. Si
   spreca solo se la fase 2 finisce nell'alternativa E (obiettivo su 1 FPGA): anche lì le 8 FPGA servono per la
   regressione parallela (alternativa B della fase 4), quindi la misura resta utile. In cambio la fase 2 lavora con
   lo scambio misurato invece che con l'intervallo 0-10 µs.
3. **Quota F2 lenta (MEDIO).** Se arriva dopo il giorno 22,8 dal via della fase 1, ogni giorno in più è un giorno di
   ritardo (scenario con spesa anticipata). Per questo il sì su account e domanda di quota serve adesso.

**Non sono d'accordo con una cosa che sembra ovvia:** mettere in parallelo anche generatore di istruzioni e programma
degli scambi. Il programma degli scambi deve sapere in quale ciclo ogni core calcola ogni valore: è il risultato del
generatore. Farli insieme vuol dire rifarli. Restano in fila.

## Numeri (programma `lab/rtl-fpga/parallelo/parallelo.py`, secondo modo `parallelo_awk.sh`)

| Scenario | Giorni (STIMATO) | Settimane | Fine fase 2 | Fine fase 4 (numero vero) | Sessioni insieme (max) |
| --- | --- | --- | --- | --- | --- |
| Piano in fila | 145,0 | 20,7 | giorno 40,0 | giorno 110,0 | 1 |
| Parallelo a 0 € | 90,8 | 13,0 | giorno 29,8 | giorno 76,8 | 4 (2 bastano: 90,8) |
| Parallelo + misura 3a anticipata | 83,8 | 12,0 | giorno 29,8 | giorno 69,8 | 5 (2 danno 85,0) |

Conti: giorni di calendario dal via della fase 1, fase 0 esclusa (già fatta), le revisioni gstack e del revisore
dentro ogni lavoro (fase 1: +20% su ogni lavoro, come i 2 g su 10 della stima). Le durate in fila coincidono con il
piano (fase 1: 12 g della stima; fasi 2-6: 28, 7, 35, 28, 21, 14 g del piano v3).

Divisioni che il piano non scrive (STIMATE, con il motivo):
- fase 2: 25 g di lavori + 3 g di margine = 28 g, le 4 settimane del titolo del piano (il testo dice 2 g di margine:
  con 2 i tre totali calano di 1 giorno, il conto con 2 sessioni di 0,3);
- fase 3: 3,5 g di revisione = 35 g del piano meno i 31,5 g dei lavori elencati (il piano dice 2-3 g: il resto è
  margine);
- fase 4: 1,5 g di revisione = 28 g del piano meno i 26,5 g dei lavori elencati;
- fase 5: la prova in FPGA (display, finish, memorie e DPI sull'hardware) prende la terza settimana intera, 7 g,
  invece di pochi giorni, perché è la prima volta che il testbench gira sul motore vero e lì escono gli errori; i
  14 g a 0 € (primitive 7, riscv-tests 4, DPI 3) restano nel modello software, come dice il piano.

Effetto sulla regola dei 4 mesi (17,4 settimane): in fila il numero vero arriva alla settimana 15,7; in parallelo a 0 €
alla settimana 11,0 (STIMATO).

## Revisione gstack (plan-eng-review, letta dal codice di gstack) e revisore esterno

Skill: `plan-eng-review` di gstack (clonata da github.com/garrytan/gstack e seguita dal file `review-sections.md`; gli
script di gstack non sono installati, quindi niente telemetria né registro). Punti di approvazione: deciso da Claude,
da rivedere.

- **Scope Challenge:** domanda singola, nessun piano nuovo; si riusano le durate del piano v3 e della stima.
- **1. Architettura:** dipendenze e punti unici di rottura. Punto unico: la catena generatore → scambi → confronto
  della fase 2 (cammino critico in tutti gli scenari). Contratti tra corsie: FNX-IR e file delle istruzioni, da
  versionare prima di dividersi (aggiunto sopra).
- **2. Qualità:** due programmi brevi; la parte che conta (le dipendenze) sta in un solo file dati, `lavori.csv`.
- **3. Test:** ogni corsia si verifica contro Verilator con l'hash dello stato a ogni ciclo, come nel piano: le corsie
  parallele non aggiungono un tipo di test nuovo.
- **4. Prestazioni:** ogni sessione ha un container suo (RIPORTATO; 4 core e 15 GB MISURATI in questa): Chipyard e il convertitore
  non si rubano CPU.
- **Modi di rottura:** core in RTL da rifare se cambiano le istruzioni (rischio 1); quota F2 lenta (rischio 3).
- **Corsie (worktree parallelization strategy):** sezione "Le corsie di lavoro".

Revisore esterno (un'altra istanza di Claude con solo i file e la domanda):

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 0 | 2 | 3 | pulito |
| 2 | 0 | 1 | 0 | 4 | non pulito, corretto |
| 3 | 0 | 0 | 1 | 2 | pulito; corretti riga fase 5 ed etichette |
| 4 | 0 | 0 | 1 | 4 | pulito; corsie ora con tutti i 35 lavori, attese della fase 2 e della sintesi precisate, revisione fase 3 spiegata |
| 5 | 0 | 0 | 0 | 1 | **pulito**, nessuna correzione: il BASSO (i 3 g di margine della fase 2 stanno sul cammino critico; se non servono, si guadagnano fino a 3 g in più) è una scelta prudente già scritta |

Rilievi del giro 1, tutti corretti: alcuni numeri (2 sessioni, picchi, fine di ogni fase in fila) erano rifatti da un
solo programma: ora `parallelo_awk.sh` li rifà tutti; etichette mancanti nella tabella fase per fase; rimando a una
sezione vuota; corsie (3) e sessioni (2) non spiegate; la prova della fase 5 dipende anche dal SoC grande compilato
(dipendenza aggiunta, nessun numero cambia).

Rilievi del giro 2, corretti: (ALTO) anticipare il SoC grande su r7i vale 0 giorni ma chiedeva circa 143 € prima del
tempo: tolto dallo scenario, il SoC resta dopo la fase 3; (BASSO) margine della fase 2 e divisione della fase 5 ora
spiegati; `soglia_fase3.py` non è nel ramo, detto nel testo; 60 h di r7i in 2 giorni vengono dal piano e non stanno sul
cammino critico.
