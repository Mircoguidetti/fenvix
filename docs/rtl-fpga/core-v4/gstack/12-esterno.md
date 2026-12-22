# Progetto del core v4, giro 5: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 6 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti, prove e correzioni sono le sue.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: progetto, contratto, RTL e prove letti per intero; conti delle BRAM, del trasporto, dei giorni, 547 e 336 passi dalla matrice
  A2; soglie DP ≥ L + 8 e L + 6 rifatte sui cicli dell'RTL; densità dei programmi densi 0,94-0,99.
- NON verificato: i numeri che hanno come sola fonte `gstack/`; area, frequenza, BRAM vere; le corse intere; se le stime in giorni
  sono realistiche.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | `scambio_massimo` contava un periodo solo. Toro 4 × 3, 40 + 40 `XSEND` per core, VCPL 965: limite 588, misurato **954**, e una pausa in più; con 20 + 60: 796 contro 942 | il conto segue i periodi finché il ritardo è stabile; prova nuova `scambio` con le due forme |
| B1 | 1.024 voci di consegna bastano solo se le parole di una riga vanno in core diversi: 337 passi a caso, 2.666 con righe intere in un core | frase corretta |
| B2 | "nessun conto cambia" con DT | come 11-B3 |
| B3 | manca "voci dell'agenda ≤ VCPL" | come 11-B5 |
| B4 | il banco non confronta le scritture nella cassetta a ogni ciclo; letture N1 assenti in 6 prove | frase corretta, letture aggiunte |
| B5 | Cp oltre il core accettato se il posto non è usato | come 11-B6 |
| B6 | "L da 3 a 16": le prove usano 3, 4, 7 e 14 | frase corretta |
