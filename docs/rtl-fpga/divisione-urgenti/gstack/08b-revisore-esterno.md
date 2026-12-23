# Giro 8, revisore esterno indipendente (23/12/2026)

**Esito: PULITO.** 0 critici / 0 alti / 0 medi / 3 bassi. La risposta («scende di circa il 4 % in media, nei limiti del core v4, ma con la regola scritta prima non vale») torna con i dati.

## Rifatto da me
- **Tabelle:** `confronto.py /tmp/u oggi rc c2 c1 c3` uguale a `risultati/confronto.txt`; `conto.awk` uguale a `risultati/conto.txt`. Percentuali del testo ed esito della regola (§3) rifatti a mano: tornano.
- **RTL, 2 prove con il comando del documento:** nuova a0 seme 2 con X = 2.770 → 4.418,0; oggi a1 seme 2 lento → 4.473,0. Uguali ai file salvati.
- **RTL, 2 prove più lunghe (8 e 16 cicli del chip invece di 6 e 12):** nuova a0 seme 2 con X = 2.717 → 4.441,0; nuova a2 seme 2 lento → 4.440,0. Il 4.441 è quindi un valore a regime.
- **Controllo dei calendari:** `controlla.py` su nuova a1 seme 1 lento, uguale al file salvato. Nei file salvati: 88 calendari più i 3 di `x-a0`, nessun errore nei tempi; fuori limite solo oggi a2 seme 2, coi due trasporti (331 su 256).
- **Limiti, caso peggiore dei 24:** 235 / 1.120 / 250 / 3.331 e 49 lotti: tornano.
- **Scambio X:** `scambio_x.py` ridà 2.717 / 1.746 (nuova), 2.675 / 1.706 (cieca 2).

**Non rifatto:** le compilazioni, i calendari da capo (`insieme.py`), `limite.py`, `tutto.sh` e `prova_x.sh` per intero (troppo lunghi per questo giro): letti, non eseguiti.

## Rilievi
1. **BASSO, «il circuito è lo stesso» è provato dal repo solo su a0.** `prove.py`, `prova34`, legge solo `oggi-a0` e `rc-a0`; il documento non lo dice. L'ho provato io su a1 e a2: 77.018 fra registri e memorie, ognuno una volta sola, nuova uguale a oggi. La conclusione è giusta.
   Correzione: aggiungere a1 e a2 a `prova34` (confronto nuova-oggi dentro la stessa compilazione: fra a0 e a1 cambiano i nomi di 140 contatori impacchettati), o scrivere «provato su a0».
2. **BASSO, `tutto.sh` vuole percorsi assoluti e non lo dice.** Fa `mkdir -p "$D"; cd "$QUI"` e poi usa `$D`, `$FNX`, `$OGGI` e `$Q` come sono. Gli stessi due passi con una cartella relativa danno `lavoro/c1.log: No such file or directory`.
   Correzione: `readlink -f` sui quattro argomenti, o «percorsi assoluti» nella riga d'uso.
3. **BASSO, §3 consiglio 2: «vale il 3,5 %» è una media di −4,5 / −0,8 / −5,1 %.** In a1 non vale quasi niente. I tre numeri sono nel §1, ma qui è la frase su cui si decide.
   Correzione: «vale in media il 3,5 % (4,5 / 0,8 / 5,1 %)».
