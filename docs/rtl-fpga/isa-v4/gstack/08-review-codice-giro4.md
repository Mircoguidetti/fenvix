# Revisione del codice dell'ISA v4, giro 4: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI. Nessuna correzione applicata.

In breve:
- **I rilievi del giro 3 sono corretti**, tranne una parte di B4 (due regole senza prova, senza un motivo scritto).
- **Una correzione del giro 3 ha portato un errore nuovo, BASSO:** il modello ora rifiuta R che non è una potenza di 2, e il contratto non lo chiede (B2).
- **Nessun errore trovato sui programmi giusti:** 420 programmi nuovi (12.156 Vcycle) uguali a un interprete e a un'ALU scritti da me.
- I due medi: una regola della pausa che le prove non difendono, e due usi sbagliati che danno un risultato sbagliato senza errore.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutto quello che sotto ha un risultato, con comandi eseguiti su una copia uguale ai file del repo (`cmp`).
- **NON verificato:** le fonti esterne (arXiv 2301.09413, Lotus), i giorni di §10, RTL e chip veri. Non ho rifatto per intero
  `guasti_v4.py`: di quell'uscita ho controllato solo che nomi, righe e numero di controlli corrispondano al codice.
- Non ho aperto i rapporti `07` e `07b` di questo giro (ne ho visto solo i nomi).

## Rilievi MEDI

### M1. La pausa per mancanza di credito può durare un ciclo solo, e nessuna prova se ne accorge
`modello_v4.py` r. 401; `prove_v4.py` r. 594 (`prova_pausa_minima`). Contratto §5.3: ogni pausa dura almeno NX + NY − 2 cicli.

La FPGA va in pausa per tre motivi: un lotto in ritardo, la fermata in ritardo, il credito finito (§5.4). Il giro 3 ha aggiunto la
prova per i primi due. Il terzo resta scoperto.

- **Guasto:** se manca il credito, la pausa dura 1 ciclo invece di hmax. **NON PRESO** da tutte le prove, neanche con i 400
  circuiti a caso della corsa intera.
- **Il guasto fa danni veri.** Toro 4 × 3, VCPL 21, V = 1, Q = 1: core 0 → 11 al ciclo 0, core 11 → sé stesso al ciclo 1, `XSEND` del core 5 al
  ciclo 1, lotto di uscita con ritardo 11 all'andata e 11 al ritorno. Modello sano: nessun errore con ritardi da 1 a 39. Modello guasto: con
  ritardo 11 "scontro sulla rete nel tempo vero, ('arrivo', 11)".

Il modello oggi è giusto: per questo è MEDIO. Conta perché l'RTL si proverà contro queste prove.

**Correzione:** aggiungere quel programma a `prova_pausa_minima` (ritardi `(r, r)`, r da 1 a 39, 4 Vcycle) e il guasto a `guasti_v4.py`.
Provato: passa sul sano, fallisce sul guasto.

### M2. Due usi sbagliati danno un valore sbagliato senza errore
`modello_v4.py` r. 134 (derivati), r. 338 (ingressi fermi), intestazione r. 8; contratto r. 26.
L'intestazione dice "Ogni regola stretta violata è un `ErroreV4`", con la sola eccezione della `LUT`. Non è così:

| Uso accettato | Regola | Atteso | Modello |
| --- | --- | --- | --- |
| `derivati` fuori ordine: d2 = b[d1] scritto prima di d1 = a[q]; deposito di q e delle due memorie | §8, "in ordine di dipendenza" | 77 | **0** |
| corsa a ingressi fermi senza aver scritto gli ingressi, dopo una corsa a flusso (100-103) | §5.5, "prima della corsa l'host scrive lo stesso valore nelle due copie" | errore, o un valore fisso | **102, 103, 102, 103** |

**Ho provato a smentirlo:** `anticipa.py` oggi scrive i derivati nell'ordine giusto, quindi il primo caso nasce solo da un errore del
compilatore nuovo. Il modello però serve proprio a trovare quegli errori. Stesso voto del rilievo uguale del giro 3 (M2).

**Correzione:**
- al caricamento: gli argomenti `["r", nome]` di un derivato non possono essere un derivato che viene dopo, né sé stesso;
- in `corsa` senza ingressi: errore se le due copie di un posto di ingresso sono diverse.

## Rilievi BASSI

### B1. Diciassette regole si possono togliere o indebolire senza che una prova se ne accorga
Tutti guasti miei, provati con la stessa macchina di `guasti_v4.py`. Per i primi 15 ho una prova a mano che passa sul sano e fallisce sul guasto.

| Regola | Guasto non preso | Prova che lo prende |
| --- | --- | --- |
| §2.2 | nella fine del periodo i salti in y di un `SEND` non contano | `SEND` 0 → 3 con u = 1 al ciclo 16, VCPL 20, L 3: "ultimo stadio dopo la fine" |
| §2.5 | un `SEND` può scrivere una costante | r1990 del core 1 in `init` |
| §2.5 | un `SEND` può scrivere un posto singolo nello stadio 0 | r1990 padrone di q |
| §2.4 | un `SEND` può scrivere la copia sbagliata, V = 2 | r1800 padrone di q, scritto da u = 0 |
| §2.4 | una `LUT` può scrivere la copia sbagliata, V = 2 | `LUT` su r10 padrone di q |
| §2.4 | un'uscita può andare nella copia sbagliata, V = 1 | `SET` di r11 con l'uscita in r10 |
| §2.5 | il riporto vecchio di uno stato si può leggere con `ADDC` e `SUBB` | come la prova di `GETC`, con le altre due |
| v2 §2 | `LLD` con una `LST` in volo ammessa se il predicato è 0 | la prova che c'è già, con c = 0 |
| §3 | la stessa casella scritta nei due stadi | `XSEND` con u = 0 e u = 1 sulla stessa casella |
| §5.2 | la scadenza può venire dopo il primo di due `XRCV` dello stesso posto | `XRCV` ai cicli 2 e 9, scadenza 5 |
| §5.5 | host reattivo: `<` diventa `<=` | `XSEND` a VCPL + 5, scadenza 5: non è reattivo, e si blocca davvero |
| §6.3 | il deposito di un pezzo non rifà i derivati | d = a[q], deposito dei 2 bit bassi di q: atteso 53, esce 50 |
| §6.4 | ripristino delle uscite: solo la prima parola | uscita da 20 bit: atteso 0x90005, esce 0x5 |
| §6.1 | `ripristina` a motore acceso | aggiungerlo all'elenco dei comandi |
| §6.1 | `passa` a motore acceso | aggiungerlo all'elenco dei comandi |
| §5.1 | numero di corsa a 17 bit invece di 16 | `prova_codifica` usi 16 e 32 scritti a mano, non le costanti del modello |
| §5.1 | numero di Vcycle a 33 bit invece di 32 | come sopra |

Le due di §6.1 erano già in B4 del giro 3: non sono state corrette e il motivo non è scritto.

**Un caso al limite, non contato:** una `LST` che arriva un ciclo dopo passa le prove di `guasti_v4.py` (120 circuiti) e la prende un
solo circuito dei 400 della corsa intera (seme 233, V = 2). Una prova a mano costa poco: V = 1, VCPL 20, `LST` al ciclo 17, `LLD` al ciclo 0
sulla stessa parola; dopo 6 Vcycle si legge 5, con il guasto 4.

**Correzione:** aggiungere le prove della tabella.

### B2. Il modello rifiuta un R che il contratto permette (errore nuovo, portato dalla correzione del giro 3)
`modello_v4.py` r. 89-90, `potenza(self.R)`. La v2 §1 vuole una potenza di 2 solo per Rn; R è "2.048 (parametro)", con tetto 2.048. La v4 non aggiunge altro.
Con R = 1536 e Rn = 256: il modello v2 della fase 3 accetta, il modello v4 dice "macchina fuori dai limiti".

**Correzione:** togliere `potenza(self.R)` e mettere `1 <= self.R`. Se invece si vuole la potenza di 2, scriverlo in §1.

### B3. Restano documenti sbagliati accettati, o fermati con un errore di Python
`modello_v4.py` r. 90, 134, 270.

| Documento | Cosa succede |
| --- | --- |
| NX = NY = 64: 4.096 core, tetto 2.048 (v2 §1) | accettato; il modello v2 lo rifiuta |
| `scadenza` = 2.5, `XRCV` al ciclo 5, ingressi in ritardo di 60-90 cicli | accettato; la FPGA non aspetta mai e in corsa esce "posto letto prima della consegna" |
| maschera 1 in un programma senza lotto di fermata | accettato; la corsa non si ferma mai prima di N, senza dirlo |
| derivato senza `nodi`, o con `["n", 3]` che non esiste | `KeyError` e `IndexError` al deposito |

Il secondo caso smentisce anche una frase del contratto (r. 21): "nessun programma accettato li ha fatti scattare". Quel controllo (r. 508) è uno dei 7.

**Correzione:** `NX * NY <= 2048`; `scadenza` intera; errore se la maschera non è 0 e non c'è la fermata; forma dei derivati controllata al caricamento.

**Note, non contate:** `usati` in `un_programma` (r. 63) è ancora mai letta. `ISA-v4.md` finisce con il titolo "§14 Revisione" e nessun testo: va riempita
con giri e voti prima di chiudere.

## Rilievi del giro 3, uno per uno

| Rilievo | Stato | Prova |
| --- | --- | --- |
| `06` M1, quattro regole senza prova | corretto | i quattro guasti sono in `guasti_v4.py`, presi. Resta il terzo tipo di pausa: M1 di oggi |
| `06` M2, tre documenti sbagliati | corretto | posto doppio non scritto rifiutato con V = 1 e V = 2; copie e cassette diverse dal padrone: due prove in `prova_regole` |
| `06` M3, scontro nascosto da una pausa | corretto | `SEND` ai cicli 19 e 0: rifiutato al caricamento, con ritardi 1 e 60-90 |
| `06` M4, Rn = 384 | corretto | generatore `[256, 512]`, 384 rifiutato. La correzione ha portato B2 |
| `06` M5, frase sul credito | corretto | 1.459 casi a caso (Q da 1 a 3): dentro la regola nuova **0** con pause; oltre, 908 su 1.007 |
| `06` B1, numeri dei controlli tolti | corretto | in `guasti.txt`: 81 su 88, e le 7 righe elencate sono quelle del codice |
| `06` B2, documenti malformati | corretto | R 4096, W 40000, F 9, Cp 4096, tabella corta, core assente, FPGA 7: tutti rifiutati. Ne restano altri: B3 |
| `06` B3, documento cambiato | corretto | JSON identico prima e dopo il caricamento |
| `06` B4, altre regole senza prova | **in parte** | le prime quattro hanno la prova; `ripristina` e `passa` no (B1). Gli ingressi aperti un periodo più tardi rallentano soltanto: non lo conto |
| `05b` 1, numero di corsa | corretto | ripristino con numero sbagliato nelle FPGA, host a 1, 100, 32.766, 32.767, 40.000 e 60.000 corse: 86 su 86 ogni volta |
| `05b` 2, j = 0 al caricamento | corretto | scritto in §5.6 |
| `05b` 3, posto doppio da riscrivere | corretto | regola in §2.4 e controllo nel modello |
| `05b` 4, 398 e 458 | corretto | uguali a `prove.txt` |
| `05b` 5, uscita salvata | corretto | come `06` B1 |

## Le domande del compito

**Il modello fa rispettare ogni regola?** Sì per i programmi che un compilatore può produrre, tranne i due casi di M2, i limiti di B3 e la `LUT`, già dichiarata.

**Le prove prendono i guasti che contano?** Quasi tutti. Ho scritto **51 guasti nuovi: 26 presi, 25 no.** Dei 25:
- 18 sono in M1 e B1;
- 1 è la `LST` in ritardo, presa solo dalla corsa intera;
- 6 non contano: due rallentano soltanto (ingressi e fermata aperti un periodo dopo), tre non cambiano il risultato (credito guardato
  solo al primo `XSEND`, uscite della corsa prima, uno scritto male da me), uno non è una regola del contratto (documento copiato).

Fra i presi: un core che non si ferma nello stesso ciclo degli altri, rete prima y e poi x, credito non contato per uscite e fermata, credito
non reso per i lotti buttati, fermata non azzerata all'avvio, memorie fuori dal ripristino, deposito nella copia di j + 1, memorie e riporti non a 0 al
caricamento.

**L'interprete RTL è indipendente?** Sì, tranne l'ALU: `genera_v4.py` importa `alu` dal modello. Non è un buco:
- `prova_alu` confronta quella funzione con il modello v2 della fase 3; 17 errori miei messi nell'ALU, 17 presi;
- ho riscritto da zero interprete e ALU: 300 programmi (semi 5000-5149, 9.367 Vcycle) e 120 con 3 FPGA e toro 2 × 3 (2.789 Vcycle), tutti uguali.

**I numeri del testo tornano?** Sì. `prove.txt` e `conti.txt` rifatti: identici (prove in 51 s); Python e awk uguali. 856 (398 + 458), 457, 19.132, 242, 83 su 83,
117, 81 su 88, 11 su 86, 116 su 116, 98 e 20: uguali alle uscite. Da 7 a 38 operazioni e fino a 94: ricontate.

## Skill e passaggi

Skill gstack `review` 1.0.0 (gstack 1.113.1.0), full review con `--all-specialists`. Bersaglio: `64cee8a2` contro il commit prima, più i file interi. Copia e
programmi in `/tmp/rev4-codice` (i miei in `mio/`: spariscono con la macchina, per questo i casi sono descritti sopra).

| Passo | Come è andato |
| --- | --- |
| Script `bin/` | su un clone in `/tmp`, con lo stato in `/tmp`: `gstack-gate-diff` (0 elencati), `gstack-review-precision select` (10 specialisti), `gstack-banned-terms` (nessuna lista), `gstack-state-matrix detect` (`false`) |
| Avvio, telemetria, registro, `learnings`, `git fetch` | non eseguiti, per ordine |
| Specialisti e casi limite | fatti da me uno dopo l'altro: **non sono agenti indipendenti** |
| Revisore esterno | gira a parte; Codex non usato: copertura mancante qui |
| Commenti dei bot, coda versioni, ricerca web, piano legato al ramo | non applicabili: nessuna PR, nessun `TODOS.md` né `docs/designs/` |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte, per ordine. Le raccomandazioni sono "decise da Claude, da rivedere" |

**Scope Check: CLEAN.** I cambi sono le correzioni del giro 3. **Gate edits:** none, nessun controllo allentato nei file rivisti.

| Specialista | Esito |
| --- | --- |
| testing | M1, B1 |
| api-contract (contratto contro modello) | M2, B2, B3 |
| cross-cutting | M1 (credito, pausa e rete insieme) |
| data-migration (fotografia e ripristino) | due righe di B1; nessun errore nel modello |
| maintainability | la nota su `usati` |
| simplification | niente da togliere |
| security | nessun rilievo: niente rete né dati esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo |
| state-machines, design | non applicabili: nessuna macchina di approvazioni, nessuna interfaccia |
| casi limite | B3 |

## Per chiudere

Il giro è pulito. M1 è una prova già scritta, M2 due controlli, B2 una parola nel codice, B1 e B3 righe in più nelle prove e nel caricamento. Nessuno
cambia il comportamento del modello sui programmi giusti.
