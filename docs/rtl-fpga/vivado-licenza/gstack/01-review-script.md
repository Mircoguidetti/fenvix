# Revisione gstack del piano e degli script della prova licenza Vivado (19/12/2026)

gstack 1.113.1.0 (commit `919b0d549` di github.com/garrytan/gstack, clonato in `~/.claude/skills/gstack`, non
modificato). Skill `review` in modalità "full review" con `--all-specialists`: 12 specialisti (api-contract,
cross-cutting, data-migration, maintainability, performance, reliability, security, simplification, state-machines,
targeted, testing, testing-reliability) più l'audit dei casi limite, un agente per ognuno. Revisore esterno: un'altra
istanza di Claude con solo i file e la domanda (Codex non è installato). Il piano (`PIANO.md`) è stato rivisto insieme
agli script dal revisore esterno in ogni giro.

| Giro | Commit | Specialisti + audit (rilievi provati) | Revisore esterno | Correzioni |
| --- | --- | --- | --- | --- |
| 1 | 87ba67d | 2 ALTO (lettura del nome dell'immagine spezzata sugli spazi: la prova non partiva; risultati persi se la macchina si cancella prima di `raccogli.sh`), 4 MEDIO (cartella sbagliata con più lanci; CloudShell chiude dopo 20-30 min; budget fallito in silenzio; HOME non impostata), 4 BASSO (filtro env troppo largo; `pipefail` con `grep -q`; `sleep` orfani nel test; righe LUT as Memory non lette) | PULITO (2 MEDIO: risultati persi; CloudShell; 1 BASSO: costo 115 min e non 105) | tutte, commit 4b179b0, e3bee99 |
| 2 | e3bee99 | 2 ALTO (se lo user-data non parte la macchina non ha tetto e `raccogli.sh` non la terminava; rami di freno senza test), 3 MEDIO (test dei controlli prima dell'accensione; terminazione fallita in silenzio), 3 BASSO | PULITO (1 MEDIO: motivo di un Vivado che non parte perso; 1 BASSO: sha256 tagliati) | tutte, commit 5ff2bd5 |
| 3 | 5ff2bd5 | 0 CRITICO, 0 ALTO; 3 MEDIO (LaunchTime vuoto = mezzanotte, termina una prova sana; test della macchina giovane; commenti superati), 4 BASSO (bordi delle soglie; righe `# puts` del log; piano B sbagliato) | PULITO (0 rilievi) | tutte, commit 3f6d035 |
| 4 | 3f6d035 | 0 CRITICO, 0 ALTO; 1 MEDIO (valore del secondo freno non provato), 4 BASSO (stato non letto termina; costo 0,23 → 0,24 €; test nome immagine e VPC) | PULITO (1 BASSO: commit non ancora spinto) | tutte, commit f8ee07e (spinto con il merge e935a22) |
| 5 | e935a22 | 0 CRITICO, 0 ALTO, 0 MEDIO; 3 BASSO (riassunto saltato con stato non letto; messaggio "console non disponibile" che non scatta mai; test senza chiavi/porte/budget) | **PULITO** (1 MEDIO: CloudShell imposta `AWS_REGION`, che vince su `AWS_DEFAULT_REGION`: con CloudShell aperto in un'altra regione `raccogli.sh` non vede la macchina) | regione e riassunto corretti, commit 0cf3f6d (spinto con il merge 559edd9); il resto scritto qui sotto |

**Rilettura delle correzioni del giro 5 (giro 6, 559edd9):** specialista testing: nessun rilievo (le mutazioni che
tolgono `AWS_REGION` da uno dei due script fanno fallire il test); revisore esterno nuovo: **PULITO**, 3 BASSO sul testo
di questo rapporto (commit del giro 4 indicato col merge; rimando a una riga mancante; numero dei casi), corretti qui.
Fonte sulla regione citata dal revisore: aws-cli v2 `botocore/configprovider.py` r. 54, `'region': ('region',
['AWS_REGION', 'AWS_DEFAULT_REGION'], ...)`.

**Bassi lasciati, con il motivo:**
- "console non disponibile" non stampato quando la console manca: il riassunto resta vuoto, la terminazione e il
  controllo finale non cambiano.
- Nessun test su chiave SSH, IP pubblico e budget: lo script non passa nessuna chiave né regola di rete (letto nel
  codice da 3 specialisti); il budget è facoltativo e il freno vero è il tetto, che ha i suoi test.
- `raccogli.sh` con stato `pending` dopo l'attesa termina la macchina: non raggiungibile, perché `lancia.sh` esce solo
  dopo `FNX|INIZIO`.

**Rischi che nessun revisore ha potuto provare né escludere (si vedono solo con la prova vera):**
- come l'immagine dà la licenza (per esempio solo all'utente `rocky` e non a root): le righe `FNX|env|` e
  `FNX|licenza_file|` lo fanno vedere prima di concludere "no";
- se `get-console-output --latest` mostra subito la seriale della m7i (se arrivasse tardi, la macchina verrebbe
  terminata a 15 o 20 min: dalla parte sicura per il costo);
- dischi dell'immagine oltre a quello di avvio: il controllo finale di `raccogli.sh` li conta;
- clock fuori contesto senza `HD.CLK_SRC` (UG905: "strongly encouraged" per tempi più accurati): da scrivere come
  limite della misura nei risultati.

**Test (MISURATO):** `test_locale.sh` (Vivado finto: licenza sì, licenza no, secondo freno, uscita in errore) e
`test_aws_finto.sh` (aws finto: 17 casi, numerati 1-11 con 6b, 6c, 10b, 10c, 10d, 10e; il 10c prova 4 bordi; tra cui abbonamento mancante, disco oltre 300 GB, immagine o VPC
sbagliate, doppio lancio, prova mai partita, terminazione fallita, soglie 19/21 e 114/116 min, LaunchTime e stato
non letti, regione di CloudShell diversa). Le mutazioni dei revisori (freni tolti, soglie spostate, regione tolta)
fanno fallire i test.
