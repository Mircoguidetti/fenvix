# gstack review (full, --all-specialists): compilatore (`fase2/compilatore/`)

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (sessione
  `409-1797396131-141637f0`, log `5981b0d0-7217-4af7-a97a-3e20b4bfbaf1`). Diff `24b6735..ad0c263` (codice
  `dividi.py`, `calendario.py`, `compila.py`, `mgen.py`, prove, piano `COMPILATORE.md` e risultati).
- Specialisti in due agenti: A (correttezza, tempi dell'ISA, testing), B (qualità, prestazioni, API, documenti).
  Codex non installato: il revisore esterno di CLAUDE.md è un'istanza nuova di Claude (solo file e domanda).
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: **0 CRITICAL** (A: 3 INFORMATIONAL; B: 2 INFORMATIONAL; circuiti avversari dei revisori, k fino
a 64, tutti uguali all'interprete). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti | `mgen.py --k N` si fermava con `KeyError: 'scartati'` (la chiave c'è solo quando k si sceglie da solo) | `info.get("scartati", "nessuno: k dato")`; provato con `--k 16` |
| 2 | esterno (BASSO) | `test_compila_fase1.py` contava male: la riga diceva 267 compilazioni uguali | contatore `uguali` a parte; le righe di `F_LARGO` che non stanno a 16 e 32 core vanno in `non_stanno`; ora 266 uguali e 10 che non stanno (264 + 2 di `F_LARGO` a 64 core) |
| 3 | specialisti | memoria per core fissa a 16.384 parole, mentre T1 dice 1 o 2 URAM: una memoria da 32.768 parole (Rocket grande) non si compilava | `parole_per_core(W)` = la memoria più grande arrotondata a URAM, al più 32.768; prova `prova_memoria_da_due_uram` (k = 1 e 2) e guasto "memoria più grande di una URAM rifiutata", preso |
| 4 | specialisti | la scelta di k (`compila(k=None)`) e i limiti R = 2.048 registri e P = 4.096 parole non avevano prova né guasto | prova `prova_scelta_di_k` (4.000 `XOR` in catena con L = 14: k = 1 scartato per parole; 2.200 parole di stato lette tutte: un k scartato per registri) e due guasti ("limite dei registri largo", "limite delle parole largo"), presi |
| 5 | specialisti | il testo di C1 in `COMPILATORE.md` descriveva ancora il filtro "più di P / 2" | testo di C1 riscritto (media > P); stima vecchia dei `NOP` segnata come superata; il cambio della memoria aggiunto ai "Cambi" |

Dopo le correzioni (MISURATO, `fase2/risultati/compilatore.txt` e `m-gen.txt`): 11 prove passate, 29 guasti tutti
presi, 34 casi della fase 1 (266 compilazioni uguali, 10 di `F_LARGO` che non stanno, attese); M-GEN invariato
(k = 8, VCPL 7.729, 300 cicli uguali). Le correzioni vanno a un revisore nuovo (giro 2).

## Giro 2 (passata completa sul diff `24b6735..60fb002`, specialisti e revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL**, 1 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
2 BASSI. Rifatti da tutti e due: prove, guasti, fase 1 (uguale riga per riga) e M-GEN; in più 400 + 800 + 1.350
circuiti a caso loro (k fino a 64, k dispari, L fino a 20, 3 disposizioni) e memorie da 1 o 2 URAM, 0 differenze.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (INFORMATIONAL) | il campo `W` del file del programma era la memoria usata (per esempio 30.000), non la memoria del core della macchina (16.384 o 32.768, ISA §1 e §8): il file non diceva se servono 1 o 2 URAM | `'W': W_core` (`parole_per_core`); il modello controlla gli indirizzi contro W, che resta ≥ della memoria usata |
| 2 | esterno (BASSO) | il testo di C1-bis diceva "per k ≤ 8 tutte le disposizioni (362.880)", il codice le prova tutte solo fino a 40.320 (`dividi.py:17`, `:165`) | testo di C1-bis corretto (corretto ancora nel giro 3) |
| 3 | esterno (BASSO) | `test_compila_fase1.py` scriveva `'1 e 14'` per 16 e 32 core, ma se L = 1 falliva L = 14 non partiva | L = 1 e L = 14 provate ognuna da sola. **Dato nuovo (MISURATO):** `F_LARGO` con L = 1 sta in 32 core (100 cicli uguali, VCPL 21.393); con L = 14 a 32 core non sta (4.729 parole di programma). Conteggio ora 267 uguali e 11 che non stanno; `COMPILATORE.md` corretto ("non sta in 1-32 core" era vero solo per L = 14) |

Il revisore esterno ha controllato anche la riga 50 di `REGISTRO-GSTACK.md` (legalizzazione) contro
`risultati/legalizzazione.txt`: torna (8 prove, 62 guasti, 33 casi). Dopo le correzioni (MISURATO,
`risultati/compilatore.txt` e `m-gen.txt`): 11 prove, 29 guasti presi, fase 1 267 uguali e 11 che non stanno
(tutti `F_LARGO`), M-GEN invariato (il file del programma passa da 282.121 a 282.122 byte per il campo W). Le
correzioni vanno a un revisore nuovo (giro 3).

## Giro 3 (passata completa sul diff `24b6735..13ff233`, specialisti e revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL**, 2 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
1 BASSO. Rifatti da tutti e due: prove, guasti, fase 1 (uguale riga per riga, 267 + 11) e M-GEN (282.122 byte); in
più 400 circuiti a caso con k = 3, 5, 6, 7, 9, 12 e L fino a 17, tutti uguali; `'W': W_core` controllato contro
`modello_rif.py:157`, `:258`, `:422`, `:433`.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti + esterno (BASSO) | C1-bis, corretto nel giro 2, era ancora sbagliato: il toro di k = 5 e 6 è 3 × 2 (720 disposizioni, tutte provate), non 3 × 3; tutte le disposizioni si provano fino a k = 6, non 5; e oltre si parte dalla disposizione in fila (`dividi.py:167`), non da una golosa; righe citate nel giro 2 sbagliate (17 e 165, non 18 e 150) | testo di C1-bis rifatto con i numeri del codice (k, NX × NY, disposizioni: 5-6 → 3 × 2, 720; 7 → 181.440; 8-9 → 362.880); righe corrette |
| 2 | specialisti (INFORMATIONAL) | "(NOP lunghi spezzati)" scritto su ogni riga da 16 core in su, anche con VCPL 21.393 < 65.535 | scritto solo se un VCPL supera `NOP_MAX` |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 11 prove, 29 guasti presi, fase 1 uguale a prima tranne
l'etichetta tolta dalla riga di 32 core; M-GEN non cambia (codice del compilatore non toccato). Le correzioni vanno a un revisore nuovo
(giro 4).

## Giro 4 (passata completa sul diff `13ff233..fa4cdfa`, specialisti e revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL**, 2 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
1 BASSO. Rifatti: le tre prove (file dei risultati identico); conteggio dei `NOP` di `F_LARGO` (a 64 core con
L = 14, 92 `NOP` da 65.535: l'etichetta è giusta; a 32 core il `NOP` più lungo è 16.373).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (INFORMATIONAL) | "fino a k = 6: toro 3 × 2, 720" si leggeva come se valesse per ogni k ≤ 6 (k = 2 è 2 × 1, k = 3-4 è 2 × 2) | C1-bis elenca toro e disposizioni per ogni k fino a 9 |
| 2 | specialisti + esterno (BASSO) | la ricerca locale non fa solo scambi: sposta anche un pezzo su un core libero (`dividi.py:173-179`) | C1-bis e "Cambi" descrivono le due mosse |

Le correzioni sono solo testo; vanno a un revisore nuovo (giro 5).

## Giro 5 (passata completa sul diff `fa4cdfa..2590e5b`, specialisti e revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL**, 1 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
2 BASSI. Rifatti da tutti e due: tori e disposizioni per k = 2-10, mosse della ricerca locale lette nel codice,
`NOP` di `F_LARGO` (92 da 65.535 a 64 core con L = 14; il più lungo 16.373 a 32 core con L = 1).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti + esterno (BASSO) | il commento di `dividi.py:17` diceva ancora "scambi a coppie" | commento corretto (scambi e spostamenti su core liberi); solo commento, codice uguale |
| 2 | esterno (BASSO) | il giro 4 citava `dividi.py:173-178`, lo spostamento `prova[i] = q` è alla riga 179 | riferimento corretto in `173-179` |

Le correzioni (un commento e un riferimento) vanno a un revisore nuovo (giro 6).

## Giro 6 (passata completa sul diff `2590e5b..58b914d`, specialisti e revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL, 0 INFORMATIONAL**. Revisore esterno: **PULITO**, 0 rilievi (albero sintattico di
`dividi.py` uguale prima e dopo: cambia solo il commento; 11 prove passate). **Review chiusa.**

## Riassunto
6 giri, tutti con 0 CRITICAL e revisore esterno PULITO. Rilievi corretti: giro 1: 5 (4 specialisti, 1 BASSO);
giro 2: 3 (1 INFORMATIONAL, 2 BASSI); giro 3: 2; giro 4: 2; giro 5: 2; giro 6: 0. Due dei rilievi hanno cambiato il
codice in modo che conta: la memoria per core fino a 2 URAM (Rocket grande) e il campo `W` della macchina nel file
del programma. Un dato nuovo misurato: `F_LARGO` con L = 1 sta in 32 core.

## Revisione da capo contro il piano (regola del progetto: compilatore fatto in circa 1 h 20 min contro 14,5 h)
Revisore nuovo (istanza di Claude, solo file e domanda): ogni promessa di `COMPILATORE.md` C1, C1-bis, C2, C3, C4, C6,
sezioni 3 e 5, cercata nel codice con file:riga. **PULITO**: 0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI; nessuna parte da
buttare e rifare.

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| D1 | MEDIO | la "mappa dei nomi per il test del debug" di C6 (valore FNX-IR → core, registro, parole) non c'è | per l'opzione A del debug bastano registri, memorie e porte, già nei campi `registri`/`ingressi`/`uscite`/`memorie`; C6 riscritto; la mappa dei valori combinatori la fa il passo del debug se i fili avranno un nome (*deciso da Claude, da rivedere*) |
| D2 | BASSO | il guasto "memoria troppo grande accettata" di §3 mancava: i controlli sono due (`dividi.py` e `compila.py`), toglierne uno non fa fallire nulla | prova diretta su `dividi` da sola; guasto nuovo (rifiuto di `dividi` tolto), preso. Il controllo di `compila.py` resta come difesa senza guasto |
| D3 | BASSO | "padrone dopo le letture" e "copia dopo l'ultima lettura" erano presi solo in modo indiretto | `prova_legami` li controlla sul calendario (300 circuiti); i due guasti di prima ora li prende anche questa prova (verificato) |
| D4 | BASSO | un'uscita costante o ingresso va sempre nel primo core usato, il piano diceva "in un core che ha quel valore" | testo di C2 corretto (al più un registro in più) |

Dopo (MISURATO, `risultati/compilatore.txt`): 11 prove, 30 guasti tutti presi. Le correzioni vanno al giro 7 della
review (specialisti e revisore esterno nuovi).

## Giro 7 (passata completa sul diff `62b2e07..18ae518`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL, 0 INFORMATIONAL**. Revisore esterno: **PULITO**, 0 rilievi sul codice e sulla
revisione da capo (11 prove, 30 guasti, fase 1 uguale riga per riga; i guasti di D2 e D3 presi dalle prove dirette,
ognuno lanciato da solo; il controllo di `compila.py` tolto non fa fallire nulla, come scritto). **Review chiusa.**
