# Giro 5, revisore esterno: piano del compilatore v4 (23/12/2026)

Letti: il piano, i contratti ISA v2 e v4, `CL.md`, il codice da cui parte (fase 2, fase 3, quota-scambio, O8, lr10-fnxir, pacchi) e i loro
risultati. Non letti: gli altri rapporti in `gstack/` e il codice in scrittura. Programmi di prova in `/tmp/rv-es5` (fuori dal repo).

**Esito: PULITO. 0 critici, 0 alti, 0 medi, 3 bassi.**

## Rilievi

**B1 (BASSO). Manca W, le parole di memoria di un core.** Il §3.7 butta i candidati che non stanno nei limiti "(due parti, 4.096 parole di
programma, memoria)", ma il limite della memoria non ha un numero e W non è fra i "Parametri" del §3.
Prova: la regola di oggi (`compila.parole_per_core`) dà 16.384 quando la memoria più grande sta in 16.384 parole, ed è il caso di lr10 (8.192,
`RISULTATI-LR10.md` §2). O8 invece usa 32.768 (`o8.py` r. 29 e 203). Con N 4 e k 331 il core più pieno di ogni FPGA di lr10 ha 25.088-32.768 parole
(12 file `o8-memorie/risultati/lr10sm/p*-k331-N4-*.json`): con W = 16.384 nel documento il modello li rifiuta tutti ("memoria fuori dalla memoria locale").
L'errore si vede subito, non dà un programma sbagliato.
Correzione: "W = 32.768 nei core con memoria se N > 1; con N = 1 la regola di oggi", e W fra i parametri.

**B2 (BASSO). Gli ingressi del chip non hanno una parte dei registri.** Il §3.6 mette nella pipeline "risultati, padroni, arrivi da altre FPGA" e
nella rete "arrivi dei `SEND` e copie"; poi le costanti. Gli ingressi del chip non ci sono.
Prova: ISA §6 li vuole in registri scritti dall'host; `compila_fpga.pezzo` li dà tutti alla FPGA 0 e a chi li legge; `calendario.pianifica` dà un posto
anche a quelli che nessuno legge; `compila_v2.py` (testa e `fissi_p`) li mette nella pipeline. Occupano il registro per tutto il Vcycle, quindi contano nel tetto di 1.792.
Correzione: aggiungere "ingressi del chip" all'elenco della pipeline.

**B3 (BASSO). Fonte sbagliata per i tre semi.** Il §6 scrive "due passi e tre semi (1 g, quota-scambio §3)". Lì il giorno è solo per "V = 1 con la divisione
in due passi"; i tre semi vengono da `divisione-urgenti/RISULTATI.md` §3, "poche righe di codice". Il totale non cambia.
Correzione: citare tutte e due le fonti.

## Prove fatte, senza errori
- **`lista.cpp` contro il calendario di oggi:** 1.500 circuiti a caso, tori 1 × 1 - 4 × 2, L 1, 3 e 14, divisione a caso, con `XSEND`: stessi cicli
  nodo per nodo 1.500 su 1.500.
- **Due passi su circuiti piccoli:** 400 circuiti, k 2, 4 e 6, KaHyPar con i vertici fermi: 327 divisi, nessun blocco, nessun vertice fermo spostato. Gli
  altri 73 sono i casi piccoli o senza lavoro urgente, che il piano tratta a parte.
- **P8 si può fare come è scritta:** 330 FPGA prese da sole (parole `x:` a caso, registri a caso, 10 parole senza posto, 520 `XSEND` verso caselle senza
  destinazione), ISA v2, nel modello Python e in quello C++ della fase 3: uguali all'interprete per 15 cicli.
- **Il generatore di P2 fa capitare le parole tolte:** in 600 circuiti, 52 parole `x:` non lette in una FPGA, 32 che non servono a nessuna FPGA (29 circuiti).
  80 circuiti su 1.500 non hanno uscite che dipendono da uno stato: lì il compilatore si ferma, come scritto, e P2 conta solo gli eseguiti.
- **Parola presa dalla posizione:** confermato leggendo `togli_non_lette` e `unisci` (`enumerate(v['parole'])`). Il numero fisso del §3.3 lo evita.
- **Tori:** 12 × 8 con N 4 dà 24 posti con memoria, 18 × 18 ne dà 81: tutti dalla formula, senza riempimento. `_posti` con 8 core su 8 posti prova 40.320
  disposizioni, cioè il tetto della ricerca completa: "fino a 8 core" è giusto.

## Numeri ricontrollati sui file, tutti giusti
- 3.601 e la soglia 3.781 (`periodo-meglio.txt`, 3.601 × 1,05 = 3.781,05).
- 275 cicli su 2.570 (2.843 − 2.568, FPGA 5); al più 645 e 234 registri e 0 core oltre i limiti sulle 8 FPGA a k 331.
- 31.918 contro 2.607 a 320 core; `vivo` a r. 71 di `FnxRocket.scala`; 217 compilazioni di O8.
- 3.713-4.031 del caricatore (`rtl-a*-X2666.txt`); 6.196 cicli con X = 4.000; 5.001-5.072 contro 4.679-4.696.
- Somme della stima: 9 + 7,5 = 16,5 g; 10 g in `PROGETTO-core-v4.md` §4; core v4 mezza giornata contro 18 g; r. 66-67 di `RISULTATI-A2.md`.

## Non controllato
- I numeri che il piano prende dai rapporti in `gstack/` (341-350 registri, 8 programmi su 400): non potevo leggerli.
- P7 e P8 sui chip veri: oltre il minuto e i 2 GB. Che P7 stia sotto 3.781 lo dirà la misura.
