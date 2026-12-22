# plan-eng-review sul contratto ISA v4, giro 6 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI, tutti provati. I rilievi del giro 5 (rapporti 09, 09b, 10) sono tutti
corretti, compreso l'ALTO. Una correzione però è più larga del dovuto (M1): la regola nuova "una volta sola" vale anche per le uscite, e
il modello adesso rifiuta 1.201 programmi giusti su 1.350 del compilatore vero.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `818bd5501b9b…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit `1040f1ed`, ramo
  `claude/agenti`. Il testo non è ricopiato qui. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copia sotto `/tmp/rev6-plan`; i programmi sono in `mio/`, fuori dal repo: i casi sono descritti qui):**
  - `prove_v4.py` intero: 17 prove ok, uscita identica a `risultati/prove.txt`; conti Python identici a `conti.txt`. I numeri della sezione
    "Verificato" del contratto tornano con le uscite salvate (125 guasti, 161 usi sbagliati, 99 controlli: 90 + 2 + 7);
  - compilatore vero (`compila_v2.py`, F = 1, k = 1, 2, 4, costanti a 0 messe in `init`) nel modello v4 con V = 1: 1.350 programmi (M1);
  - semi nuovi (970000-970059, fino a 8 FPGA e toro 5 × 3): 300 programmi, 5.817 Vcycle, 0 errori;
  - programmi a caso istruzione per istruzione, senza compilatore: 1.224, il risultato non dipende da ritardi, pause, divisione in corse, veleno,
    fotografia: 0 differenze;
  - un banco con stato che non si può rifare, code, clock fermo, depositi e ripristini: 210 programmi, 1.260 corse, 158 fermate prima di N, 0 errori;
  - 8 guasti miei sulle regole nuove: 6 presi, 2 no (B4);
  - righe citate di `PIANO-v4.md` (302, 406, 409, 585, 759) e di `compila.py` (149-155, 173).
- **Da sapere:** quattro di questi programmi (compilatore vero, semi nuovi, istruzione per istruzione, banco) li hanno scritti i revisori del giro 5. Li ho
  riusati sul modello corretto (semi nuovi, tranne nel banco e in un terzo di quelli del compilatore vero): non sono una seconda scrittura indipendente. I casi di M1, B1, B2, B3 e B4 li ho scritti io (B1 e B3
  partono dai casi minimi di `09`).
- **NON verificato:**
  - `guasti_v4.py` intero: non rifatto (chiesto dal mandato), ho letto l'uscita salvata e controllato i 20 guasti nuovi;
  - M1 su un chip vero: nel repo non c'è un programma già compilato e KaHyPar qui manca, quindi la divisione fra i core è a caso. Sono circuiti piccoli;
  - il compilatore vero con ingressi o con F > 1; RTL, sintesi, giorni di §10; le due fonti esterne (Manticore, Lotus), non aperte.
- Non ho aperto il rapporto `11b` di questo giro (ne ho visto solo il nome).

## Rilievi

### MEDIO

**M1. La regola "una volta sola" vale anche per le uscite: rifiuta quasi tutti i programmi giusti del compilatore di oggi.**
`[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:105-106`, `modello_v4.py:239` (errore nuovo, portato dalla correzione di `10` M1)
> r. 105: "Un posto **di architettura** si scrive **una volta sola** per Vcycle: con due scritture, il Vcycle dopo potrebbe leggere il valore provvisorio."

Il rapporto `10` chiedeva la regola solo per i posti di **stato**. Il testo e il modello l'hanno estesa alle uscite. Per le uscite il motivo scritto non
vale: §2.5 (r. 126) dice già che un'uscita "nel programma non si rilegge nel Vcycle dopo". E il compilatore vero usa il registro di un'uscita anche come
temporaneo, prima di scriverci l'uscita (`compila_v2.py`, scansione lineare: un registro libero si riusa).

- **Prova, compilatore vero** (V = 1, 3 semi × 150 circuiti × k = 1, 2, 4; 4 Vcycle l'uno contro l'interprete, veleno fra le corse):

  | Modello | Accettati | Rifiutati | Risultati giusti |
  | --- | --- | --- | --- |
  | di oggi | 149 | **1.201 su 1.350** | 149 su 149 |
  | prima del giro 5 (senza la regola) | 1.350 | 0 | 1.350 su 1.350 |
  | regola solo per lo stato | 1.350 | 0 | 1.350 su 1.350 |

  I 1.201 posti rifiutati sono **tutti** di uscite, nessuno di stato.
- **Prova minima** (un core, VCPL 20, L 3): `ADD r700 = 1 + 1` al ciclo 1, `ADD r700 = r700 + 1` al ciclo 5, uscita `o` in r700. Oggi: "scrive (0, 0, 700) due volte
  nello stesso Vcycle". Con la regola solo per lo stato: accettato, o = 3, con V = 1 e con V = 2.
- **Ho provato a smentirlo:** forse due scritture di un'uscita fanno danno in un altro modo. No: con la regola solo per lo stato, 810 programmi a caso
  istruzione per istruzione, 107 con un'uscita scritta più volte, danno **0** differenze fra ritardi, pause, divisioni in corse e fotografie.
- **Perché MEDIO e non ALTO:** l'errore si vede subito, al caricamento, e nessun risultato è sbagliato. Un compilatore nuovo può dare a ogni uscita un registro suo. È lo
  stesso voto di `03` N3 (mappe del compilatore vero rifiutate). Pesa però sulla strada consigliata in §9 (cominciare da V = 1, che "chiede meno al compilatore"),
  e il testo non avverte, come invece fa per gli zeri di `init`.
- **Correzione:** r. 105: "Un posto di **stato** si scrive una volta sola per Vcycle: … Il registro di un'uscita può fare prima da temporaneo nello stesso Vcycle: conta l'ultima
  scrittura." Modello r. 239: `esige(base not in self.posti_stato or base not in self.scritti, …)`. Più la prova minima, che oggi manca (nessuna prova usa un'uscita così).
  Provata in copia: `prove_v4.py` intero dà la stessa uscita di oggi.

### BASSI

**B1. "Dopo la fermata l'host butta…" non dice che vale anche quando la corsa finisce per N.** `[INFORMATIONAL] (confidenza 8/10)` `ISA-v4.md:310`
> "**Dopo la fermata** l'host butta le uscite **e le parole della fermata** con numero ≥ j"

§2.6 (r. 152) dà a "fermata" un senso preciso: la corsa finisce "quando ha chiuso N Vcycle, **o prima se scatta la fermata**". Letta così, la regola non copre il caso che
l'ha fatta nascere: in `09` M1 la prima corsa finisce per N = 5, non per la fermata. Il Vcycle in più c'è lo stesso, e la sua parola può essere già dall'host.
- **Prova** (il caso minimo di `09` M1: corsa(5), 50 cicli fermi, corsa(5); la condizione vale 1 solo per k = 5; 40 semi):

  | L'host butta le parole ≥ j | Ultima uscita vista dal banco |
  | --- | --- |
  | sempre (come il modello) | O(5), 40 su 40 |
  | solo se è scattata la fermata (alla lettera) | O(5) 27 volte, **O(6) 13 volte**, senza errore |
- **Smentita provata, in parte riuscita:** il motivo scritto ("sono del Vcycle buttato") fa capire che vale sempre, e per le sole uscite r. 290 lo dice già. Per questo
  BASSO. `prova_parola_vecchia` prende il guasto.
- **Correzione:** "**Quando la corsa finisce, per la fermata o per N,** l'host butta…".

**B2. "Si recupera solo ricaricando la FPGA" non è vero: basta che l'host ricominci a mandare.** `[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:173-174`
> "se smette, il motore lo aspetta per sempre. Un motore rimasto così si recupera solo ricaricando la FPGA."

Il motore fermo ad aspettare un ingresso è in pausa, e una pausa può durare qualsiasi tempo (§2.1).
- **Prova:** 48 programmi (24 con V = 1, 24 con V = 2), corsa da 8: l'host smette al gruppo 4 per almeno 60.900 cicli, poi riprende. 48 su 48 finiscono, con registri, memorie e uscite uguali
  all'RTL.
- **Smentita provata:** se il programma dell'host è morto e non sa più a che Vcycle era, la frase vale. Ma il testo non lo dice.
- **Correzione:** "Se smette, il motore aspetta. Riparte quando l'host manda di nuovo, anche valori qualunque, fino a `basta` o a N. Se l'host ha perso il conto dei Vcycle,
  si ricaricano tutte le FPGA."

**B3. "Fino a 1,39 volte, quasi tutto il guadagno" è il valore di una corsa corta: su una corsa lunga è 1,42, cioè tutto.** `[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:288-289`
- **Prova** (stesso programma di `09` M2, VCPL 4.450, scambio 1.878, `XSEND` della fermata al limite di §5.4; cambia solo N):

  | N | Cicli, maschera 0 | Cicli, maschera 1 | Rapporto |
  | --- | --- | --- | --- |
  | 40 | 184.330 | 255.808 | 1,388 |
  | 400 | 1.786.330 | 2.534.968 | **1,419** |

  Il limite è (4.450 + 1.878) / 4.450 = 1,42: lo stesso 1,42 del guadagno massimo di §9 (r. 391).
- **Smentita provata:** 1,39 è una misura vera, ma "fino a" la presenta come il massimo.
- **Correzione:** "può costare fino a (VCPL + scambio) / VCPL, 1,42 con i numeri di §9: **tutto** il guadagno".

**B4. Due regole nuove si possono indebolire e nessuna prova se ne accorge.** `[INFORMATIONAL] (confidenza 9/10)` `prove_v4.py:547-566`. Provate tutte le prove, `prova_caso` con 120 circuiti.

| Regola | Guasto non preso | Prova che lo prende (sano: rifiutato; guasto: accettato, provato) |
| --- | --- | --- |
| §2.5, `LST` solo in una memoria con un nome | va bene anche la memoria di un **altro core** | memoria 4-7 nel core 0, `LST` alla parola 7 nel core 1 |
| §2.4, una volta sola | non si guardano i `SEND` | V = 1, stato in r2000, due `SEND` a r2000 ai cicli 1 e 9 |

- Il modello oggi è giusto in tutti e due i casi. **Correzione:** le due righe in `prova_una_parola_sola`, i due guasti in `guasti_v4.py`.

## Verifica dei rilievi del giro 5

"Guasto" = guasto nuovo in `risultati/guasti.txt`, riga "PRESO".

| Rilievo | Testo | Modello e prove | Stato |
| --- | --- | --- | --- |
| 09b A1 (ALTO): il gruppo di k parte lo stesso | §5.5 r. 297-305 | rifatto con semi miei: 137 fermate prima di N, testo vecchio 43 bloccate, nuovo **0**; guasto | corretto |
| 09b M1: tenere tutti i gruppi già calcolati | §5.5 r. 306-309, V = 1 e V = 2 | `prova_stimoli` (99 fermate con gruppi oltre j); il banco: 0 errori su 158 fermate | corretto |
| 09b M2: finire prima di N, larghezza di N | §2.6 r. 165-174 | `prova_basta` con N = 2^32 − 1, V = 1 e 2; N = 2^32 rifiutato | corretto; una frase sbagliata, B2 |
| 09b B1, 10 B2: ingressi fermi e fotografia | §5.5, §6.4 | segno `pronti`, `prova_fermi`; 3 guasti; mio guasto preso | corretto |
| 09 M1: parola della fermata vecchia | §5.5 r. 310 | `prova_parola_vecchia`, con e senza 50 cicli; 2 guasti | corretto; parola ambigua, B1 |
| 09 M2: velocità con la maschera | §5.5 r. 286-289 | `prova_rallenta`: soglia 176 / 177 | corretto; numero da ritoccare, B3 |
| 09 B1: quattro prove sottili | — | tutte e quattro in `prova_una_parola_sola` e `prova_regole`, con i guasti | corretto |
| 10 M1: due scritture dello stesso stato | §2.4 r. 105 | caricatore, prove su r600 e r11, 0 differenze su 1.224 programmi a caso | corretto per lo stato; **troppo largo per le uscite, M1** |
| 10 M2: guasto "preso" perché non finisce | — | `NON FINISCE` a parte, 300 s; nell'uscita salvata 0 fra i guasti e 2 controlli, dichiarati nel contratto | corretto |
| 10 B1: undici regole senza prova | — | undici prove e undici guasti | corretto |
| 10 B3: memoria senza nome | §2.5 r. 125-128 | controllo sulla `LST`; `avvelena` riempie quelle parole; 1.350 programmi veri: nessuno rifiutato per questo | corretto; prova in più in B4 |
| Note: `"host"` nel JSON, 60 s, pezzi sovrapposti | §8 | `LEGGIMI.md`; pezzi sovrapposti rifiutati | corretto |

**Errori nuovi portati dalle correzioni:** M1 nel testo e nel modello; B1, B2 e B3 solo nel testo.

**§2.4, §2.5, §2.6, §5.5 e §6.4 letti riga per riga.** Rifatti a mano, senza altri controesempi: la prova "non può bloccarsi" (il gruppo di k dipende da O(k − 1) e dalla parola di k − 2,
già partita prima del periodo k); `basta` con V = 2 (il gruppo dopo può essere qualunque, perché il Vcycle k + 1 si butta); la fermata sull'ultimo Vcycle, dove il gruppo di k è quello
in più (coperto dall'eccezione di r. 308); gli ingressi fermi dopo una corsa ferma con V = 2 (nessuno tocca le due copie); il ripristino.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, learnings, registro, cruscotto | non eseguiti: vietati dal mandato o scrivono fuori dal rapporto |
| `gstack-plan-reality rows` | eseguito con lo stato in `/tmp`, righe sotto |
| Storia (`git log`, `--grep=revert`) | 7 commit, nessun ritorno indietro |
| Design doc, offerta di `/office-hours` | saltati (deciso da Claude, da rivedere) |
| Aside e ricerca web | non fatti: nessun rilievo dipende da una fonte esterna |
| Outside Voice | **non fatta qui: il revisore esterno gira a parte** |
| Domande | non potevo chiedere: ogni rimedio è una raccomandazione, "deciso da Claude, da rivedere" |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. **Ambito:** accettato com'è.
- **Complessità:** 2 file di contratto e 5 di prova, nessun servizio nuovo: sotto la soglia.
- **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare.

REALITY: premise-table finding il motivo di r. 105 non vale per le uscite (M1) e r. 174 è falsa se l'host riprende (B2), unverified=2 docs/rtl-fpga/isa-v4/ISA-v4.md:105
REALITY: already-done pass nessun lavoro doppio nei 7 commit di questi file (senza git fetch) docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata, core v2 intatto docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers finding prove e conti rifatti e identici, ma "fino a 1,39" è 1,42 su una corsa lunga (B3) docs/rtl-fpga/isa-v4/ISA-v4.md:288
REALITY: deferred-asks pass i punti lasciati alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:441
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Sezioni 1-4

1. **Architettura: 2 rilievi** (M1, B1). Passaggio seguito a mano, la fine di una corsa vista dall'host (V = 2):

```
fine corsa --+-- per la fermata di k-1 --> j = k      gruppo di k: gia' partito, si tiene     ok
             |                                         parole e uscite >= j: si buttano        ok
             +-- per N ------------------> j = j0+N   gruppo in piu': qualunque, si ricalcola ok
                                                       uscite >= j: si buttano (r. 290)        ok
                                                       parole >= j: r. 310 dice "dopo la fermata"   B1
```

   Nessun modulo nuovo: il confronto fra due forme è in §12.
2. **Qualità del testo e del modello: 1 rilievo** (B2).
3. **Prove: 1 rilievo** (B4).
4. **Prestazioni: 1 rilievo** (B3).

Disposizione di tutti: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                              COPERTURA
caricamento -- posti, copie, fermata, uscite       [★★★] prova_regole, prova_una_parola_sola
            |- uscita usata prima come temporaneo  [GAP] M1
            `- due SEND, memoria di un altro core  [GAP] B4
code, credito, pausa, clock fermo                  [★★★] prova_code, prova_pausa_minima, prova_caso
host -- flusso, fermi, sordo, reattivo             [★★★] prova_code, prova_fermi, prova_host_bloccato
     |- banco con memoria, fermata, deposito       [★★★] prova_banco, prova_stimoli
     |- parola vecchia, finire prima di N          [★★★] prova_parola_vecchia, prova_basta
     `- velocità con la maschera                   [★★]  prova_rallenta
stato -- deposito, pezzi, derivati, fotografia     [★★★] prova_larghezze, prova_caso
```
Coperti 7 percorsi su 9. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Uscita in un registro riusato | il caricatore rifiuta il programma giusto (M1) | no | sì, errore chiaro al caricamento |
| Parole vecchie dopo una corsa finita per N | il runtime le butta solo dopo una fermata (B1) | sì, `prova_parola_vecchia` | no |
| Host in ritardo o ripartito | si ricarica la FPGA senza bisogno (B2) | no | sì |

Buchi critici secondo la skill (niente prova, niente errore, silenzioso): **0**.

## Prove da aggiungere

- Prova minima di M1. Value: protects=un'uscita può riusare un registro; fails_when=la regola torna sulle uscite; why_new=il compilatore di prova dà a ogni uscita un registro suo; seam=none; no_claim=chip veri
- Le due righe di B4. Value: protects=§2.4 e §2.5; fails_when=il controllo salta i SEND o il core; why_new=le prove di oggi hanno un core e la pipeline; seam=none; no_claim=compilatore vero

Prove da togliere: nessuna. File del Test Plan per `/qa` e JSONL dei compiti: **non salvati** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P2, umano ~1 h / CC ~5 min)** — contratto §2.4, `modello_v4.py` r. 239, `prove_v4.py` — M1. Verifica: 1.350 programmi veri accettati, `prove_v4.py` uguale
- [ ] **T2 (P3, umano ~30 min / CC ~3 min)** — contratto §2.6 e §5.5 — B1, B2, B3: tre frasi
- [ ] **T3 (P3, umano ~30 min / CC ~3 min)** — `prove_v4.py`, `guasti_v4.py` — B4. Verifica: i due guasti sono presi

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

## NOT in scope

- RTL, sintesi, runtime e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.
- §14: si completa a revisione finita.

## What already exists

Codifica (`fase2/motore/isa.py`), modello v2 della fase 3, porta N1, `anticipa.py`, `impacchetta.py`: tutto riusato o citato dalla v4.

## Decision ledger

M1, B1, B2, B3, B4: State: pending; Actual answer: unanswered (non potevo chiedere). Ogni correzione è una mia raccomandazione, **non approvata**.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 2 premesse non verificate (Manticore, Lotus)
- Architettura 2, qualità 1, prove 1 (2 percorsi scoperti), prestazioni 1
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 0 buchi critici
- Decisioni in attesa: 5
- Outside voice: non fatta qui, gira a parte
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- §2.6 r. 173 ("l'host non smette mai di mandare gruppi finché il motore non si ferma") e §5.5 r. 297 ("non parte nessun gruppo dopo quello di k") sembrano in contrasto. Non fa danno: dopo il gruppo di k
  il motore si ferma da solo, e un gruppo in più si butta (3/10).
- Quanti registri costa dare a ogni uscita un registro suo su un chip vero: non misurato (4/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra istanza, a parte | Independent 2nd opinion | 0 | skipped | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 6 | ISSUES OPEN (non salvato nel registro gstack) | 5 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: il revisore esterno gira a parte.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack restano 5 decisioni aperte: 1 medio e 4 bassi da correggere, o da scrivere con il motivo; le correzioni ripassano dal revisore.

**UNRESOLVED DECISIONS:**
- M1: "una volta sola" solo per i posti di stato
- B1: parole vecchie da buttare anche quando la corsa finisce per N
- B2: il motore riparte se l'host riprende a mandare
- B3: 1,42 invece di 1,39
- B4: due prove in più
