# Revisione gstack del piano `docs/rtl-fpga/PIANO.md` (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** prezzi e memoria delle istanze dal listino AWS (m7i.4xlarge 64 GiB 0,8064 $/h, f2.6xlarge,
  f2.48xlarge); costi del piano rifatti in due modi (`lab/rtl-fpga/script/costi_piano.py` e `costi_piano_awk.sh`);
  circt-verilog usa il parser slang (documentazione CIRCT); 545 LUT per core Manticore (app. A.7).
- **NON verificato:** collegamento diretto tra le FPGA di f2.48xlarge; licenza Vivado per la VU47P sull'AMI; se
  Parendi si compila senza l'SDK Graphcore; le durate.

Skill usate, nell'ordine: `office-hours` (modo startup), `plan-ceo-review` (HOLD SCOPE, solo strategia),
`plan-eng-review` (architettura, test, rischi). Codex non è installato: il revisore esterno è un'altra istanza di
Claude con solo i file e la domanda. Per decisione di Mirko (14/12, riferita dal coordinatore con il suo messaggio
allegato): un solo giro di revisore esterno sul piano finale. Punti di approvazione: deciso da Claude, da rivedere.

## 1. office-hours (modo startup, le sei domande)

1. **Domanda reale:** nessun cliente sentito. Segnali indiretti: VeriFire vende lo stesso servizio su AWS; 80 startup
   di chip finanziate nel solo terzo trimestre 2026. Nessuna prova che qualcuno paghi: **NON VERIFICATO**.
2. **Status quo:** Verilator su più CPU in cloud (gratis + ore di CPU), FireSim (gratis), GEM su GPU (gratis), VeriFire
   e gli emulatori (a pagamento).
3. **Cliente preciso:** il responsabile della verifica in una startup RISC-V o AI con un SoC grande (milioni di porte)
   che aspetta ore o giorni per un test lungo (per esempio far partire Linux).
4. **Cuneo più stretto:** il test lungo su un SoC grande. Nella regressione corta la CPU in cloud è forte; nel test
   lungo Verilator non scala oltre una macchina. Il piano lo usa come obiettivo principale (sezione 2).
5. **Osservazione:** nessuna, per scelta di Mirko (clienti solo con il prodotto in mano). Rischio scritto nel piano.
6. **Adattamento al futuro:** i chip crescono, e il vantaggio del metodo spaziale cresce con la dimensione (Parendi
   0,67× → 5,02× da lr2 a lr10). Va nella direzione giusta.

## 2. plan-ceo-review (HOLD SCOPE)

**0A Premessa.** Problema vero: test lunghi lenti su SoC grandi. Il piano lo attacca direttamente.
**0B Cosa esiste:** Parendi (divide già i SoC grandi), Manticore (core e compilatore statico, MIT), CIRCT, FireSim
(runtime per F2). Il piano riusa Parendi come base A invece di ripartire da zero.
**0C Stato ideale a 12 mesi:**
```
  OGGI                      QUESTO PIANO                         12 MESI
  verifica fatta,    --->   6 fasi, 5-6 mesi, ~1.185 $ AWS,  --->  servizio con clienti pilota che
  nessun codice             soglie di stop a fase 2 e 4             pagano a ore, numeri pubblicati
```
**0D Alternative.** A) motore spaziale su FPGA (il piano); B) motore su GPU partendo da GEM/Jacquard (Apache-2.0):
niente sintesi FPGA, GPU ovunque, ma è il campo di NVIDIA e il vantaggio "spaziale" è minore; C) chip direttamente su
FPGA come VeriFire: più veloce ma ore di sintesi a ogni modifica, ed è già venduto. Raccomandazione: A, perché è
l'idea scelta da Mirko e la fase 2 la mette alla prova gratis; B resta il ripiego se la fase 4 fallisce. [deciso da
Claude, da rivedere]
**0E Modo:** HOLD SCOPE.
**Rilievi CEO (corretti nel piano):** criterio di successo diviso in test lungo e regressione (sezione 2); rischio
"nessun cliente sentito" scritto; GEM nominato come concorrente più pericoloso con confronto in fase 4.

## 3. plan-eng-review

**Architettura:** frontend (Parendi o CIRCT) → compilatore statico → griglia di core su FPGA → runtime → servizio.
Diagramma nel piano, sezione 3.
**Punto debole n. 1:** la comunicazione tra FPGA; il piano la misura in fase 4 e ha il ripiego su 1 FPGA.
**Punto debole n. 2:** la base A dipende da un fork di Verilator legato all'SDK Graphcore; fase 1 lo verifica prima di
tutto il resto.
**Test (obbligatori in ogni fase):**
- confronto ciclo per ciclo con Verilator: hash dello stato a ogni ciclo, primo ciclo diverso stampato;
- 3 design fissi di riferimento (PicoRV32, Rocket piccolo, Rocket grande), con i comandi per rigenerarli;
- riscv-tests come test funzionali dalla fase 5;
- ogni numero di velocità con programma salvato e secondo modo.
**Errori e rimedi:** design che non entra (messaggio chiaro con istruzioni necessarie e capacità); sintesi che non
chiude i tempi (frequenza ridotta e registrata); differenza con Verilator (stop del test, ciclo e segnale stampati).
**Prestazioni:** il modello software della fase 2 deve contare i cicli del motore esattamente come l'hardware, così il
numero della fase 2 è confrontabile con quello della fase 4.
**Rilievo eng (corretto nel piano):** base A Parendi aggiunta; fase 1 riscritta per verificarla.

## 4. Revisore esterno

**Giro 1** (istanza nuova, solo file e domanda): VERDICT FINDINGS. 0 CRITICO, 1 ALTO, 4 MEDIO, 2 BASSO. Costi e durate
controllati e giusti; soglia 3× raggiungibile solo se la comunicazione mangia meno del 41%.
- ALTO, fasi 1-2 "qui a costo 0" ma i SoC grandi chiedono fino a 55 GiB (Parendi) e 1.043 GiB (Verilator), questa
  macchina ha 15 GB: **accettato.** Prima correzione: istanza r7i.8xlarge per 60 h, 127 $. Cambiata dopo la regola
  di Mirko sulle spese (14/12): le fasi 1-2 usano solo SoC piccoli e medi su questa macchina a 0 €; l'istanza resta
  fuori dal totale, solo se dimostrata indispensabile.
- MEDIO, ripiego su 1 FPGA con 8,7 M istruzioni: **accettato**, sono 5,3 M.
- MEDIO, il ripiego non raggiunge il 3× su lr10 (1,82× al massimo): **accettato**, scritto nel rischio 1.
- MEDIO, la soglia della fase 3 (300 MHz, 200 core) lasciava passare configurazioni senza speranza: **accettato**,
  ora è ricavata dall'efficienza misurata (core × MHz ≥ 112.000 per lr10 con l'efficienza media).
- MEDIO, la fase 1 chiede installazioni di sistema (g++-10, Verilator, sbt, SDK Poplar): **accettato**, scritto che
  serve il sì di Mirko.
- BASSO, Parendi 5,02× è una media tra due macchine, contro il miglior multithread fa 4,13×: **corretto.**
- BASSO, due soglie diverse per la regressione: **corretto** (obiettivo 2×, pareggio come caso migliore).
- In più, dal revisore: la shell AWS dà un clock di 250 MHz; aggiunto come rischio 6 (letto dal revisore, non da me).

Le correzioni del giro 1 sono state rilette nel giro 2 (Mirko ha chiesto di far passare dai revisori anche il piano
aggiornato).

**Giro 2** (dopo la regola di Mirko "prima gratis, poi AWS", rilegge anche le correzioni del giro 1): VERDICT
FINDINGS. 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO. Le correzioni del giro 1 risultano applicate e giuste (controllati
4,13×, 27,8 kHz e 41%, 5,3 M istruzioni, 1,82×, soglia della fase 3, 1.184,98 $). Il revisore ha trovato che l'SDK
Poplar 3.3 si scarica gratis e vuole Ubuntu 20.04; qui Docker è installato (il revisore del giro 3 ha visto che è spento: avviarlo chiede il sì di Mirko).
- ALTO, la riga della fase 1 parlava ancora di AWS e del SoC grande: **accettato**, riscritta (0 €, piccoli e medi,
  container per Poplar).
- MEDIO, gli script davano 1.311,98 $ e non 1.184,98: **accettato**, tolta la riga delle fasi 1-2 dal totale (resta
  stampata a parte), risultati rigenerati.
- BASSO, il registro descriveva la vecchia correzione: **corretto.**

**Giro 3** (rilegge le correzioni del giro 2): **VERDICT CLEAN.** 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO. Costi, tetti e
numeri di Parendi ricontrollati e giusti; totale 1.184,98 $ uguale nei tre file e negli script.
- MEDIO, Docker è installato ma spento, e avviarlo tocca la macchina (CLAUDE.md, Autorizzazione punto 4):
  **accettato**, scritto nella fase 1 che serve il sì di Mirko; la base B (circt-verilog) non ne ha bisogno.
- MEDIO, stato delle revisioni contraddittorio tra i file: **corretto** qui e nell'HANDOFF.
- BASSO, 300 × 373 = 111.900 sotto 112.000: **corretto** a 375 MHz.
Queste ultime tre correzioni sono di testo e non sono state rilette.

**Stato:** 3 giri; rilievi CRITICO/ALTO per giro: 0/1, 0/1, 0/0. Esito dell'ultimo giro: pulito.
