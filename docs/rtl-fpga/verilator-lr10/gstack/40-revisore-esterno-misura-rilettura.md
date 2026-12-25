# 40 - Revisore esterno, rilettura: `RISULTATI-MISURA.md` (25/12/2026)

**Esito: 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. PULITO.** Nessun numero sbagliato nelle parti cambiate.

## Rilievi
**1. BASSO. §1: "Con 32 thread si perde circa un quinto (§3)" conta anche il cambio di compilatore.**
Prova: con le stesse opzioni (guida, clang, giro largo) 32 thread fanno 15,6976 e 64 ne fanno 18,9326: −17,1%, cioè circa un sesto. È lo stesso × 1,21 del §2. Il −21,4% viene da 15,70 (clang) contro 19,96 (g++), quindi non dipende solo dai thread.
- Testo: "Con 32 thread, a parità di opzioni, si perde circa un sesto (15,70 contro 18,93 kHz)."

**2. BASSO. §1: "la regola scritta prima dice "non deciso", quindi vale il più alto" ha il legame sbagliato.**
Prova: `PIANO-97-CORE.md` §3: vale "la più alta fra i due programmi", e "Vale **anche** se l'esito è 'non deciso'". Il più alto vale con qualsiasi esito, non per colpa di questo. Il 19,96 non cambia.
- Testo: "ma la regola scritta prima dice "non deciso". Per il 5,5× vale comunque il più alto dei due."

## Controllato e giusto
- **In cima:** 19,96; × 2,15; 109,8 e 51 kHz; 2,71-2,83 e 3,22-3,37 volte; 4,09-4,27 con lo scambio gratis; 127 core. Dice che i 324 core non sono provati.
- **§1:** 58 corse giuste, 19,92 / 19,96 / 19,73, 3,7%, clang 18,88 (−4,3%). Con il solo `PIANO.md` la riga `REFERENCE` è davvero 19,92, cioè 109,6 kHz.
- **§2, versione:** otto coppie rifatte, da 1,219 a 1,785, mediana 1,417. Con le opzioni (1,162): 1,65, estremi 1,42 e 2,07.
- **§3:** a 28 thread 12,93 e 12,70, a 24 thread 14,47 e 12,94; finestre da 9,27 a 14,83. Una corsa per modo, e nella tabella c'è la più veloce.
- **§4:** tutte le celle, 2.277 cicli, 408-426 e 322-336 MHz, gli invii alla fine, l'obiettivo 1. La nota sui cicli dello scambio a 250 MHz è uguale a quella di `speed_synthesis.py`.
- **§4, condizioni:** `TABELLA-DI-MARCIA.md` r. 13 ne ha una in più, la revisione degli invii anticipati. Non è un errore: è passata (`compilatore-v4/RISULTATI-lotti-invii.md`, giri 3 e 4 puliti).
- **§6:** i voti sono quelli dei rapporti 36-39; i 6 testi chiesti dal 39 sono nel documento.
- **`PIANO-97-CORE.md`, riga cambiata:** 19,42, 19,96, −2,2% e "non deciso" sono giusti.
- **5,5×:** il documento non propone di cambiarlo.
- **Programmi:** `read_c8a.py`, `read_c8a.awk` e il file salvato sono uguali (82 righe).

**Non verificato:** l'articolo di Parendi (niente rete), gli orari di CloudShell e la fattura, la segnalazione al coordinatore delle righe 103 e 139 (nella tabella di marcia sono ancora quelle vecchie).

**PULITO**
