# Revisione del codice dell'ISA v4, giro 2: modello, prove, guasti, conti (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 5 MEDI, 6 BASSI. Nessuna correzione applicata.

In breve:
- **I rilievi del giro 1 sono corretti**, tranne tre rimasti a metà: A1 (altre regole senza prova), A2 (uscite a
  flusso), B3 (il modello tace ancora su una classe di letture sbagliate).
- **Il rilievo alto è nuovo:** con memorie RTL più larghe di 16 bit il modello legge, scrive e fotografa le parole
  sbagliate, senza errore. Il modello v2 le legge giuste.
- **Le uscite salvate e i numeri del contratto tornano tutti**, rifatti da me.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutto quello che è scritto sotto con un risultato, con comandi eseguiti su una copia uguale ai file del repo (`cmp`).
- **NON verificato:** le due fonti esterne del contratto (arXiv 2301.09413, Lotus), le stime in giorni di §10 e il
  comportamento su chip veri. Non ho letto i rapporti degli altri revisori del giro 2.

## Skill e metodo

- Skill gstack `review`, versione 1.0.0, gstack 1.113.1.0, full review con `--all-specialists`, copia in `/home/claude/garrytan/gstack/review/`.
- Bersaglio: `lab/rtl-fpga/isa-v4/` a `72a40b8d` (ultimo cambio `7d00f185`), contro `1adec95e`: 678 righe aggiunte, 234 tolte, 10 file.
- Copie e programmi di prova in `/tmp/rev2-codice`. Python 3.13.18.

| Passo della skill | Come è andato |
| --- | --- |
| Script `bin/` | girati su un clone in `/tmp`: `gstack-gate-diff`, `gstack-review-precision select`, `gstack-banned-terms` (nessuna lista), `gstack-state-matrix detect` (`false`) |
| `gstack-approval-classes` | non ha controllato niente: vuole una base `origin/...` |
| Avvio, telemetria, registro, `learnings`, `git fetch` | non eseguiti: scrivono fuori dal rapporto o toccano il repo |
| Specialisti e casi limite | fatti da me uno dopo l'altro, come chiesto: **non sono agenti indipendenti** |
| Revisore esterno (Codex) | `CODEX_MODE: not_installed`: copertura mancante qui |
| Commenti dei bot, coda delle versioni, ricerca web | non applicabili: nessuna PR, nessun rilievo dipende da una fonte esterna |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte, per ordine. Le raccomandazioni sono "decise da Claude, da rivedere" |

**Scope Check: CLEAN.** I cambi sono le correzioni del giro 1 e quello che il contratto ha aggiunto (pezzi, registri
derivati, code per mittente). Diff letto per intero nei file del bersaglio.

**Gate edits:** 2 elencati, 2 letti, 0 rilievi (sono i `# noqa` già visti nel giro 1).

## Rilievi del giro 1, uno per uno

| Rilievo | Stato | Prova |
| --- | --- | --- |
| A1, guasti non visti | **corretto per i 9 indicati**; altre regole restano scoperte (M5 di questo giro) | i 9 sono in `guasti_v4.py` e sono presi; "credito" e "vite oltre II" riscritti; l'apertura della fermata ora ha due posti veri |
| A2, controlli sulla larghezza | **corretto per i 3 casi**; manca lo stesso controllo sulle uscite a flusso (M4 di questo giro) | registro da 4 bit con 0xFFFF, ingresso 0xFFFF su 4 bit, iniziale 70000: tre `ErroreV4` |
| M1, costante nella zona doppia | corretto | i due programmi del giro 1: "costante (0, 0, 10) in una zona doppia" |
| M2, riporto dello stato | corretto | `GETC` di uno stato del Vcycle prima: "non scritto in questo Vcycle"; regola in §2.5 |
| M3, spiegazione dei 50 programmi | corretto | ne restano 2 su 860: seme 331, con V = 1 e 2. Lì r0 prende r6 e r6 prende r0: è lo scambio che il contratto dice. Con altri semi del compilatore entra 29 volte su 30 |
| M4, lotti di fermata | corretto | due caselle e `posti` nella fermata: rifiutati tutti e due |
| B1, "si bloccherebbe" | corretto | regola resa esatta: 96 programmi la rispettano e non si bloccano, 24 no e si bloccano tutti |
| B2, `leggi_memoria` a motore acceso | corretto | "comando a motore non fermo" |
| B3, valori che passano al Vcycle dopo | **corretto per i temporanei, non per lo stato** (M2 di questo giro) | il temporaneo del giro 1 ora dà errore |
| B4, documenti malformati | **corretto per i casi indicati**; ne restano altri (B1 e B2 di questo giro) | iniziale 5000, scadenza mancante, due registri nello stesso posto: tre `ErroreV4` |

## Rilievo ALTO

### A1. Memorie più larghe di 16 bit: valori sbagliati in silenzio, e la fotografia ne perde metà
`modello_v4.py` r. 647 (`leggi_memoria`), r. 614 (`deposita`), r. 660 (`ripristina`).

La v2 (`ISA.md` §6) dice: "La voce j occupa le parole base + j · parole_per_voce". La v4 eredita questa regola e il campo
`parole_per_voce` sta anche nei documenti delle sue prove, ma il modello non lo legge mai: usa sempre una parola per voce.

Memoria da 32 bit, 2 voci, parole `1111 2222 3333 4444`:

| Operazione | Atteso | Modello v4 |
| --- | --- | --- |
| lettura | `22221111`, `44443333` (il modello v2 della fase 3 dà questo) | `1111`, `2222` |
| deposito di `AABBCCDD` nella voce 1 | parole 2 e 3 | `0xaabbccdd` tutto nella parola 1, che è da 16 bit |
| fotografia e ripristino di `1 2 3 4` | `1 2 3 4` | `1 2 0 0` |
| registro derivato dalla voce 1 | `0x40003` | `0x2` |

Nessun caso dà errore. Le prove non se ne accorgono perché tutte le memorie hanno `parole_per_voce` = 1.

Perché ALTO: la lettura dello stato (N1), il deposito e la fotografia di §6 sono parte del contratto v4, e questo è il
modello di riferimento. Il compilatore vero scrive già `parole_per_voce` = `d['n']` (`fase2/compilatore/compila.py` r. 137).

**Raccomandazione:** usare `parole_per_voce` nelle quattro operazioni, controllare che valga ⌈w / 16⌉, e aggiungere a
`prova_larghezze` una memoria da 20 o 32 bit con lettura, deposito, derivato e fotografia, più il suo guasto.

## Rilievi MEDI

### M1. Il credito non conta i lotti della corsa prima: nel trasporto ce ne sono più di Q
`modello_v4.py` r. 489 (`in_viaggio`); contratto §5.4 e tabella di §1.
Il contratto dice: "se il trasporto ha già Q lotti uguali non ancora entrati, chi manda va in pausa". `in_viaggio` conta
solo i lotti della corsa in corso. Quelli vecchi restano nel trasporto finché chi riceve non riparte, e lì occupano posto.
- 240 programmi, 6 corse da 3 Vcycle, partenze sfalsate: in **86** ci sono più di Q lotti uguali, fino a 2 in più (19 con
  V = 1, 67 con V = 2; lotti di stato, fermata, uscita e ingresso).
- Il controllo del modello "più di Q in viaggio" usa lo stesso conto, quindi non lo vede.
- Il risultato è giusto solo perché la coda del modello non ha limite. Un trasporto con Q posti ne perderebbe.

**Raccomandazione:** sommare tutte le corse in `in_viaggio`. L'ho provato: 480 macchine con Q = 1, nessun blocco, stato
uguale all'interprete in tutte. La regola del contratto è giusta: scriverci "anche della corsa prima".

### M2. Uno stato letto troppo presto non dà errore, e il risultato dipende da come l'host divide le corse
`modello_v4.py` r. 413; contratto r. 26 ("Una regola che il modello non può controllare del tutto"), intestazione r. 8.
Il modello dichiara una sola eccezione, la `LUT`. Ce n'è un'altra. Per i posti di stato controlla solo il riporto, non il
valore. Circuito `q <= q + 1; p <= q`, 6 Vcycle, atteso p = 5:

| Programma accettato | Risultato |
| --- | --- |
| V = 2, stato singolo letto nello stadio 0 prima che il Vcycle prima lo scriva | p = **4** con una corsa da 6; p = 5 con sei corse da 1 |
| lo stesso con una memoria (`LLD` prima della `LST` del Vcycle prima) | p = **4** con una corsa da 6; p = 5 con sei corse da 1 |
| V = 1, posto doppio, letta la copia b + 1 prima di riscriverla | p = **2**; dopo fotografia e ripristino p = **0** |

Con la lettura spostata dopo la scrittura il primo programma dà 5 in tutti e due i modi. È un errore del compilatore, ma
è proprio quello che questo modello deve scoprire, e il contratto non ha una riga che lo vieti.
**Raccomandazione:** scrivere in §2.4 che il Vcycle k legge solo S(k), dopo che k − 1 l'ha scritto, o S(k + 1) dopo averlo
scritto lui. Nel modello `scritto` ha già il numero del Vcycle: basta usarlo anche per il valore. Per la memoria, lo stesso
controllo o una riga fra le cose non controllate.

### M3. Un'uscita è un posto di architettura per il contratto, ma non per il modello
`modello_v4.py` r. 108 e 413; contratto §2.4 e §2.5.
§2.4 mette le uscite fra i posti di architettura, e §2.5 dice che un valore può passare al Vcycle dopo da lì. Il modello rifiuta:
- V = 1 o V = 2, il Vcycle k legge l'uscita di k − 1 prima di riscriverla: "legge r600, non scritto in questo Vcycle";
- un'uscita con un valore iniziale è presa per una costante: "scrive la costante (0, 0, 600)".

Il caso non è strano: §2.6 consiglia di confrontare un segnale con il suo valore del Vcycle prima.
**Raccomandazione:** scegliere una delle due. La più semplice è cambiare il contratto: "da un Vcycle al successivo passa solo
lo **stato**". Se invece si permettono, vanno aggiunte `posti_uscita` alle r. 108 e 413 e le uscite di j − 1 ai posti che `avvelena` salva.

### M4. Le uscite a flusso non hanno il controllo sulla larghezza
`modello_v4.py` r. 505. È il pezzo mancante di A2 del giro 1.
Uscita da 4 bit, il programma manda 0xFFFF: `corsa` torna **65535**, nessun errore. Lo stesso valore letto con
`leggi_uscita` dà "bit accesi sopra la larghezza". Il flusso è la strada normale delle uscite in v4.
**Raccomandazione:** controllare la parola all'arrivo all'host (bit sopra w nell'ultima parola) e aggiungere il caso a `prova_larghezze`.

### M5. Altre regole che si possono rompere senza che una prova se ne accorga
Guasti miei, con la stessa macchina di `guasti_v4.py` (tutte le prove). Passano tutti:

| Regola | Guasto | Perché passa |
| --- | --- | --- |
| §1 e §2.3, Rd per core | `r < 512` al posto di `Rd` | tutte le prove hanno Rd = 512 |
| §1 e §2.3, Rnd | `r < rete + 128` al posto di `Rnd` | tutte le prove hanno Rnd = 128 |
| v2 §4, un `SEND` scrive C = 0 | porta il riporto del mittente | nessuno legge il C di un valore arrivato dalla rete (anche con 400 programmi) |
| §2.6, 16 condizioni di fermata | conta solo il bit 0 | la maschera è sempre 0 o 1 |
| §6.3, deposito nelle cassette | scrive sempre la parola 0 | tutti i registri con cassette hanno una parola |
| v2 §4, scontri sui collegamenti | quelli in direzione y non visti | l'unico scontro provato a mano è in x |

Le regole nel modello **oggi sono giuste**: con Rd, Rnd e Rn scelti a caso, 399 programmi nuovi (semi da 5000, 9.464
Vcycle) danno lo stesso stato dell'interprete. Manca la prova, per questo è MEDIO.
**Raccomandazione:** Rd, Rnd e Rn a caso in `genera_v4.py` (prende i primi due guasti, provato) e quattro prove a mano. Le ho
scritte: passano sul modello sano e ognuna fallisce sul suo guasto (`/tmp/rev2-codice/prove_nuove.py`):
- `ADD` con riporto 1, `SEND` a un altro core, lì `GETC`: deve dare 0;
- parola di fermata 0x8000: con maschera 0x7FFF la corsa da 5 arriva in fondo, con 0x8000 si ferma dopo un Vcycle;
- registro da 20 bit con due cassette, deposito di 0xA1234: nelle cassette 0x1234 e 0xA;
- toro 3 × 3, core 0 e core 3 verso il core 6, partenze ai cicli 0 e 1: "scontro".

## Rilievi BASSI

- **B1. Memorie fuori misura o sovrapposte accettate.** Base 30, 8 voci e W = 32: `leggi_memoria` torna **2** voci invece di
  8. Due memorie sulle stesse parole: accettate. Il modello v2 rifiuta tutte e due (`modello_rif.py` r. 183 e 187).
- **B2. Mappe sbagliate accettate.** Una cassetta con indice di parola 5 per un registro da una parola: il deposito di
  0x1234 ci scrive **0**. Un lotto di uscita con nome "boh", o con la parola 7 di un'uscita da una parola: accettato, e
  l'host riceve quel nome.
- **B3. Le posizioni di §7 non le controlla nessuna prova.** Ho cambiato in `isa-v4.csv` il codice di `XRCV` (27 invece di
  25) e il bit `u` di `ADD` (7) e di `XSEND` (5): tutte e 10 le prove passano, con 60 programmi a caso. Bastano tre confronti con parole scritte a mano.
- **B4. Il giro dei numeri a 32 e 16 bit (§5.1) non è provato e non è dichiarato.** Il modello usa interi senza limite:
  nessuna operazione modulo 2^32 o 2^16. Va messo fra le cose NON verificate, o provato con contatori vicini al giro.
- **B5. Un programma accettato fa scattare un controllo "sul modello stesso".** V = 2, L = 5, VCPL = 4, Q = 1, un `XSEND`
  nello stadio 0: "più di Q in viaggio". Succede solo con L > VCPL, lontano dai casi veri (14 contro 4.450), ma la frase del
  contratto a r. 20-21 ("nessun programma accettato li ha fatti scattare") così non regge. Basta chiedere L ≤ VCPL: con L = 4 e VCPL = 4 passa.
- **B6. Indirizzi dei registri derivati (§6.3): due casi mai provati.** "0 se l'indirizzo è fuori dalla memoria" (il
  generatore taglia sempre l'indirizzo) e il riporto dentro l'espressione (`_valuta` senza riporto passa anche 400 programmi).

**Nota facoltativa (non conta):** `usati` in `un_programma` è ancora una variabile mai letta.

## Specialisti

| Specialista | Esito |
| --- | --- |
| testing | M5, B3, B6 |
| api-contract (qui: contratto contro modello) | A1, M1, M3, M4, B4 |
| cross-cutting | M1 (corsa vecchia e credito), M2 (corse e lettura dello stato) |
| data-migration (qui: fotografia e ripristino) | A1 |
| maintainability, simplification | nota facoltativa |
| security | nessun rilievo: niente rete né ingressi esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo: prove in 44,7 s, come scritto in `LEGGIMI.md` |
| state-machines, design | non applicabili: nessuna macchina di approvazioni, nessuna interfaccia |
| casi limite (fatto da me) | B1, B2, B5 |

## Cosa ho controllato e regge

- **Uscite salvate:** `prove.txt` e `conti.txt` identici byte per byte. 58 guasti presi su 58, con gli stessi motivi; 65
  controlli visti su 71, con gli stessi 6 non visti.
- **Numeri del contratto:** 858 programmi (399 + 459), 19.547 Vcycle, 242 con letture anticipate, 86 usi sbagliati, 23 su
  86, 118 su 118, 96 e 24: uguali alle uscite. §9 uguale a `conti.txt`; Python e awk uguali; 2.666 parole è la colonna più
  pesante della matrice in `RISULTATI-A2.md`. Le somme di §10 tornano (12,5 g e 6 g).
- **L'apertura dei lotti è provata dai risultati.** In `guasti.txt` i due guasti sull'apertura di stato e ingressi sono
  presi da `prova_code`, solo perché cambia il numero di macchine bloccate. Senza `prova_code` li prende `prova_rete`, con uscite diverse.
- **L'ordine dei registri derivati** è provato con 400 programmi (con i 120 di `guasti_v4.py` il guasto passa): 45 programmi hanno una catena.
- **Q = 1** regge anche in `prova_fra_corse`, scritta con Q = 2.
- **Altri guasti miei, presi:** `LLD` con riporto 1, rete prima y poi x, apertura di stato, ingressi e fermata un periodo
  prima, pausa di un ciclo più corta, gruppo di ingressi in più, memorie fuori dal ripristino, `LLD` con `LST` in volo un ciclo
  prima, effetto in volo un ciclo più corto, X tolto dalla fermata, `<=` nella regola dell'host reattivo.

## Per arrivare a PULITO

Basta A1: quattro funzioni che usano `parole_per_voce` e una prova. M1 e M4 sono una riga di codice ciascuno con la sua
prova; M2 e M3 sono una riga di contratto più il controllo; M5 sono prove già scritte. Nessun rilievo tocca l'idea della v4.
