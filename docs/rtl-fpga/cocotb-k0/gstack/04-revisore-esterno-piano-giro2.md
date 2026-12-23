# Revisione esterna del piano K0, giro 2 (23/12/2026)

Revisore indipendente, senza skill. Letti: `PIANO.md`, `CONTROLLO-COCOTB.md`, il codice al commit 7e39d9e0, cocotb 2.0.1,
i due rapporti del giro 1.

**Esito: PULITO** (zero critici, zero alti). **Conteggio: 0 critici, 0 alti, 1 medio, 3 bassi.**

## Risposta alle domande

- **Domanda 1 (cocotb regge il guscio?): sì, avrà una risposta vera.** I valori attesi di P1-P6 tornano nelle corse già
  fatte dai revisori del giro 1 (log riletti). P3 dà davvero "nessun trap in 1000000 cicli" (`rotto-banco/results.xml`).
- **Domanda 2 (quanto costa?): sì.** Il modo 1 toglie l'avvio e il banco semplice con le stesse opzioni. I file del chip
  sono compilati con le stesse opzioni di ottimizzazione (`-Os` nei log di tutti e due).
- **Una prova può passare quando non dovrebbe?** Sì, due: P7 (rilievo 1) e P9 (rilievo 2). Nessuna delle due cambia le
  risposte alle domande 1 e 2.
- **Limiti del controllo:** nessuna violazione trovata nei 7 punti. Solo K0, solo cartelle nuove, commit fissato.

## Rilievi

**1. MEDIO: P7 passa ancora con la sonda nel punto sbagliato.** Il piano chiede due cose: "vecchio + nuovo = 307.385" e
"gli stessi due numeri su chip e guscio". Una sonda messa dopo `ReadOnly` le rispetta tutte e due.
- Prova (MISURATO, corse intere, `/tmp/rev-piano2-esterno/py/test_p2.py`):

  | Sonda | Chip | Guscio | P7 come è scritta |
  | --- | --- | --- | --- |
  | tardi (sbagliata) | 0 vecchi, 307.385 nuovi | 0 vecchi, 307.385 nuovi | **passa** |
  | giusta (log del giro 1) | 307.385 vecchi, 0 nuovi | 307.385 vecchi, 0 nuovi | passa |

- Effetto: a G3 si direbbe "lì si vede il valore nuovo", che è falso. `sonda_tardi` da sola non lo impedisce: prova che lei
  dà 0 vecchi, non che `sonda` sia diversa da lei.
- Correzione: scrivere l'atteso di `sonda`: 307.385 vecchi e 0 nuovi. In più, `sonda_tardi` deve dare 0 e 307.385.

**2. BASSO: P9 passa anche sul chip, se la corsa fallisce per un altro motivo.** Per P9 l'atteso è solo "fallisce", e la
regola "vale solo se il messaggio è quello atteso" nomina P3 e P4, non P9.
- Prova: lanciato il **chip** senza `+FNXM` e senza la variabile che dà il firmware. Fallisce con `KeyError 'FW'`: P9
  sarebbe passata con il chip al posto del guscio.
- Attenzione nel codice: sul guscio vero il messaggio giusto ("guscio: manca +FNXM=programma.fnxm") sta **solo nel log**.
  In `results.xml` c'è "Simulator shut down prematurely", e `runner.test()` esce con `sys.exit(1)` (`runner.py`, fine di
  `test()`): se lo script non lo prende, si ferma lì.
- Correzione: per P9 pretendere quel messaggio nel log.

**3. BASSO: la regola delle corse sparse non copre `solo_clock`, che è un numero pubblicato.** Vale solo "oltre 5 s";
`rtl-solo_clock` dura 2-4 s.
- Prova (`/tmp/rev-piano-gstack/tempi.txt`): 2,583 / 2,164 / 3,481 s, avvio 0,261 / 0,213 / 0,218 s. Con la formula del
  piano: **3,7 / 3,1 / 5,2 µs**, +67% fra la più bassa e la più alta (macchina occupata). Nessuna regola lo segnala, e il
  numero va accanto ai 4,7 µs.
- Correzione: applicare il 15% anche a `rtl-solo_clock`, oppure pubblicarne sempre minimo e massimo.

**4. BASSO: `gus-solo_clock` non ha una formula, e il risultato cambia con quella che si sceglie.** Il piano dice solo che
"dice quanta ne resta senza Python a ogni ciclo".
- Prova (dati di `corto2.txt`, medie di 5 coppie): `gus-solo_clock` − `gus-base` = 10,0 µs; togliendo anche la stessa
  differenza sul chip (`rtl-solo_clock` − `rtl-base`) = 7,7 µs. Solo il secondo si confronta con "modo 2 − modo 1".
- In più il guscio qui sta in reset e in `gus-base` no. Motore da solo, 10 coppie da 60.000 cicli: in reset è più veloce in
  9 su 10, mediana 2,2 µs (macchina rumorosa: vale come indizio, non come misura).
- Correzione: scrivere la formula con le quattro varianti e "chip in reset" come limite.

## Nota, non è un rilievo

`analisi.py` usa le medie e `analisi.awk` le mediane, come in G0. Con le tre corse di `tempi.txt` danno 64,7 e 62,5 µs:
conviene scrivere prima quale dei due è "il numero" (in G0 erano le medie).

## Cosa NON ho verificato

- Nessuna misura a macchina libera. Il motore da solo è andato da 52 a 80 µs per ciclo fra una corsa e l'altra: la regola
  sulle corse sparse servirà davvero.
- Che la parte "cocotb" sia proprio un tetto: dipende da quanto pesa il banco SystemVerilog dentro `rtl-base`, non misurato.
- Le stime in ore; `installa.sh` non rilanciato; P1-P6 non rilanciati da me, solo riletti nei log.

Prove: `/tmp/rev-piano2-esterno/` (`py/`, `*/log`, `*/results.xml`, `motore_reset.txt`).
