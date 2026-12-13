# Prova 6: densità vera, risultati (bozza: mancano 1x e ripetizioni)

## Cosa vendiamo e a chi
Liberare la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), ad aziende che fanno girare
quelle sandbox sui propri server.

## Domanda
Con la stessa RAM (1 GiB, cgroup v1), quante sandbox Vite reggono rigiocando sessioni vere di agenti (TraceLab, Claude),
senza che il lavoro peggiori oltre la soglia? Regola fissata prima (`PIANO.md`, `script/regola.py`): p99 del lavoro
al massimo quello di Nlib a 4 sandbox + 0,5 s = **0,69 s**; anteprima sotto 1 s; zero errori (lavori falliti o mai
finiti, processi uccisi per memoria). La regola deve valere anche per tutti i K più piccoli. **S o F "valgono" se
reggono almeno ceil(1,3 x il massimo dello swap del kernel).**

## Risultato della griglia (compressione 3x, 300 s misurati + 60 s di assestamento, un giro per punto)

| Condizione | Massimo che regge | p99 al massimo | Primo che non regge |
|---|---|---|---|
| N: niente, swap vietato | 0 (a 4 il kernel uccide esbuild) | — | 4 |
| K: swap del kernel, swappiness 60 | **19** | 0,690 s | 20 (1,30 s) |
| K: swap del kernel, swappiness 100 | 18 | 0,669 s | 19 (0,81 s) |
| **S: segnali + swap + svuotamento, senza congelare** | **28** | 0,657 s | 29 (1,49 s) |
| F: come S più congelamento | 19 | 0,498 s | 20 (1,15 s) |

- **S regge 28 contro 19: 1,47 volte.** L'obiettivo era 25 (ceil(1,3 x 19)): **S vale**, in attesa di 1x e ripetizioni.
- **F non vale:** regge quanto lo swap del kernel. A 20 sandbox compaiono lavori lenti di 2-3 s che in S non ci sono
  (0 lavori sopra 0,9 s in S a 20, 12 in F a 20). Il congelamento costa più di quanto rende; la causa non l'ho ancora
  verificata.
- Controllo indipendente (`analisi2.sh`, sort + awk, percentile per interpolazione): stessi verdetti a ogni punto.

## Cosa spiega i "gradini"
I punti dove una condizione cede coincidono con l'arrivo di una sandbox con una sessione molto attiva: la sandbox 20
(fx19, 304 lavori in 5 minuti) e la sandbox 29 (fx28, 221 lavori). Lo swap del kernel cede appena entra fx19; S la
assorbe e cede quando entra fx28. Il carico è uguale per tutte le condizioni (stessa sessione per sandbox), quindi il
confronto è giusto, ma il massimo esatto dipende da queste sessioni: per questo servono le ripetizioni con altri tratti
di sessione.

## Costi della variante S (a 28 sandbox)
- CPU di fenvixd: 156 s su 360 s, circa 0,43 vCPU su 4 (prototipo in Python; resta dentro la CPU della macchina, quindi
  è già nel confronto).
- Swap letto: circa 25.000 pagine/s (100 MB/s) contro 1.700 pagine/s dello swap del kernel a 19: S rilegge tutto alla
  sveglia. Su un disco vero è carico in più da tenere d'occhio.
- RAM di fenvixd fuori dal limite: misurata solo dalle ripetizioni in poi (`rss_max_mib`).

## Cosa la misura copre e cosa no
Copre: container Docker, cgroup v1, 4 vCPU, swap su file in un disco virtio, una sola app (Vite), sessioni di
sviluppatori con Claude Code, tempi compressi 3x. Non copre: cgroup v2 (`memory.reclaim` non provabile su questa
macchina), microVM, NVMe, altre app, app builder, Kubernetes (memoria prenotata).

## Revisioni
- Codice: due revisori esterni indipendenti e gstack `review` (`PIANO.md`, seconda e terza revisione).
- Piano: gstack `plan-eng-review` retroattivo con voce esterna (`PIANO.md`, quarta revisione).
- Questi risultati: gstack `review` completa (tutti gli specialisti) e revisore esterno, da fare.

## Stato al 13/12/2026, 20:09 (ora italiana): misure ferme per decisione di Mirco
- Mirco ha chiesto di fermare tutto finché la direzione non è confermata dalla ricerca. Il giro 2 è fermo: è stato fatto un solo punto (Nlib 4, seme 0). Anche la macchina si era riavviata due volte.
- I dati grezzi del giro 1 (superato: sessioni corte ripetute e altri errori critici, vedi PIANO.md) sono in `risultati/giro1/`, quelli del giro 2 in `risultati/giro2-parziale/`.
- Per ripartire: codice al commit 2a9b991 o successivo, `python3 script/esegui2.py CARTELLA` (riusa i punti già fatti della stessa versione).
