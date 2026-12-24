# Revisore esterno, prova sui chip, seconda versione, giro 2 (24/12/2026)

**Esito: 0 CRITICO, 0 ALTO, 3 MEDIO, 5 BASSO. PULITO.**

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `calendar.py`, `calendar.awk`, `campaign.py`, `campaign.awk` rifatti: uguali ai `.txt` salvati. Rifatti a parte: somme dei gruppi (150, 60, 60, 222, 28), 31 nomi (9 + 22), 13 medi + 3 piccoli + 6 pezzi = 22, date, 16 giorni liberi, limiti al 95%, costi, i 68 minuti di lr10 (4.081 s). Lette le fonti: taglie di HighTide, XiangShan 6.218.427 nodi, 247 e 48 progetti di MHRC-Bench, i nomi nell'elenco dei chip aperti. Le fonti sono passate da un lettore automatico, non dal testo originale.
- **Misurato qui:** taglia di 10 dei 13 medi, più SERV, con Yosys 0.60, ai commit di `PIANO-v1-due-lettori.md` §5.3.
- **NON verificato:** taglia di ZipCPU (Yosys si ferma su un `$finish`), Ibex e CV32E40P (non provati); taglia dei grandi; la fonte Open MPW; le durate, che sono stime.
- **Da sapere:** una ricerca nel repo mi ha mostrato per sbaglio una riga di `gstack/15` e una di `gstack/17`. Non le ho usate come prova.

## MEDIO
**M1. La soglia fra piccoli e medi non è ancora fissata, e molti "medi" sono piccoli.** Il piano dice "Le due soglie sono fissate qui", ma il comando di Yosys è da scrivere, e il conto cambia da 3 a 100 volte secondo il comando.

| Chip | Celle, prima della sintesi (`proc; flatten; opt; stat`) | Celle, dopo `synth` |
| --- | --- | --- |
| MAC Ethernet | 334 | 952 |
| DarkRISCV | 407 | 10.136 |
| SHA-256 | 464 | 15.495 |
| FemtoRV32 | 310 | 17.022 |
| Crossbar AXI | 2.881 | 18.783 |
| AES | 690 | 18.999 |
| ultraembedded | 1.236 | 22.575 |
| tinyriscv | 607 | 23.121 |
| DMA AXI | 550 | 56.158 (la memoria conta come registri) |
| biRISC-V | 8.139 | 56.797 |

Con `synth` 6 su 10 stanno sotto 20.000. Con il primo comando tutti e 10. Il piano dice "se qualcuno": sono almeno 6 dei 18 posti, da sostituire entro il 30/12.
**Conseguenza sui medi:** ne servono 222, più 120 di scorta: 342. Le fonti citate hanno 247 + 48 + 250 = 545 progetti di ogni taglia: dovrebbe essere medio il 63%. Qui, fra chip scelti come medi, lo è il 40% (al massimo 7 su 13, 54%). È un campione piccolo e non a caso, quindi non prova che mancano, ma "probabilmente sì" non è sostenuto. C0 misura solo i grandi, e non c'è una regola se mancano i medi.
**Correzione:** scrivere il comando accanto alle soglie; correggere la lista dei 25; far contare a C0 anche un campione di medi; dire che cosa si fa se mancano.

**M2. Se passa il secondo esame, le frasi sui grandi sono sbagliate.** Il secondo esame ha 8 grandi, non 12. La tabella dà il numero del secondo esame per le prime due righe, ma non per la terza: 0 su 8 vuol dire al massimo **31 su 100**, 37 con il 5% diviso in due come nelle altre righe, non 22. Anche la frase per il cliente "60 chip..., 12 dei quali grandi" sarebbe falsa.
**Correzione:** aggiungere 31-37 su 100 e la frase con 8 grandi.

**M3. Per i grandi non c'è nessuna scorta nel conto.** Un grande "poco provato" o "non si può dire" non conta e "si prende il chip dopo". Ma la soglia di C0 è 28 = 8 + 12 + 8 esatti. Con 28 buoni, un solo cambio nell'esame lascia 7 grandi nella riserva, sotto gli 8 richiesti. Il caso è reale: su lr10 "lavora solo il core 0; gli altri 96 stanno fermi" (`LAVORI-24-12.md`, lavoro 1), quindi meno di metà dei bit può muoversi. Il controllo di Mirco è previsto solo prima di aprire l'esame.
**Correzione:** soglia sopra 28, oppure misurare in Verilator, prima di aprire, quanti bit si muovono; e dire da dove viene il sostituto.

## BASSO
**B1. C4 non aspetta il guscio UVM sulla FPGA (C6).** I 150 comprendono 10 chip con UVM, ma C4 aspetta solo CG, CU e F3. Aggiunto C6 al calendario: caso liscio uguale; con intoppi C4 finisce il 30/03 e il prodotto il **22/04**, non il 21/04.

**B2. CU comincia prima della sua lista.** CU parte al giorno 13,5 e la lista degli altri 245 (CL) finisce al giorno 15. I 10 chip UVM di lavoro stanno in quella lista, che va salvata prima di provarli. Con CL aggiunto, CV finisce il 23/01 e il 21/02 (un giorno dopo); il lancio non cambia.

**B3. Crossbar e DMA AXI sono due file dello stesso progetto** (`ZipCPU/wb2axip`, stesso commit, chip 19 e 20). Il piano dice che conta "un progetto intero" e non "un pezzo", e toglie per questo lo switch AXI. Qui la regola non è applicata.

**B4. UVM al doppio: circa 14 giorni, non 13.** (10 × 0,5 + 15 × 1,5) / 2 = 13,75. Resta sotto i 21.

**B5. I 40 fermi "con intoppi" non contano le due ondate in più.** `campaign.py` conta 25 + 75 + 50 chip; `works.csv` mette in CG altri 100 chip nuovi. I giorni ci sono (47 fra C1, C2 e CG contro 26 di correzioni), ma il testo non lo dice.

## Risposta alla domanda
I conti tornano e il piano sta in piedi. Un esame passato **al primo colpo** sostiene le frasi scritte. Passato al secondo, sostiene quelle sui 60 chip ma non quelle sui grandi (M2).

**PULITO** (zero CRITICO e zero ALTO).
