# Revisore esterno: istruzioni di lancio (25/12/2026)

Letti: messaggio nuovo, testo che sostituisce il vecchio, `COME-SI-LANCIA.md`, script al commit `27726365`. Nessuna chiamata ad AWS; `launch.sh` e `collect.sh` solo letti, non eseguiti.

Voti: CRITICO 0, ALTO 0, MEDIO 1, BASSO 1.

## Rilievi provati

**1. MEDIO - testo del messaggio vecchio: "Se non ce l'hai più, scrivimelo qui."**
Chi ha già lanciato e ha perso il comando aspetta una risposta mentre la macchina costa circa 3,90 € l'ora; dopo 5 ore e mezza può perdere i risultati. L'attesa non serve: la raccolta nuova va bene anche per la misura vecchia.
Prova: `diff` tra `collect.sh` di `6adb4a37` e quello di `27726365`: nessuna differenza. Cerca la macchina per etichetta (riga 20), non per commit. In più stampa solo l'avviso "ALTRA CORSA" (riga 80). La spesa resta comunque entro il massimo.
Frase da mettere: "Se non ce l'hai più, usa il comando 2 (Raccolta) del messaggio nuovo: va bene anche per quella misura. Se scrive ALTRA CORSA è normale."

**2. BASSO - messaggio e foglio: "al più 15 minuti".**
Prova: `launch.sh` righe 141-142: 30 giri con 30 secondi di pausa fanno già 15 minuti, senza contare le chiamate ad AWS. Se la corsa non parte, dopo i 15 minuti deve ancora spegnere la macchina (righe 155-163). Chi chiude a 15 minuti precisi può interrompere lo spegnimento. Restano l'allarme e la raccolta dei 35 minuti.
Frase da mettere, nel messaggio e nel foglio: "Resta sulla pagina finché scrive "CORSA PARTITA" o ERRORE e si ferma: di solito meno di 15 minuti, al più circa 25." I 25 minuti sono una stima, non misurati.

## Controllato e giusto
- **Comandi:** uguali nel messaggio e nel foglio, sintassi giusta, commit intero e giusto. I 12 file che servono si scaricano da GitHub a quel commit e sono identici a quelli locali.
- **Costi** (`cost.py` rifatto): 12,91 € tipici, 22,39 € massimi; 19 minuti in più fanno circa 1,23 €; circa 3,90 € l'ora.
- **Tempi** (`limits.sh`): 35 minuti, 2 ore e 20, 4 ore e 50, 5 ore e 30.
- **Comandi vecchi già lanciati:** se la macchina è accesa, il lancio nuovo si ferma con FERMO o ERRORE. Se è già raccolta, si ferma con FERMO, perché resta `machine.txt` nella stessa CloudShell.
- **FERMO:** non accende niente e stampa la raccolta con il commit della misura vecchia.
- **ERRORE:** se una macchina può essere accesa, stampa sempre la raccolta.
- **Pagina chiusa:** `unknown.txt` è scritto prima dell'accensione, quindi un secondo lancio dà FERMO. La macchina ha i suoi freni.
- **Numero di prima:** stessa misura, e la parte nuova parte solo dopo che il numero è stampato (`on_machine.sh`).
- **Programma nuovo su lr10:** finisce al ciclo giusto, 491403 (`results/lr10-all-cores.txt`). La revisione 27 era NON PULITO; quelle dopo, da 28 a 32, sono tutte PULITO.
- **Messaggio e foglio:** d'accordo su comandi, costi, tempi e casi.

## Non verificato
Il comportamento su AWS vero e la durata vera della misura.

PULITO
