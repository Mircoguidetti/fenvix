# Giro 3: `plan-eng-review` sul piano "radice" (23/12/2026)

Oggetto: `../PIANO.md`. Istanza nuova, skill gstack applicata a mano (niente telemetria, Codex, domande, push).
**Verdetto: NON PULITO. 0 CRITICI, 1 ALTO, 1 MEDIO, 1 BASSO.** La strada regge. L'alto e il medio nascono dalle correzioni del giro 2.
Per tutti e due c'è una correzione piccola; quella dell'alto è già provata qui.

## Cosa ha verificato / cosa NON ha verificato
Verificato (eseguito qui, `/tmp/rev_g3_gstack/`): misura su `full_case`; passi 4a e 5 su una copia della sonda (i 36 casi di `fuzz_n5`
fra i primi 600 che oggi passano, più circa 35 file miei); regola dei moduli di 5.3 B sul **testo** dei 19 archivi (mai convertiti).

NON verificato: i passi 4a e 5 sugli altri 1.600 casi, sui controesempi e sui test di N5; il passo 6 (nomi); PicoRV32 con il firmware;
quanti moduli di 5.3 B passano (vietato convertirli); la stima totale (la somma, 24 h, torna).

## Rilievi provati

**1. ALTO. Con i passi 4a e 5 scritti nel piano, 2 casi su 36 vanno da "passa" a "fermato": 5.2 lo vieta e usa proprio quei casi.**
Il passo 5 ferma ogni registro nato dal secondo giro in poi con clock o reset negato e dice "come oggi". Non è così: oggi quei casi
passano. Il passo 4a (via le scritture dei segnali mai letti) dovrebbe evitarli, ma non basta, e a volte fa danno.

| Caso | Oggi | Con il piano | Perché |
| --- | --- | --- | --- |
| `fuzz_n5` 498 | 0 differenze | FERMATO "registro nato dopo il primo giro con fronte negato" | `t2` è letto, ma solo per calcolare `l2_0`, che è morto: una passata non basta |
| `fuzz_n5` 562 | 0 differenze | FERMATO "--clock clka: la porta non è usata da niente" | 4a toglie l'unico registro rimasto su quel clock |
| `c/g5.v`: `always @* begin yy = r1; if (DBG) yy = l[0]; end`, `DBG = 0` | 0 differenze | FERMATO come il 498 | `l` è letto nel testo, ma sotto un parametro spento |

Ripetere 4a fino a che non cambia più niente recupera il 498 (35 su 36), non il 562 né `g5`.
*Correzione provata* (era la voce (a) del rilievo 1 in `04`; il piano ha scelto solo la (b)):
- leggere il verso **una volta, dal formato del passo 2**, da `llhd.wait`: per ogni segnale scritto dal processo, quale porta osserva e
  con quante inversioni (seguendo `llhd.net` e `llhd.assign_net`). Le porte si abbinano per **posizione**, non per `%argN`, che cambia;
- in ogni giro verso = inversioni del registro meno quelle della tabella; se il segnale non c'è o ha due risposte, ci si ferma;
- togliere la regola dei segnali mai letti, che non serve più.

Risultato senza 4a: **36 su 36** passano; `g5` passa; **`T5` e `S1` passano** (0 differenze, 4 corse su 4), non solo "si fermano". In 5.1
spostare `T5` e `S1` fra quelli che devono passare e aggiungere `g5`, 498 e 562. Sparisce anche l'eccezione "mai letti" di 5.

**2. MEDIO. La regola meccanica di 5.3 B tiene molti moduli fermi nel reset: "passano" senza provare niente.** "Bassi se il nome finisce in
`n`, `ni`, `_n`" contraddice le righe 5 e 6 della tabella dello stesso piano (`rst` e `reset`, bassi). Ricerca nel testo (`cens.py`):
- **almeno 26 moduli con il verso sbagliato**: 17 di tinyriscv (`rst`), 3 di learn-fpga (`resetq`), `FemtoRV32` (`reset`), 2 di I2C
  (`nReset`), `spi_master` (`nrst`), `cv32e40p_alu_div` (`Rst_RBI`), `pulp_clock_gating_async` (`rstn_i`);
- `RES` di DarkRISCV (8 file) non contiene `rst` né `reset`: diventa un ingresso a caso, cioè reset in metà dei tick;
- "contiene `rst`" prende anche `S_AXI_AWBURST`, `S_AXI_ARBURST` (9 moduli di wb2axip), `rstrb`, `first`: fermi a 0 quasi sempre.

Con il verso sbagliato il modulo è fuori dal reset per 20 e 16 tick su 1000 (semi 1 e 2), al massimo 12 di fila. Prova (`pol.py`): modulo mio in
stile tinyriscv, risultato pronto dopo 16 passi, con un errore messo apposta. Regola del piano: "0 differenze", 2 semi su 2. Verso giusto:
errore visto al tick 28, 2 semi su 2. Quei moduli contano fra i 30 che devono passare.
*Correzione:* (a) nome intero, senza maiuscole: `res`, oppure `rst`/`reset` come parola o pezzo separato, mai `burst`, `first`, `rstrb`; (b) verso
dal sorgente se c'è (`negedge`), se no si prova con **solo Verilator** nei due versi e si tiene quello con più stati diversi (`stati_diversi`
c'è già in `prova2.py`); si scrive nella tabella prima di convertire; (c) un modulo conta come *passa* solo se almeno metà dei bit di
stato cambia almeno una volta, se no "poco provato" (soglia decisa dal revisore, da rivedere).

**3. BASSO. "Regola meccanica, senza scelta a mano" lascia una scelta a mano, e il numero è basso.** "Non banchi di prova né modelli di
simulazione" non dice quali cartelle. Con un filtro ragionevole sui nomi delle cartelle trovo 514 moduli con un fronte, contro i 200-300 stimati
(17 leggono due clock già nel loro testo: il minimo di 3 non è impossibile). Tempo: circa 11 minuti, resta nella stima. *Correzione:* scrivere in
`chip.tsv` le cartelle prese per ogni archivio, prima di convertire; numero stimato 400-500.

## I rilievi del giro 2
| Rapporto | Chiusi | Riaperti |
| --- | --- | --- |
| 03 (12) | 1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 | 2 → qui 1 (ordine a posto, resta la regressione) |
| 04 (10) | 2, 3, 4, 5, 6, 7, 8, 9, 10 | 1 → qui 1 (niente più errore in silenzio, ma la fermata scelta è una regressione) |

## Le due scelte nuove del piano
- **`full_case`: la misura è giusta.** Rifatta: senza l'attributo (9 punti su 10) 0 differenze strette, 3 semi, 151 registri; con l'attributo
  diverso ai tick 65, 1271, 862. In più, con il reset di 5.3 e istruzioni valide a caso: 6 semi × 3000 tick, 0 differenze, circa 2.960 stati diversi.
- **Togliere la maschera X: scelta giusta.** `4'bx` in un registro e in una somma, `=== 1'bx` su un filo scollegato, bit fuori misura, `default: 'x`: 0
  differenze strette, oggi e con "radice". `unique` e `priority` senza voce valida, con `--no-assert`: 0 differenze. Gli esiti salvati della
  prova a caso erano già stretti (`prova_mirata` e `fuzz_n5` non usano la maschera).
- Attributo tenuto dove serve: valore diverso con avviso, come scritto nella sezione 4 (`c/lat1.v`: 0x3 contro 0x0; senza, `c/lat2.v` si ferma).

## Le sezioni della skill, in breve
- **Passo 0, ambito:** accettato. Già esistente e riusato: `converti2.py`, `abbassa.py`, `banco2.py`, `programma.py`, gli esiti salvati.
- **Architettura** (rilievo 1):
```
testo unico -> --ir-llhd -> Modifica 1 -> [llhd-deseq + Modifica 2 + passi in mezzo] x n giri -> controllo del segno
                   |                                   ^
                   +-> tabella: segnale -> porta osservata, inversioni (letta UNA volta, vale in ogni giro)
```
- **Codice e prestazioni:** nessun rilievo. **Prove:** rilievi 2 e 3. Nei 25 file di forme letti (su 26) nessun registro è "mai letto": 5.1 non è vuoto.
- **Modi di guasto silenziosi:** nessuno nuovo nel traduttore; uno nella misura (rilievo 2).
- **Luogo di lavoro:** scelta confermata (qui, 0 €). **Fuori ambito:** cicli `for`, latch, memorie a due clock. **In parallelo:** no.
- **Compiti:** T1 tabella dei versi al posto di 4a (1); T2 regola dei reset e stato che si muove (2); T3 cartelle (3). Poi un revisore nuovo.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN (script gstack non eseguiti) | 3: 1 alto, 1 medio, 1 basso |
| Outside Review | altra istanza, lanciata dal chiamante | Independent 2nd opinion | 0 | non lanciata da qui | - |

- **VERDICT:** NON PULITO. Le correzioni devono tornare a un revisore nuovo.
- **UNRESOLVED DECISIONS** (deciso dal revisore, da rivedere): tabella dei versi al posto di 4a; soglia "metà dei bit di stato si muove".
