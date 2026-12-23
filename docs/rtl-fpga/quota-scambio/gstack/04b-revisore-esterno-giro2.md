# Revisore esterno, giro 2 sui risultati (22/12/2026)

**Esito: PULITO.** CRITICI 0, ALTI 0, MEDI 0, BASSI 4. I numeri sono giusti, la risposta è onesta e completa per le decisioni che chiede.
Letti: `RISULTATI.md`, `PIANO.md`, il codice e le uscite al commit `2f06fd95`. Non ho letto gli altri file di `gstack/`. Prove scritte da me in `/tmp/rev-est2`.

## Confermati (con prove mie)
| Cosa | Prova | Uscita |
| --- | --- | --- |
| I 6 calendari calcolano i valori giusti | `sem.py`: esegue ogni calendario con valori simbolici, registro per registro, e lo confronta con il programma eseguito in fila (48 FPGA × caso) | 0 errori su 48; 7 guasti messi apposta, 7 presi |
| Limiti del core v4 | stesso programma, conto mio; tetti letti in `carica4.py` | pipeline 1.170, rete 243, cassetta 250, programma 3.307: uguali al testo |
| Periodi con lo sfasamento | `tempi.py`: 8 FPGA che si fermano solo se il lotto non è arrivato, 400 Vcycle | 4.718 / 4.896 / 4.647, 4.161 / 4.640 / 4.325, X = 0: 4.094 / 4.703 / 4.156. Uguali al ciclo |
| Limite inferiore | `lim.py`: metodo diverso (crescita dei cammini, 240 passi) | giro 1.493 / 1.494 / 1.497 cicli: 4.173 / 4.174 / 4.177 con X = 2.666; con 1.700 a0 3.207, a1 3.208, a2 3.255 (decide il calcolo) |
| RTL | rifatto a2 veloce con altri numeri: trasporto 890, corse da 5 e 9 Vcycle | 4.325,0 cicli per Vcycle, 0 pause |
| Lavoro urgente | `urg.py`, conto mio sulle istruzioni | 10-14 %, FPGA 3 26,1 %; per core al più da circa 2.950 (oggi) a 257-698 (divisione nuova) |
| Parole non lette | conto mio dal programma | 2.949 su 20.165 |
| Quando partono gli `XSEND` (lento) | conto mio, solo parole lette | 90 %: 35-45 % del periodo, FPGA 3 89 / 64 / 92 %; ultimo: 36-51 %, FPGA 3 97 / 74 / 99 % |
| "La FPGA 3 decide da sola" | `senza3.py`, a0 lento: stesso calcolo con i soli scambi della FPGA 3 senza peso | da 4.718 a 4.277: 441 dei 624 cicli persi vengono da lei |
| Tabelle del §1 e percentuali del §3 | rifatte in awk | tutte uguali |
| Fonti | A2 (4.450-5.040, 20.165, t_x 3,56-7,51 µs = 890-1.878 cicli), core v4 (381-788), `CL.md` §3 (8,2 cicli), consegna 336 | uguali |

## Corretti
Nessun numero della risposta va cambiato.

## Rilievi (tutti BASSI: non cambiano conclusioni né decisioni)
1. **BASSO: il costo di V = 2 è solo quello del compilatore.** §3 scrive "5 + 2 g, 0 €". Il core costruito rifiuta V = 2 (`carica4.py`: `chiede(p.voli == 1, ...)`) e `PROGETTO-core-v4.md` §2.6 elenca
   cosa manca nel core (bit `u`, seconda raccolta, chiusura di j − 1, apertura della fermata, scolo). Quei giorni non sono scritti. V = 2 è già l'ultimo rimedio: l'ordine non cambia, anzi si rafforza.
2. **BASSO: i 3 g della voce D sono di un altro lavoro.** In `PIANO-v4.md` la voce D è "rimettere i registri dei cicli che decidono sulla stessa FPGA (ripartizione guidata dalle ricorrenze)". Qui si propone di
   dividere il chip contando il lavoro urgente. È un lavoro vicino, ma la stima è presa in prestito e va detto. Dato utile: per a0 il guadagno possibile è al più circa 440 cicli su 4.718 (prova sopra; stima da una ricerca, non un limite provato).
3. **BASSO: nel §4 "circa 7.800" conta due volte la consegna.** X = 2.666 è 1.878 + 788, e i 788 comprendono già la consegna della v4 (336 passi, `risultati/scambio-a2.txt`); poi si sommano i 2.733 cicli della porta di oggi.
   Con il solo trasporto il conto è 5.080 − 788 + 2.733 = 7.025, più la raccolta. Resta sopra i 6.483 di oggi: la conclusione non cambia.
4. **BASSO: "la soglia del 15 %" non ha una fonte.** Il testo dice che viene dal confronto con "consegna gratis", ma non cita un file e fuori da questa cartella non l'ho trovata (`grep` su `docs/rtl-fpga`). Dai numeri della tabella il trasporto
   pesa il 15,0-16,7 % del tempo col veloce (890 / 5.930, 890 / 5.340) e il 27-30 % col lento. Basta scrivere questo conto.

## Aperti (già dichiarati nel testo)
- Il trasporto vero fra 8 FPGA (serve AWS), l'host e la fermata, il compilatore v4, altri chip, i 250 MHz.
- X = 2.666 e 1.700 non sono una garanzia: nel mio simulatore, se **tutti** gli scambi durassero 2.770 cicli (il più lungo visto sull'RTL), a0 salirebbe a 4.822 e a2 a 4.751. Sull'RTL non succede, perché solo alcuni lotti sono così lunghi.
