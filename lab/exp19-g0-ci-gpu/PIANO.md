# Prova G-0: quanto tempo dei job GPU va in avvio e modelli (piano, 14/12/2026, versione 2)

Origine: `docs/memos/angolo-servito-male-gpu-14-12.md` sezione 6. Mirco ha detto sì il 14/12/2026 alle 15:58 UTC.
Richiesta aggiunta: dire in modo esplicito quanto tempo va nel far partire la macchina e nello scaricare o caricare i
modelli, rispetto al test vero. Versione 2: corretta dopo `plan-eng-review` e il revisore esterno
(`REVISIONE-PIANO.md`).

## Domanda

Nei job di CI su GPU di vLLM, che parte del tempo in cui la GPU è occupata va in:
- **1a** scaricare l'immagine Docker del commit;
- **1b** il resto della preparazione (hook, variabili, checkout) fino al primo comando di test;
- **2v** scaricare e caricare i pesi veri nel motore vLLM ("Model loading took" dei motori non `dummy`);
- **2d** creare il modello con pesi finti (`load_format=dummy`: "Model loading took" senza scaricamento né lettura,
  si riporta a parte e NON si chiama "caricare i pesi");
- **2s** scaricamenti misurati fatti dai test fuori dal motore (righe `Downloading bytes` → `Download complete`);
- **2h** caricare i pesi fuori dal motore (barre `Loading weights: ... it/s` di Hugging Face transformers, per
  esempio i modelli di riferimento dei test). Le barre `Fetching N files` NON sono una categoria: sono letture del
  frontend di vLLM per il modello del motore che sta per partire (revisione, giro 3);
- **3** avviare il motore dopo il caricamento (profilo, cache KV, compilazione, grafi CUDA: "init engine");
- **5** chiusura (dalla riga finale di pytest alla fine del job: caricamento dei risultati, hook di uscita);
- **4** il test vero: tutto il resto.

A parte, perché non occupa la GPU: l'attesa in coda (`runnable_at` → `started_at`). In più: quanti job stanno in
24 GB.

## Il punto più importante: vLLM ha già il prodotto

vLLM tiene già i pesi su un disco condiviso (`docker run` monta una cache di Hugging Face, `HF_HOME`) e già compila
in cache [AN021 r.152-153]. Quindi la categoria 2 qui sarà piccola **per costruzione**: misura un cliente che il
prodotto ce l'ha già. Per questo la prova dà due numeri diversi:

1. **Misurato (con cache).** Le categorie sopra, come sono nei registri di vLLM.
2. **Senza cache (calcolato).** Per ogni job, ogni modello **diverso** di Hugging Face si scarica una volta sola
   (il disco del container resta per tutto il job; un job nuovo su una macchina nuova riscarica). Si contano solo i
   motori il cui modello è un nome di Hugging Face: `model='org/nome'`, oppure un percorso della cache di Hugging
   Face `.../models--org--nome/snapshots/...` (il nome si ricava dal percorso); non un percorso locale scritto dal
   test come `/tmp/...`. E solo i `load_format` che leggono pesi veri: `auto`, `safetensors`, `pt`, `npcache`,
   `bitsandbytes`, `gguf`, `runai_streamer`, `fastsafetensors` (elenco chiuso: ogni altro formato, per esempio
   `dummy`, `sharded_state` o `pp_equivalence_random` registrato dai test, non si conta e si elenca nel risultato). La dimensione si prende dai
   **byte veri** dei file dei pesi su Hugging Face (`https://huggingface.co/api/models/<id>?blobs=true`, somma dei
   `.safetensors` senza i `consolidated*.safetensors` quando ci sono anche gli altri (i repo Mistral hanno due copie),
   o dei `.bin` se non ci sono `.safetensors`; provato: Qwen/Qwen3-0.6B = 1,50 GB), non dai GiB della GPU (che con
   più GPU in pipeline contano due volte i pesi condivisi, revisione giro 4). Se l'API non risponde o il modello è
   chiuso, il modello si conta con i GiB di "Model loading took" e si segna.
   **Banda:** si misura dai registri stessi: byte della riga `Download complete: ... X GB` divisi per il tempo
   trascorso scritto nella barra della stessa sequenza (`Fetching N files ... [mm:ss<...]`), non per la differenza
   fra le ore delle righe (l'ora di Buildkite è quella in cui la riga comincia). Si riporta la mediana con il numero
   di casi. Primo campione letto dai revisori: 2,48 GB in 6 s, cioè circa 410 MB/s, sulla rete di vLLM in AWS. Il cliente senza cache può avere una banda diversa: si riportano anche 50, 100 e 200 MB/s.

Le soglie si applicano al numero **senza cache**. Il numero misurato con cache si riporta, ma non serve a bocciare:
è un limite basso.

## Cosa toglie il nostro metodo e cosa no

- **Toglie:** 2v e 2h nella parte di scaricamento (non la copia dal disco alla GPU), e la parte di 1b che una
  macchina calda evita.
- **Non toglie:** 1a (l'immagine è nuova a ogni commit: una macchina calda salva solo gli strati già presenti); 3
  (compilazione e grafi: li toglie una cache, che vLLM ha già, o un'istantanea del motore avviato); 5; 4.
- **Istantanea del motore:** vLLM ce l'ha già in sviluppo (`vllm/snapshot/`, "Create and restore explicitly
  compatible vLLM engine snapshots", e il passo notturno ":nvidia: (H200) [Nightly] Initialized Snapshot E2E" in
  `.buildkite/test_areas/entrypoints.yaml` r.5, codice al commit 2a675107). Quindi la categoria 3 il progetto la sta
  già affrontando da sé: si riporta, ma non come vantaggio nostro.

Numero A (decide) = byte dei modelli diversi del job / banda, diviso (durata del job + quello stesso tempo).
La categoria 1b NON entra in A: quanto ne toglie una macchina calda non si sa dai registri; si riporta a parte come
"preparazione della macchina", che è anche la risposta alla richiesta di Mirco. Il 2v misurato NON entra in A: con la cache è la copia dal disco alla GPU, che resta anche con il nostro
metodo. Il 2h entra solo come misurato e riportato a parte: le barre di Hugging Face non danno i byte, quindi il suo
scaricamento senza cache non si calcola (A è sottostimato da questo lato, e lo si scrive). Numero B = 3, a parte.

## Avvio della macchina (richiesta di Mirco)

Per le code che accendono una macchina per job, l'accensione avviene prima che il job parta: cade nell'attesa in
coda, e dai dati non si separa dalla coda vera. Il nome della macchina è in step-jobs (`agent_hostname`, per esempio
`h200-ci-5`, `mithril-h200-6`; il campo `agent` è vuoto). Si riporta l'attesa per coda e il nome della
macchina, senza indovinare quali si accendono per job.

## Fonti dei dati

- **vLLM su Buildkite (pubblico, senza chiave).** Controllato il 14/12:
  - elenco delle build su `main`: dalla pagina HTML `https://buildkite.com/vllm/ci/builds?branch=main` (il JSON della
    build non dà il ramo);
  - passi: `https://buildkite.com/vllm/ci/builds/<n>/data/steps?depth=top` e `?group_uuid=`;
  - job: `.../data/step-jobs?uuid=<step>` (orari, coda in `agent_meta_data`, etichetta del passo);
  - registro: `https://buildkite.com/organizations/vllm/pipelines/ci/builds/<n>/jobs/<id>/log` (JSON con `output`
    in HTML e `truncated`; ora su ogni riga).
- **Job GPU su GitHub: NON leggibili da qui.** API 403 fuori dal repo del progetto, pagina web 403,
  hud.pytorch.org 429 con controllo anti-robot anche dal browser. La prova si fa solo su vLLM, e lo si scrive.

## Cosa misura ogni riga (codice di vLLM, commit 2a675107)

- `Model loading took X GiB memory and Y seconds` (`vllm/v1/worker/gpu/model_runner.py` r.465-473): Y comprende lo
  scaricamento se i pesi non sono sul disco (`default_loader.py` r.164, r.221).
- `init engine (profile, create kv cache, warmup model) took Z s` (`vllm/v1/engine/core.py` r.424-441): l'orologio
  parte in `_initialize_kv_caches` (r.296-297), dopo la creazione dell'esecutore che carica il modello (r.173, r.187):
  nessuna sovrapposizione con Y.
- `Initializing a V1 LLM engine` (`core.py` r.163): prima riga del motore, dopo gli import del suo processo.
- Le barre di Hugging Face hanno il tempo trascorso dentro (`[mm:ss<...`). L'ora di Buildkite è quella in cui la
  riga **comincia** (la barra si ridisegna sulla stessa riga): l'intervallo è [ora, ora + tempo trascorso]
  (revisione giro 5, job 110715 01a2754d-7c47: riga alle 16:15:06.204 con `0/464` e poi `464/464 [00:06<00:00]`).

## Metodo 1 (durate dichiarate)

Ogni riga con una durata diventa un intervallo [ora − durata, ora]. Per categoria si fa l'unione degli intervalli
(più GPU o più processi dello stesso motore scrivono righe uguali in parallelo: contate una volta). Fra categorie: se
due si sovrappongono, il tempo va a una sola, nell'ordine 2v, 2h, 3. 1a = somma, per ogni scaricamento dell'immagine, dell'intervallo dalla riga che lo apre (`Pulling image ...` o
`--- :docker: Pulling ...` o `Waiting for another agent to finish pulling ...`) alla prima riga
`Status: Downloaded newer image`, `Status: Image is up to date` o `Image ... is now available.` che segue (così gli hook fra due scaricamenti restano in 1b). Nelle code k8s (per esempio `l4-k8s`) non ci sono righe di
pull: l'immagine è quella del pod e 1a vale 0 per costruzione, e lo si scrive. Il primo comando di test è la prima riga
`+++ ... Command` che non sia dentro un `echo` (nei k8s l'elenco dei comandi viene stampato prima); 1b = da `started_at` al primo `+++ ... Command`, meno 1a. 5 = dalla riga
finale di pytest (`==== ... in N s ====`) a `finished_at`. 4 = durata − tutto il resto. Il tempo del frontend (config,
tokenizer, avvio del processo del motore) NON è nelle righe con durata: nel metodo 1 finisce in 4.

## Metodo 2 (indipendente: solo le ore delle righe)

Scritto in awk, codice separato dal metodo 1, rifà da solo due conti:
- **Avvio del motore:** per ogni riga "init engine" (fine), si prende la riga "Initializing a V1 LLM engine" che la
  precede, e come inizio l'ultima riga `Fetching N files` che precede quella "Initializing" entro 180 s **e viene
  almeno 1 s dopo la fine del motore precedente** (così la coda del motore prima non si conta); se non c'è, la riga
  "Initializing". Si usano solo i motori che hanno sia "Initializing" sia "init engine": i job dove le righe
  "init engine" sono meno dei motori (per esempio i test d'inizializzazione) si segnano "non confrontabili".
  Finestra = [inizio, fine]; unione delle finestre = avvio
  del motore compreso il frontend. Atteso: ≥ metodo 1 (2v + 3) del job meno 2 s; i job che non lo rispettano si
  elencano e si guardano a mano.
- **Numero A senza cache:** modelli diversi del job e `load_format` letti di nuovo dal registro con un'altra
  espressione, byte presi dallo stesso elenco scaricato da Hugging Face, stessa formula di A. Deve coincidere con il
  metodo 1 entro 0,5 punti; se no, si cerca il motivo prima di scrivere il risultato.

## Campione

Le ultime build della pagina `?branch=main` fino ad avere almeno 10 build con job GPU NVIDIA finiti (qualunque sia lo
stato della build: `passed`, `failed`, `blocked` per il passo d'input in attesa). Filtro sui job: finiti
(`finished_at` presente), con coda o etichetta NVIDIA (`:nvidia:`, h100, h200, b200, l4, a100, `gpu`), non
annullati né scaduti. Da questo insieme 200 job a caso, seme 20261214. Job passati e falliti si riportano separati
(un job fallito si ferma presto e ha più preparazione in proporzione). I job AMD si contano a parte, fuori dalle 200.
Dati salvati in `lab/exp19-g0-ci-gpu/dati/`.

## Aggregazione e soglie

- Quota = rapporto delle somme (somma dei secondi di categoria / somma delle durate), non media dei rapporti.
- Peso principale: per durata del job. Peso secondo: per durata × parte di GPU (job su N GPU intere: N; fetta MIG:
  GiB della fetta / GiB della scheda, per esempio 18/141 e 35/141 per H200; etichetta senza numero: 1).
- **24 GB:** si guarda il modello più grande del job (byte da Hugging Face; per i pesi finti o locali i GiB di
  "Model loading took" divisi per il numero di GPU del motore) e l'etichetta: sta in 24 GB se l'etichetta è
  "MIG 18GB" o L4 (24 GB), oppure se è su una scheda più grande ma il modello più grande è sotto 12 GB (NON VERIFICATO: si assume che pesi + cache KV + attivazioni stiano nel
  doppio dei pesi). "MIG 35GB" e multi-GPU: no. Quota per numero di job e per tempo.
- **Soglie (dal memo; A senza cache su tutti i 200 job, rapporto delle somme).** Ad = A alla banda di decisione: la
  mediana misurata nei registri se ci sono almeno 5 scaricamenti misurati, altrimenti 100 MB/s. A50 = A a 50 MB/s
  (cliente con rete lenta). Tabella completa, i casi si escludono e coprono tutto:
  - Ad ≥ 30% e almeno metà dei job (per numero) in 24 GB → **continua**;
  - Ad ≥ 30% e meno di metà in 24 GB → **continua senza fette** (GPU intere: le fette erano solo flessibilità);
  - Ad < 15% e A50 < 30% → **il metodo "pesi pronti" non vale**: per la regola 2 la risposta sull'idea 1 diventa
    "non c'è", da proporre a Mirco con i numeri (non la chiudo io);
  - ogni altro caso → **vicino**: si dice quanta banda o quanti modelli servirebbero per arrivare al 30%.

## Prove dei programmi

`script/test_misura.py` controlla il metodo 1 su registri finti scritti a mano: righe uguali da due GPU (una volta);
due motori in sequenza (sommati); job senza motore (2v e 3 a zero); registro `truncated` (escluso); riga senza ora
(saltata); barra di Hugging Face con `[00:05<00:00]` (intervallo di 5 s); sovrapposizione fra 2v e 3 (contata una
volta). Il confronto metodo 2 / metodo 1 è il controllo sui dati veri.

## Programmi

- `script/scarica.py`: elenco job e registri (solo GET pubblici, 1 s fra le richieste, fino a 4 nuovi tentativi con
  attesa crescente su 429 o errori di rete; se fallisce lo scrive e si ferma).
- `script/misura.py`: metodo 1 e conti. `script/misura2.awk`: metodo 2.
- Uscite in `risultati/`, risultato in `RISULTATI.md`.

## Cosa NON misura

- Quanto si paga.
- La banda vera di scaricamento dei clienti (intervallo dichiarato).
- Progetti senza cache su GitHub (non leggibili da qui).
