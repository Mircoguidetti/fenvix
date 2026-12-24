# Piano dei pacchetti UVM, giro 2: revisore nuovo con gstack `plan-eng-review` (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 3 MEDIO, 4 BASSO.** Il codice può partire da questo piano. Nessun rilievo può dare un "sì" falso nel conto finale.
I tre medi si chiudono con poche righe nel piano, prima delle prove 4 e 5.

Sigle: SA = `slave_agent.svh`, TA = `tile_agent.svh`, SB = `scoreboard.svh`, BT = `bench_test.svh`; CTRL = `CONTROLLO-24-12-banco-uvm.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo:** tutto `uvm/` del banco; i controlli sono 34 + 9 + 1; l'ordine dentro un agente (piano r. 38-39) è quello di TA; i campi del pacchetto bastano allo scoreboard.
- **Verificato, con un conto:** i numeri della sezione 6 con `uvm_verdict.py` (2,43×, 2,44×, circa 36 µs, 120.000 operazioni) tornano tutti.
- **Verificato, con una prova piccola in Verilator 5.054:** dopo `$finish` il ciclo `for` in corso continua (`/tmp/rev-plan-g2/t.sv`).
- **NON verificato:** il banco e la logica non sono stati fatti girare; il convertitore; l'ordine vero degli agenti; la velocità del collegamento con la FPGA.
  Il piano non dice se la lista delle operazioni e l'impronta sono spente durante la misura: va scritto, ma non ho un numero.
- **Passi di gstack non fatti:** script, telemetria, ricerca web, domande a Mirco.

## I rilievi del giro 1 sono corretti?
- **Sì:** U più piccolo del rumore (due modi e prova a vuoto); maschera e secondo ciclo; spegnimento delle finestre (ora lo decide la logica); viaggi e letture contati separati;
  impronta degli ingressi; limiti della sezione 6; 24 operazioni mmio; 1 agente; stima 45-90 ore; banco corretto dentro il confronto; risultato finale e limite dei 107,87 µs.
- **A metà:** la regola del rumore (M2), la licenza di lr10 (M3), le età con due richieste vecchie (B1), il caso "stesso ciclo" delle finestre (B2).

## MEDIO
**M1. Il limite di 50 errori rompe il confronto dei guasti (prova 4).** BT r. 60 ferma il banco al 50° errore. È già successo in 3 corse su 28: guasto 2 con 8 agenti, guasto 7 con 4 e 8
(`results/3x3-faults.txt`, "no end | errors 50"). Lì gli errori sono COHERENCE e DATA: con i pacchetti li trova lo scoreboard al viaggio, quando il chip è già andato avanti.
- Quindi il ciclo di arresto e l'impronta degli ingressi sono diversi anche se tutto è giusto. In più `$finish` non interrompe il giro sui pacchetti del viaggio: nella mia prova, con limite 3,
  stampa anche gli errori dal 4° al 10°. "Stessi messaggi" fallisce per un motivo falso.
- *Rimedio:* la parte C smette di consegnare al 50° errore; l'impronta si confronta fino all'ultimo ciclo comune. Scriverlo prima, non dopo aver visto la differenza.

**M2. "Il rumore della prova a vuoto" non dice quale numero (r. 85-87).** La regola deve essere fissata prima della misura, ma con gli stessi dati del giro 1 (`misure_alterna2.csv`, 8 copie)
si leggono tre rumori: 0,32 µs (differenza vera delle mediane), 0,77 (confine del 90%), 1,85 (peggiore di 10 coppie).
- Con U = 0,35, banco 40 e motore a 3×, la logica può crescere del 5,5%, del 4,8% o del 3,3%: il "fino a quanti agenti" dipende dalla scelta. L'errore è sempre contro di noi, mai un "sì" falso.
- La corsa più lunga da sola non basta: quei dati vengono già da corse di 621.533 cicli. *Rimedio:* scegliere un numero (propongo il confine del 90%) e scrivere anche il risultato con il solo modo (a).

**M3. Licenza di lr10: il piano vieta meno di CTRL.** Piano r. 91: "mai righe del Verilog di lr10 nei log". CTRL r. 38 vieta di pubblicare anche le **uscite registrate**, nemmeno nei file di
GitHub Actions. La prova 3 (r. 71-72) confronta su GitHub la lista delle operazioni di lr10 "dati compresi", e il repository è pubblico: una differenza stampata nel log la pubblica.
*Rimedio:* scrivere che liste e uscite di lr10 restano sulla macchina; nel log solo impronte, conteggi e numero della prima riga diversa.

## BASSO
- **B1. Due Probe vecchi insieme.** Oggi esce quello con l'indirizzo più basso (`open_b` è ordinata per indirizzo, TA r. 30 e 177); una tabella a 8 posti letta per posto fa uscire il primo arrivato.
  La prova delle 5 età (r. 76) ne guasta uno per volta e non lo vede. Aggiungere il caso, con `+MAX_OPEN` piccolo.
- **B2. Risultato e finestra nello stesso ciclo.** Con l'ordine memoria, mmio, core (r. 38) la finestra di un core si spegne nello stesso ciclo, quella della memoria dal ciclo dopo (SB r. 95-96).
  Il piano non lo dice e non lo prova.
- **B3. Il testo di TRAFFIC usa un valore già cambiato.** SA r. 53 stampa `win_start`, r. 58 lo riscrive nello stesso ciclo. Le "tabelle ferme" (r. 36) hanno già il valore nuovo: va tenuto quello vecchio.
- **B4. Un caso salta finestra ed età.** Dopo "answer without a request" il banco fa `continue` (SA r. 120). Succede con una sorgente ripetuta. La logica deve fare uguale.
