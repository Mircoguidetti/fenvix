# gstack `plan-eng-review` del piano "Pacchetti UVM attaccati al motore" (25/12/2026)

**Esito: NON pulito. 0 critici, 1 alto, 6 medi, 5 bassi.** L'idea è giusta e si può fare: i due programmi, la fermata calcolata in anticipo e il modello tradotto reggono.
L'alto va corretto prima del codice. I medi si chiudono quasi tutti con una riga nel piano.

Bersaglio: `../PIANO.md`, scelto da chi ha lanciato la revisione. Voto e sicurezza (n/10) su ogni rilievo. UP = `lab/rtl-fpga/uvm-packets/`, BR = `lab/rtl-fpga/uvm-reference-bench/`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui**, sul chip a 6 core già convertito, con programmi piccoli miei fuori dal repository:
  - `stop` dipende da 70 registri, 123 operazioni, **0 memorie** e solo dagli ingressi `limit` e `draining`: il passo della §2 si può fare. Gli 8 registri `err` stanno già tutti sulla stessa FPGA;
  - i nomi dei registri e delle memorie che `pk_taps.sv` legge, nel programma compilato (rilievo 1);
  - delle 132 letture anticipate dal compilatore, **0** sono su memorie di `pk_logic` (rilievo 10);
  - Verilator, su un circuito finto: `g_ac[0].req` si trova, `g_ac_0.req` no.
- **RIFATTO il conto** dai risultati salvati: cicli, pacchetti per ciclo, ore (rilievi 6 e 7).
- **LETTO:** codice di UP e BR, `run_model.cpp`, `motore.cpp`, `confronto.py`, `anticipa.py`, il progetto del programma host.
- **NON verificato:** la velocità del modello tradotto; se il 5×5 sta nel container; se il convertitore accetta il chip guasto riscritto; quanto si allunga il programma con `stop_next`. Nessuna compilazione rifatta.
- **Non fatto della skill:** script di supporto, telemetria, registri di gstack e Codex non ci sono. La seconda voce manca: la dà il revisore esterno (prova 7 del piano).

## Rilievi
**1. ALTO (9/10) — PIANO:14 e 48. Metà dei registri di `pk_logic` non ha lo stesso nome, e il confronto che c'è già si ferma.**
Il piano dice che i registri "hanno ancora il loro nome, quindi si leggono per nome come fa oggi `pk_taps.sv`". Non è così per tre gruppi:
- **456 registri su 900** stanno in blocchi `generate`: in FNX-IR `u_logic/t0/g_ac_0.req`, in Verilator `g_ac[0].req`. `fase1/banco/confronto.py:13` lo dichiara: la mappa non li traduce e il confronto si ferma. Nel chip non ce n'è nessuno, per questo finora non si è visto;
- le 8 tabelle di ogni core che `pk_taps.sv` legge (`oa_req`, `oa_cycle`, `ob_addr`...) e le 2 di ogni bus (`o_addr`, `o_cycle`) sono fili, non registri: nel programma non ci sono;
- `u_mmio/u_watch/longest`, `windows` e `from` **non esistono più**: valgono sempre 0 e il convertitore li ha tolti. `pk_taps.sv:97` ne legge due a ogni fermata.

Rischio: se il confronto nuovo salta i nomi che non trova, la prova 1 passa con metà della logica non guardata.
**Correzione:** una tabella dei nomi scritta da un programma (`g_x_N.r` → `g_x[N].r`; tabelle ricomposte dai loro registri; i 3 tolti in un elenco chiuso, valore 0, controllati in Verilator). Ogni altro nome mancante ferma tutto. La prova 1 stampa quanti registri ha confrontato: devono essere tutti.

**2. MEDIO (9/10) — PIANO:41-43. Con la scelta del guasto come ingresso, i banchi di oggi non la collegano.**
`FnxTop dut (` in BR `uvm/tb.sv:45` e in UP `tb/tb_pk.sv:31` non ha `fnx_fault_sel`, e il piano dice che quei file non cambiano. L'ingresso resta a 0: nessun guasto agisce, e il passo 1 ("32 righe su 32") non può riuscire. Il piano dimentica anche `fnx_fault_pkg::nth`, la seconda variabile scritta da fuori (`tb_pk.sv:209`).
**Correzione:** l'ingresso si ferma in `FnxTop`. Con la macro dei banchi lo prende da `fnx_fault_pkg::sel`, senza macro è una porta di `PkTop`. `nth` diventa la costante 20. I moduli da attraversare sono 12: lo fa lo script, con un conto esatto per ogni modifica.

**3. MEDIO (9/10) — PIANO:32. La prova "`stop_next` = `stop` del ciclo dopo" è falsa a ogni fermata per limite.**
`stop` contiene `(cycle > limit) | (draining & idle)` (`pk_logic.sv:111`). Esempio: limite 4.094, ciclo 4.094: `stop_next` = 1 perché 4.095 > 4.094. Ci si ferma, UVM alza il limite a 8.126, e nel ciclo dopo il motore dà `stop` = 0. Nel guasto 1 con 1 agente le fermate senza anelli da leggere, cioè quasi tutte per limite, sono 62 su 102 (`results/3x3f.txt`).
**Correzione:** confrontare con lo `stop` di Verilator **dopo il fronte e prima di cambiare gli ingressi**.

**4. MEDIO (9/10) — PIANO §1. Mancano `ack` e `draining` nei viaggi.**
`ack` deve valere 1 per **un solo ciclo** alla ripartenza (`pk_tile.sv:235`, UP `RISULTATI.md` §7). Se resta a 1 l'anello risulta sempre vuoto: la fermata "anello pieno" non scatta più e i pacchetti si sovrascrivono. Se manca, dopo il primo anello pieno ci si ferma a ogni ciclo.
Conta anche per la FPGA: nel modo a ingressi fermi del programma host gli ingressi valgono per tutta la corsa (`PROGETTO-runtime.md:62`), quindi `ack` vuol dire una corsa da 1 ciclo e poi il resto, cioè un viaggio in più a fermata.
**Correzione:** nella §1 il comando è "1 ciclo con `ack` = 1, poi `ack` = 0 fino a stop"; `stop_next` si guarda anche in quel primo ciclo; il viaggio in più entra nella prova 6 e nel campo `trips` del conto.

**5. MEDIO (9/10) — PIANO:55. Nessuna delle due difese vede un messaggio perso.**
Numero, ciclo e somma si controllano quando un messaggio **arriva**. Se la risposta non arriva, UVM aspetta sul socket per sempre, e `UVM_FATAL [LINK]` non esce mai.
**Correzione:** una terza difesa, un tempo massimo di attesa dai due lati, più lungo della corsa più lunga tra due fermate (4.094 cicli: circa 9 secondi a 480 cicli al secondo; 60 secondi bastano).

**6. MEDIO (8/10) — PIANO:36 e 73. Il tempo macchina è sottostimato: i 7 milioni di cicli sono solo la prova 2.**
12 corse buone = 2,05 milioni, 28 con i guasti = 5,43 milioni: totale 7,49. Mancano le prove 1, 3, 4 e 5. La prova 5 da sola è 5 × 10 × 133.636 = **6,7 milioni di cicli sul 5×5**, che ha 3,2 volte le operazioni. Se il 3×3 va a 2.000 cicli al secondo e la velocità segue le operazioni, sono circa **3 ore**, non "sotto le 2 ore" in tutto.
**Correzione:** una tabella cicli × chip × prova; la soglia di velocità scritta per il 3×3 **e** per il 5×5; se non basta, dire prima quali corse si tolgono (per esempio 5 ripetizioni invece di 10).

**7. MEDIO (8/10) — PIANO:60-61. Il conto mescola due macchine senza una regola.**
Il tempo di UVM si misura qui, il banco di oggi viene da UP §4, un'altra sessione. Quanto può pesare: in `results/5x5.txt`, 24 agenti, quasi lo stesso lavoro (15.473 e 15.553 pacchetti) costa 158 e 295 ms, **1,9 volte**. Il piano rifà UVM da solo, ma non dice che cosa ne fa.
**Correzione, da scrivere prima di misurare:** rapporto = UVM da solo in UP / UVM da solo qui; se è più di 1 si moltiplica (d), se è meno di 1 non si tocca. E nel caso peggiore il banco è la sua ripetizione **più bassa**, come vuole `uvm_verdict.py`.

**8. BASSO (9/10) — PIANO:52.** Per i guasti serve `+QUIT=1000000` (UP `check_live.sh:9`). Senza, 3 corse su 28 (guasto 2 con 8 agenti, 7 con 4 e 8) finiscono a 50 errori con "no end", e `compare.py` le dà `NOT COMPLETE`. **Correzione:** scriverlo; il passo 1 della §4 invece resta a 50.

**9. BASSO (9/10) — PIANO:53.** "Fermata a ogni ciclo: stesso risultato" vale solo con la tabella delle attese (`+STIM`). UVM estrae i numeri a caso a ogni fermata, prima `a_ready` e poi le attese (`pk_agents.svh:166-169`): con altre fermate l'ordine cambia e il chip fa un'altra strada. **Correzione:** dirlo nella prova 3.

**10. BASSO (9/10) — PIANO:67.** "La prova 1 con le scritture lo controlla" non è vero per questo programma: nessuna delle 132 letture anticipate tocca `pk_logic`, quindi la trappola non può scattare. Potrebbe sul 5×5. **Correzione:** uno script elenca le letture anticipate; se una è su una memoria scritta da UVM lo dice, e per quella la prova va fatta apposta.

**11. BASSO (7/10) — PIANO:52 e 58.** La prova 2 dice "se il 5×5 ci sta", la prova 5 è tutta sul 5×5 e non ha una riserva. **Correzione:** se non ci sta, il programma del motore rimanda dallo stesso socket i pacchetti registrati del 5×5 e il chip a 6 core gira accanto, scrivendo che è una registrazione.

**12. BASSO (8/10) — PIANO:53.** Tra i motivi di fermata manca `stub_done & ~was_done` (`pk_logic.sv:111`), la fine del test con 1 agente. **Correzione:** aggiungerlo all'elenco che si conta.

## Le quattro sezioni della skill
- **Ampiezza:** circa 10 file nuovi, sopra la soglia di 8. Tenuta com'è: il pezzo più tagliabile è il modello tradotto, ma senza la sola prova 2 dura 4,3 ore e la 5 circa 12. *Deciso da Claude, da rivedere.*
- **Architettura:** rilievi 1, 3, 4, 5. Seconda forma provata: chi legge gli anelli sta nel programma del motore. Un viaggio in meno, ma il motore dovrebbe conoscere UVM, e su FPGA non è così. Si tiene quella del piano.
- **Qualità:** rilievi 2, 10. Da riusare: `fase1/banco/verilator.py` (nomi visibili) e la direzione degli indici di `confronto.py`.
- **Prove:** rilievi 8, 9, 11, 12. **Velocità e conto:** rilievi 6, 7.
- **Controllato e a posto:** il traffico corto somiglia a quello lungo (22 agenti: 0,110 contro 0,114 pacchetti per ciclo; 14: 0,085 contro 0,088); i valori fissi di `PkTop` (100.000 e 50.000) sono quelli del banco; `pk_need` scrive solo posti che il chip non guarda.

## Che cosa può rompersi
| Dove | Guasto vero | Prova | Si vede? |
| --- | --- | --- | --- |
| nomi | registro non trovato e saltato | manca (1) | **no, in silenzio** |
| ripartenza | `ack` tenuto a 1 | prova 2 | sì, operazioni diverse |
| socket | risposta persa | manca il tempo massimo (5) | resta appeso |
| tabelle di UVM | dato vecchio già letto | non scatta qui (10) | da dire |
| conto | macchina più veloce di quella di UP | manca (7) | **no, numero troppo bello** |

**Fuori da questo lavoro:** lr10 intero, la FPGA vera, il programma host. **Ordine:** prima `stop_next`, tabella dei nomi e prova 1; poi collegamento e chip guasto, che si possono fare insieme; poi le prove 2-4; la misura da sola, a macchina ferma. Nessuna voce per TODOS.

## Compiti
- [ ] **T1 (P1)** tabella dei nomi e conteggio completo — rilievo 1. Verifica: 900 registri di `pk_logic` su 900.
- [ ] **T2 (P1)** `ack`, `draining`, tempo massimo nel protocollo — rilievi 4 e 5. Verifica: messaggio perso dà `[LINK]`.
- [ ] **T3 (P1)** ingresso del guasto in `FnxTop`, `nth` costante — rilievo 2. Verifica: 32 righe su 32.
- [ ] **T4 (P1)** regola del conto scritta prima della misura — rilievo 7.
- [ ] **T5 (P2)** correggere le prove e il tempo macchina nel piano — rilievi 3, 6, 8-12.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN (non registrata) | 12 rilievi, 1 buco silenzioso critico per la skill (nomi, rilievo 1) |
| Outside Review | Codex | Seconda voce | 0 | unavailable | non installato |

- **OUTSIDE COVERAGE:** nessuna; la dà il revisore esterno del progetto.
- **VERDICT:** NON pulito. Tutte le correzioni proposte sono raccomandazioni decise da Claude, da rivedere. Dopo le correzioni serve un altro giro.

NO UNRESOLVED DECISIONS
