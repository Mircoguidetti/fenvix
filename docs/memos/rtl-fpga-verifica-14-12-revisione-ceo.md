# Revisione gstack plan-ceo-review del memo `rtl-fpga-verifica-14-12.md` (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** i numeri del memo contro le tabelle degli articoli (revisore esterno, giro 1, e io); i prezzi AWS
  dal listino pubblico; i conti del caso A e del caso B rifatti in due modi (Python e awk).
- **NON verificato:** prezzi dei concorrenti, se una startup paga, numero di clienti (non pubblici).

Skill: gstack `plan-ceo-review` (sessione 3182-1797270004-379defcb), modo **HOLD SCOPE**, profondità **solo
strategia** (il memo è una verifica e una decisione, non un piano di codice). Codex non è installato: il revisore
esterno è un'altra istanza di Claude che ha ricevuto solo i file e la domanda. Per decisione di Mirko sulla velocità
(riferita dal coordinatore) si fa un giro di revisore per fase; dopo le correzioni c'è un secondo giro di rilettura,
come chiede `CLAUDE.md`.

## Step 0

**0A Premessa.** Problema vero: le startup di chip aspettano giorni per le simulazioni con Verilator e non comprano
emulatori da milioni. Il memo risponde alla domanda giusta (il motore spaziale su FPGA affittate conviene?), non a un
sostituto. Costo del non fare niente: nessuno oggi, non c'è prodotto né cliente.

**0B Cosa esiste già.** Nel repo: niente su RTL o FPGA (`grep -ril "fpga\|verilator\|manticore" docs` trova solo file
di fonti non correlati). Fuori: Manticore (MIT, fermo dal 01/2024), Parendi (LGPL, serve IPU), FireSim, GEM/Jacquard
(Apache), VeriFire (commerciale).

**0C Stato ideale a 12 mesi.**
```
  OGGI                         QUESTO MEMO                          IDEALE 12 MESI
  idea da un articolo   --->   mercato con concorrenti; metodo --->  motore misurato su F2 su un SoC
  (WaferSim)                   spaziale già più economico della      grande: conviene (si costruisce)
                               CPU sui SoC grandi (Parendi, IPU,     oppure strada chiusa con i dati
                               test solo Verilog); su FPGA aperto    in mano
```

**0D Alternative.** A) fase 2 sul SoC grande (raccomandata, gratis); B) fermarsi ora (scartata: per la regola di Mirko
non si chiude senza dati, e mancano i dati sui chip grandi); C) affittare subito una F2 (scartata: costa e non serve
prima di sapere se il design ci sta). Deciso da Claude, da rivedere.

**0E Modo.** HOLD SCOPE: allargare ad altri motori (GPU, chip direttamente su FPGA) è una scelta di prodotto di Mirko.

**0I Interrogazione nel tempo (fase 2, aggiornata dopo il giro 5).** Ora 1: scegliere un frontend gratuito che legga
i SoC Rocket con packed arrays (Verilator o yosys-slang). Ore 2-6: generare il Verilog di un SoC grande e contare le
istruzioni del motore per ciclo; decisione nascosta: **l'efficienza (1,71 o 6,29 cicli per istruzione x86) cambia
l'esito**, quindi va misurata sul compilatore, non presa dai benchmark piccoli. Ore 6+: come sono collegate le 8 FPGA
di f2.48xlarge e quanto costa la comunicazione per ciclo. Verilator non si rimisura qui (dati pubblicati da Parendi).

## Righe di realtà

| Premessa | Affermazione | Prova | Esito |
|---|---|---|---|
| velocità Manticore | 2,06× media su Verilator MT EPYC, 1,58× sul migliore | `lab/rtl-fpga/dati/risultato_costo.txt`; articolo "2.07" | pass |
| tetti fase 2 | lr10 3,3-12,2 kHz contro 4,59 | `lab/rtl-fpga/dati/risultato_tetti_fase2.txt` | pass |
| WaferSim simulato | "did not have access to WSE-2 hardware" | 2612.14096 sez. IV | pass |
| prezzi F2 | 1,98 $ e 2,475 $ | `lab/rtl-fpga/dati/prezzi_aws_14-12.txt:1-8` | pass |
| caso B | pareggio 10,2× | `lab/rtl-fpga/dati/risultato_regressione.txt:1` | pass |
| Parendi caso B | lr10 0,52 | `lab/rtl-fpga/dati/risultato_parendi.txt` | pass |
| Parendi cresce con la dimensione | 0,67× → 5,02× | 2403.04714 tab. 3 righe lr2 e lr10 | pass |
| VeriFire 125 MHz | blog AWS 06/11/2024 | fonte letta | pass |
| prezzi concorrenti | non pubblici | memo sez. 3 | unverified |

`unverified=1` (prezzi dei concorrenti e se una startup paga).

REALITY: premise-table finding unverified=1 (prezzi concorrenti) docs/memos/rtl-fpga-verifica-14-12.md:3
REALITY: already-done pass nessun lavoro RTL sul ramo (grep) docs/memos/
REALITY: surface-check pass comandi degli script eseguiti lab/rtl-fpga/script/
REALITY: binding-decisions pass regola "non chiudere senza dati" rispettata CLAUDE.md
REALITY: numbers pass ogni numero rifatto in due modi lab/rtl-fpga/dati/
REALITY: deferred-asks pass nessuna issue collegata
REALITY: pr-count pass nessuna PR (CLAUDE.md: le PR vogliono il sì di Mirko)

## Sezioni 1-10 (solo strategia)

1. **Architettura.** Tre motori possibili: spaziale (Manticore/Parendi/WaferSim), chip direttamente su FPGA
   (FireSim/VeriFire), GPU (GEM). Il memo ne misura uno; gli altri due sono nominati con i loro numeri pubblici.
2. **Errori e rimedi.** Il rischio principale è il design che non sta nella FPGA (Manticore: 900.000 istruzioni). La
   fase 2 deve dirlo prima di qualsiasi spesa.
3. **Sicurezza.** Nessun dato di clienti; il servizio futuro riceverebbe il progetto del chip, il bene più prezioso di
   una startup: da trattare nel piano di prodotto, non qui.
4. **Flussi e casi limite.** Caso A (un test lungo) e caso B (regressione) separati nel memo: correzione dal revisore.
5. **Qualità.** Script brevi, dati in CSV con fonti in commento.
6. **Test.** Ogni conto ha il secondo modo (awk): caso A e B in `verifica_awk.sh`, Parendi in `parendi_awk.sh`.
7. **Prestazioni.** È l'oggetto del memo.
8. **Osservabilità.** n/a per una verifica.
9. **Rilascio.** Nessun rilascio; niente spese senza il sì di Mirko.
10. **Traiettoria.** Se la fase 2 dà il pareggio sui SoC grandi, il lavoro grosso è il compilatore SystemVerilog.

## Revisore esterno

**Giro 1** (istanza nuova, solo file e domanda): VERDICT FINDINGS. 5 ALTO, 2 BASSO, 0 CRITICO.
- ALTO 1, soglia sbagliata per la CI (un test per core): **accettato dopo la verifica.** Rifatto con
  `script/regressione.py` e awk: pareggio a 22,2×. Difesa trovata solo in parte: Parendi dichiara di essere più
  economico anche nelle regressioni notturne, ma su IPU e non su F2.
- ALTO 2, il vantaggio di compilazione non regge: **accettato.** Le fonti dicono 16 minuti per Manticore contro meno
  di 1 per Verilator, e 30 per VeriFire. Tolto dal verdetto.
- ALTO 3, "sui chip grandi va meglio" contraddetto: **respinto in parte.** La tabella 3 di Parendi mostra che il
  vantaggio cresce con la dimensione (lr2 0,67× → lr10 5,02×). Accettato invece che Manticore non contiene chip grandi
  e che WaferSim fa 11,2× contro il miglior Verilator.
- ALTO 4, fase 2 inutile sul core piccolo: **accettato.** Il core rv32r è già nell'articolo; la fase 2 passa al SoC
  grande.
- ALTO 5, conclusioni non sostenute: **accettato** al giro 1 (il verdetto diventò "non ancora sostenuto"). Al giro 2
  i nuovi conti (caso B corretto e Parendi) hanno cambiato il verdetto in "si continua, resta la domanda della
  capacità della FPGA".
- BASSO 1-2 (1 thread contro multithread; VeriFire a 125 MHz): **corretti.**

**Giro 2** (istanza nuova, solo file e domanda): VERDICT FINDINGS. 3 ALTO, 2 MEDIO, 3 BASSO, 0 CRITICO.
- ALTO 1, il pareggio del caso B ignora i 12 core dell'host F2: **accettato** (listino AWS: 24 vCPU). Pareggio da
  22,2× a 10,2×; mm 0,57 e mc 0,72, cioè già sotto la CPU. Il verdetto cambia a favore dell'idea.
- ALTO 2, lo script awk prendeva anche le righe a 1 thread e il caso B non aveva il secondo modo: **accettato.**
  Filtri esatti in `verifica_awk.sh`, caso B aggiunto lì, `parendi_awk.sh` nuovo; risultati rigenerati.
- ALTO 3, la fase 2 rifaceva misure già pubblicate da Parendi: **accettato.** Usati i dati di Parendi (sezione
  5bis): sui SoC grandi il metodo spaziale costa già meno della CPU (lr10 0,52). Fase 2 nuova: capacità della FPGA.
- MEDIO 4 (4 core e 15 GB qui non bastano) e MEDIO 5 (il modello di Manticore non stima i design che non ci stanno):
  **accettati**, la fase 2 non misura qui e non usa quel modello.
- BASSO (11,2× che diventa 29,4×; sr2 è il più piccolo; giro 2 mancante): **corretti.**
- In più, trovato rileggendo Parendi: compilazione 40 minuti contro 8 ore di Verilator sui SoC grandi (tab. 2).

**Giro 3** (istanza nuova, solo file e domanda): VERDICT FINDINGS. 1 ALTO, 2 MEDIO, 3 BASSO, 0 CRITICO. I cinque
risultati salvati coincidono con gli script rieseguiti.
- ALTO 1, Parendi usa solo test in Verilog senza DPI, non il flusso normale dei clienti: **accettato come limite, non
  come smentita.** Difesa: è lo stesso vincolo di ogni acceleratore hardware (anche il chip su FPGA dei concorrenti
  vuole test sintetizzabili o adattatori), quindi non separa noi dai concorrenti; ma la frase "chip dei clienti" era
  troppo larga. Limite scritto in sez. 1, 5bis e 6.8; aggiunto che il frontend di Manticore non legge i packed arrays.
- MEDIO 2, il caso A usava Verilator multithread anche dove è più lento di quello a 1 thread: **accettato.** Caso A
  ora contro il migliore (media 1,74×) e solo sul tempo; i costi restano nel caso B. Script e awk rigenerati.
- MEDIO 3, la fase 2 non diceva come stimare la velocità: **accettato.** Aggiunto il tetto di banda HBM e la soglia
  in kHz per lr10.
- BASSO (log non aggiornato, compilazione minimo/massimo, 207-3.826× è la Fmax di Vivado): **corretti.**

**Giro 4** (istanza nuova, solo file e domanda): VERDICT FINDINGS. 1 ALTO, 3 MEDIO, 3 BASSO, 0 CRITICO. I cinque
risultati salvati coincidono con gli script.
- ALTO 1, la fase 2 non poteva dire di no (il tetto di banda HBM sta sopra la soglia anche con zero memoria interna):
  **accettato.** Aggiunti il tetto di calcolo e la memoria istruzioni (`script/tetti_fase2.py` + awk). Esito: con 225
  core il tetto su lr10 va da 3,3 a 12,2 kHz contro 4,59 di soglia; le istruzioni sono circa 35 volte il prototipo.
  Ora la fase 2 può dare un no.
- MEDIO 1, memoria della VU47P 340,9 Mb e non 500: **accettato**, corretto.
- MEDIO 2, "miglior Verilator" solo su EPYC: **accettato.** Dati i7 e Xeon aggiunti; media 1,58×; caso B mm 0,79,
  mc 0,82 (conclusione uguale).
- MEDIO 3, VeriFire "più forte" contraddetto dal suo "typically 10x": **accettato**, ora i due numeri del venditore
  sono riportati come in contraddizione.
- BASSO (log, sr15 e lr10 hanno la stessa dimensione, prezzo Dv4 prudente): **corretti.**

**Giro 5** (istanza nuova, solo file e domanda): VERDICT FINDINGS. 2 ALTO, 1 BASSO, 0 CRITICO. I sette risultati
salvati coincidono con gli script; i casi A e B, Parendi e i limiti DPI reggono.
- ALTO 1, il tetto HBM usava il binario x86 e non le istruzioni del motore (8 byte l'una): **accettato.** Rifatto:
  con l'efficienza media il tetto HBM su 1 FPGA è 2,14 kHz, sotto la soglia.
- ALTO 2, "3984 core" era una lettura sbagliata (il 4 è il richiamo di una nota; l'appendice A.7 dice 398):
  **accettato**, verificato nell'articolo. Errore mio di lettura, corretto.
- BASSO, log incoerente (0I e giro 5 mancante): **corretto.**
- Nuovo conto (`script/tetti_fase2.py` + awk, stessi numeri): Manticore così com'è non contiene i SoC grandi; un
  motore nuovo passa su 1 FPGA solo con l'efficienza migliore e su 8 FPGA anche con quella media (47 contro 36,7 kHz,
  ottimista). Verdetto aggiornato: si continua con un motore nuovo, non con la copia di Manticore.

**Stato dei giri:** 5 giri; rilievi CRITICO/ALTO per giro: 0/5, 0/3, 0/1, 0/1, 0/2. Il giro 5 non è pulito: le sue
correzioni non sono ancora state rilette da un revisore nuovo. Per la regola di `CLAUDE.md` (massimo 5 giri) mi fermo
e lo dico a Mirko; un sesto giro di rilettura parte solo con il suo sì.
