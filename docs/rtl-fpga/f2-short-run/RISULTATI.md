# Risultati: il kit della seconda corsa breve su AWS è pronto (25/12/2026)

**Sì, è pronto e provato con un AWS finto e una macchina finta. Non è stato acceso niente e non è stato speso niente.** Per lanciarlo servono due cose da Mirco: riaprire i lanci a pagamento, fermi dal 25/12, e il sì alla spesa di questa corsa. I comandi li ha il coordinatore.
Codice, in inglese: `lab/rtl-fpga/f2-short-run/` (si parte da `README.md`). Piano: `PIANO.md`. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo i programmi qui:**
- accensione, freni, raccolta e prova dell'allarme, contro un AWS finto con davanti la **vera** AWS CLI (1.46.3). Un comando scritto male verrebbe rifiutato come da AWS;
- quello che gira sulla macchina, con il programma di misura **vero** e l'esempio di AWS simulato in Verilator al posto della FPGA;
- la barriera con 8 thread, i programmi delle FPGA finte e i file host: si compilano e girano qui con gcc 13;
- il codice di AWS scaricato davvero da GitHub al suo commit, con i suoi strumenti compilati;
- i sorgenti della misura sono uguali a quelli del 21/12 (commit `fb19a1f2`).

**NON verificato, perché serve la corsa vera:**
- tutto quello che riguarda AWS vero e la FPGA vera;
- che l'allarme spenga davvero la macchina: è una delle cose che la corsa deve dire. La documentazione non dice quale motivo di spegnimento lascia un allarme, né le parole esatte della storia: se sono diverse da quelle note l'esito è "DA LEGGERE", con la storia salvata;
- che l'allarme scatti **da solo** dopo 120 minuti: la prova lo fa scattare a mano, quindi prova lo spegnimento, non il conteggio;
- se sul disco dell'immagine di AWS c'è il comando `aws`: lo dice la corsa;
- se tutto si compila su quella macchina. Con lo stesso gcc di Rocky 8 (8.5.0, in un contenitore) lo ha provato il revisore esterno del giro 3, e si compila; io non l'ho rifatto;
- se la seconda macchina è un computer diverso da quello del 21/12: AWS non lo dice;
- quanto costa la barriera su due processori: la f2.6xlarge ne ha uno, quindi il numero è un minimo per la macchina da 8 FPGA;
- se queste ore bastano ad AWS per concedere le 192 vCPU della macchina grande.

## 1. Che cosa fa la corsa
1. `launch.sh` scrive il costo, accende una f2.6xlarge, mette l'allarme e aspetta la partenza. Poi scrive l'ora entro cui raccogliere.
2. La macchina rifà le misure del 21/12, poi le quattro cose nuove: barriera veloce con 8 thread (tre volte), comando `aws`, pagine grandi, programmi delle FPGA finte. Se una fallisce, le altre vanno avanti.
3. `collect.sh`, circa 10 minuti dopo, salva i risultati, fa scattare l'allarme, scrive l'esito, spegne quello che è ancora acceso e controlla che non resti niente. Si può rilanciare quante volte si vuole.

**Da non rimandare:** i risultati stanno solo nella console della macchina finché non si raccolgono. `launch.sh` scrive due ore: quella entro cui provare l'allarme, e quella dopo cui i risultati si possono perdere (90 minuti dopo la partenza).

Crea solo la macchina, il suo disco e un allarme, e alla fine non resta niente. Se manca, crea anche il ruolo di servizio di AWS per gli allarmi, che resta ed è gratis: la corsa del 21/12 lo ha già creato. Nessun deposito, nessun altro ruolo, nessuna immagine nostra.

## 2. Costo (STIMATO, con IVA)
| Caso | Minuti | Costo |
| --- | --- | --- |
| Tipico | 60 | **2,27 €** |
| Massimo, tutti i freni al limite | 135 | **5,10 €** |

Calcolato in due modi, uguali (`cost.py`, `cost.awk`). Sono gli stessi numeri dell'incarico.

## 3. Le otto prove dell'incarico
Righe stampate: `lab/rtl-fpga/f2-short-run/results/`.

| # | Prova | Esito |
| --- | --- | --- |
| 1 | `barriera.c` con 8 thread; lanciata senza argomenti (4 thread) è rifiutata | sì |
| 2 | giro intero; macchina che non parte, misura che si blocca, zona senza posto, righe perse, file cambiato dopo il commit. Alla fine non resta niente | sì |
| 3 | prova dell'allarme: prima i risultati, poi lo scatto, poi storia **e** macchina spenta. Allarme morto con la macchina che si spegne da sola, allarme senza misure, allarme già scattato: tutti riconosciuti | sì, contro l'AWS finto |
| 4 | una misura nuova che fallisce non fa perdere le altre; ognuna ha un tempo massimo. Tutti i massimi insieme fanno 109 minuti, sotto il tetto di 120 | sì |
| 5 | i 37 numeri da confrontare e quanto possono scostarsi, scritti prima (`expected.txt`) | sì |
| 6 | costo in due modi | 2,27 € e 5,10 € |
| 7 | nessun deposito, nessun ruolo nuovo, nessuna immagine nostra: ogni chiamata fuori elenco fa fallire le prove | sì |
| 8 | gstack e revisore esterno puliti | sì, puliti tutti e due al giro 3 (paragrafo 5) |

In più:
- **pagina chiusa o errore di AWS a ognuna delle chiamate di `collect.sh`, e pagina chiusa a ognuna di quelle di `launch.sh`:** 127 casi. Con l'allarme buono l'esito è sempre "RIUSCITA", con quello rotto mai, e non resta mai niente acceso;
- **91 guasti messi uno alla volta** nei nostri file: visti tutti, 91 su 91 (`results/faults.txt`);
- le prove hanno trovato 4 errori veri nei comandi, corretti. Il più serio: `collect.sh` cancellava l'allarme di una macchina appena accesa, che AWS non elencava ancora;
- i revisori ne hanno trovati altri, corretti. Il più serio: se la macchina ci mette più di 10 minuti a spegnersi, un allarme buono risultava "NON RIUSCITA", per sempre.

## 4. Che cosa cambia con la nuova velocità di Verilator
Verilator misurato fa 19,96 kHz (`../verilator-lr10/RISULTATI-MISURA.md`): 5,5 volte vuol dire un ciclo ogni 9,11 µs. Il motore di oggi ne usa 10,43 per il solo calcolo, a 250 MHz: per lo scambio non resta tempo. `compare.py` lo scrive nel risultato. **La corsa serve lo stesso:** i tempi del PCIe, la barriera, l'allarme e il comando `aws` non dipendono dal motore.

## 5. Revisioni del codice
Ogni giro: skill gstack `review` completa e un revisore esterno nuovo, che riceve solo i file e la domanda. Rapporti in `gstack/`.

| Giro | Chi | Critici / alti / medi / bassi | Esito | Dopo |
| --- | --- | --- | --- | --- |
| 1 | gstack | 1 / 2 / 3 / 3 | non pulito | corretti tutti |
| 1 | revisore esterno | 0 / 1 / 2 / 1 | non pulito | corretti tutti |
| 2 | gstack | 0 / 1 / 2 / 3 | non pulito | corretti tutti |
| 2 | revisore esterno | 0 / 1 / 2 / 2 | non pulito | corretti tutti |
| 3 | gstack | 0 / 0 / 0 / 2 | **pulito** | corretti tutti |
| 3 | revisore esterno | 0 / 0 / 0 / 3 | **pulito** | corretti tutti |
| rilettura delle ultime correzioni | revisore esterno nuovo | 0 / 0 / 0 / 1 | **pulito** | salvate di nuovo le uscite delle prove |

I revisori dei giri 1 e 2 hanno trovato sempre sequenze nel tempo che le prove non avevano (spegnimento lento, ritorno dopo un'ora, due pagine insieme). Perciò l'AWS finto adesso spegne le macchine in qualche minuto e le dimentica dopo un'ora, e una prova automatica chiude la pagina a ogni chiamata dei due comandi.

Il piano ha avuto due giri suoi (`PIANO.md`, paragrafo 7).
