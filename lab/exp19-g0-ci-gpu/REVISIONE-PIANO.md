# Revisione del piano G-0 con gstack `plan-eng-review` (14/12/2026)

Target: `lab/exp19-g0-ci-gpu/PIANO.md` (nominato per percorso). La copia del piano prima della revisione è quella del
primo stato del file. Lavoro autonomo autorizzato da Mirco: ogni scelta è "deciso da Claude, da rivedere".

Preflight: nessun documento di design per il ramo; l'offerta di `/office-hours` è stata saltata (il piano viene dal
memo `docs/memos/angolo-servito-male-gpu-14-12.md`, già passato da office-hours). Aside non installato: nessuna
ricerca web per questo piano (non servono librerie nuove: solo `urllib`, `json`, `awk`). Nessun TODOS.md nel repo.
Apprendimenti precedenti: nessuno.

## Scope Challenge

- Cosa esiste già: `docs/ricerca-idee/strumenti/prendi.py` scarica pagine ma toglie il JSON (visto con AN067), quindi
  non va bene per le risposte JSON di Buildkite: serve un programma nuovo piccolo. Il codice di vLLM (commit
  2a675107) dice cosa misurano le righe del registro.
- Complessità: 3 programmi nuovi + 1 test, nessuna classe o servizio: sotto la soglia (8 file / 2 servizi), domande di
  complessità saltate. Scope accettato così com'è.

REALITY: premise-table pass 6 premesse, unverified=1 (accensione macchina non separabile dalla coda) PIANO.md "Avvio della macchina"
REALITY: already-done pass nessun commit precedente su lab/exp19-g0-ci-gpu (git log vuoto) PIANO.md:1
REALITY: surface-check pass le 4 URL di Buildkite provate oggi con HTTP 200 e JSON (scarica in /tmp/g0) PIANO.md "Fonti dei dati"
REALITY: binding-decisions pass decisione vincolante: soglie del memo sezione 6; il sì di Mirco del 14/12 15:58 UTC PIANO.md:3
REALITY: numbers finding le soglie 30%/15%/50% vengono dal memo e vanno applicate alla parte giusta (R1) PIANO.md "Soglie"
REALITY: deferred-asks pass la richiesta di Mirco (avvio macchina, modelli, test) è coperta; GitHub escluso con il motivo PIANO.md "Fonti dei dati"
REALITY: pr-count pass nessuna PR: solo commit sul ramo claude/agenti PIANO.md "Programmi"

Premesse:

| Premessa | Prova | Esito |
|---|---|---|
| I registri di vLLM si leggono senza chiave | curl HTTP 200 su `/data/steps`, `/data/step-jobs`, `/jobs/<id>/log` | verificata |
| "Model loading took" comprende lo scaricamento | `model_runner.py` r.465-473; `default_loader.py` r.164, r.221 | verificata |
| "init engine" non comprende il caricamento | `core.py` r.173, r.187, r.296-297 | verificata |
| Le righe hanno l'ora | registro di prova, righe `2026-12-14T14:33:17.185Z...` | verificata |
| I job GitHub non si leggono | API 403, web 403, hud.pytorch.org 429 con controllo anti-robot | verificata |
| L'accensione della macchina si separa dalla coda | nessun campo che la dia | NON verificata |

## Rilievi e decisioni

### R1: separare la parte che il metodo toglie
Rilievo: [CRITICAL] (confidence 9/10) PIANO.md "Soglie": "almeno il 30% del tempo GPU è preparazione, scaricamento o
compilazione". La compilazione e l'avvio del motore (categoria 3) non li toglie il metodo "pesi pronti"; con la
soglia unica un risultato alto sulla categoria 3 farebbe "continuare" per una ragione che il prodotto non copre.
Revisore: Claude (plan-eng-review).
Scelta: A) soglia applicata solo a categorie 1 + 2, categoria 3 riportata a parte (raccomandata); B) soglia sul totale
come nel memo. Stato: approvata A, deciso da Claude, da rivedere. Ambito: modifica del piano fatta.

### R2: peso per numero di GPU
Rilievo: [INFORMATIONAL] (confidence 8/10) PIANO.md "Metodo 1": le parti sono per durata del job; un job su 4 GPU
occupa 4 volte la GPU. Scelta: A) due pesi, per durata e per durata × GPU (raccomandata); B) solo per durata.
Stato: approvata A, deciso da Claude, da rivedere.

### R3: campione da più build, a caso
Rilievo: [INFORMATIONAL] (confidence 9/10) PIANO.md "Campione": "fino a 200 job, presi in ordine dalle build più
recenti". Una build di vLLM ha oltre 40 gruppi di passi (build 110700: 42 gruppi), quindi 200 job in ordine verrebbero
quasi tutti da una o due build. Scelta: A) 10 build, 200 job a caso con seme fisso (raccomandata); B) come prima.
Stato: approvata A, deciso da Claude, da rivedere.

### R4: prove del programma prima della misura
Rilievo: [INFORMATIONAL] (confidence 8/10) PIANO.md "Programmi": nessuna prova del conto (unione degli intervalli,
doppioni delle GPU, registri tagliati). Scelta: A) `test_misura.py` con registri finti (raccomandata); B) nessuna.
Stato: approvata A, deciso da Claude, da rivedere.

### R5: avvio della macchina
Rilievo: [INFORMATIONAL] (confidence 8/10) Mirco chiede il tempo per "far partire la macchina". Nelle code che
accendono una macchina per job, l'accensione sta prima di `started_at`. Correzione di fatto (non una scelta): il piano
ora lo dice e riporta l'attesa per coda, distinguendo host AWS (`ip-...`) e macchine fisse.

Approval readiness: PASS (R1-R4 approvate da Claude in lavoro autorizzato; R5 correzione di fatto).

## Sezione 1, Architettura
Flusso:

```
build main (10) -> steps?depth=top -> steps?group_uuid -> step-jobs?uuid -> job (orari, coda, etichetta)
     -> filtro GPU NVIDIA -> estrazione a caso (seme) -> /jobs/<id>/log -> dati/*.json
     -> misura.py (metodo 1) ---\
     -> misura2.awk (metodo 2) --+--> confronto job per job -> risultati/
```
Nessun servizio nuovo, nessun segreto, solo GET pubblici. Guasto realistico: Buildkite limita le richieste (429):
pausa di 1 s tra le richieste e nuovo tentativo con attesa crescente, massimo 4. Nessun rilievo oltre R1-R3.
Design-twice: non applicabile (nessun modulo con interfaccia pubblica).

## Sezione 2, Qualità del codice
Rilievo: il registro arriva come HTML con escape (`&#47;`, `<span>`): va pulito prima del conto (già provato con
`html.unescape` e rimozione dei tag). Incluso nel piano come parte di `scarica.py`. Nessun altro rilievo.

## Sezione 3, Prove

```
CODE PATHS                                   
[+] misura.py
  ├── unione intervalli         [GAP -> test_misura.py] doppioni GPU, motori in sequenza
  ├── job senza motore          [GAP -> test_misura.py]
  ├── registro truncated        [GAP -> test_misura.py]
  └── riga senza ora            [GAP -> test_misura.py]
[+] misura2.awk
  └── confronto con metodo 1    [GAP -> controllo job per job, tolleranza 2 s]
COVERAGE: 0/5 oggi, 5/5 dopo R4
```
Value: protects=unione degli intervalli senza doppioni; fails_when=due GPU dello stesso motore contate due volte;
why_new=nessun test esiste; seam=none; no_claim=formato reale di tutti i registri (provato solo su campioni).

## Sezione 4, Prestazioni
Circa 10 × 45 richieste di passi + 200 registri da 20-500 KB: qualche minuto, sotto i limiti del disco. Nessun
rilievo.

## Fuori ambito
- Job GPU su GitHub e PyTorch: non leggibili da qui (motivo sopra).
- Quanto si paga: la prova misura il tempo, non la spesa.
- Istantanea del processo avviato: solo citata come possibilità, non provata.

## Modi di guasto
- 429 da Buildkite: gestito con nuovi tentativi; se resta, il programma si ferma e lo scrive (non silenzioso).
- Formato delle righe cambiato: conteggio dei job senza "init engine" riportato (non silenzioso).
Nessun buco critico.

## Implementation Tasks
- [ ] T1 (P1) scarica.py: elenco job e registri, con pausa e nuovi tentativi.
- [ ] T2 (P1) test_misura.py + misura.py (metodo 1), R1 R2 R4.
- [ ] T3 (P1) misura2.awk (metodo 2) e confronto.
- [ ] T4 (P2) RISULTATI.md con i numeri A e B, attesa per coda, quota in 24 GB.

Parallelizzazione: lavoro in sequenza, nessuna possibilità di parallelo.

## Voce esterna

Codex non è installato (`CODEX_MODE: not_installed`). Voce esterna di riserva: un agente Claude di tipo Plan, solo
lettura, con il piano e la revisione, entro 5 minuti (timer fermato all'arrivo del rapporto completo). Esito giro 1:
**VERDICT: FINDINGS**, 1 critico, 3 alti, 4 medi, 2 bassi. Tutti accettati (deciso da Claude, da rivedere) e corretti
nella versione 2 del piano:

| # | Voto | Rilievo | Correzione nella versione 2 |
|---|---|---|---|
| 1 | critico | vLLM ha già i pesi in cache: la categoria 2 è piccola per costruzione, non può bocciare | numero "senza cache" calcolato (GiB / banda 50-200 MB/s); le soglie si applicano a quello |
| 2 | alto | il pull dell'immagine (nuova a ogni commit) non lo toglie una macchina calda | categoria 1 divisa in 1a (immagine) e 1b; solo 1b nel numero A |
| 3 | alto | metodo 2: prefissi sbagliati, Worker senza "init engine", frontend perso | metodo 2 rifatto per motore, dalla riga `Fetching`/"Initializing" alla riga "init engine", senza pid |
| 4 | alto | caricamenti di Hugging Face fuori dal motore finiscono nel test | nuova categoria 2h dalle barre con tempo trascorso |
| 5 | medio | l'istantanea del motore esiste già in vLLM | scritto: categoria 3 non è un vantaggio nostro (verificato `vllm/snapshot/`, `entrypoints.yaml` r.5) |
| 6 | medio | build su main di composizione diversa; il filtro "finite" sposta il campione | filtro sui job, ogni stato di build; passati e falliti separati; elenco dalla pagina HTML |
| 7 | medio | peso e aggregazione della soglia non fissati; MIG contato come GPU intera | rapporto delle somme, peso per durata; MIG = GiB fetta / GiB scheda |
| 8 | medio | "MIG 35GB" non classificato; l'etichetta non è il bisogno | regola con i GiB dei pesi e l'etichetta; 35GB = no; quota per numero e per tempo |
| 9 | basso | `agent` vuoto, host non `ip-...` | regola sugli host tolta; nome macchina dal registro |
| 10 | basso | chiusura contata nel test; frase ripetuta | categoria 5; frase tolta |

Le correzioni ripassano da un revisore nuovo (giro 2, sotto).

### Giro 2 (revisore nuovo, agente Claude Plan, solo file e domanda)

Esito: **NON PULITO**, 0 critici, 2 alti, 2 medi, 2 bassi. Tutti accettati e corretti (deciso da Claude, da rivedere):

| # | Voto | Rilievo (con la prova del revisore) | Correzione |
|---|---|---|---|
| 1 | alto | A conteneva il 2v misurato, che è la copia disco→GPU e resta (job 110658: 115,4 s su 1114) | 2v fuori da A |
| 2 | alto | scaricamento contato per motore: 16 motori dello stesso Qwen3-0.6B nello stesso job; A 28% invece di 8% | una volta per modello diverso per job |
| 3 | medio | soglie con casi scoperti | tabella completa di quattro esiti |
| 4 | medio | A senza un secondo calcolo indipendente; 2h senza byte | metodo 2 in awk rifà anche A; 2h solo misurato, scritto che A è sottostimato |
| 5 | basso | la finestra del metodo 2 partiva sempre da "Initializing" | inizio = ultima `Fetching` prima di "Initializing" |
| 6 | basso | `agent_hostname` esiste in step-jobs | frase corretta |

Le correzioni ripassano da un revisore nuovo (giro 3).

### Giro 3 (revisore nuovo)

Esito: **NON PULITO**, 0 critici, 1 alto, 3 medi, 0 bassi. Verificato dal revisore e vero: il nome del modello si
legge (`model='...'`), i GiB stimano bene i pesi, le soglie coprono tutti i casi senza sovrapporsi. Correzioni:

| # | Voto | Rilievo | Correzione |
|---|---|---|---|
| 1 | alto | motori con `load_format=dummy` contati come scaricati (job 01a27459-8f4a: A 16% invece di 1,7%) | esclusi; GiB divisi per `data_parallel_size` |
| 2 | medio | il testo "Pulling image" non c'è in tutti i registri | 1a riconosce tutte e tre le forme di riga |
| 3 | medio | A conteneva tutto 1b, ma il metodo ne toglie solo una parte | 1b fuori da A, riportato a parte |
| 4 | medio | le barre `Fetching` sono del frontend di vLLM, non scaricamenti esterni; il metodo 2 prendeva la coda del motore prima | `Fetching` non è più una categoria; inizio della finestra almeno 1 s dopo la fine del motore precedente |

Le correzioni ripassano da un revisore nuovo (giro 4).

### Giro 4 (revisore nuovo)

Esito: **NON PULITO**, 0 critici, 2 alti, 3 medi, 2 bassi. Correzioni:

| # | Voto | Rilievo | Correzione |
|---|---|---|---|
| 1 | alto | modelli salvati in locale (`/tmp/...`, `sharded_state`) contati come scaricati (job 01a274ef-899e: A100 12,3% invece di 2,1%) | si contano solo nomi di Hugging Face non `dummy` né `sharded_state` |
| 2 | alto | banda 50-200 MB/s smentita dai registri (2,48 GB in 3,5-6,8 s, 360-400 MB/s) | banda misurata dai registri, mediana come banda di decisione; 50 MB/s solo come caso del cliente lento |
| 3 | medio | i motori `dummy` finivano in 2v ("caricare i pesi") | nuova categoria 2d, separata |
| 4 | medio | gli scaricamenti veri fatti dai test finivano nel test vero | nuova categoria 2s dalle righe `Downloading bytes`/`Download complete` |
| 5 | medio | sommare i GiB delle GPU in pipeline conta due volte i pesi | dimensione dai byte veri su Hugging Face (API provata: Qwen3-0.6B 1,50 GB) |
| 6 | basso | il controllo del metodo 2 fallisce da solo sui test d'inizializzazione | quei job "non confrontabili" |
| 7 | basso | 1a prendeva hook fra due pull; k8s senza pull; `echo` del +++ | 1a per singolo pull; k8s 1a = 0 scritto; si salta l'`echo` |

Le correzioni ripassano da un revisore nuovo (giro 5, l'ultimo ammesso prima di fermarsi e dirlo a Mirco).

### Giro 5 (revisore nuovo)

Esito: **NON PULITO**, 0 critici, 1 alto, 3 medi, 1 basso. Correzioni già scritte nel piano, **non ancora rilette da
un revisore** (CLAUDE.md: dopo 5 giri non puliti mi fermo e lo dico a Mirco):

| # | Voto | Rilievo | Correzione |
|---|---|---|---|
| 1 | alto | `load_format=pp_equivalence_random` (pesi casuali registrati da un test) contato come scaricato: 281,8 GB finti in un job, A100 77% invece di 18% | elenco chiuso dei formati che leggono pesi veri |
| 2 | medio | modelli passati come percorso della cache di Hugging Face (`models--org--nome`) tolti da A | nome ricavato dal percorso |
| 3 | medio | l'ora di Buildkite è l'inizio della riga: barre spostate, banda sovrastimata fino a 1,7 volte; "360-400 MB/s" sbagliato (2,48/3,5 = 709) | intervallo [ora, ora + trascorso]; banda col tempo della barra (2,48 GB in 6 s ≈ 410 MB/s) |
| 4 | medio | riga "Waiting for another agent to finish pulling" non riconosciuta: attesa dell'immagine finita in 1b | aggiunta come quarta forma di pull |
| 5 | basso | repo Mistral con due copie dei pesi | esclusi i `consolidated*` quando ci sono gli altri |

Andamento dei giri: 1 critico + 3 alti, poi 2 alti, 1 alto, 2 alti, 1 alto. Ogni giro ha trovato casi nuovi del
formato dei registri (pesi finti, copie locali, formati dei test), non errori del metodo già corretti.

