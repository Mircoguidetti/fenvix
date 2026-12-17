# Verdetti del revisore esterno (nuova istanza di Claude a ogni giro, solo file e domanda)

## Giro 1 (17/12/2026, circa 15:35-15:38 UTC)
**NON PULITO**: 0 CRITICO, 1 ALTO, 2 MEDIO, 3 BASSO.
- ALTO: "le aziende N usano simulatori commerciali e UVM, non Verilator" non è nei CSV: simulatore commerciale
  nominato da 4 su 15 (DeepX, EdgeCortix, Normal Computing, Unconventional AI generico), UVM 11 su 15, Fractile usa
  Verilator. Corretto: §1 punto 4, §3.3, S2 riscritti sui conteggi del programma (ora 3 su 14 e 10 su 14).
- MEDIO: Normal Computing è A, non N (annuncio drivecapital: "or emulation"; già nel CSV del repo). Corretto.
- MEDIO: C5 usava "nominano" come prova di "hanno"; le tre aziende del noleggio non sono seed/A/B. Corretto.
- BASSO: "più di 100 startup" non confermato nella pagina (tolto); Biren è nel censimento (18 aziende fuori, non
  circa 20: corretto); pareggio con compilazione del 64 core e velocità di lr10 (aggiunto lr8: 34,3-43,8 e
  68,5-87,7 milioni di cicli; in minuti di Verilator uguale).
- Controllato e giusto: tutti i programmi (diff vuoto), tabella §3.2, Fisher, censimento, pareggio, fatti del repo,
  9 citazioni web.

## Giro 2 (17/12/2026, revisore nuovo)
**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.
- MEDIO: "nel campione largo 72%" in A4 e C1, i programmi danno 74% (45/61). Corretto.
- BASSO: "2 volte all'1,5×" è 3 volte (i minuti 91-117 erano giusti); le 18 aziende fuori dal censimento comprendono
  AWS Annapurna e Sapeon, già dentro (totale circa 185); Houmo AI ha fase B nel censimento (seed/A/B 24, X 9).
  Corretti tutti.
- Controllato e giusto: tutti i programmi (diff vuoto), Fisher rifatto (0,4823), numeri del testo, fatti del repo,
  7 citazioni web nuove (Fractile, Rebellions, Ampere, DeepX, d-Matrix, Syntiant, EdgeCortix).

## Giro 3 (17/12/2026, revisore nuovo)
**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.
- BASSO: "circa 185 = 169 + 18 meno AWS e Sapeon": AWS non è fra le 18 (è già nel censimento); il totale è 186.
  Corretto.
- Controllato e giusto: 12 programmi (diff vuoto), censimento, tabella §3.2, gruppo N, seed/A/B, Fisher, pareggio,
  fatti del repo, 8 citazioni web nuove (Electronic Design, TechNode, Axelera, SiMa.ai, Tensordyne, Eliyan, Enflame,
  Black Sesame).

## Giro 4 (17/12/2026, revisore nuovo)
**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.
- BASSO: "15" invece di "14" seed/A/B in C5; Sapeon contata anche fra le 92 (X, percentuali invariate);
  TechNode non dice che le cifre vengono da ICCAD. Corretti tutti.
- Controllato e giusto: 12 programmi (diff vuoto), censimento, §3, Fisher, pareggio, fatti del repo, 6 citazioni web
  nuove (Tachyum, Velaura, Quadric, NextSilicon, Speedata, Electronic Design).

## Giro 5 (17/12/2026, revisore nuovo)
**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.
- BASSO: "sotto circa 6 core" (lr3 a 6 core vale 0,96, perde ancora: ora "fino a circa 6 core"); riga del giro 4
  fuori dalla tabella del §7 ed "Esito" con 3 giri. Corretti; non riletti (limite di 5 giri).
- Controllato e giusto: 12 programmi (diff vuoto), §2, §3, 186, Fisher, pareggio, fatti del repo, 6 citazioni web
  nuove (Snowcap, Efficient Computer, Neurophos, Semron, Electronic Design, TechNode).
