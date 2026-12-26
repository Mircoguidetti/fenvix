# Revisione gstack `review`, giro 5 del codice (commit 587a988f)

## Esito: **PULITO** (0 critici, 0 alti, 2 medi, 0 bassi)
Nessun valore sbagliato in silenzio trovato. La correzione del reset "dato e sparito al tick dopo" regge.

## Come è stata fatta
- Skill `review` di gstack, modalità completa. Non avevo lo strumento per lanciare altre istanze: la lista dell'unico specialista (`cross-cutting`) e il passaggio "avversario" li ho fatti io. **Non c'è una seconda opinione indipendente.**
- Saltati: telemetria, aggiornamenti, `git fetch`, registro e strumenti "gate" di gstack.
- Lavorato in `/tmp/rev-gstack-5`. I gusci delle prove a caso sono fatti con `--senza-confronto`.

## 1. MEDIO: la prova del guasto nuovo in `prova_faults.py` non gira
`lab/rtl-fpga/multi-clock-wrapper/prova_faults.py:58` cerca nel codice `if (active || !m.ticks) return 0;`. In `guscio_comune.cpp:325` c'è `if (!open || active || !m.ticks) return 0;`. Il testo non si trova e il guasto non viene mai messo.

    python -I -B prova_faults.py /tmp/rev-gstack-5/f/a 'a pulse of a reset with #0 in a block that waits for it is not seen'
    WRONG a pulse of a reset with #0 in a block that waits for it is not seen: its text is 0 times in guscio_comune.cpp
    total: 1 faults, 0 seen        (exit 1)

- `prova_faults.py` quindi fallisce su questo commit: la prova 8 non può risultare tutta buona.
- **Le altre prove però vedono il guasto.** Messo a mano su una copia (`fault/`): `prova_forms.py` dà WRONG su `echo_0` e `echo_0_low`; `prova_orders.py ... 300 mix` dà WRONG su 3 programmi di 4 (corse 252 e 279).
- **Correzione:** mettere `if (!open || active || !m.ticks) return 0;` alla riga 58.

## 2. MEDIO: si ferma un banco giusto con il clock che parte da 1 e il reset attivo alto dato in un `initial`; il messaggio è falso e il suo consiglio non funziona
**Chip:** un solo reset attivo alto, `st` torna a 1 (diverso dal valore iniziale 0), nessun registro senza reset (`w/fsm/chip.v`).
**Banco** (`t2.py`, `t3.py`):

    always begin clk=1; #5; clk=0; #5; end
    initial begin rst=1; #22 rst=0; end

**Comandi:** `python -I -B t2.py new`, `python -I -B t2.py old`, `python -I -B t3.py`

    begin1 / init11 / order2   chip rc 0; guscio STOP al tempo 0: "the asynchronous reset rst is 1 from its declaration,
                               or it is given and taken away before the first active edge ..."
    advice  (rst=0; rst=1;)    STOP, stesso messaggio
    advice2 (rst=0; #1 rst=1;) uguale al chip fino in fondo
    rst_nb  (rst <= 1)         uguale
    decl1   (reg clk=1)        uguale
    init01  (clk parte da 0)   uguale

- **Il banco è giusto per questo chip:** `st` e `n` prendono il valore di reset in qualunque ordine partano i blocchi (ragionamento sul codice), e nessun registro senza reset li legge. In Verilator il chip va fino in fondo.
- **Il messaggio è falso:** il reset è dato in un `initial` ed è tenuto. Il consiglio "Give it in an `initial` (rst = 0, then 1)" non basta: serve `#1` in mezzo, o `<=`.
- **Il piano si contraddice:** "Al tempo 0 passano i valori dati negli `initial`" e "un reset attivo alto che *sale* prima del primo passo passa". Qui il reset non passa.
- **Non è nuovo:** a151cbd5 si fermava sullo stesso banco, con l'altro messaggio ("changes with `=` at the same instant as an edge"), che era vero. Con 587a988f il messaggio è cambiato in quello falso.
- **La fermata serve** quando un registro senza reset legge quelli con il reset (`mix.v`): lì, togliendo i due controlli nuovi, il guscio sbaglia (chip `00`, guscio `07` al tempo 1).
- **Perché non è ALTO:** si ferma subito, con un messaggio, nessun valore sbagliato; riguarda solo un clock che sale al tempo 0 con un valore di reset diverso da quello iniziale.
- **Correzione minima:** messaggio con `#1` (o `<=`, o clock che parte da 0) e una riga nei Limiti.

## Risposte alle domande
| Domanda | Risposta |
| --- | --- |
| Valore diverso senza messaggio? | Non trovato |
| Ferma un banco giusto? | **Sì**, rilievo 2 (con messaggio, al tempo 0) |
| Cambia il guscio di un chip a un orologio? | No sui 2 chip provati (sotto) |
| Prove buone con codice sbagliato? | Non trovato; ma una prova di guasto non gira (rilievo 1) |
| Buco nuovo dalle ultime correzioni? | Nessun valore sbagliato; peggiorato solo il messaggio del rilievo 2 |

## Provato senza trovare differenze
- **Ordini a caso, più larghi di `prova_orders.py`** (`fz.py`, `fy.py`, `fb.py`): blocchi che rispondono a clock, reset, ingressi e uscite, con `=`, `<=`, `#0` doppio, `<= #n`, `fork`. Chip `mix`, `sel`, `due`; due programmi con `--backdoor`. **4.000 corse, 1.056 uguali fino in fondo, le altre uguali fino a una fermata, 0 diverse.**
- **Tempo 0** (`t5.py`): reset, ingressi e clock dati in 6 modi, 3 ordini, 3 chip: 2.700 corse, 912 uguali fino in fondo, le altre uguali fino a una fermata, 0 diverse.
- **I controlli nuovi per il tempo 0 sono coperti:** togliendoli tutti e due (`fault2/`), `prova_orders.py` su `mix` dà 35, 33 e 33 corse diverse su 300.
- **Array e reset:** task e funzione che scrivono l'array si fermano nel convertitore; vettore da 32 bit e memoria con il solo clock sono uguali al chip.
- **Reset tolto sul fronte che il chip non usa, o dato e tolto con `<=` al tempo 0 e a 22:** uguale (`sync_release`, `rst_nb`).
- **Chip a un orologio contro `/home/claude/base2`:** chip `one` (memoria, senza `--backdoor`, confronto acceso) 8 file identici; chip `neg` (con segno, `--backdoor`, `--senza-confronto`) 9 file identici. Le altre combinazioni non sono finite in tempo.

## Non provato
Rocket, PicoRV32, UVM, `rifai_*.sh`, `fuzz_multi.py`, `prova_same.py`, `prova_faults.py` intera, `prova_orders.py` intera sul codice giusto; letture e scritture per nome in simulazione; il giro del contatore a 64 bit (solo letto); `-D` e `--fnx` v2.

## Pre-Landing Review: 2 issues (0 critical, 2 informational)
- [INFORMATIONAL] (10/10) `lab/rtl-fpga/multi-clock-wrapper/prova_faults.py:58`: il testo del guasto non c'è più nel codice
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/g1-g2/multi_clock.py`, `body()`, fermata `rst !== fnx_a_K`: al tempo 0 ferma un banco giusto con un messaggio falso
- Lettori che non hanno risposto: nessuno lanciato.
- Gate edits: none: strumento di gstack non lanciato; a mano, il commit aggiunge prove e non ne toglie.

**PULITO**
