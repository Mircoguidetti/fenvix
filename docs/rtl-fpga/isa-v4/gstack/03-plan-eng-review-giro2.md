# plan-eng-review sul contratto ISA v4, giro 2 (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 2 ALTI, 1 MEDIO, 4 BASSI, tutti provati.
Tutti i 28 rilievi del giro 1 sono corretti nel testo e, dove serve, nel modello. I due alti nuovi sono dello stesso tipo
di quelli del giro 1: il modello segue una regola giusta che il testo non scrive. Si correggono con una frase ciascuno.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `bfd6c723d71d…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit
  `7d00f185`, ramo `claude/agenti`. Il testo non è ricopiato qui: vale quel file a quel commit. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0, gstack 1.113.1.0, commit `db6adbd`, copia in `/home/claude/garrytan/gstack`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copie sotto `/tmp/rev2-plan`):**
  - `prove_v4.py` rifatto: 10 prove ok in 44,7 s, uscita identica a `risultati/prove.txt`; conti Python, awk e
    `risultati/conti.txt` identici;
  - programmi con semi nuovi (20000-20299, più 60 semi con F = 3 e toro 4 × 2): 719 programmi, 0 errori;
  - 17 dei 58 guasti rifatti, scelti fra quelli legati ai rilievi del giro 1: 17 presi;
  - la regola dei derivati (§6.3) con il **vero** `anticipa.py` e l'interprete della fase 1: 1.280 circuiti, 5.120
    depositi di un registro e di una parola di memoria, 0 sbagliati; senza rifare i derivati, 338 circuiti sbagliati;
  - il credito di §5.4 letto alla lettera (contando anche i lotti della corsa prima): 200 programmi, 0 errori;
  - righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e somme di §10 (12,5 g e 6 g): tornano.
- **NON verificato:**
  - gli altri 41 guasti e i 71 controlli tolti uno alla volta: ho letto `risultati/guasti.txt`, non l'ho rifatto (circa
    4 minuti su 4 core, e la macchina era condivisa);
  - le due fonti esterne (Manticore, Lotus): la rete di questa sessione rifiuta i due siti (403);
  - circuito, sintesi, chip veri e giorni di §10: come dice il contratto.
- I programmi delle mie prove stanno solo in `/tmp`; per ognuna scrivo cosa ho cambiato, così si rifà.
- Non ho letto `03b-revisore-esterno-giro2.md`, comparso mentre lavoravo.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| Preamble (`gstack-skill-start`), telemetria, brain, learnings | non eseguiti: scrivono fuori dal rapporto. Fatto a mano: storia git dei percorsi (2 commit, nessun ritorno indietro) |
| `gstack-plan-reality rows`, `gstack-tasks prior` | girati con lo stato in `/tmp`: nessun compito precedente |
| Aside e ricerca web | non fatti: nessun rilievo dipende da una fonte esterna |
| Design doc, offerta di `/office-hours` | nessuna ricerca fatta; scelta la raccomandazione: si salta |
| Scope Challenge, sezioni 1-4 | fatte, sotto |
| Outside Voice | **non fatta qui**: il mandato vieta altri agenti, la fa un'altra persona |
| Domande | non potevo chiedere: ogni rimedio è la mia raccomandazione, non una decisione presa |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, banco Verilator, porta N1, `anticipa.py`, `impacchetta.py`: riusati. Giusto.
- **Complessità:** 1 contratto, 1 tabella, 5 file di prova, nessuna classe nuova rispetto al giro 1. Ambito accettato com'è.
- **Due forme:** nessun modulo nuovo dal giro 1; il confronto è in §12.
- **Distribuzione:** nessun prodotto da pubblicare. **TODOS.md:** non c'è.

REALITY: premise-table finding "Non può bloccarsi, se valgono le regole di §5.1" è falso in un caso provato (N2), unverified=2 docs/rtl-fpga/isa-v4/ISA-v4.md:211
REALITY: already-done pass due soli commit toccano questi file, nessun lavoro doppio docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata: core v2 intatto, v4 in parallelo docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers finding il costo di un Vcycle alla volta non conta i viaggi con l'host (N5) docs/rtl-fpga/isa-v4/ISA-v4.md:295
REALITY: deferred-asks pass i punti che il piano lasciava alla v4 hanno una risposta docs/rtl-fpga/isa-v4/ISA-v4.md:332
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Stato dei rilievi del giro 1

"Guasto" = guasto rifatto da me oggi e preso.

| Rilievo (01 = gstack, 01b = esterno) | Testo | Modello | Stato |
| --- | --- | --- | --- |
| 01 A1, 01b A2: uscite perse fra due corse | §5.6 | attesa, guasto "l'host non aspetta le uscite" | corretto |
| 01 A2, 01b A3: lotti a FPGA ferma, partenze sfalsate | §5.2, §5.6 | `sfalsa`, `passa`; 2 guasti | corretto |
| 01 A3: coda di arrivo comune | §5.1, §5.4 | code `lotto` e `coppia`, `UnaCoda` (23 bloccati su 86) | corretto; la frase nuova apre N2 |
| 01 A4, 01b A4: letture anticipate nel deposito | §6.3, §8 `derivati` | `deposita`, guasto; più la mia prova col vero `anticipa.py` | corretto |
| 01 M1, 01b A1: stadio della `LUT` | §2.2 | guasto "LUT nominata come nello stadio 0" | corretto |
| 01 M2, 01b B3: costante in zona doppia | §2.5 | controllo in `_leggi`, prova in `prova_regole` | corretto |
| 01 M3, 01b M2: raccolte a metà | §5.1 | 2 guasti | corretto per chi manda; per chi riceve vedi N1 |
| 01 M4, 01b B2: host reattivo | §5.5 | 96 programmi reggono, 24 no e si bloccano tutti; guasto | corretto |
| 01 M5: condizioni della fermata in una FPGA | §5.1 | controllo "una casella sola" | corretto |
| 01 B1, 01b B1: almeno 28 `XRCV` | §9 | `conti_v4.py`: 27,8 | corretto |
| 01 B2, 01b M6: ripristino, j e uscite | §6.4 | `ripristina`; 2 guasti | corretto |
| 01 B3: dati dell'avvio | §2.6 | — | corretto |
| 01 B4, 01b M4: due posti per la fermata | §5.2 | 2 guasti | corretto |
| 01 B5: credito dell'host | §5.4 | controllo in `spedisci`; guasto | corretto |
| 01b M1: l'host svuota sempre le uscite | §5.5 | `HostSordo`: 118 bloccati su 118 | corretto |
| 01b M3: riporto di un posto di stato | §2.5 | controllo in `leggi` | corretto |
| 01b M5: registri impacchettati | §6.3, §8 `pacchi` | `_scrivi`, `leggi_registro`; guasto | corretto |
| 01b B4: larghezze dei numeri | §5.1: 32 e 16 bit | non modellate (interi senza limite) | corretto |

## Rilievi nuovi

### ALTI

**N1. All'avvio di una corsa il testo non azzera i lotti già arrivati: il Vcycle rifatto usa i valori di quello buttato.**
`[CRITICAL] (confidenza 9/10)` `ISA-v4.md:162`, `:183-186`
> "Si azzerano all'avvio di una corsa, perché il Vcycle buttato può averne lasciata una a metà."
> "Se a quel ciclo del periodo j il lotto che serve al Vcycle j non è arrivato per intero, la FPGA va in pausa."

L'azzeramento è scritto solo per le raccolte di chi **manda**. Ma il Vcycle buttato j può aver già consegnato, nella
corsa prima, il suo lotto di stato, la sua fermata e il suo ingresso (che con V = 2 può essere un valore qualunque, §5.5).
Nella corsa nuova j si rifà con altri ingressi. Per chi applica la frase alla lettera quei lotti "sono arrivati":
la FPGA non aspetta quelli nuovi. §5.6 butta i lotti vecchi che arrivano dopo, non quelli già entrati. Il modello
non sbaglia perché rifà il conto a ogni avvio (`modello_v4.py:284`, `self.fatto = {i: (self.j0 - 1) ...}`, e
`self.fermate = [None, None]`), e il testo non lo dice.
- **Prova:** tolti dal modello i due controlli su sé stesso (numero in ordine, fermata sopra una non usata) restano 0
  programmi rotti su 200. Poi, lasciando il conto degli arrivi da una corsa all'altra:

  | Conto tenuto | V = 1 | V = 2 |
  | --- | --- | --- |
  | lotti di stato | 0 su 100 | **17 su 100** (16 con valori sbagliati e nessun errore, 1 bloccato) |
  | lotti di ingresso | **6 su 100** | **58 su 100**, tutti valori sbagliati senza errore |
  | fermata (programma a mano: ingresso → fermata nello stadio 0, VCPL 40, ritardi 1-200) | — | **12 su 200** finiscono al Vcycle sbagliato |
- **Controesempio:** seme 0, V = 2, corsa 1: uscite a flusso diverse dall'RTL, nessun errore del modello.
- **Da dire a favore del testo:** r. 186 ("si aspettano solo gli ingressi") fa capire che gli ingressi del primo periodo si
  aspettano di nuovo. Per lo stato (serve al secondo periodo) e per la fermata non c'è niente.
- **Raccomandazione:** in §5.2: "All'avvio di una corsa ogni FPGA dimentica anche i lotti già arrivati, di ogni tipo, e
  svuota i due posti della fermata: conta solo quello che arriva con il numero della corsa nuova". Più un guasto.

**N2. La regola delle code permette una coda che blocca la macchina per sempre.**
`[CRITICAL] (confidenza 8/10)` `ISA-v4.md:170-172`, `:211`
> "Un lotto che aspetta l'apertura (§5.2) può fermare solo lotti dello **stesso mittente** … Quindi una coda per ogni
> mittente, o una per ogni lotto."

Così una FPGA A può avere una coda di uscita sola per tutte le destinazioni: un lotto A → B che aspetta può fermare
A → host. Alla fermata il lotto di stato del Vcycle buttato (stadio 0, periodo j) sta davanti alle uscite di j − 1
(ultimo stadio, stesso periodo). B è ferma e per §5.2 non fa entrare niente; l'host per §5.6 non avvia la corsa dopo
senza quelle uscite. Nessuno si muove più. La dimostrazione di §5.4 non vede il caso, perché guarda solo le FPGA in corsa.
- **Prova:** `coda_di` = mittente, invece di (mittente, destinatario), su 86 programmi con F > 1: **3 programmi su 86**
  non finiscono mai (4 corse su 172), tutti a motore fermo con le uscite in coda dopo 200.000 cicli. Con la coda per
  (mittente, destinatario), quella del modello: 0 su 86.
- **Controesempio:** seme 8, V = 2, 2 FPGA, VCPL 43, Q = 2, tutte e due ferme a j = 8. Nella coda della FPGA 0, in ordine:
  `stato` 8 verso la FPGA 1, poi due `uscita` 7 verso l'host. Bloccato sia a ingressi fermi sia a flusso.
- **Da dire a favore del testo:** parla di "coda di arrivo", e chi legge così fa una coda per coppia. Ma la frase
  sul lotto che aspetta permette l'altra, e un solo motore di scrittura PCIe per FPGA la rende naturale.
- **Raccomandazione:** "può fermare solo lotti con lo stesso mittente **e lo stesso destinatario**; quindi una coda per
  ogni coppia, o una per ogni lotto". Più il caso in `prova_code`.

### MEDI

**N3. Il modello rifiuta mappe dei nomi che il compilatore di oggi scrive davvero.** `[INFORMATIONAL] (confidenza 9/10)`
`ISA-v4.md:271`, `modello_v4.py:138`
> "Come in v2, con questi cambi nel JSON" … `esige(tuple(p) not in self.posti_stato | self.posti_uscita, ... già di un altro nome')`

Il testo non vieta che due nomi stiano nello stesso posto, il modello sì. Il compilatore della fase 2 lo fa in due casi:
due uscite con lo stesso valore, e una copia parziale di un registro largo, completata con i posti del padrone
(`compila.py:166`, `compila_fpga.py:141`).
- **Prova:** circuito con `out a %2` e `out b %2`, compilato con il vero `compila.py` (k = 1): `a` e `b` hanno tutti e due
  il posto [0, 0, 2]. Il modello v2 lo accetta; il modello v4 dice "b: posto [0, 0, 2] già di un altro nome". Una copia
  [[0,1,1800],[0,0,601]] di un registro con padrone [[0,0,600],[0,0,601]]: rifiutata allo stesso modo.
- L'errore si vede subito, per questo è MEDIO.
- **Raccomandazione:** scrivere in §8 cosa è permesso. Due uscite nello stesso posto e una copia completata con il padrone
  si possono accettare: hanno lo stesso valore. In alternativa si vietano nel testo, e il compilatore cambia.

### BASSI

- **N4.** `ISA-v4.md:92`, `:110` Le uscite sono "posti di architettura" (§2.4) e un valore passa al Vcycle dopo "da un posto di
  architettura" (§2.5): quindi leggere O(k − 1) nel Vcycle k è permesso. Il modello lo rifiuta. **Prova:** contatore nel
  posto di un'uscita, V = 1: "legge r600, non scritto in questo Vcycle". **Raccomandazione:** "da un posto di stato";
  le uscite no.
- **N5.** `ISA-v4.md:295` "Un Vcycle alla volta con V = 2: da 1,41 a 1,70 volte il tempo della v2" è 2T / (T + t_x): non conta
  l'ingresso che deve arrivare né l'uscita che l'host deve ricevere (§5.6). **Prova** sul modello, corse da N = 1, ingresso
  letto al ciclo 0, uscita a metà dell'ultimo stadio, viaggio con l'host lungo t_x (ipotesi mia): da **1,70 a 1,85**; con
  V = 1, 1,00. **Raccomandazione:** scrivere "almeno". Il consiglio (reattivo o V = 1) resta giusto.
- **N6.** `ISA-v4.md:276-281` I due elenchi nuovi del JSON non bastano a scrivere un file. `cassette` è "l'elenco dei posti"
  ma il modello vuole anche il numero della parola (`modello_v4.py`, `for i, f, c, posto in x['cassette']`), che serve per
  un registro oltre 16 bit. `derivati` ha tre campi nel testo e cinque nel modello (anche `nodi` e `tabella`, con
  istruzioni ISA invece di FNX-IR). **Raccomandazione:** scrivere i campi di una voce, e dire che il modello usa una forma sua.
- **N7.** `ISA-v4.md:77` "Gli effetti dello stadio 0 possono arrivare nel periodo dopo", senza un limite. Se L > VCPL arrivano
  due o più periodi dopo e il credito non basta più. **Prova:** V = 2, VCPL 3, L 10, Q 1, un'uscita: programma accettato, poi
  "più di Q in viaggio (§5.4)". Con i chip veri (VCPL 4.450, L 14) non succede. Smentisce anche r. 21 ("nessun
  programma accettato li ha fatti scattare"). **Raccomandazione:** "L ≤ VCPL", con il controllo.

## Sezioni 1-4

1. **Architettura: 2 rilievi** (N1, N2). Il resto dell'impianto regge: nessun controesempio al modello.
2. **Qualità del testo e del modello: 4 rilievi** (N3, N4, N6, N7). Bandiera rossa rimasta: decisioni che stanno solo
   nel modello (azzeramento degli arrivi, coda per coppia, un nome per posto).
3. **Prove: nessun rilievo in più**, 4 buchi sotto.
4. **Prestazioni: 1 rilievo** (N5).

Disposizione di tutti: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                        COPERTURA
avvio ── insieme e sfalsato                  [★★★] prova_caso, prova_rete
      ├─ raccolte azzerate (chi manda)       [★★★] prova_fra_corse, guasti
      └─ arrivi azzerati (chi riceve)        [★★]  prova_caso lo vede; nessun guasto, testo muto [GAP] N1
code ── per lotto, per coppia, unica         [★★★] prova_code
     └─ per mittente, verso tutti            [GAP] N2
fermata ── maschera, N, ingresso in ritardo  [★★★] prova_caso, prova_fra_corse
host ── reattivo, sordo, flusso, fermi       [★★★] prova_host_bloccato, prova_code
stato ── deposito, pezzi, derivati, foto     [★★★] prova_caso, prova_larghezze
mappa ── due nomi nello stesso posto         [GAP] N3
stadio 0 ── L > VCPL                         [GAP] N7
```
Coperti 6 percorsi su 10. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Vcycle rifatto | usa stato, fermata o ingresso di quello buttato (N1) | sì nel modello, non per chi segue il testo | no: **buco critico** nel contratto |
| Fine corsa | uscite ferme dietro un lotto buttato (N2) | no | sì, l'host aspetta per sempre |
| Caricamento | mappa vera rifiutata (N3) | no | sì, errore chiaro |

## Prove da aggiungere

- Guasto "arrivi e fermate non dimenticati all'avvio". Value: protects=valori del Vcycle rifatto; fails_when=una FPGA tiene il conto della corsa prima; why_new=nessuno dei 58 guasti lo tocca; seam=none; no_claim=DMA vero
- `prova_code` con una coda per mittente, che deve bloccarsi. Value: protects=§5.1; fails_when=la coda è condivisa fra destinatari; why_new=si provano solo lotto, coppia e coda unica; seam=none; no_claim=trasporto vero
- Un programma del compilatore vero (due uscite uguali, una copia parziale) nel modello v4. Value: protects=mappa dei nomi; fails_when=il modello rifiuta un file giusto; why_new=il compilatore di prova dà un posto a ogni nome; seam=none; no_claim=chip veri

Prove da togliere: nessuna. File del Test Plan per `/qa`: **non salvato** (il mandato permette solo questo rapporto); i punti sono questi.

## Implementation Tasks

- [ ] **T1 (P1, umano ~1 h / CC ~5 min)** — testo §5.2 e un guasto — N1: azzerare gli arrivi all'avvio. Verifica: il guasto è preso
- [ ] **T2 (P1, umano ~1 h / CC ~5 min)** — testo §5.1 e `prova_code` — N2: stesso mittente e stesso destinatario. Verifica: la coda per mittente si blocca, quella per coppia no
- [ ] **T3 (P2, umano ~2 h / CC ~10 min)** — testo §8 e `_nome_posti` — N3: posti condivisi. Verifica: il file di `compila.py` passa
- [ ] **T4 (P3, umano ~1 h / CC ~5 min)** — testo §2.2, §2.5, §8, §9 — N4-N7

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

## NOT in scope

- RTL, sintesi e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.
- V > 2: esclusa dal contratto (§12.6).

## What already exists

Codifica (`fase2/motore/isa.py`), modello v2 della fase 3, porta N1 (`fnx_macchina.sv`), `anticipa.py` e `impacchetta.py`:
tutto riusato o citato dalla v4.

## Decision ledger

N1-N7: State: pending; Actual answer: unanswered (non potevo chiedere). Ogni riga è la mia raccomandazione, **non approvata**.
Approval readiness: non passata, restano in attesa.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 2 premesse non verificate (Manticore, Lotus)
- Architettura 2, qualità 4, prove 0 (e 4 buchi), prestazioni 1
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 1 buco critico
- Decisioni in attesa: 7
- Outside voice: non fatta qui (altri agenti vietati dal mandato)
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- "Lo stesso ordine vale anche fra due corse: se no, un lotto vecchio coprirebbe quello nuovo" (§5.6): con il numero di corsa
  il vecchio si butterebbe comunque. Non provato, e la regola è prudente (3/10).
- Una FPGA ferma non sa se le altre lo sono, quindi non può segnalare un comando a "motore non fermo" (§6.1). Solo ragionato (4/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra persona, a parte | Independent 2nd opinion | 0 | skipped | altri agenti vietati dal mandato |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN (non salvato nel registro gstack) | 7 issues, 1 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: la voce esterna è affidata ad altri.
- **VERDICT:** NOT CLEARED: 2 rilievi alti aperti; eng review required dopo le correzioni.

**UNRESOLVED DECISIONS:**
- N1: azzerare gli arrivi e i posti della fermata all'avvio
- N2: code per mittente e destinatario
- N3: posti condivisi nella mappa dei nomi, permessi o vietati
- N4: le uscite non sono posti da cui passa un valore
- N5: "almeno" sul costo di un Vcycle alla volta
- N6: campi di `cassette` e `derivati`
- N7: L ≤ VCPL
