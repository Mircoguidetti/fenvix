# Revisore esterno sul progetto del core v4 (22/12/2026)

Letti: `PROGETTO-core-v4.md` (qui "piano"), `ISA-v4.md`, `modello_v4.py`, `genera_v4.py`, `fnx_core.sv`, `fnx_macchina.sv`,
`fnx_nodo.sv`, il banco N4 e il generatore denso della fase 3. L'RTL v4 non esiste ancora: le prove sono fatte sul modello v4,
cambiato solo nel punto in cui il piano dice una cosa sua, e su piccole simulazioni. I programmi delle prove E1, E3 e E6 passano
tutti i controlli di `modello_v4.py`. Gli script erano in `/tmp/rev` (non nel repo).

**Conteggio: 0 CRITICO, 3 ALTO, 3 MEDIO, 1 BASSO.**

## ALTO

### A1. La regola della consegna, letta come è scritta, butta i lotti buoni e la macchina si blocca (piano r. 70)
Piano: "corsa vecchia **o FPGA ferma → si butta**; corsa nuova o copia ancora in uso → aspetta; se no si scrive".
Contratto §5.2 (r. 232-234): a FPGA ferma si butta solo un lotto della corsa finita o più vecchia; "uno della corsa dopo
**aspetta** che la FPGA parta". Se la FPGA 0 parte prima della FPGA 1, il primo lotto della corsa nuova trova la 1 ferma: con
l'ordine del piano è perso.
Prova (E1): 120 programmi di `genera_v4` con V = 1 e F = 2, partenze sfalsate fino a 200 cicli, corsa da 5 Vcycle.
- Contratto: 120 su 120 finiscono.
- Ordine del piano: 1 finisce, 113 "macchina bloccata", 6 si fermano per un lotto mancante ("numero 1 fuori ordine").

Correzione: prima "corsa nuova → aspetta", poi "corsa vecchia o FPGA ferma → si butta".

### A2. Lo scolo non aspetta la consegna in corso: un ingresso vecchio copre quello nuovo (piano r. 57)
Lo scolo aspetta "la pipeline, la rete, la raccolta e i lotti di stato". Non aspetta un lotto di **ingresso** che si sta già
scrivendo nelle cassette. Con "una parola per core per passo" (§2.4) un lotto può durare molti cicli. Contratto §5.2: a FPGA
ferma nella cassetta non entra nessun lotto.
Prova (E6): 1 core, VCPL 2.100, un lotto di ingresso da 1.900 parole (Cp = 2.048, permesso), Q = 2, fermata al primo Vcycle.
Dopo la fermata l'host scrive gli ingressi fermi = 7 (500 cicli dopo, 2 µs a 250 MHz) e fa una corsa da 1.
- Contratto: uscita 7.
- Piano: a FPGA ferma mancano ancora 1.699 parole; finiscono sopra quelle dell'host e l'uscita è **101**, senza errori.
- Piano con lo scolo che aspetta anche la consegna in corso: uscita 7.

### A3. "Caso peggiore, senza pause" è falso: con una pausa la coda degli `XSEND` trabocca (piano r. 64-65)
In pausa il ciclo logico è fermo, ma i valori già partiti arrivano lo stesso nella coda (fino a L − 1 = 13 in più per core). La
raccolta non può prendere un passo che aspetta un ciclo logico non ancora arrivato. Succede quando un passo mette insieme parole
di core diversi, pronte in cicli diversi, cioè la forma del piano.
Prova (E3): 2 core, L = 14, VCPL 1.500. Il core 0 fa 700 `XSEND` di fila; la prima parola del lotto è del core 1, al ciclo 511;
un ingresso scade al ciclo 524. Il modello v4 accetta il programma e lo esegue, anche con l'ingresso in ritardo.
- Conto senza pause: massimo 512 parole, uguale a XF, quindi il caricatore accetta.
- Con una pausa al ciclo 524 (bastano 14 cicli): massimo **524**, 12 parole oltre la coda.

Correzione: contare come già in coda le parole emesse da meno di L cicli (o lasciare L − 1 posti liberi nel conto).

## MEDIO

### M1. Programmi validi con Rn diverso da 256 o L < 3: il core non li può eseguire e il piano non lo dice
Il piano riusa il banco `rf_diviso_rete256_lutram.v` (rete fissa a 1.792-2.047) e la pipeline della v2 (`fnx_core.sv` r. 340:
serve L >= 3; r. 236: di `rd` di un `SEND` restano 8 bit). Il contratto accetta ogni Rn potenza di 2 e L >= 1. Con Rn = 512 un
`SEND` al registro 1.536 scriverebbe il 1.792. Fra i limiti dichiarati in §7 questi non ci sono. Il banco v2 li rifiuta
(`rtl.py` r. 155).
Prova: `modello_v4` accetta Rn = 128 (con la pipeline che scrive r1800), Rn = 512 e L = 1. Dei 119 programmi V = 1 che
`genera_v4` compila con i semi 0-119, **87** hanno Rn = 512 o L < 3. Sono gli stessi "programmi a caso di `genera_v4`" che §3
vuole usare: serve un generatore con Rn = 256 e L >= 3.

### M2. I programmi densi v2 non si convertono con le "stesse istruzioni" (piano r. 24)
Il modello v4, da cui il piano fa passare ogni programma (r. 88), li rifiuta. Il generatore v2 riscrive lo stesso registro più
volte per Vcycle e legge prima il valore del Vcycle precedente. In v4 non si può: uno stato si scrive una volta sola (§2.4) e un
temporaneo non passa al Vcycle dopo (§2.5).
Prova (E2): 60 programmi densi (toro 2 × 2, L = 14, F = 1): **60 su 60** hanno almeno un registro così. Portati in v4 con le
stesse istruzioni, 60 rifiutati su 60 ("legge r.., non scritto in questo Vcycle"). Serve un generatore denso v4: è lavoro
che la stima non nomina.

### M3. Una casella che va in più lotti: la raccolta non dice come si fa (piano r. 60-62)
Il piano prende le parole da una coda e le scrive "in **una** riga". Per il contratto (§5.1) una casella può stare in più lotti,
e quella della fermata ci sta sempre: F lotti per le FPGA e uno per l'host. Se la parola esce dalla coda al primo passo, gli
altri lotti non si completano mai e la FPGA aspetta la fermata per sempre.
Prova: 120 programmi su 120 di E1 hanno una casella in più di un lotto. Il piano deve dire che un passo può leggere la testa
della coda senza toglierla (o scrivere più righe), e contare quei passi in più.

## BASSO

### B1. "Come P7 della fase 3" per 2 g di prove (piano r. 132)
P7 sono solo i guasti, 1 g (`PROGETTO-fase3.md` r. 79). Le prove a caso, dense e dirette erano P4, 3 g con il banco (r. 76).

## Controllato e giusto
- Somme delle stime: 15,5 g e 10 g; 13 g in ISA §10, e la differenza è modello C++ (1,5) più chip veri (1).
- Memorie: 4.096 × 32 bit = 4 BRAM36; coda 512 × 16 e cassetta 512 × 16 = mezza l'una; 3 in meno per core.
- X da 900 a 1.900 cicli (3,56-7,51 µs a 250 MHz); VCPL 4.450-5.040 in `RISULTATI-A2.md` r. 101; 11 stadi vuoti con L = 14.
- `compila_v2.py` fa solo F = 1; i file citati in §1 esistono; `XRCV` e la cassetta non sono usati fuori da `isa-v4/`.
- Credito al primo `XSEND` con V = 1: non ho trovato un programma che si blocca per questo.

**NON PULITO** (0 critici, 3 alti).
