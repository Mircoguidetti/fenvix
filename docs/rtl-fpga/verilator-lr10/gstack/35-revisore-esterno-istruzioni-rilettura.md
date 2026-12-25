# Revisore esterno: rilettura delle istruzioni di lancio (25/12/2026)

Letti: messaggio nuovo, messaggio che sostituisce il vecchio, `COME-SI-LANCIA.md`, script al commit `27726365`. Nessuna chiamata ad AWS; `launch.sh` e `collect.sh` solo letti, non eseguiti.

Voti: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

## Rilievo provato
**BASSO - tabella, riga "4 ore e 50": "ultima ora" si può leggere come "resta un'ora".** Restano 40 minuti.
Prova: `limits.sh`, `LAST_MIN=290` e `CEILING_MIN=330`: 330 - 290 = 40. La riga dopo (5 ore e 30) è giusta, quindi il danno è limitato.
Riga da mettere, nel messaggio e nel foglio: "| 4 ore e 50 | orario limite per raccogliere: dopo restano solo 40 minuti |"

## Controllato e giusto
- **Comandi:** uguali nel messaggio e nel foglio; i quattro script su GitHub a quel commit sono identici a quelli locali.
- **Comandi vecchi già lanciati:** i tre testi portano alla raccolta, mai a un secondo lancio. `collect.sh` è identico nei due commit e trova la macchina per etichetta; "ALTRA CORSA" è solo un avviso.
- **Doppia spesa:** `launch.sh` si ferma con FERMO prima di chiamare AWS se trova `machine.txt` (lo scriveva anche il lancio vecchio) o `unknown.txt`.
- **ERRORE:** se una macchina può essere accesa, lo script stampa la raccolta, con i 5 minuti di attesa quando servono. I testi dicono di seguirlo.
- **Stop senza scritte:** i comandi che possono fermare lo script così vengono prima dell'accensione. I testi dicono di incollare.
- **Tempi:** 35 minuti, 2 ore e 20, 4 ore e 50, 5 ore e 30 tornano con `limits.sh`.
- **Costi** (`cost.py` rifatto): 12,91 € tipici, 22,39 € massimi, circa 1,23 € in più, circa 3,90 € l'ora.
- **Numero di prima:** è stampato prima della parte nuova (`on_machine.sh`).
- **Programma nuovo:** risultato su lr10 salvato, ciclo 491403.

## Non verificato
AWS vero, durate vere, e che il messaggio nuovo stia davvero "più sotto" nella chat.

PULITO
