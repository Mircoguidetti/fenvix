# Revisore esterno del passo 2 (PIANO-v4, Piano B UVM anticipato)

Ogni giro: un'istanza nuova di Claude con solo i file e la domanda. Rapporti delle skill gstack nella stessa cartella.

## Giro 1 (19/12/2026, commit 2dbad82)

Domanda 1 (piano): **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO). Rifatti `margine.py` e `margine.awk` (uguali), la
prova slang con `pyslang==9.1.0` (uguale), i conteggi 29/26/3 dai log, `gruppi.py`; lette UG900, licenze AMD, forum
Altair; rete verso AMD: 403.
- M1 U5c "con il Verilator del momento" non può dare un dato nuovo (`installa.sh` fissa la 5.054 con l'hash) e "con il
  guscio" contraddice "così come sono". Corretto: parte 1 con l'ultimo tag in una cartella a parte, parte 2 (guscio)
  nella 5b.
- B1 rimando alla sezione 9 voce 8 che non parlava della riga di vendita. Corretto (voce 8 ora la nomina).
- B2 C1 è "UVM o simulatore a pagamento". Corretto (81 con UVM, 21 con simulatore nominato).
- Nota: UG973 dà il limite di xsim in BASIC (50 K istanze). Usato.

Domanda 2 (mercato, correzioni del giro 10): **PULITO** (0/0/0/1).
- B1 frasi del 18/12 su "Piano B" al presente e "riga 498". Corrette.

gstack (stesso giro, `01-plan-eng-review.md`, `02-plan-ceo-review.md`): **NON PULITO**, 1 ALTO in tutte e due: il chip
della UART di OpenTitan ha il reset asincrono attivo basso (14 `negedge rst_ni`, ricontato), che FNX-IR v0 ferma: U5c
con il guscio, P2 e P3 sulla UART dipendono da N5. Corretto: U5c parte 2 dopo N5, P3 prima su un banco di U5.

## Giro 2 (19/12/2026, commit 1b6e92e)

Revisore esterno: **NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO). Rifatti `margine.py` e `.awk` (uguali), la prova
slang, la prova di P1 su due librerie, i conteggi di C1; lette UG973, UG900, licenze AMD, guida AWS F2, Altair.
- A1 ALTO: il banco della UART legge 4 segnali interni (`dut.uart_core.*`, `tb.sv` r. 84-87; ricontrollato): con un
  guscio fatto solo di porte l'elaborazione si ferma in ogni simulatore. Difesa cercata: U3 copre solo `uvm_hdl_*`, U4
  solo `bind`; nessuna voce lo copre. Corretto: G5 (4-8 h, nella 5b) e dipendenza di U5c parte 2 da G5.
- M1 U5c parte 1 rimetteva Verilator 5.054 per `ambiente.sh`. Corretto: opzione `VERILATOR_BIN` in `prova1.sh` ed
  `esegui.sh`, versione in `log/versione.txt` (provato con un `verilator` finto).
- B1 ore di f2 per P3 sull'host assenti da §7 e §9. Corretto.

gstack (`03-plan-eng-review-giro2.md`, `04-plan-ceo-review-giro2.md`): **PULITO** 0/0/3/3 e 0/0/3/2. Corretti: convertitore
fermato per memoria sulla UART (misurato dalla revisione; ora dipendenza scritta, da chiedere a Mirco); stesso M1;
fermate del reset di FNX-IR v2 §5 nel guscio della UART (U5c parte 2 ora 4-8 h); §1 senza le aggiunte del 19/12;
ore di f2 per P3; prova di P1 su due librerie.
