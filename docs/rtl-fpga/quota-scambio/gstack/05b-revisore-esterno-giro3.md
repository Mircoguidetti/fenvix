# Revisore esterno, giro 3 dei risultati (22/12/2026)

Letti: `RISULTATI.md`, `PIANO.md`, il codice e `risultati/` al commit 681bb1d6, le fonti citate. Gli altri rapporti di questa cartella non li ho letti. Programmi miei in `/tmp/rev-est3` (non salvati nel repo).

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 3 bassi (tutti nel §4, il core di oggi). La risposta alla domanda è giusta, onesta e completa.

## Confermati (rifatti da me)
- **Calendari** (`est.py`: regole ISA riscritte a partire dal programma FNX-W; dal lavoro prendo solo la lista dei nodi). 24 FPGA × 3 calendari (X = 2.666, 1.700, 0) = 72: 0 errori su dipendenze,
  stato e copie, memorie, un'istruzione per ciclo, scontri sulla rete, effetti entro il periodo.
- **Limiti del core v4**, massimo dei 6 casi dichiarati: registri di rete 252, pipeline 1.177, cassetta 250, programma 3.306 parole: uguali. Memoria locale entro 32.768 parole. Lotti per verso: 49.
- **Le 8 FPGA che si aspettano solo con i lotti** (`sim.py`, simulatore mio con pause di almeno 18 cicli, apertura, credito Q = 4, 20.165 parole comprese le 2.949 che nessuno legge): a regime
  4.690 / 4.696 / 4.679 e 4.163 / 4.643 / 4.327, 0 pause, anche con partenze sfasate a caso. Margine minimo dei lotti: 0 cicli.
- **RTL** rifatto per a0 lento, trasporto 2.032: 4.690,0 cicli a regime, scambio più lungo 2.847, limite del caricatore 4.031. Uguale al file. Gli altri 5 casi RTL li ho solo letti.
- **Limite** (`lim.py`, cammini rifatti in C++ mio): si ferma a P e continua a crescere a P − 1 in 6 casi: 4.173, 3.207 e 3.707 (a0), 4.174 e 3.208 (a1), 4.177 (a2). Il 5.507 di X = 4.000 non l'ho rifatto.
- **Tabelle del §1**, percentuali del §2 (90 % e ultimo `XSEND`), lavoro urgente (10-14 % contando le sole istruzioni del programma, 26 % sulla FPGA 3), catena 1.509-1.850, circa 3.000 istruzioni urgenti nel core
  più carico di oggi (2.719-2.976), 1 parola non letta su 7: tornano. VCPL di A2 a0 rifatti uguali per FPGA.
- **Fonti:** trasporto 3,56-7,51 µs a 250 MHz = 890-1.878 cicli (`a2-otto/A2-k96-a-a0.txt`); 787-788 cicli dentro la macchina (`RISULTATI-core-v4.md`); 10 g (`PROGETTO-core-v4.md` §4); 5 + 2 g e voce D 3 g (`PIANO-v4.md`).

## Corretti (rilievi provati)
1. **BASSO: la tabella del §4 è con le FPGA sfasate e non lo dice.** `tutto.sh` lancia `--oggi --fasi`, e `core-di-oggi-a0.txt` scrive "P 5080 con le fasi [563, …]". Con la regola usata nel resto del
   documento (partono tutte insieme) gli stessi calendari danno 5.643 / 5.824 / 5.615 (X = 2.666) e 4.677 / 4.858 / 4.649 (X = 1.700), dal 5 al 14 % in più (`oggi.py`). Il numero scritto si può raggiungere, se ogni
   FPGA parte appena ha i suoi valori. Va scritto, anche perché il §2 dice che lo sfasamento "non serve": per il core v4 è vero, per questo no.
2. **BASSO: le scritture del §4 sono contate per parola, ma quel calendario vuole il valore in ogni core che lo legge.** Sulla FPGA 3 sono 2.745 / 2.749 / 2.759 registri, non 2.463 (`est.py`, `scr.py`): circa 2.820
   cicli, non 2.500. Totale rifatto FPGA per FPGA, sfasate: 6.959-7.424 (senza i 788) e 7.715-7.825, invece di "circa 6.800" e "7.600" (`tot.py`). La conclusione non cambia.
3. **BASSO: il confronto finale del §4 mette le scritture da una parte sola.** 6.800-7.600 le comprende, 6.483 no ("consegna gratis"). Con le stesse scritture il core di oggi, a0 lento, sta a circa 9.090 (4.605 + 1.878 +
   2.541 registri × 8,2 / 8). A parità di conto, mandare mentre calcola gli conviene: 7.747 contro 9.090, 1,17 volte. Basso perché la frase dice "consegna gratis" e il confronto D4 non si ribalta: il core v4 (4.690) resta
   davanti in tutti e due i conti.

## Aperti (già dichiarati nel documento, non sono rilievi)
- Il trasporto vero fra 8 FPGA, l'host e la fermata, e i valori calcolati in un programma intero.
- X usato (1.700 e 2.666) sotto il limite alto del caricatore: nessuna garanzia per ogni programma. Nel mio simulatore, se **ogni** lotto durasse quanto il peggiore visto sull'RTL, a0 salirebbe a 4.880 (lento) e 4.172
  (veloce); gli altri 4 casi non cambiano. Sull'RTL non succede.
- Il guadagno del rimedio 1 (4.277 contro 4.718, 3-10 %) è un conto di un altro revisore su calendari di prima: non l'ho rifatto.
