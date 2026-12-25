# Revisione gstack `review` del kit della seconda corsa breve (commit 58f4ad39)

**CRITICI 1, ALTI 2, MEDI 3, BASSI 3. NON PULITO.**

Nessun caso trovato in cui si spende senza limite o una macchina resta accesa. I tre rilievi gravi riguardano l'esito dell'allarme e i risultati che si possono perdere. Si correggono con poche righe.

## CRITICO

### C1. Un allarme sano può risultare "NON RIUSCITA", per sempre
`aws/judge.py:98-104`, `aws/collect.sh:49` e `:55`
- **Che cosa succede:** `judge.py` accetta solo lo stato `terminated`. Se dopo 10 minuti la macchina è ancora `shutting-down` (l'allarme l'ha già spenta, AWS sta finendo) scrive "NON RIUSCITA". L'esito scritto non si ricalcola più.
- **Prova.** Nell'AWS finto, in una mia copia, ho fatto durare lo spegnimento 3, 8 e 12 minuti, con un allarme buono:

| Spegnimento | Esito |
| --- | --- |
| 3 minuti | RIUSCITA |
| 8 minuti | RIUSCITA |
| 12 minuti | `NON RIUSCITA: AWS dice che l'azione è riuscita, ma la macchina è shutting-down`; rilanciato dopo 15 minuti, resta uguale |

- **È un caso reale:**
  - il 21/12 la stessa f2.6xlarge doveva spegnersi al più verso le 15:28:30, e verso le 15:35 era ancora "in spegnimento" (`fase3a/RISULTATI.md` r. 33-35, orari dichiarati): circa 6,5 minuti, e non era finita;
  - un utente riporta "about 10 mins in shutting-down" su macchine g3s ([re:Post](https://repost.aws/questions/QUWP0KsYA2SIG8E3LFl0g6Gg/expensive-gpu-ec2-instances-consistently-take-a-long-time-to-terminate-after-power-down));
  - AWS prevede che lo stato duri più di qualche minuto ([documentazione](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/TroubleshootingInstancesShuttingDown.html)).
  - Quanto ci mette in tutto una f2 non è misurato.
- **Perché le prove non lo vedono:** l'AWS finto passa subito da `running` a `terminated` (`tests/fake_aws.py:156-161`).
- **Correzione, provata nella copia.** In `judge.py`, prima di `if not last:`:
  `if last and state == 'shutting-down': return 4, 'la macchina si sta ancora spegnendo'`
  Così non si scrive nessun esito e si chiede di rilanciare. Con 12 minuti il rilancio dà RIUSCITA. Va cambiato anche il messaggio di `collect.sh:116`, che in questo caso direbbe "AWS non ha detto com'è andata". Serve una prova nuova con lo spegnimento lento.

## ALTI

### A1. Se la pagina si chiude durante la prova e si torna dopo più di un'ora, `collect.sh` non finisce mai
`aws/collect.sh:63-67` e `:114-116`
- **Che cosa succede:** l'allarme ha spento la macchina e AWS l'ha già dimenticata. `judge.py` risponde 4 ("AWS non ha detto in che stato è la macchina") a ogni rilancio. Non arrivano mai né l'esito né il testo "DA INCOLLARE IN CHAT". I risultati restano nel file, ma nessuno lo dice.
- **Prova.** Pagina chiusa sulla chiamata `SetAlarmState`, 75 minuti di attesa, macchina dimenticata. Tre rilanci a distanza di un'ora, tre volte uguali:
  `macchina ...: gone` → `ERRORE: AWS non ha detto com'è andata la prova dell'allarme. Non tocco niente: rilancia questo comando fra 2 minuti.`
  Alla fine `verdict=''` e `closed=[]`.
- **È un caso reale:** il piano scrive che CloudShell chiude dopo 20-30 minuti senza tasti, e una raccolta può durarne 35 (10 + 15 + 10).
- **Correzione, provata nella copia.** In `try_alarm`, prima di `[ $rc = 3 ] || return 1`:
  `[ $rc != 4 ] || [ $STATE != gone ] || { write_verdict "DA LEGGERE: AWS ha già dimenticato la macchina; guarda la storia dell'allarme"; return 0; }`
  Con questa riga il primo rilancio stampa il rapporto e chiude.

### A2. `launch.sh` dice che si può raccogliere anche tardi, ma dopo circa due ore e mezza i risultati sono persi
`aws/launch.sh:117`
- **Che cosa succede:** il messaggio è "Dopo quell'ora i risultati si raccolgono lo stesso", senza un limite. Le misure stanno solo nella console della macchina. Lei si spegne 90 minuti dopo la fine, e AWS la dimentica dopo circa un'ora (lo dice anche `collect.sh:19`).
- **Prova.** Corsa finita e mai raccolta, macchina dimenticata: `RISULTATI: INCOMPLETI, 0 righe su ?`, poi `Non resta niente acceso` con codice 0. La documentazione di AWS dice che una macchina terminata "remains visible for a short while before being deleted" (stessa pagina di C1).
- **Danno:** chi si fida della frase e torna la sera ha speso circa 3,60 € per niente.
- **Perché alto e non medio:** la riga prima dice "NON DOPO LE", ma questa rassicura e non è vera.
- **Correzione:** scrivere un'ora limite, per esempio "si raccolgono lo stesso fino alle HH:MM; più tardi si perdono", con HH:MM = partenza + `HOLD_MIN` (90 minuti).

## MEDI

### M1. Le prove salvate dicono "1 sbagliato", il documento dice "sempre"
`results/tests.txt:48-49`, `RISULTATI.md:54`
- **Prova.** Il file nel commit contiene `FAIL sweep: ... 83 cases, 1 wrong` e `47 tests and the sweep: FAILED 1`. `RISULTATI.md` cita quella cartella e scrive "Con l'allarme buono l'esito è sempre RIUSCITA".
- **Non ho trovato la causa:** ho rifatto il giro completo 4 volte, di cui 3 con la macchina molto carica, ed è venuto sempre `83 cases, 0 wrong`. Il file salvato non dice quale caso è fallito, quindi non posso escludere un errore vero.
- **Correzione:** `--save` deve scrivere anche il testo dei casi sbagliati (oggi solo a schermo). Poi rifare e salvare. Finché il file dice FAILED, la frase va tolta.

### M2. Se `launch.sh` si ferma prima di mettere l'allarme, la prova dell'allarme va persa
`aws/collect.sh:80-83`, promessa in `aws/launch.sh:80`
- **Che cosa succede:** `launch.sh` promette che `collect.sh` "le rimette l'allarme". Lo fa solo se la corsa non è finita. A corsa finita scrive "NON FATTA" e termina la macchina, che era ancora accesa e con tempo davanti.
- **Prova.** Pagina di `launch.sh` chiusa a ognuna delle sue 15 chiamate, poi `collect.sh`. Alla dodicesima (macchina accesa, allarme non ancora messo) l'esito è `NON FATTA: l'allarme non c'è`. Le altre finiscono bene.
- **Danno:** la corsa va ripetuta solo per l'allarme.
- **Correzione:** in `try_alarm`, prima del ciclo di attesa, se l'allarme manca chiamare `make_alarm`.

### M3. Numeri presi su un'altra immagine FPGA possono dare "SI RIPETONO"
`compare.py:30-35`, `compare.awk:10`
- **Che cosa succede:** se le misure PCIM falliscono due volte, `on_machine.sh:84-85` le rifà sull'immagine `cl_sde`, che ha un'altra shell. Il confronto non guarda quale immagine è.
- **Prova.** Corsa del 21/12 con la seconda chiamata segnata `base=0x1100` e `pcim=no`: `ESITO: SI RIPETONO. Dentro 37, fuori 0, mancanti 0`, codice 0, nessun avviso.
- **Correzione:** scartare nei due programmi le chiamate con `base` diversa da `0x0`. L'esito diventa INCOMPLETO.

## BASSI

### B1. Manca l'avviso di non terminare la macchina a mano durante la prova
`aws/collect.sh:73`
- **Prova.** Il revisore del giro 2 lo chiedeva e il piano dice "corretti tutti e tre", ma nei comandi "a mano" non compare (`grep` vuoto). Con un allarme che dice `Succeeded` e non spegne, una terminazione a mano dopo 5 minuti dà `RIUSCITA: l'allarme ha terminato la macchina in 300 secondi`.
- **Correzione:** una frase in quella riga.

### B2. "Non resta niente acceso" anche se resta un disco
`aws/collect.sh:181-182`
- **Prova.** Con un disco nostro rimasto: `macchine nostre: 0   allarmi: 0   dischi: 1`, poi `Non resta niente acceso.`, codice 0. È raro, perché il disco si cancella con la macchina, ma un disco si paga.
- **Correzione:** se i dischi non sono 0, dirlo e chiedere di rilanciare.

### B3. Una prova dipende dalla velocità del computer
`tests/run_tests.py`, `test_machine_barrier_arguments`
- **Prova.** Con questa macchina carica è fallita: la barriera è stata fermata dopo 20 secondi, prima di stampare `thread=4`. Lancia 100.000 giri veri. Non è un errore dei comandi.
- **Correzione:** `BARRIER_ARGS="4 20"`, oppure un tempo più lungo.

## Che cosa ho controllato e va bene
- **Prove del kit rifatte:** 45 delle 47 prove del kit passano; `machine_barrier_arguments` è fallita (B3), `network_real_sdk` non l'ho lanciata. I guasti messi apposta (`run_faults.py`) non li ho rifatti.
- **Spesa:** senza `FNX_SPENDO=si` non parla con AWS. Una risposta persa non accende due macchine. Secondo lancio rifiutato. Con `launch.sh` interrotto a ognuna delle 15 chiamate non resta mai niente acceso dopo `collect.sh`.
- **Freni:** spegnimento a 120 minuti e `poweroff` partono prima di ogni altra cosa; l'ordine a 90 minuti non supera mai il tetto; l'allarme si cancella solo a macchina terminata.
- **Tempi:** la somma dei massimi rifatta a mano dà 102 minuti, sotto 120.
- **Costo:** 2,27 € e 5,10 € nei due modi.
- **Confronto:** `expected.txt` è quello che scrive `compare.py`. Rifatti 9,19 e 8,27 µs, 6,64 e 5,34, 5,72 e 4,42, 9,14 e 10,43.
- **Sorgenti della misura:** uguali al commit `fb19a1f2`. I 21 file di `files.txt` ci sono tutti.
- **Misure del 21/12:** stesso ordine e stessi argomenti di `sulla_macchina.sh`. Una cosa nuova che fallisce non ferma le altre.
- **Segreti:** nessuno nel diff. Nessun deposito, ruolo nostro o porta aperta.

## Le otto prove dell'incarico
| # | Esito |
| --- | --- |
| 1, 2, 4, 6, 7 | coperte |
| 3, allarme | coperta, tranne lo spegnimento lento (C1) e la macchina dimenticata (A1) |
| 5, numeri scritti prima | coperta, tranne l'immagine diversa (M3) |
| 8, revisioni pulite | non ancora |

## Come ho lavorato
- **Skill `review` completa:** `SKILL.md`, `sections/`, `second-look.md`, `gate-integrity.md` e l'unico file che c'è in `specialists/` (`cross-cutting.md`), fatto da me sull'intero diff, prove comprese.
- **Saltati:** telemetria, registri, GitHub. **Manca la seconda opinione:** Codex non è installato e qui non potevo lanciare altre istanze.
- **Danno che non si annulla, se va male:** soldi spesi in una corsa da rifare.
- **Gate edits:** `[skip ci]` nel commit (RH-14), giustificato: la regola del progetto vuole push che non fanno partire GitHub Actions. Nessuna prova tolta o allentata.
- **Non verificato:** AWS vero, FPGA vera, compilazione su Rocky 8.
- **File delle mie prove:** `/tmp/review-gstack-1-tests/` (`judge_cases.py`, `scen.py`, `scen_slow.py`, `scen_fix.py`, `launchkill.py`, `sweep3.py`). La copia con le due correzioni provate è `/tmp/review-gstack-1-slow`; lì le 11 prove dell'allarme e della raccolta che ho rifatto passano. In `/home/claude/fenvix` non ho cambiato niente.
