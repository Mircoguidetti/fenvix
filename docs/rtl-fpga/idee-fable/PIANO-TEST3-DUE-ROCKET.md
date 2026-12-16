# Piano: due Rocket spenti nei core di uno intero (seguito del test 3, 16/12/2026)

Sì di Mirko: "Si" (16/12, 21:09 UTC) alla proposta 1 di `RISULTATI-TEST3.md`. Costo 0 €. Si scrive solo in
`lab/rtl-fpga/idee-fable/` e `docs/rtl-fpga/idee-fable/`; compilatore e interprete si usano come sono.

## Cosa ha verificato / cosa NON ha verificato

- Verificato prima di scrivere: `compila_fpga(f, 1, k=...)` compila un FNX-IR qualsiasi a k fisso e dà VCPL,
  istruzioni per core e nop (`fase2/compilatore/compila.py:79-141`); limite di 4.096 parole di programma per core
  (`compila.py:23`, `P_MAX`); il compilatore prova k fino a 256, "la potenza di 2 sotto i circa 400 core del caso
  prudente" (`compila.py:24-26`).
- NON verificato: quanti core ha davvero una FPGA F2 (il numero 400 è del piano della fase 2, STIMATO); la velocità
  vera sulla FPGA.

## La domanda

Il knock-out toglie il 16% delle istruzioni ma non accorcia il cammino critico di una sola copia (VCPL). Allora: con
gli stessi core, **quante simulazioni per secondo** si fanno con Rocket spenti invece che interi? Conta per chi fa
girare molte prove insieme (regressioni): è velocità totale, non velocità di una prova sola. Lo scrivo chiaro nel
risultato.

## Misura

Rocket grande, carico A ∩ B del test 3: intero = riferimento pulito (49.306 istruzioni), spento = knock-out con gli
ingressi per l'host (41.387). FNX-IR rifatti con `knockout.py` dagli stessi `.fnx` e `.ist.json` del test 3.

**M1. Una copia, k = 16, 32, 64, 128** (k = 8 non sta: più di 4.096 parole per core). Per ognuno: VCPL, parole per
core (massimo), nop. Simulazioni per secondo per core ∝ 1 / (k × VCPL). Con C core in tutto si mettono C / k copie
indipendenti: velocità totale ∝ C / (k × VCPL). Confronto spento / intero allo stesso k e al k migliore di ognuno.

**M2. Due copie nello stesso programma** (`idee-fable/due_copie.py`, nuovo: un FNX-IR con due copie, nomi con
prefisso `c0/` e `c1/`, ingressi separati), k = 32, 64, 128. Domanda diretta della proposta: due spenti con k core
hanno un VCPL vicino a uno intero con k core? Confronto anche con due interi con k core (controllo: forse anche due
interi ci stanno, e allora il merito non è del knock-out).

**Rumore:** a k fisso la compilazione è ripetibile (revisore del test 3), ma la divisione di KaHyPar cambia il VCPL
di circa il 5% per piccole differenze del grafo. Una differenza sotto il 6% si scrive "non distinguibile".

## Regola (deciso da Claude, da rivedere)

Guadagno = velocità totale spento / intero, ognuno al suo k migliore fra quelli provati (M1), confermato da M2.
≥ 1,15 (il 15% di Fable): utile per le regressioni; 1,06-1,15: piccolo; < 1,06: nessuno (rumore).

## Prova a mano

`test_due_copie.py`: sul caso `casi/ko.fir` le due copie nell'interprete danno, ognuna, gli stessi valori della
copia sola; nomi e ingressi separati; numero di operazioni doppio.

## Limiti

- Un solo carico (A ∩ B); il ritorno indietro non c'è.
- Il compilatore oggi compila una prova sola: M2 la finge con due copie in un FNX-IR, senza cambiare il compilatore.
- 1.892 bit per ciclo per copia verso l'host non sono nel conto.

## Stima (ore di Claude e di macchina)

| Passo | Claude | Macchina | Motivo |
|---|---|---|---|
| Piano e revisione | 30 min | - | plan-eng-review e revisore esterno |
| `due_copie.py` e prova | 30 min | 1 min | copia del FNX-IR con prefisso, caso piccolo |
| M1 | 10 min | 2 min | 8 compilazioni da circa 6 s |
| M2 | 10 min | 5 min | 6 compilazioni di un grafo doppio (circa 15-30 s ciascuna, STIMATO) |
| Review, risultati | 45 min | - | review completa e revisore esterno |
| Totale | circa 2 h | circa 10 min | |

Piano B: se il grafo doppio non si compila (memoria o tempo), M1 da sola risponde alla domanda "velocità totale" e
si scrive che M2 manca.

## Revisione (plan-eng-review)

Skill gstack `plan-eng-review`. Scope: 2 file nuovi (`due_copie.py`, `test_due_copie.py`), nessuna classe o
servizio nuovo: scope accettato com'è. Premesse verificate nel codice (righe citate sopra); nessun lavoro uguale
già fatto (`git log` della cartella). Architettura: un solo modulo nuovo senza interfaccia pubblica. Qualità:
[INFORMATIONAL] (confidence: 7/10) `compila.py:23` — oltre a `P_MAX` contano anche registri (`R` = 2.048) e memoria
locale per core: k = 16 può non stare per questi; se succede si scrive, non è un errore della misura. Test: prova a
mano prevista. Prestazioni: grafo doppio di circa 65.000 operazioni, tempo STIMATO.

Voce esterna (altra istanza di Claude), giro 1: PULITO (0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI), corretti così:
- MEDIO: lo scambio con l'host pesa solo sullo spento (1.892 bit per ciclo per copia): "utile" vale solo se quel
  costo non lo annulla; si scrive accanto al verdetto.
- BASSO: per Rocket grande i core per FPGA sono circa 266 nel caso prudente (2 URAM per core, `PROGETTO-fase2.md`
  T1), non 400; le copie si arrotondano per difetto (C // k). Si riporta anche il conto con C = 266.
- BASSO: M2 conta soprattutto a k = 32 (16 core per copia, il k migliore di M1). Se M1 e M2 non sono d'accordo,
  vale la misura peggiore per lo spento e si scrive.
- Il revisore ha già misurato k = 16: intero VCPL 2.989, spento 2.979 (k = 8 non sta per tutti e due). Si rifà
  nel programma salvato.
