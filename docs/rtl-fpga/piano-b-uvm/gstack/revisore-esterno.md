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
