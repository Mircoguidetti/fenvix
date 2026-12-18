# Giro 7: gstack `review` (full review, `--all-specialists`) del commit 3adc5f6

Revisore: un'istanza di Claude separata, solo lettura (nessun commit, nessun push, nessun file del repo cambiato
tranne questo rapporto). Data: 18/12/2026, verso le 11:28-11:31 UTC.

## Cosa ho rivisto

Solo `git diff 01cea1e 3adc5f6 -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` (5 righe: la parentesi della riga di
Gemmini con G 32 nella tabella di §4, la riga 5 della tabella dei giri in §6, e la riga 6 nuova). I file in
`docs/rtl-fpga/n4-memoria/gstack/` non li ho letti, come chiesto.

## Esito

**PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati.

Riga del gstack: `Pre-Landing Review: No issues found.` `Gate edits: none: il diff tocca solo un file markdown, nessun
test, CI o soglia (GATE_SUMMARY listed=0 eligible=0).`

## I tre controlli chiesti

### 1. "80 → 50-61 (da -23% a -37%)" contro `o8-o5-conti.txt`

Righe del file (le stesse con `--bram 4`, `3` e `2`: righe 83/91, 188/196, 293/301):

    O5, s 0.2391, G 32: programma per core 0.7684 URAM; URAM di programma 80 -> 61 (risparmio 19, 23.2%)
    O5, s 0.3851, G 32: programma per core 0.6269 URAM; URAM di programma 80 -> 50 (risparmio 30, 37.3%)

- 80 → 61 e 80 → 50: nel documento "80 → 50-61". Torna.
- 23,2% → "-23%", 37,3% → "-37%". Torna. L'ordine "da -23% a -37%" segue s (23,9% → -23%, 38,5% → -37%),
  come la colonna "s 23,9-38,5%".
- Rifatto in tre modi, oggi:
  - `python3 -I -B conti_n4.py risultati/gemmini16-k80 --s 0.2391 --G 32 --s 0.3851 --G 32 --bram 4`: stesse due righe.
  - `awk -v W=32768 -v S="0.2391 0.3851" -v G="32 32" -f conti_n4.awk ...core.tsv ...memorie.tsv`: "0.7684 URAM per
    core, 80 -> 61" e "0.6269 URAM per core, 80 -> 50".
  - A mano con la formula di §4, (1 − s) + s / 32: 0,7684 e 0,6269; 80 × 0,7684 = 61,5 → 61; 80 × 0,6269 = 50,2 → 50.

### 2. Intervalli scritti "x% / y%"

Comandi: `grep -nE '% */' N4-MEMORIA.md` e `grep -nE '[0-9]+(,[0-9]+)? *% */ *[-+]?[0-9]+(,[0-9]+)? *%' N4-MEMORIA.md`.
Risultato: tre righe.

- Riga 177: `420 / 504 (+58% / +57%)`. È "caso prudente / tetto": la tabella (righe 171-172) dice "URAM libere 800
  nel caso prudente e 960 nel tetto", e 266 → 420 = +57,9%, 320 → 504 = +57,5%. Va bene.
- Righe 331 e 332: sono citazioni dei rilievi vecchi nella tabella dei giri ("+23% / +31%" e "(-23% / -37%)"),
  tra virgolette. Vanno bene.

Nessun altro intervallo "x% / y%" resta nel documento.

### 3. Orari delle righe 5 e 6 (UTC)

`TZ=UTC git log --date=format-local:%H:%M:%S` e `TZ=UTC ls -l --time-style=+%H:%M:%S`:

| Fatto | Ora |
| --- | --- |
| commit 2f360b7 (fine correzioni giro 4, inizio giro 5) | 11:18:05 |
| `05-review-giro5.md` | 11:22:48 |
| `revisore-esterno-giro5.md` | 11:23:01 |
| commit 01cea1e (correzioni del giro 5) | 11:23:43 |
| `revisore-esterno-giro6.md` | 11:25:10 |
| `06-review-giro6.md` | 11:27:00 |
| commit 3adc5f6 (correzioni del giro 6) | 11:27:34 |

- Riga 5 "revisione 11:18-11:23, correzioni fino alle 11:24": 11:18:05 → 11:23:01, poi commit alle 11:23:43. Torna.
- Riga 6 "rilettura delle correzioni del giro 5, 11:24-11:27": comincia dopo 11:23:43 e i due rapporti finiscono
  alle 11:25:10 e 11:27:00. Torna.
- Il vecchio rimando della riga 5 ("rilette dal giro 6, sotto") è tolto, e la riga 6 ora c'è: il rilievo del giro 6
  è chiuso. La parentesi "(-23% / -37%)" esisteva davvero in 01cea1e (riga 234), quindi la riga 6 la descrive bene.

## Osservazioni (non sono rilievi: niente di sbagliato provato)

- Minuti arrotondati in due modi nella tabella dei giri: la riga 1 arrotonda al minuto più vicino (10:19:55 → 10:20),
  la riga 2 tronca (10:59:34 → 10:59), la riga 5 arrotonda (11:23:43 → 11:24). Ogni orario è comunque giusto al minuto,
  e la riga 2 è fuori dal diff. Non è un errore.
- Le percentuali di O5 sono quelle per core del programma, 100 × (1 − programma per core) (`conti_n4.py` r. 126), non
  calcolate sulle URAM intere arrotondate (19/80 = 23,75%, 30/80 = 37,5%). È la stessa regola di tutte le righe della
  tabella (per esempio "-42%" da 41,6%) e segue la formula scritta sopra la tabella. Non è un errore.
- "Rilette al giro 7" nella riga 6 parla di questo giro, che è in corso: è vero. Quando il giro 7 si chiude, la
  tabella avrà bisogno della sua riga (o di una nota), come è stato fatto per il giro 6.

## Passi della skill gstack `review`

- Avvio: `gstack-skill-start` eseguito (`SKILL_START_PROTO: 1`, ramo `claude/agenti`). Il blocco sulla telemetria non
  l'ho eseguito: è un cambio di configurazione (deciso dal revisore: saltato, telemetria resta `off`).
- Passo 1: base del diff fissata a 01cea1e come chiesto (non la base del ramo). `gstack-review-precision select
  --all-specialists`: `PR_TYPE: docs-only`, `REVIEW_MODE: multi-agent`, 10 specialisti scelti. `gstack-contributor-mode`:
  off (nessuna PR). `gstack-review-log --start` per `review` e `edge-case-audit`.
- Passo 1.5 (scope): intento del commit "bassi del giro 6 (intervallo -23% a -37%, tabella dei giri)"; il diff su
  `N4-MEMORIA.md` fa solo questo. Scope Check: CLEAN. Nessun piano legato a una PR (non c'è PR).
- Passo 2 (checklist attiva): gate-integrity, approval-classes, shell-injection, forced-critical-sideways,
  completeness-gaps, distribution-ci, repo-conventions, calibration. Nessuna si applica a un cambio di testo markdown;
  controllate lo stesso: niente test, CI, script o soglie nel diff. `gstack-approval-classes`: non eseguibile
  (`origin/01cea1e` non esiste: nessun file di classi da leggere). `gstack-banned-terms`: nessuna lista nel repo.
- Passo 2.5 (commenti di bot): nessuna PR, saltato.
- Passo 3.4 (coda delle versioni) e slop scan: non si applicano a un documento, saltati.
- Passo 3.5 (gate scan): `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`.
- Passo 3.6 (learnings): nessuna trovata. Ricerca sul web: non serve (nessuna correzione da proporre).
- Passo 4 (passata critica) e Passo 4.7 (QA): i "probe" sono i tre controlli sopra, con i programmi rifatti
  (`conti_n4.py` e `conti_n4.awk`). Nessuna app da lanciare.
- Passo 4.5, specialisti: `Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting.` Fatti **in linea**: questa istanza non ha
  lo strumento per lanciare sotto-agenti. Esito:
  - security: nessun segreto nel diff (grep di key, token, secret, password, ghp_, sk-: nessuna riga). NO FINDINGS.
  - data-migration, api-contract, performance, state-machines: niente nel diff a cui si applicano. NO FINDINGS.
  - design (tabelle markdown): tabella dei giri, righe 325-332, tutte con 6 barre (5 colonne); tabella di §4, righe
    229-235, tutte con 7 barre (6 colonne). NO FINDINGS.
  - testing: i numeri rifatti con due programmi e a mano (controllo 1). NO FINDINGS.
  - maintainability, simplification: cambio minimo, stessa forma "da x a y" delle righe 73, 239, 259, 263. NO FINDINGS.
  - cross-cutting: "50-61" e "-23%/-37%" non sono copiati in altri file del repo fuori da `gstack/` (grep su tutto il
    repo); la sezione "Cosa ha verificato / cosa NON ha verificato" in cima non va cambiata (nessun numero nuovo).
    NO FINDINGS.
- Passo 4.8 (edge-case audit): fatto in linea. Casi provati: ordine dei due intervalli (50-61 contro da -23% a -37%,
  coerente con s); arrotondamenti (sopra); un'altra forma con la barra nello stesso documento (sopra). Nessun rilievo.
- Revisore esterno della skill (outside voice): `CODEX_MODE: not_installed`; `gstack-outside-voice runners`: tutti
  UNAVAILABLE (codex-cli non c'è; api richiede una chiave e manderebbe il testo fuori, non autorizzato; host-subagent
  richiede un sotto-agente che qui non posso lanciare). Per la regola del progetto il revisore esterno è un'altra
  istanza di Claude, lanciata da chi ha chiesto questo giro: non è questo rapporto.
- Passo 5 (correzioni): revisione di sola lettura, niente da correggere.
- Passo 5.8: `gstack-review-log` chiuso con `status: clean, critical: 0` per `review` e per `edge-case-audit`.
- Decisioni ai punti di approvazione (deciso dal revisore): telemetria non attivata; learnings tra progetti non
  attivate (cambi di configurazione).
