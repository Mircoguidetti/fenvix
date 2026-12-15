# Stima lavoro per lavoro delle fasi 0 e 1 (15/12/2026)

Cosa ha verificato / cosa NON ha verificato:
- **Verificato oggi (MISURATO):** questa macchina ha 4 core e 15 GB di RAM; Java c'è, Verilator, sbt, CIRCT,
  KaHyPar non ci sono; i binari precompilati di CIRCT `firtool-1.165.0` si scaricano gratis da GitHub
  (`circt-full-shared-linux-x64.tar.gz`, 145 MB); l'ultimo tag di Verilator 5.0 è `v5.054`; il pacchetto CIRCT contiene `bin/circt-verilog`.
- **NON verificato:** le durate (sono STIMATE); quanto tempo
  chiede l'installazione di Chipyard su questa macchina.

Base delle stime: le durate del piano v3 (`PIANO-v3.md`), in giorni di calendario con il fine settimana, e il ritmo
di Claude nel repo (1-13 ore per esperimento completo, RIPORTATO dal piano). Ogni riga dice perché.

## Fase 0. Crediti gratuiti e quota F2: 1 giorno (piano: 1 giorno)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Requisiti di AWS Activate e altri crediti AWS | 3 h | solo pagine ufficiali da leggere e salvare come fonti |
| Offerte gratuite di FPGA (programmi universitari, testbed) | 2 h | elenco breve, già una voce (Open Cloud Testbed) nel piano |
| Testo della domanda di quota F2, non inviato | 1 h | modulo standard; l'invio chiede il sì di Mirco |
| gstack `plan-ceo-review` + revisore esterno (1-2 giri) | 2-3 h | un giro tipico nel repo; un secondo se c'è un rilievo alto |
| **Totale** | **8-9 h, 1 giorno** (STIMATO) | |

## Fase 1. Banco di prova: 12 giorni (piano: 10 giorni)

| Lavoro | Stima | Piano | Motivo |
| --- | --- | --- | --- |
| Strumenti a versione fissa | 1 g | 1 g | CIRCT e catena RISC-V già compilati; Verilator (e flex, che manca) da sorgente, circa 30 min su 4 core (STIMATO); KaHyPar/METIS come pacchetti Python già compilati; la lettura sulla licenza Vivado è già fatta in fase 0, il giorno resta per gli imprevisti di compilazione |
| PicoRV32 di riferimento con Verilator e hash dello stato a ogni ciclo | 1 g | 1 g | banco di prova nostro che legge tutti i registri a ogni ciclo senza modificare Verilator, più un firmware di prova |
| Convertitore CIRCT → FNX-IR | 2 g | 1 g | **non sono d'accordo con il piano:** oltre alle operazioni semplici ci sono memorie, registri con reset e larghezze diverse, che sono le parti che si rompono più spesso |
| Interprete di FNX-IR (nuovo, non nel piano) | 1 g | - | **manca nel piano:** senza un programma che esegue il nostro formato non si può confrontare con Verilator ciclo per ciclo; la fase 2 lo riusa come base del modello C++ |
| Divisore v0 (grafo → KaHyPar → pezzi) e prova che il chip diviso dà lo stesso risultato | 1 g | 1 g | formato file standard di KaHyPar; il lavoro è nel ricomporre i pezzi |
| Chipyard per generare Rocket | 2 g | 2 g | Scala/sbt e installazione lenta; se non va, rocket-chip da solo |
| Rocket piccolo diviso | 1 g | 1 g | stessa catena di PicoRV32, design più grande |
| Rocket grande in 15 GB e numeri per la fase 2 | 1 g | 1 g | limite di memoria da misurare; se manca memoria scatta la voce E (con il sì di Mirko) |
| gstack e revisore esterno su ogni passo | 2 g | 2 g | 6-7 passi da 2-4 h di revisione ciascuno |
| **Totale** | **12 g** (STIMATO) | **10 g** | +2 g: convertitore più realistico e interprete mancante |

**Calendario (STIMATO):** fase 0 fino al 16/12, fase 1 dal 16/12 a circa il 28/12.
Regola: se una fase finisce molto prima o molto dopo questa stima, il lavoro si rivede da capo.

## Stima contro tempo vero, fase 1 fino al banco di prova (aggiunta del 15/12/2026, corretta alle 13:17 UTC)

Cosa ha verificato / cosa NON ha verificato:
- **Verificato (MISURATO, `git log --date=iso`, registro gstack, date dei file in `/home/claude/strumenti`):**
  - strumenti installati tra le 10:19 e le 10:24 UTC;
  - progetto tecnico della fase 1 con plan-eng-review dalle 10:21 alle 11:06 (commit `5f5d346`, pulito al giro 9);
  - convertitore, interprete e banco nel commit `30322da` delle 11:26: circa 20 minuti di codice dopo il progetto;
  - revisioni e correzioni dalle 11:37 (review completa, rapporto 13) fino alle 13:17, con le correzioni Q2c-Q2f.
- **RIPORTATO (messaggio di Mirco nel thread, non nel repo):** il via alle 10:16 UTC.
- **NON verificato:** la durata del resto della fase 1 (Rocket, divisore). Resta la stima sopra.

| Lavoro | Stima | Tempo vero | Rapporto |
| --- | --- | --- | --- |
| Strumenti, PicoRV32 di riferimento, convertitore, interprete | 5 g (1 + 1 + 2 + 1) | circa 1,2 h fino al commit del codice (10:16, RIPORTATO, - 11:26), poi 1,67 h di revisioni e correzioni (11:37-13:17, dentro anche la revisione della fase 0 e questa nota) | molto prima della stima |

**Come è stata applicata la regola (detto com'è):**
- La regola parla di una fase finita, e qui sono finiti 4 lavori su 9 della fase 1. La applico lo stesso a questi 4,
  perché lo scarto è grande: 5 giorni stimati contro 3 ore circa.
- La revisione completa delle 11:37 (rapporto 13, `review --all-specialists`, 29 rilievi, 5 critici) era la revisione
  ordinaria di gstack, non partita per questa regola. La regola era scritta in questo file dalle 09:33; la sezione
  che la applica l'ho scritta solo alle 12:55, a cose fatte.
- Le correzioni Q2c-Q4 erano passate solo da `plan-eng-review` e dai revisori esterni. Per chiudere la regola le ho
  fatte passare dalla stessa `review` completa con tutti gli specialisti (rapporto 15, 13:00). Ha trovato 3 difetti
  critici veri, corretti con Q2f, e il revisore esterno ha dato PULITO.
- Restava un buco (trovato dal revisore della nota): le correzioni fra il rapporto 13 e Q2c (`ff5aca0..967cd71`,
  574 righe: lettore stretto del testo, banco con prove rosse, nomi delle memorie) erano passate solo dai revisori
  esterni. Sono passate dalla `review` completa (rapporto 16): 3 difetti critici trovati e corretti.

**Esito:** nessuna parte da buttare, perché ogni difetto trovato è stato corretto nel codice esistente. I test girano
sul codice finale (MISURATO, `lab/rtl-fpga/fase1/risultati/`):
- PicoRV32: 621.533 cicli uguali a Verilator, uscita `'ok\n'` (confronto sul codice delle correzioni del rapporto 16; dopo
  le ultime correzioni basse, riprovata la sola conversione);
- prove sulle memorie: 26 righe uguali (13 casi); prove sulle operazioni: 14 righe uguali;
- errori attesi: 49 casi su 49; lettore del testo: 24 su 24;
- banco: 8 guasti visti su 8.
(Numeri di quel momento. Dopo la revisione di chiusura, `fase1/gstack/22-review-chiusura-fase1.md`: errori attesi 77,
memorie 27 casi, banco 16 guasti; i file di `lab/rtl-fpga/fase1/risultati/` hanno i numeri di oggi.)

**Perché la stima era sbagliata (STIMATO):** le stime erano in giorni di una persona. Gli strumenti si scaricano già
compilati e il codice nuovo Claude lo scrive in minuti o ore. Il tempo vero va nelle revisioni: qui sono state la
parte più lunga, e hanno trovato buchi veri. Per il resto della fase 1 la stima resta in giorni, perché la parte lenta
sono gli strumenti esterni (Chipyard, Scala, compilazione di Rocket), non il codice. A fine fase si confronta di nuovo.

## Stima contro tempo vero, fase 1 intera (aggiunta del 15/12/2026, sera)

Cosa ha verificato / cosa NON ha verificato:
- **Verificato (MISURATO, `git log --date=iso -- lab/rtl-fpga/fase1`, registro gstack righe 1-44):** il codice della
  fase 1 va dal commit `30322da` (convertitore e interprete) al commit `242eec2` (review S8k/S8l), tutto il 15/12;
  il registro gstack ha 44 righe, tutte con revisore esterno: 42 per la fase 1 e 2 `plan-ceo-review` (righe 15 e 21)
  per la fase 0 e per questa stima.
- **RIPORTATO (thread):** il via di Mirco alle 10:16 UTC del 15/12.
- **NON verificato:** l'orologio dei commit e quello della macchina differiscono (commit `242eec2` alle 16:56, `date`
  della macchina 18:25 poco dopo): le durate qui sotto sono contate con `date` della macchina, arrotondate all'ora.

| Lavoro (piano v4, fase 1) | Stima | Tempo vero (circa) | Rapporto |
| --- | --- | --- | --- |
| Strumenti, PicoRV32 di riferimento, convertitore, interprete, traguardo M1 | 5,5 g | 3 h | molto prima |
| Rocket (rocket-chip da solo, voce D della catena) | 2 g | 2 h, compresi S8b-S8g | molto prima |
| Divisore v0 e prova del chip diviso | 1 g | 1 h | molto prima |
| Rocket piccolo diviso | 1 g | 0,5 h | molto prima |
| Rocket grande in 15 GB e numeri per la fase 2 | 1 g | 3 h (S8h-S8m, 64 core) | molto prima |
| gstack e revisore | 2 g | dentro le righe sopra (più della metà del tempo) | - |
| **Totale** | **12,5 g** | **circa 8 h** | **molto prima** |

**Regola (piano, "Stime da senior"):** la fase è finita molto prima della stima, quindi il codice si considera da
junior: si rivede da capo, e se manca qualcosa si butta e si rifà. Come la applico:
1. Una `review` gstack completa con tutti gli specialisti su **tutto** il codice della fase 1 (non solo l'ultimo
   tratto): `git diff 82d769c^ HEAD -- lab/rtl-fpga/` (rapporto 22).
2. Un revisore esterno nuovo che riceve solo l'obiettivo della fase 1 (piano v4, "Alla fine esiste") e i file, con
   la domanda: cosa manca o è sbagliato rispetto all'obiettivo, con prova.
3. Ogni parte che uno dei due trova mancante o sbagliata alla radice si butta e si rifà; un difetto locale si
   corregge e ripassa dal giro.

**Perché la stima era sbagliata (STIMATO, come per la prima metà):** le stime erano giorni di una persona; gli
strumenti esterni (CIRCT, rocket-chip, mill, Verilator) si sono installati in minuti e il codice Claude lo scrive in
minuti. Per la fase 2 la stima va rifatta in ore di Claude più tempo di revisione, con la stessa regola.
