# plan-eng-review sul contratto ISA v4, giro 5 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 1 BASSO, tutti provati. I rilievi del giro 4 (rapporti 07, 07b, 08) sono tutti
corretti nel testo e nel modello. I due medi nascono dalla correzione più grossa del giro 4 (la parola della fermata
mandata all'host): il modello fa la cosa giusta, il testo non la dice tutta.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `17d7c9897994…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit `e90062c9`, ramo
  `claude/agenti`. Il testo non è ricopiato qui. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0, gstack 1.113.1.0.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copia sotto `/tmp/rev5-plan`; programmi miei in `mio/`, fuori dal repo: la cartella è temporanea,
  per questo i casi sono descritti qui):**
  - `prove_v4.py` intero: 12 prove ok in 60 s, uscita identica a `risultati/prove.txt`; conti Python e awk identici a `conti.txt`;
  - i 22 guasti nuovi del giro 4 e quello sulla regola dell'host reattivo, rifatti: 23 presi. `risultati/guasti.txt` ha 105 righe "PRESO"; nel modello ci sono 96 controlli e le 7 righe
    "non visto" sono quelle giuste;
  - semi nuovi (910000-910129, 5 forme di macchina, fino a 8 FPGA e toro 5 × 3 con L = 7): 649 programmi, 12.451 Vcycle, 0 errori;
  - un banco di prova scritto da me (stato a caso che non si può rifare, tre tipi di coda, clock fermo, numero di corsa vicino al giro,
    depositi, ripristini in una macchina nuova): 263 programmi, 1.578 corse, 190 fermate prima di N, 0 errori. Vede ogni O(k) una volta, in
    ordine, mai una del Vcycle buttato;
  - il compilatore vero con il banco diviso (`compila_v2.py`, F = 1, k = 1, 2, 4; costanti a 0 messe in `init`) nel modello v4 con V = 1: 450
    programmi su 450 accettati e giusti, 266 con copie. La regola nuova "padrone e copie insieme" non rifiuta programmi buoni. La
    divisione fra i core l'ho fatta a caso, perché KaHyPar qui non c'è;
  - 16 guasti miei sulle regole nuove: 10 presi, 6 no (M1 e B1);
  - righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e di `compila.py` (149-155, 173); somme di §10 (13 g e 6 g).
- **NON verificato:**
  - gli altri 82 guasti e i 96 controlli tolti: ho letto l'uscita salvata, non li ho rifatti (chiesto dal mandato);
  - le due fonti esterne (Manticore, Lotus): non le ho aperte;
  - il compilatore vero con ingressi o con F > 1; circuito, sintesi, chip veri, giorni di §10.
- Non ho aperto il rapporto `09b` di questo giro (ne ho visto solo il nome).

## Rilievi

### MEDI

**M1. L'host deve dimenticare anche la parola della fermata del Vcycle buttato, e il testo parla solo delle uscite.**
`[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:276` e `:282`; `modello_v4.py`, `self.parole = {}` in `corsa`
> r. 276: "ha la parola della fermata di k − 1, e in AND con la maschera vale 0" … r. 282: "L'host butta le **uscite** con numero ≥ j dopo la
> fermata: sono del Vcycle buttato."

Con V = 2 il Vcycle j buttato può avere già mandato all'host la sua parola. Quella parola è calcolata su ingressi a caso (il gruppo in
più) o sullo stato prima di un deposito. Nella corsa dopo il Vcycle j si rifà, ma se l'host tiene ancora la parola vecchia la regola di
r. 276 risulta già soddisfatta: dà O(j + 1) al banco prima di sapere se j ha fermato il motore. È l'errore del rilievo 07b 1.
§2.6 dice di dimenticare le parole alle FPGA, non all'host. §5.6 butta i lotti di una corsa vecchia quando arrivano dopo, non quelli già arrivati.
- **Prova, caso minimo** (2 FPGA, V = 2, VCPL 40, L 3, una coda per mittente; la condizione è un ingresso da 1 bit che vale 1 solo per k = 5;
  FPGA 0: `XRCV` al ciclo 0, `XSEND` della fermata al 30, ritardo 30; FPGA 1: `XSEND` dell'uscita al ciclo 0, ritardo 1; corsa(5), 50 cicli fermi, corsa(5);
  nessun deposito; 40 semi, che cambiano il gruppo a caso):

  | Host | Il motore si ferma con | Ultima uscita vista dal banco |
  | --- | --- | --- |
  | come il modello (dimentica le parole) | j = 6 | O(5), 40 volte su 40 |
  | come il testo (butta solo le uscite) | j = 6 | O(5) 27 volte, **O(6) 13 volte**, senza nessun errore |
- **Circuiti a caso** (semi 0-399, 259 programmi reattivi, depositi fra le corse): con l'host che tiene le parole succede 1 volta su 586 fermate (seme 303).
  Senza depositi 0 su 528: raro nei circuiti a caso, sicuro quando la condizione dipende da un ingresso.
- **Ho provato a smentirlo:** con una FPGA sola non succede, se vale l'ordine di §5.1. "Uscite" non può voler dire anche la fermata: §5.1 li dà come due tipi diversi.
- **Perché MEDIO e non ALTO:** il modello di riferimento è giusto e il runtime si prova contro di lui. Ma l'errore è silenzioso, e nessuna prova lo
  difende: togliere l'azzeramento dal modello non fa fallire niente. Lo stesso per un host che accetta la parola di una corsa vecchia arrivata tardi
  (§5.6): 13 volte su 40 nello stesso caso senza i 50 cicli fermi, e nessuna prova se ne accorge.
- **Correzione:** r. 282: "Prima della corsa dopo l'host butta le uscite **e le parole della fermata** con numero ≥ j: sono del Vcycle buttato". Il caso
  minimo in `prova_banco`, con e senza i 50 cicli fermi, e i due guasti in `guasti_v4.py`. Provato: passa sul sano, prende tutti e due.

**M2. "Per non rallentare" manca una condizione: con la maschera diversa da 0 l'host aspetta anche la parola della fermata.**
`[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:269-270`
> "Per non rallentare serve di più: fra i due punti devono starci L e due scambi, l'uscita che va e l'ingresso che torna."

La frase è di prima del giro 4 e guarda solo le uscite. Adesso, con V = 2 e maschera diversa da 0, il gruppo di k + 1 parte solo dopo la parola di k − 1.
Un programma che rispetta la frase può andare molto più piano, e il caricatore non lo dice.
- **Prova** (1 FPGA, V = 2, `XSEND` delle uscite al ciclo 0, scadenza degli ingressi 0, `XSEND` della fermata al limite permesso da §5.4, host reattivo; stesso
  programma, cambia solo la maschera; la condizione non scatta mai):

  | VCPL | Scambio | Uscite: L + due scambi | Cicli, maschera 0 | Cicli, maschera 1 | Rapporto |
  | --- | --- | --- | --- | --- | --- |
  | 120 | 30 | 63 ≤ 120, frase rispettata | 24.152 (200 Vcycle) | 30.686 | **1,27** |
  | 4.450 | 890 | 1.794 ≤ 4.450, rispettata | 183.355 (40 Vcycle) | 217.213 | **1,18** |
  | 4.450 | 1.878 | 3.770 ≤ 4.450, rispettata | 184.342 (40 Vcycle) | 255.820 | **1,39** |
- **Perché conta:** le ultime due righe usano i numeri di §9. Lì il guadagno massimo della v4 è 1,20 e 1,42: con la fermata accesa se ne va quasi tutto.
- **La soglia** (VCPL 120, scambio 30): con l'`XSEND` della fermata al ciclo 176 nessuna differenza (176 + L + 60 = 239), al 177 già 1,025 (240 = 2 · VCPL), al 190 1,123.
- **Ho provato a smentirlo:** con V = 1, o con la fermata calcolata presto, il rapporto è 1,000. Nessun blocco: rallenta e basta.
- **Correzione:** aggiungere in §5.5: "Con V = 2 e maschera diversa da 0 serve anche s_f + L + due scambi < 2 · VCPL + la prima scadenza degli ingressi, con s_f
  il ciclo dell'`XSEND` della fermata: il compilatore la calcola presto". Conviene che il caricatore lo dica, come per gli ingressi senza voci.

### BASSO

**B1. Quattro controlli nuovi si possono indebolire e nessuna prova se ne accorge.** `[INFORMATIONAL] (confidenza 9/10)` `prove_v4.py`, `prova_regole_fini`

| Regola | Guasto non preso | Prova che lo prende (sano: rifiutato; guasto: vedi) |
| --- | --- | --- |
| §2.4, copie scritte col padrone | guarda solo la prima parola | registro da 20 bit, padrone r600-r601 scritto, della copia r602-r603 solo r602: accettato |
| §2.4 | guarda solo la prima copia | padrone r600, copie r602 (scritta) e r604 (mai): accettato |
| §5.5, ingressi fermi nelle due copie | guarda un posto solo | V = 1, ingresso da 20 bit in due posti, corsa a flusso con la sola parola alta che cambia, poi corsa ferma: accettata |
| §5.1, la fermata va a ogni FPGA | conta F + 1 lotti e basta | F = 2, lotti a 0, 0 e host: caricato, poi errore in corsa |

- Il modello oggi è giusto in tutti e quattro i casi. **Correzione:** le quattro righe fra le prove, i quattro guasti in `guasti_v4.py`.

**Note, non contate:** `LEGGIMI.md` dice "circa 50 s" per le prove: oggi 60. §8 non dice che nel JSON l'host si scrive `"host"` in `da` e `a` (il modello
vuole così). §1: "il modello C++ di oggi" è quello della fase 3; quello della fase 2 è ancora alla v1 (`contratti/ISA.md` §9). §14 è vuota apposta.

## Verifica dei rilievi del giro 4

"Guasto" = guasto rifatto oggi e preso.

| Rilievo | Testo | Modello e prove | Stato |
| --- | --- | --- | --- |
| 07 R1: host reattivo a clock fermo | §5.5 "s + L ≤ VCPL + la prima scadenza", §5.3 | `fine_invio` conta L; `prova_host_bloccato` prova il limite (t = 2 e 3) e le due strade; guasto; mio guasto "senza L" preso | corretto |
| 07 R2: versione del compilatore | r. 3-5 | `compila.py:173` scrive `'isa': 1` | corretto |
| 07 R3: tre regole senza prova | — | limite esatto, `ripristina` e `passa` a motore acceso; 3 guasti | corretto |
| 07 R4: copia mai scritta | §2.4, riga nuova | controllo al caricamento, due prove; 450 programmi del compilatore vero accettati | corretto; prove sottili in B1 |
| 07b 1 (ALTO): il banco vede il Vcycle buttato | §5.1 (anche all'host), §5.5 "Quando un'uscita è buona", §5.6, §11 | `uscite_buone`, `prova_banco`, guasto; il mio banco: 0 su 190 fermate | corretto; resta M1 nel testo |
| 07b 2: quale condizione è scattata | §2.6 punto 3 | `m.parola` confrontata in `prova_banco`, anche a fine N e con maschera che non conta; guasto | corretto |
| 07b 3: casella due volte in un lotto | §5.1, riga nuova | c'era già il rifiuto | corretto |
| 07b 4: ingressi e uscite senza lotto | §8 | uscita intera o niente; `senza_voci` per gli ingressi; prove | corretto |
| 07b 5: `posti` è una lista | §8 con esempio | — | corretto |
| 08 M1: pausa quando manca il credito | — | programma 4 × 3 in `prova_pausa_minima`; guasto | corretto |
| 08 M2: derivati fuori ordine, ingressi fermi mai scritti | §8 "né sé stesso" | `_derivati` e controllo in `corsa`; prove | corretto |
| 08 B1: 17 regole senza prova | — | un guasto per ognuna in `guasti_v4.py`, più quello della `LST` in ritardo: tutti presi | corretto |
| 08 B2: R non potenza di 2 | §1 "R − Rn pari" | R = 1536 accettato, 1535 con zona doppia rifiutato | corretto |
| 08 B3: documenti sbagliati | §2.6 (maschera 0) | 4.096 core, scadenza 2.5, maschera senza fermata, coni rotti: rifiutati | corretto |

**Errori nuovi portati dalle correzioni:** M1 e M2 nel testo. Nel modello nessuno trovato.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, learnings, registro, cruscotto | non eseguiti: vietati dal mandato o scrivono fuori dal rapporto |
| `gstack-plan-reality rows` | eseguito, righe sotto |
| Design doc, offerta di `/office-hours` | saltati (deciso da Claude, da rivedere) |
| Aside e ricerca web | non fatti: nessun rilievo dipende da una fonte esterna |
| Outside Voice | **non fatta qui: il revisore esterno gira a parte** |
| Domande | non potevo chiedere: ogni rimedio è una raccomandazione, "deciso da Claude, da rivedere" |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. **Ambito:** accettato com'è.
- **Complessità:** 2 file di contratto e 5 di prova, nessuna classe nuova dal giro 4: sotto la soglia.
- **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare.

REALITY: premise-table finding la frase "per non rallentare" non vale con la maschera (M2), unverified=2 docs/rtl-fpga/isa-v4/ISA-v4.md:270
REALITY: already-done pass nessun lavoro doppio nei commit di questi file docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata, core v2 intatto docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers pass prove e conti rifatti, identici alle uscite salvate lab/rtl-fpga/isa-v4/risultati/prove.txt:1
REALITY: deferred-asks pass i punti lasciati alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:403
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Sezioni 1-4

1. **Architettura: 1 rilievo** (M1). Passaggio seguito a mano, la parola della fermata:

```
Vcycle k-1 --XSEND--> F+1 lotti --+--> ogni FPGA: due posti, azzerati all'avvio (§2.6)      ok
                                  +--> host: tabella per k ----> O(k) al banco?  (§5.5)     ok
                                          |
                       fermata: j si butta e si rifa'
                                          +--> parola di j gia' arrivata: chi la toglie?    M1
```

   Rifatti a mano, senza controesempi: due copie della cassetta, aperture, due posti della fermata, credito con `XSEND` ancora nella pipeline, prova di
   §5.4 con la fermata verso l'host e a clock fermo, limite di §5.5, pausa di hmax. Nessun modulo nuovo: il confronto fra due forme è in §12.
2. **Qualità del testo e del modello: nessun rilievo** oltre alle note.
3. **Prove: 1 rilievo** (B1).
4. **Prestazioni: 1 rilievo** (M2).

Disposizione di tutti: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                              COPERTURA
caricamento -- numero di corsa, j, S(0), limiti    [★★★] prova_numero_di_corsa, prova_regole
            `- copie, ingressi fermi, fermata      [★★]  prova_regole_fini; casi al limite in B1
code -- per lotto, per coppia, per mittente        [★★★] prova_code
credito e pausa -- tre motivi, hmax, clock fermo   [★★★] prova_pausa_minima, prova_caso
host -- flusso, fermi, sordo, reattivo             [★★★] prova_code, prova_caso, prova_host_bloccato
     |- banco con memoria, fermata, deposito       [★★★] prova_banco
     |- parola del Vcycle buttato                  [GAP] M1
     `- velocità con la maschera                   [GAP] M2
stato -- deposito, pezzi, derivati, fotografia     [★★★] prova_larghezze, prova_caso
```
Coperti 7 percorsi su 9. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Parola della fermata vecchia nell'host | il runtime tiene la tabella fra due corse (M1) | no | no: il banco vede un ciclo in più |
| Fermata calcolata tardi | il compilatore la mette al limite di §5.4 (M2) | no | solo come lentezza |
| Controllo delle copie indebolito | chi riscrive il caricatore guarda la prima parola (B1) | no | sì, appena l'host legge quel registro per nome |

Buchi critici secondo la skill (niente prova, niente errore, silenzioso): **1**, M1. Nel modello non c'è: è un rischio di chi scrive il runtime dal testo. Per la
regola del progetto resta MEDIO, con il motivo scritto sopra.

## Prove da aggiungere

- Caso minimo di M1, con e senza 50 cicli fermi. Value: protects=il banco non vede il Vcycle buttato; fails_when=l'host tiene o accetta la parola vecchia; why_new=prova_banco non tocca il caso; seam=none; no_claim=runtime vero
- Le quattro righe di B1. Value: protects=§2.4, §5.1, §5.5; fails_when=il controllo guarda solo il primo elemento; why_new=le prove di oggi hanno un elemento solo; seam=none; no_claim=compilatore vero

Prove da togliere: nessuna. File del Test Plan per `/qa` e JSONL dei compiti: **non salvati** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P2, umano ~1 h / CC ~5 min)** — contratto §5.5, `prove_v4.py`, `guasti_v4.py` — M1. Verifica: i due guasti sono presi
- [ ] **T2 (P2, umano ~30 min / CC ~3 min)** — contratto §5.5 — M2. Verifica: la frase dà la soglia misurata qui
- [ ] **T3 (P3, umano ~1 h / CC ~5 min)** — `prove_v4.py`, `guasti_v4.py` — B1. Verifica: i quattro guasti sono presi

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

## NOT in scope

- RTL, sintesi, runtime e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.

## What already exists

Codifica (`fase2/motore/isa.py`), modello v2 della fase 3, porta N1 (`fnx_macchina.sv`), `anticipa.py`, `impacchetta.py`: tutto
riusato o citato dalla v4.

## Decision ledger

M1, M2, B1: State: pending; Actual answer: unanswered (non potevo chiedere). Ogni correzione è una mia raccomandazione, **non approvata**.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 2 premesse non verificate (Manticore, Lotus)
- Architettura 1, qualità 0, prove 1 (2 percorsi scoperti), prestazioni 1
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 1 buco critico secondo la skill (M1, nel testo e non nel modello)
- Decisioni in attesa: 3
- Outside voice: non fatta qui, gira a parte
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- Il contratto non dice quanti bit hanno j e N nel motore; il lotto porta i 32 bassi di j. Nessun caso sbagliato trovato (4/10).
- Un lotto di una corsa vecchia che resta in viaggio per più di 32.768 corse sembrerebbe nuovo: tempi non realistici, non provato (2/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra persona, a parte | Independent 2nd opinion | 0 | skipped | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 5 | ISSUES OPEN (non salvato nel registro gstack) | 3 issues, 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: il revisore esterno gira a parte.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack restano 3 decisioni aperte: 2 medi e 1 basso da correggere, o da scrivere con il motivo; le correzioni ripassano dal revisore.

**UNRESOLVED DECISIONS:**
- M1: l'host dimentica la parola della fermata del Vcycle buttato
- M2: condizione di velocità con la maschera diversa da 0
- B1: quattro prove al limite dei controlli nuovi
