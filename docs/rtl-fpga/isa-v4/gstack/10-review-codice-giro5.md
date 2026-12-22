# Revisione del codice dell'ISA v4, giro 5: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI. Nessuna correzione applicata.

In breve:
- **I rilievi del giro 4 sono corretti**, tutti e tre i rapporti. Le correzioni non hanno rotto niente.
- **Un buco vero nel modello (M1):** se un programma scrive due volte lo stesso registro di stato nello stesso Vcycle, il risultato
  cambia secondo come l'host divide le corse, e il modello non dà errore.
- **Il programma dei guasti può dire "PRESO" quando non è vero (M2):** conta come presa anche una prova che non finisce in 60 s. Nell'uscita
  salvata non è successo: i 105 su 105 restano buoni.
- I numeri del testo tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutto quello che sotto ha un risultato, con comandi eseguiti su una copia uguale ai file del repo (`cmp`).
- **NON verificato:** le fonti esterne (arXiv 2301.09413, Lotus), i giorni di §10, RTL e chip veri. `guasti_v4.py` non l'ho rifatto per intero
  (chiesto dal mandato): dell'uscita salvata ho controllato nomi, ordine e numeri contro il codice.
- Non ho aperto i rapporti `09` e `09b` di questo giro (ne ho visto solo i nomi).
- Le `LUT` non sono nella prova a caso di M1: il loro limite è già dichiarato nel contratto (§2.2).

## Rilievi MEDI

### M1. Due scritture dello stesso posto di stato nello stesso Vcycle: il risultato dipende dalle corse, senza errore
`modello_v4.py` r. 236 (`self.scritti.add(base)`) e r. 507-508; contratto §2.4, "Quando si legge".

Il contratto dice: "Il Vcycle k legge S(k) solo dopo che il Vcycle k − 1 l'ha scritto ... Se no il risultato dipende da come l'host divide le
corse. **Il modello lo controlla.**" Il modello guarda solo **chi** ha scritto, non se ha finito. Con V = 2, se k − 1 scrive il registro
due volte e k lo legge in mezzo, k vede il valore provvisorio.

**Prova** (V = 2, VCPL 20, L 3, un core). Il Vcycle k − 1 scrive q = 100 al ciclo 2 e q = n al ciclo 13; il Vcycle k legge q al ciclo 7 e lo mette in `visto`.
Stesso programma, 4 Vcycle, nessun errore:

| Corse | q | n | `visto` |
| --- | --- | --- | --- |
| una da 4 | 4 | 4 | **100** |
| due da 2 | 4 | 4 | **100** |
| quattro da 1 | 4 | 4 | **3** |

Uguale con q in un posto singolo (r600) e in uno doppio (r10). Il valore giusto è 3.

**Come l'ho trovato:** programmi a caso scritti istruzione per istruzione, senza il compilatore di prova. Se il modello li accetta, il risultato non deve
dipendere da ritardi, pause, clock fermo, divisione in corse, veleno e fotografia. I primi due casi diversi (semi 10742 e 10767) sono tutti e due questo.

**Ho provato a smentirlo:** il compilatore di prova scrive ogni posto una volta sola, e il testo di §2.4 non vieta la seconda scrittura. Quindi nasce solo da
un errore del compilatore nuovo: per questo è MEDIO e non ALTO, come il rilievo M2 del giro 4. Per la memoria il contratto è già giusto ("dopo **tutte** le `LST`").

**Correzione:**
- §2.4: "Un posto di stato si scrive una volta sola per Vcycle";
- `_statico`, prima di `self.scritti.add(base)`: `esige(base not in self.scritti, f'{dove}: secondo scrittore del posto {base} (§2.4)')`;
- il caso della tabella fra le prove, e un guasto che toglie il controllo.

Provata su una copia: `prove_v4.py` intero dà la stessa uscita di oggi, il caso è rifiutato, e 3.302 programmi a caso nuovi (38.342 istruzioni, 1.597 con
scambio di stato fra FPGA) danno **0** differenze.

### M2. `guasti_v4.py` conta come "PRESO" una prova che non finisce in 60 secondi
`guasti_v4.py` r. 15 (`TEMPO = 60`), r. 177 e r. 181 (`except Exception`).

Il commento dice "le prove sane finiscono in molto meno". Non è più così: la stessa corsa (120 circuiti) senza nessun guasto dura **38 s** con la macchina
condivisa. Un guasto che nessuna prova vede deve arrivare in fondo: se supera i 60 s esce "PRESO", e il programma finisce con successo.

**Prova:** due guasti miei, con la funzione `prova` del repo e 2 processi:

| Guasto | Con `TEMPO` = 60 | Con `TEMPO` = 600 |
| --- | --- | --- |
| §5.4: la fine del lotto è quella dell'ultima voce, non della più tarda | PRESO `[prova_caso: TimeoutError non finisce in 60 s]` | **NON PRESO** |
| §6.3: il deposito scrive nelle copie solo la parola bassa | PRESO `[prova_caso: TimeoutError non finisce in 60 s]` | **NON PRESO** |

**Ho provato a smentirlo:** in `risultati/guasti.txt` le righe con `TimeoutError` sono 0. Il risultato salvato vale; il rischio è per le prossime corse.

**Correzione:** tenere `TimeoutError` separato da "PRESO" (riga "NON FINISCE", uscita 1) e alzare `TEMPO` a 300. Una macchina bloccata la vede già il modello
con il suo errore.

## Rilievi BASSI

### B1. Undici regole si possono togliere o indebolire senza che una prova se ne accorga
Guasti miei, provati con la stessa macchina di `guasti_v4.py`. Per ognuno ho una prova a mano che passa sul sano e fallisce sul guasto. I primi quattro sono su regole
nuove di questo giro.

| Regola | Guasto non preso | Prova che lo prende |
| --- | --- | --- |
| §2.4 | copia larga: si controlla solo la parola 0 | q da 20 bit, padrone r600-601, copia r602-603; `SET` di 600, 601, 602: "non scritti insieme" |
| §5.5 | ingressi fermi: si guarda solo il primo lotto | due lotti di ingresso, diverse solo le copie del secondo |
| §8 | uscita con solo una parte delle parole nei lotti | uscita da 20 bit, solo la parola 0 in un lotto |
| §8 | indirizzo di un derivato preso da un pezzo: rifiutato | d = m[p], con p pezzo di q (bit 2, largo 2): deve essere accettato |
| v2 §1 | tabella delle funzioni: quella del primo core per tutti | due core con tabelle 0 e 0xFFFF. `genera_v4.py` r. 419 dà a tutti la stessa |
| §2.4 | V = 2: `LLD` dopo la `LST` dello stesso Vcycle ammessa | `LST` al ciclo 1, `LLD` con u = 1 al ciclo 9 |
| §2.5 | un'uscita riletta nel Vcycle dopo | uscita in r600 scritta al ciclo 9, letta al ciclo 1, V = 1 |
| §5.4 | la fine del lotto è quella dell'ultima voce (M2) | caselle ai cicli 17 (u = 1) e 5, in quest'ordine, scadenza 12 |
| §6.3 | deposito largo: nelle copie solo la parola bassa (M2) | deposito di 0xA1234 in un registro con una copia |
| v2 §6 | bit accesi oltre la larghezza, nella parola 1 di un'uscita a flusso | uscita da 20 bit, parola 1 = 0x10 |
| §8 | 16 condizioni rifiutate (limite a 15) | programma con 16 condizioni: deve essere accettato |

**Correzione:** aggiungere queste prove a `prova_regole_fini` e i guasti a `guasti_v4.py`.

### B2. Ingressi fermi dopo un ripristino: il motore riparte con 0, senza errore
`modello_v4.py` r. 644 e r. 805; contratto §6.4 e §5.5. La fotografia non ha gli ingressi fermi, e §6.4 non lo dice: elenca solo la memoria del banco e il gruppo
già calcolato. Il controllo nuovo di §5.5 guarda se le due copie sono uguali: in una macchina appena ripristinata lo sono, valgono 0.

**Prova** (V = 1, q = q + i, i fermo a 7): dopo 3 Vcycle q = 21. Chi continua arriva a **42**; chi ripristina la fotografia in una macchina nuova e fa altri 3 Vcycle
resta a **21**, senza errore.

**Perché BASSO:** §5.5 dice già che l'host scrive gli ingressi prima della corsa.

**Correzione:** in §6.4 "nemmeno gli ingressi fermi: dopo un ripristino si riscrivono"; nel modello un segno che `ripristina` toglie e `scrivi_ingressi_fermi`
rimette, controllato in `corsa`. Provata su una copia: il caso è rifiutato, `prove_v4.py` dà la stessa uscita.

### B3. Un valore può passare da un Vcycle all'altro in una parola di memoria senza nome, e la fotografia lo perde
`modello_v4.py` r. 518-532; contratto §2.5 ("passa solo da un posto di stato, **dalla memoria** o dalla cassetta") e §6.4 (la fotografia ha solo le memorie RTL).

**Prova:** un contatore tenuto nella parola 10, che non sta in nessuna `memorie`, copiato nel registro q. Dopo 3 Vcycle q = 3. Chi continua arriva a **6**; chi ripristina
arriva a **3**, senza errore. Uguale con V = 1 e V = 2. `avvelena` non tocca quelle parole, quindi le prove non lo vedono.

**Perché BASSO:** il compilatore di oggi usa `LLD` e `LST` solo per le memorie RTL (`legalizza.py`).

**Correzione:** in §2.5 "dalla memoria **RTL**", e nel modello `LLD` e `LST` solo dentro una memoria con un nome. Provata sui programmi del compilatore di prova (150
circuiti e i 60 di `prova_rete`): nessuno rifiutato. Alcune prove a mano di `prova_regole` usano parole senza nome: vanno date loro le `memorie`.

**Note, non contate:**
- `ISA-v4.md` finisce ancora con il titolo "§14 Revisione" e nessun testo: va riempita con giri e voti prima di chiudere.
- `LEGGIMI.md` dice "circa 50 s"; oggi `prove_v4.py` ne impiega 59 da solo.
- Due `pacchi` possono coprire lo stesso bit: depositando 0 in uno e 3 nell'altro, il primo si rilegge 2. Il contratto non lo vieta e `impacchetta.py` non lo fa.

## Rilievi del giro 4, uno per uno

"Rifatto" = controesempio del rapporto rieseguito oggi sul modello corretto.

| Rilievo | Stato | Prova |
| --- | --- | --- |
| `08` M1, pausa per credito | corretto | prova sul toro 4 × 3 in `prova_pausa_minima`; guasto in elenco, preso |
| `08` M2, derivati fuori ordine | corretto | rifatto: "legge d1, che non c'è o viene dopo" |
| `08` M2, ingressi fermi mai scritti | corretto | rifatto: "ingressi fermi non scritti nelle due copie". Un caso vicino resta: B2 |
| `08` B1, diciassette regole senza prova | corretto | tutte hanno prova e guasto, compresa la `LST` in ritardo |
| `08` B2, R = 1536 | corretto | rifatto: accettato. R = 1535 con la zona doppia: rifiutato, ed è scritto in §1 |
| `08` B3, documenti sbagliati | corretto | rifatti tutti e cinque (64 × 64, scadenza 2.5, maschera senza fermata, senza `nodi`, `["n", 3]`): rifiutati con `ErroreV4` |
| `07` R1, host reattivo a clock fermo | corretto | rifatto: `XSEND` a 15 e 17 finisce, a 18 e 19 rifiutato; forzato a 18 si blocca a clock fermo e finisce con la pausa |
| `07` R2, versione del compilatore | corretto | `compila.py` r. 173 scrive `'isa': 1`, come dice il testo |
| `07` R3, tre regole senza prova | corretto | i tre guasti sono in elenco, presi |
| `07` R4, copia mai scritta | corretto | rifatto con V = 1 e V = 2: "copia e padrone non scritti insieme" |
| `07b` 1 (ALTO), il banco vede il Vcycle buttato | corretto | `prova_banco` (321 programmi). In più, 364 programmi miei con semi nuovi, letture anticipate, pause a caso, clock fermo e ritardi fino a 400: 156 fermate, **0** Vcycle buttati visti, 0 blocchi, tutto uguale all'RTL |
| `07b` 2, quale condizione ha fermato | corretto | rifatto: `m.parola` vale 1, 2 e 0 nei tre casi, con V = 1 e V = 2 |
| `07b` 3, casella ripetuta in un lotto | corretto | scritto in §5.1 |
| `07b` 4, uscite e ingressi in nessun lotto | corretto | doppie e incomplete rifiutate; gli ingressi senza voci in `senza_voci` |
| `07b` 5, `posti` | corretto | §8: "lista di [core, posto]", con l'esempio |

**Errori nuovi portati dalle correzioni:** nessuno nel modello. M1 c'era già. M2 c'era già come forma, e pesa di più ora che le prove sono più lunghe.

## Le domande del compito

**Il modello fa rispettare ogni regola?** Sì per i programmi che il compilatore di prova produce: 218 programmi con semi nuovi (5.146 Vcycle, 44 a clock fermo) uguali all'RTL.
Per i programmi sbagliati restano M1, B2, B3 e la `LUT`, già dichiarata.

**Le prove prendono i guasti che contano?** Quasi tutti. Ho scritto **57 guasti nuovi: 40 presi, 17 no.** Dei 17:
- 12 toccano le undici regole di B1 (l'uscita riletta l'ho rotta in due modi);
- 5 non cambiano il risultato: credito dell'host che torna subito, S(0) scritto anche nella copia 1 della cassetta, numero di corsa contato dalla FPGA, limite a N che c'è già,
  letture di memoria dello stadio 1 non segnate.

Le prove nuove fanno il loro lavoro. `prova_banco` ha preso i quattro guasti miei sulla regola "quando un'uscita è buona" (parola non ancora arrivata, parola di k invece di k − 1, secondo Vcycle
trattato come primo, host che non aspetta la parola) e i due sulla regola dell'host reattivo.

**I numeri del testo tornano?** Sì. `prove.txt` rifatto: identico (59 s). `conti.txt` rifatto in Python e in awk: identico. 856 (398 + 458), 457, 19.075, 242, 172, 321, 142, 147, 17 su 86,
116 su 116, 96, 22 e 20: uguali alle uscite. 105 guasti: 105 righe "PRESO", stessi nomi e stesso ordine del codice; 96 controlli nel modello, 89 visti e 7 no. Da 7 a 38 operazioni e fino a 94: ricontate.
Le righe citate di `compila.py` e `PIANO-v4.md` sono giuste.

## Skill e passaggi

Skill gstack `review` 1.0.0, full review con `--all-specialists`. Bersaglio: `e90062c9` contro il commit prima, più i file interi. Copia e programmi in `/tmp/rev5-codice` (i miei
in `mio/`: spariscono con la macchina, per questo i casi sono descritti sopra).

| Passo | Come è andato |
| --- | --- |
| Script `bin/` | su un clone in `/tmp`, con lo stato in `/tmp`: `gstack-gate-diff` (0 elencati), `gstack-review-precision select` (10 specialisti), `gstack-banned-terms` (nessuna lista), `gstack-state-matrix detect` (`false`) |
| Avvio, telemetria, registro, `learnings`, `git fetch` | non eseguiti, per ordine |
| Specialisti e casi limite | fatti da me uno dopo l'altro: **non sono agenti indipendenti** |
| Revisore esterno | gira a parte; Codex non usato: copertura mancante qui |
| Commenti dei bot, coda versioni, ricerca web, piano legato al ramo | non fatti o non applicabili: nessuna PR, nessun rilievo dipende da una fonte esterna |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte nel repo, per ordine; provate solo in copia. Le raccomandazioni sono "decise da Claude, da rivedere" |

`Pre-Landing Review: 5 issues (0 critical, 5 informational)`. **Scope Check: CLEAN.** I cambi sono le correzioni del giro 4. **Gate edits:** none; il guasto
"regola dell'host reattivo troppo larga" è stato stretto (da + 10 a + 1), non allentato.

| Specialista | Esito |
| --- | --- |
| testing | M2, B1 |
| api-contract (contratto contro modello) | M1, B3 |
| cross-cutting | M1 (stadi e divisione in corse insieme) |
| data-migration (fotografia e ripristino) | B2, B3 |
| maintainability | commento superato in `guasti_v4.py` r. 177 (dentro M2) |
| simplification | niente da togliere |
| security | nessun rilievo: niente rete né dati esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo sul modello; la durata delle prove è in M2 |
| state-machines, design | non applicabili: nessuna macchina di approvazioni, nessuna interfaccia |
| casi limite | B2, B3 |

## Per chiudere

Il giro è pulito. M1 è una riga nel contratto e una nel modello, M2 poche righe in `guasti_v4.py`, B2 e B3 una frase nel contratto e un controllo ciascuno, B1 prove in più. M1, B2 e B3 aggiungono
controlli: nessuno cambia il risultato dei programmi del compilatore di prova.
