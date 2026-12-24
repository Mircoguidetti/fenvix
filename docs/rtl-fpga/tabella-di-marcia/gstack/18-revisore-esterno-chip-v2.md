# Revisore esterno: prova sui chip, seconda versione (24/12/2026)

File: `../PROVA-300-CHIP.md`. Numeri: `lab/rtl-fpga/tabella-di-marcia/`.
**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 5 MEDIO, 3 BASSO.**

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `calendar.py`, `calendar.awk`, `campaign.py`, `campaign.awk` rifatti: stesse uscite dei file salvati. Date del piano uguali a `calendar.txt`. Somme della tabella dei chip. Percentuali (5, 8, 18, 6, 3 su 100; 88, 66, 19, 74). Costi 313, 486, 777 € con le ipotesi scritte. Numeri del traduttore in `CONSEGNA.md` (8.878 + 1.449 + 1.385 = 11.712 uguali; 90.408, 1 diverso; giro 11, 5 critici). 16/04 in `PIANO-v4.md` §8. Cinque fonti web lette, tramite un riassunto automatico.
- **NON verificato:** quante celle hanno davvero i chip con Yosys, e se si compilano (nessuna prova fatta); le durate stimate; il prezzo AWS di oggi. Le revisioni precedenti non sono state lette.

## ALTO
**1. Il secondo esame non si può fare con i chip grandi contati dal piano.**
- L'esame "vale solo" con 15 grandi. I nomi contati sono circa 30 (6 + 24). I primi 25 ne usano 4, l'esame 15.
- Conto: 30 - 4 - 15 = **11 per la riserva, ne servono 15**. E questo prima di togliere quelli che non si compilano. Al lavoro ne restano zero oltre i primi 4, contro i 15 della tabella.
- Il piano prevede di avvisare Mirco solo se mancano i 15 dell'esame. Se manca la riserva non dice niente. Dice che i grandi finiscono dopo il secondo esame: con i suoi numeri finiscono prima.
- Il caso "21 aprile, se passa al secondo" e "60 di riserva" quindi oggi non sono coperti. Con 2 chip fermi su 100 il primo esame fallisce 34 volte su 100 (`campaign.txt`: passa 66%).
- Correzione: dire che oggi c'è posto per un esame solo, e scrivere la regola se la riserva ha meno di 15 grandi.

## MEDIO
**2. I "circa 30" grandi contano nomi che le regole del piano escludono.**
- "Stesso progetto con più core" non conta: lr10 è un Rocket con più core, e nella lista ci sono sia lr10 sia Rocket. "Vortex con più core" è lo stesso Vortex messo fra i medi dei primi 25.
- "Al massimo 5 dello stesso autore": Snitch, Ara, MemPool, HERO, PULPissimo e FlooNoC sono 6, tutti di pulp-platform.
- Eyeriss v2 ha 300.000 celle (HighTide), e la soglia dei grandi è "oltre 300.000".
- L'elenco citato non contiene BOOM, MemPool, OpenC910, Tenstorrent, lr10 (cercati nella pagina). Per questi 5 manca la fonte.
- HighTide scrive "NVDLA-small **partitions**": pezzi, non un chip intero contato in una volta.

**3. Le ondate in più del cancello non hanno chip.**
- `works.csv`, riga CG: "trouble = two more waves of 50 new chips", cioè 100 chip nuovi. La lista ne ha 50 di scorta, che servono anche a sostituire i "poco provato" e "non si può dire".
- CP e CQ preparano 125 + 120 = 245 chip: i 50 di scorta non hanno tempo di preparazione.
- La data 03/03 del cancello con intoppi non è quindi coperta dalla lista.

**4. I primi 25 finiscono il 03/01 solo se le correzioni durano meno di quanto dice il conto.**
- `campaign.py`: 8 fermi, di cui 2 grandi = 6 × 0,5 + 2 × 2 = **7 giorni**. `works.csv`: C1 dura **4 giorni** in tutto, correzioni comprese ("causes fixed").
- Con 7 giorni C1 finisce il 06/01 e CL l'08/01. Il lancio non si sposta: CP finisce al giorno 19,4 e C2 parte al 20.

**5. I 20 minuti a 5,5× non valgono per tutti i chip grandi.**
- Il 5,5× è per lr10. `fase2/NUMERI.md` §2: Rocket grande 171 kHz da noi (STIMATO) contro 170 di Verilator (MISURATO), cioè **1×**; Rocket piccolo 203 contro 470. Il vantaggio cresce con la taglia, e i grandi del piano partono da 300.000 celle.
- Un test da 2 ore a 1× dura 120 minuti, non 20. Se tutte le 40 corse dei grandi andassero a 2,75×, il primo conto sarebbe circa 593 € e non 313; a 1× circa 1.500 €, oltre il tetto di 777.
- Correzione: stimare la velocità chip per chip, o fissare i minuti di FPGA e non le ore di Verilator.

**6. La frase per il cliente è falsa in un caso in cui l'esame passa.**
- L'esame passa anche con 1 fermo. Quel chip non è stato confrontato: i confrontati sono 59, non 60.
- La frase "Su 60 chip pubblici mai visti prima [...] zero risultati diversi da Verilator" va detta con il fermo: "59 uguali, 1 fermato e poi corretto". Il limite resta circa 5 su 100 (59 chip: 4,95%).

## BASSO
**7. "Gli altri 7 dei 22" sono 6.** 22 - 3 piccoli - 13 medi = 6: i numeri 14, 15, 16, 18, 21, 22 di `PIANO-v1-due-lettori.md` 5.3.

**8. La soglia "più di 8 fermi" scatta spesso anche se va come previsto.** Il piano si aspetta circa 1 fermo su 3. Con 1 su 3, più di 8 fermi su 25 escono 46 volte su 100 (binomiale; 41 con il 32%). Superarla non dimostra che il traduttore va peggio del previsto.

**9. Manca il limite dei fermi dopo il secondo esame.** La tabella corregge gli sbagliati (6 invece di 5) ma non i fermi: 1 su 60 al secondo esame dà 8,9%, circa 9 su 100 e non 8.
