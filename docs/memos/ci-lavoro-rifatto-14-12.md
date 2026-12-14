# Quanto lavoro rifanno i job di CI (14/12/2026)

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**
- Misura su GHALogs, dataset pubblico di run di GitHub Actions (Zenodo 14796970, file `runs.json.gz`):
  1.703.827 job, 28.445 repository, 184.375 ore di passi, run tra luglio e novembre 2023.
- Due modi di fare i conti: `lab/ci-lavoro-rifatto/script/analizza.py` (Python, chiave = albero dei file) e
  `lab/ci-lavoro-rifatto/script/verifica.awk` (awk, chiave = commit o albero). Con la stessa chiave i due programmi
  danno lo stesso numero (11,1% e 6,6%). Uscite: `lab/ci-lavoro-rifatto/analizza.out`, `verifica_awk.out`.
- Fonti lette sulle pagine (sezione Fonti).

**NON verificato:**
- La parte più grande della domanda: dentro i job su codice cambiato, quanto tempo va in parti non toccate dal commit.
  Non l'ho misurata. Ho solo un numero da un paper (Ekstazi, Java, 2015).
- Gli incassi di chi vende cache dei risultati: nessuno li pubblica.
- I dati sono del 2023 e quasi tutti su runner di GitHub, non su Blacksmith.
- Metodo: gstack `office-hours` (modo memo); scelte "deciso da Claude, da rivedere"; un solo giro di revisore esterno
  sul risultato finale (Mirko ha detto "sì" a un giro solo).

**Cosa vendiamo e a chi (una riga):** un runner di CI che salta il lavoro già fatto (job e test i cui file di
ingresso non sono cambiati) senza far cambiare strumento di build, a chi paga i minuti di GitHub Actions o un runner
tipo Blacksmith. Ogni numero fuori da questa riga non conta.

## 1. Risposta breve

**Verdetto: premessa non falsa, provata solo in parte. Si tiene** (deciso da Claude, da rivedere; me ne prendo la
responsabilità).

- **Misurato:** il 6,6% del tempo dei job (esclusi i run a orario) è un job rifatto **identico**: stesso repository,
  stesso workflow, stesso job, stesso albero dei file di un job già finito con successo quando il nuovo è partito.
  Con i run a orario è l'11,1% [calcolo, due programmi]. Questo lavoro una cache dei risultati lo salterebbe intero.
  È un minimo: il 6,3% del tempo l'ho escluso perché il nome del job si ripete nello stesso run e non si sa quale è
  quale.
- **Misurato, per confronto:** preparare la macchina e scaricare dipendenze pesa circa il 9% del tempo (4,2% + 4,6%)
  [calcolo]. È il pezzo che Blacksmith accelera con la cache vicina. NON VERIFICATO all'inizio: la mia regola che
  riconosce i passi "dipendenze" ne perde una parte (installazioni dentro script lunghi), quindi il 9% è un minimo.
- **Quindi:** il solo lavoro rifatto identico (6,6%) è dello stesso ordine dello spreco "dati lontani" che Blacksmith
  ha risolto (9% o più), ma più piccolo. Da solo non è "lo spreco principale". Il 90% del tempo è compilare e testare
  ("lavoro"), ed è lì che si decide la premessa.
- **Non misurato:** quanto di quel 90% riguarda parti non toccate dal commit. NON VERIFICATO: il paper Ekstazi
  (32 progetti Java, 615 commit) toglie in media il 32% del tempo dei test, il 54% sulle suite lunghe, osservando quali
  file legge ogni test. È proprio il metodo "il runner guarda quali file legge" dell'angolo. Un solo paper, un solo
  linguaggio, 2015: non basta.

## 2. Le misure

| Cosa | Quota del tempo dei job | Come |
|---|---|---|
| Lavoro (compilare, testare, lint, build Docker) | 89,8% | passi `run` e azioni non di preparazione |
| Preparare (checkout, setup-*, cache) | 4,2% | nome dell'azione |
| Dipendenze (pip, npm, apt, go mod...) | 4,6% (minimo) | comando del passo, script di 3 righe al massimo |
| Pubblicare (upload, deploy, codecov) | 1,4% | nome dell'azione |
| **Job rifatto su albero identico dopo un successo già finito** | **11,1%** (6,6% senza run a orario) | chiave repo+workflow+job+albero; il successo deve essere finito prima che il nuovo job parta |
| Job rifatto sullo stesso commit, stessa regola | 7,3% (1,9% senza run a orario) | chiave con il commit |
| Escluso: nome del job ripetuto nello stesso run, o senza orari | 6,3% | non conta come rifatto |

Per evento (quota del tempo dell'evento che è rifatta su albero identico): push 11,4%, pull request 1,3%,
run a orario 30,2%, lanciati a mano 7,2%.

Perché albero e commit danno numeri diversi: lo stesso albero torna con commit diversi (merge "squash" sul ramo
principale dopo la pull request, rebase, revert). Il commit è il limite basso, l'albero quello giusto per una cache.

**Cosa può essere sbagliato** (regola di Mirko sui risultati grandi):
1. Albero uguale non vuol dire ingressi uguali: dipendenze scaricate "all'ultima versione", servizi esterni, data.
   I run a orario spesso esistono proprio per questo: per questo li tolgo nel numero principale (6,6%).
2. L'esito è quello del run intero, non del singolo job: un job riuscito in un run fallito non conta come successo
   (sottostima), un job fallito in un run riuscito non esiste.
3. Classificare i passi dal nome è grezzo.
4. Dati 2023, runner di GitHub, repository pubblici: aziende private e monorepo grandi possono essere diversi.
5. Il campione ha solo i run per cui GHALogs ha i registri; come ha scelto i repository non l'ho letto per intero.

## 3. Chi vende già cache dei risultati e perché la usa una minoranza

| Chi | Cosa | Soldi pubblici |
|---|---|---|
| EngFlow | esecuzione remota e cache per Bazel | Series A 18 M$ (2022) |
| BuildBuddy | stessa cosa, per Bazel | non trovati |
| Gradle Inc. (Develocity) | cache delle build Gradle e Maven | incassi non pubblici |
| Nx (Nx Cloud) | cache dei task per monorepo JavaScript | raccolti 8,6 M$ (2022) e 16 M$ (2023); incassi non pubblici |
| Vercel (Turborepo) | cache remota per monorepo JavaScript | Turborepo comprato nel 2021; incassi non separati |
| CloudBees (Launchable) | sceglie quali test lanciare, con statistica | Launchable comprata nel 2024, prezzo non pubblico |
| skip-duplicate-actions | azione gratuita: salta job già riusciti sullo stesso contenuto | gratis |
| Blacksmith | cache Bazel e Buck2 senza configurazione; "replaces remote caching, not remote execution" | già nei memo (W4, Y3) |

Perché una minoranza [fonte]:
- Serve uno strumento di build apposta. Su 383 progetti Bazel su GitHub, il 31% ha la CI ma non usa Bazel nella CI;
  la cache specifica di Bazel la usa solo il 28% (Zheng e altri, 2024).
- Chi entra spesso esce: 61 progetti su 542 che avevano adottato Bazel (11,2%) l'hanno abbandonato; i motivi più
  frequenti sono il supporto delle piattaforme e la compatibilità, e la manutenzione (Alfadel e McIntosh, ICSE 2024).
  Kubernetes ha lasciato Bazel per gli strumenti di Go: secondo il paper sul suo caso, le risorse di CI possono
  costare fino al 76% in più (2025).
- Quindi il buco è reale: chi non cambia strumento non ha la cache dei risultati. Ma esiste un'azione gratis che salta
  i job identici: il 6,6% da solo non è un prodotto, va venduto insieme al pezzo "dentro il job".

## 4. Le 12 domande

1. **Chi lo fa già, quanti, quanto incassano.** EngFlow, BuildBuddy, Develocity, Nx Cloud, Turborepo, Launchable,
   Blacksmith (solo cache Bazel). Incassi: nessuno pubblico; solo i round (sezione 3).
2. **C'è un mercato, chi paga, prova.** Sì per chi ha cambiato strumento: le aziende pagano EngFlow, Develocity e
   Nx Cloud (round e acquisizioni). Per chi non cambia strumento: nessuna prova di pagamento.
3. **Perché i concorrenti non ci vanno.** Lavorano dentro lo strumento di build, che conosce le dipendenze esatte.
   Farlo da fuori, guardando i file letti, è più difficile da rendere sicuro. Deduzione mia, NON VERIFICATO.
4. **Perché comprare da noi.** Meno minuti e build più veloci senza migrare a Bazel. Il valore misurato oggi è il
   6,6% dei minuti; il resto dipende dalla prova della sezione 5.
5. **Cosa facciamo di diverso.** Il runner osserva quali file legge ogni passo (come Ekstazi per i test) e salta i
   passi e i test i cui file non sono cambiati, per qualsiasi linguaggio.
6. **Chi c'è davvero nell'angolo, con numeri.** Nel campione: 28.445 repository, nessuno costretto a usare Bazel.
   Quanti paghino i minuti: NON VERIFICATO in questo memo (nei memo W4 e Y3 ci sono i numeri di Blacksmith).
7. **E se se lo fanno in casa con Claude Code?** Il salto dei job identici sì (esiste gratis). L'osservazione dei
   file letti con un risultato sicuro è molto più difficile da fare in casa. NON VERIFICATO.
8. **Se funziona, è difficile da copiare?** In parte: Blacksmith ha le macchine e potrebbe aggiungerlo. Il vantaggio
   sta nel rendere sicuro il salto (non saltare mai un test che doveva girare).
9. **Stile Olix?** Sì nella forma: mercato validato (EngFlow, Nx, Develocity) attaccato in modo diverso, senza
   chiedere al cliente di cambiare strumento.
10. **La prova più piccola che dà un numero (0 €).** Sezione 5.
11. **Coerente con quello detto prima?** Sì. Il memo Y3 aveva messo "Bazel/esecuzione remota" fuori come "mestiere
    diverso"; qui l'angolo è diverso: niente Bazel, il runner guarda i file.
12. **Fonti lette.** Sezione Fonti; GHALogs letto nei metadati, non nei registri completi (142 GB).

## 5. La prova più economica

Su 20 repository Go presi da GHALogs (il `git clone` dei repository pubblici funziona da qui): per 30 commit
consecutivi ciascuno, lanciare `go test ./...` sul commit precedente e poi su quello nuovo. Go salta da solo i
pacchetti i cui file non sono cambiati e scrive "(cached)". Il numero è la quota del tempo dei test che si poteva
saltare. Secondo modo: calcolare gli stessi pacchetti dal grafo delle dipendenze (`go list -deps`) e dai file
cambiati. Costo: 0 €, circa un giorno sul nostro computer. Poi lo stesso con un secondo linguaggio (Python con
pytest).

**KILL/CONTINUE entro il 31 dicembre 2026:** si continua se job identici + parti non toccate fanno almeno il 30% del
tempo dei job. Si scarta l'angolo se la parte dentro i job è sotto il 10% (allora resta solo il 6,6%, che un'azione
gratuita copre già). Gli stessi numeri si usano per decidere: nessuna chiusura senza la prova.

## Revisione

Un giro di revisore esterno (un'altra istanza di Claude, con solo i file e la domanda; Mirko ha chiesto un giro solo).
- Giro 1: 0 critici, 2 alti, 1 medio. **Non pulito.**
  - Alto 1, provato: job con lo stesso nome nello stesso run (matrici con nomi troncati) contati come "rifatti".
    Corretto: esclusi (6,3% del tempo, resta nel totale).
  - Alto 2, provato in modo approssimato: job partiti mentre il successo uguale era ancora in corso (push e pull
    request insieme) contati come rifatti. Corretto: ora conta solo un successo già finito quando il nuovo job parte
    (orari del primo e ultimo passo). Il numero principale scende da 9,9% a 6,6%; il revisore stimava circa 6,3%.
  - Medio: la cifra 11,6% sull'abbandono di Bazel era attribuita senza fonte giusta. Corretto con Alfadel e McIntosh
    (61 su 542, 11,2%), letto sulla pagina del paper.
  - Il revisore non ha controllato Ekstazi, EngFlow, Nx, Turborepo e Launchable per tempo.
- Le correzioni non sono ripassate da un revisore nuovo: Mirko ha chiesto un solo giro. Da rivedere.

## Fonti

- GHALogs: https://zenodo.org/records/14796970
- Ekstazi, "Practical Regression Test Selection with Dynamic File Dependencies" (ISSTA 2015):
  https://scispace.com/pdf/practical-regression-test-selection-with-dynamic-file-28si4g2dlc.pdf
- Zheng, Adams, Hassan, "Does Using Bazel Help Speed Up Continuous Integration Builds?": https://arxiv.org/abs/2405.00796
- Alfadel e McIntosh, "The Classics Never Go Out of Style" (ICSE 2024): https://rebels.cs.uwaterloo.ca/papers/icse2024_alfadel.pdf
- "The Cost of Downgrading Build Systems: A Case Study of Kubernetes": https://arxiv.org/abs/2510.20041
- EngFlow, 18 M$: https://techcrunch.com/2022/11/15/with-18m-in-new-funding-engflow-wants-to-speed-up-your-builds/
- Nx, 8,6 M$: https://www.businesswire.com/news/home/20221121005322/en/Nx-Raises-%248.6M-to-Make-JavaScript-Monorepos-Mainstream ·
  16 M$: https://techcrunch.com/2023/09/25/nx-lands-16m-to-build-monorepo-tools-for-software-devs
- Vercel compra Turborepo: https://vercel.com/blog/vercel-acquires-turborepo
- CloudBees compra Launchable: https://www.cloudbees.com/newsroom/cloudbees-acquires-launchable-to-boost-genai-efforts-across-devsecops
- skip-duplicate-actions: https://github.com/marketplace/actions/skip-duplicate-actions
- Blacksmith e Bazel: `docs/ricerca-idee/fonti/Y3041-bs-bazel-cache.txt`

**Come rifare i conti:** scaricare `runs.json.gz` da GHALogs; `python3 estrai.py runs.json.gz > jobs.tsv` (3 minuti);
`python3 analizza.py jobs.tsv tree_id` (o `head_sha`); `tail -n +2 jobs.tsv | LC_ALL=C sort -t$'\t' -k1,1g > jobs_ord.tsv` e
`awk -F'\t' -v col=10 -f verifica.awk jobs_ord.tsv jobs_ord.tsv` (col=9 per il commit). `jobs.tsv` (1,7 milioni di righe) non è
nel repository perché pesa troppo.
