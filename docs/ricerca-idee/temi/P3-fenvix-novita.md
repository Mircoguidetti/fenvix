# P3 – Fenvix: novità dal 1/11/2026 (ScaleOps, Kubernetes, piattaforme di sandbox)

Ricercatore: P3, giro 11, 13/12/2026. Ruolo: prima avvocato del diavolo, poi difensore.

**Pagine lette per intero (nuove): 38** — P3003-P3012, P3014-P3022, P3025-P3038, P3041, P3044, P3045, P3048, P3049.
Lette in parte: P3039 (note di rilascio AgentCore, solo novembre-dicembre), P3042 (Qovery, righe 1-260 su 597), P3050 (Telnyx, fino a "Fork").
Riletta per intero una fonte già presente: G3018 (blog Google su Agent Compute Engine).
Doppioni (già in fonti, non contati): P3001 (=G1003), P3002 (=G3004), P3013 (=G2042), P3043 (=G1037: diff vuoto, pagina invariata).
**Bloccate: 3** — P3040 (itnext 403), P3046 (dealroom 403), P3047 (towardsai 403; la fonte primaria è G3018).
Scaricate e non lette: P3023, P3024 (non usate).
Ricerche usate: 21 su 40. Calcolo: `calcoli/P3_ram_ferma.py` e `.awk` (uscite `.py.out`, `.awk.out`, coincidono).

**Cosa vendiamo e a chi.** `fenvixd`: programma su ogni server che libera la RAM delle sandbox degli agenti AI mentre aspettano il modello o l'utente, guidato dai segnali dell'agente; a chi fa girare o ospita quelle sandbox (app builder, agenti di codice, piattaforme di sandbox). La nicchia rimasta dal memo (sezione 4) sono le **attese corte del modello dentro il turno**: 15-26% del tempo acceso (`lab/exp8-tracce/RISULTATI.md`).

---

## Avvocato del diavolo

### 1. Chi lo fa già (novità dal 1/11/2026)

**ScaleOps.** Nessuna novità trovata dopo il 26/11/2026: l'elenco del blog non ha articoli più recenti [fonte: P3025]; nessun annuncio di swap su GKE o AKS, nessun cliente nuovo nominato per la funzione agenti, nessun prezzo nuovo. I clienti pubblici restano quelli del 2025 (Wiz, DocuSign, Rubrik, Coupa, Grubhub, Chewy…) [fonte: P3026]. Quindi i rilievi di G1/J5 restano validi così come sono.

**Google Agent Compute Engine (ACE): fa già esattamente la nicchia, dentro Google.** "The moment an agent finishes executing a tool call and enters the 'thinking' phase of the agentic loop, the sandbox signals that no active commands or background tasks are in flight. The host immediately transitions that sandbox from active to idle via a fast checkpoint-and-restore model … consuming zero active resources on the host" [fonte: G3018]. È proprio "liberare la RAM durante l'attesa del modello, guidato dal segnale dell'agente". In più ha "active memory reclaim and compression" e pagine condivise tra microVM [fonte: G3018]. Era già in G3, ma il memo non lo mette come concorrente diretto della nicchia: va messo.

**Blaxel (comprata da Baseten il 10/9/2026 [fonte: P3033]).** "Sandboxes scale to zero after about 5 seconds of inactivity and resume from standby in roughly 25ms" [fonte: P3031]. Documenti più vecchi dicevano ~15 s [fonte: P3035, P3036]; G3 riporta 15 s [G3021]: **da aggiornare a ~5 s**. L'inattività è "nessuna connessione attiva" [fonte: P3035]. Se l'harness sta fuori dalla sandbox, ogni attesa del modello più lunga di ~5 s è già liberata, con ripresa a 25 ms.

**AWS AgentCore Runtime V2.** "Reclaims memory within minutes of the agent releasing it", fino a "68 percent less memory consumed per session", Zuora ~60% di memoria in meno [fonte: P3037]; recupera la memoria fredda e fa pagare la memoria usata [fonte: P3038]; **da dicembre 2026 V2 è il default per i nuovi runtime** [fonte: P3039]. In arrivo sospensione con snapshot della memoria [fonte: P3038].

**Google Agent Substrate (open source, Apache 2.0, CNCF Sandbox, k8s 1.36/1.37).** "When the turn finishes, Substrate snapshots the actor" [fonte: P3042] — sospende a fine turno, non dentro il turno. Conferma J5.

**Fly Sprites.** Dopo ~30 s senza attività va in "warm suspend", sveglia in 100-500 ms; si paga la memoria usata [fonte: P3018, P3008].

**Open source.** TideSand: articolo su arXiv del 9/12/2026 sul "multiplexing" delle sandbox [fonte: P3049] (già in G4 come G4002).

**Componenti esterni comprati?** No: si comprano aziende intere — Baseten-Blaxel [fonte: P3033], OpenAI-Ona/Gitpod [fonte: P3045], LiveKit-Loophole Labs [fonte: P3033]. Nessun acquisto di un componente "libera RAM" trovato.

### 2. I clienti se lo fanno in casa
Google lo ha fatto in casa (ACE) [fonte: G3018], AWS pure (AgentCore V2) [fonte: P3037], Blaxel pure [fonte: P3031]. Google pubblica anche come farlo con Kubernetes: parcheggio con 2 min di inattività, ~40% di nodi in meno a 2 prompt/ora, solo 4% a 4 prompt/ora [fonte: P3003]. Sopra ~4 prompt/ora conviene un pod per sessione sempre acceso [fonte: P3003]. Un'analisi esterna dice che il costo evitabile più grande è la sandbox lasciata accesa di notte, non le inefficienze tra un turno e l'altro [fonte: P3041].

### 3. Chi paga e quanto vale
Le piattaforme che fanno pagare la memoria **assegnata** finché la sandbox è accesa (E2B [fonte: P3007], Vercel [fonte: P3022], Cloudflare [fonte: P3027], Daytona, Modal [fonte: P3008]) non hanno motivo di ridurre la bolletta del cliente; un risparmio interno resta margine loro [deduzione].

### 4. Kubernetes (1.35-1.38)
Niente in 1.36-1.38 toglie il limite "pod con swap: cambio di memoria solo con riavvio". 1.37 aggiunge la prelazione per il resize in-place (alpha) [fonte: P3005]: rende più sicuro "abbasso la richiesta quando è ferma, la rialzo al risveglio" per chiunque, ScaleOps compreso. 1.37 Memory QoS beta: il kubelet rimette `memory.high` al valore suo a ogni resize o riavvio [fonte: P3015] — un demone che scrive nei cgroup può essere sovrascritto. 1.38 (previsto 16/12): pod con richiesta=limite a livello di pod non ricevono swap [fonte: P3014]. AKS: ancora nessun parametro di swap per pod [fonte: P3044].

---

## Difensore

1. **Nessuno vende la nicchia come componente per server propri.** ACE è solo Google, con l'anteprima annunciata "in the coming months" [fonte: G3018 r.240]; AgentCore V2 solo AWS e lavora in "minuti" [fonte: P3037]; Blaxel/Baseten è una piattaforma, non un pezzo da installare [fonte: P3031]. Chi ha i propri server (Kubernetes o no) non può comprare nessuno dei tre. ScaleOps: solo EKS, senza segnali dell'agente (G1/J5, nessuna novità [fonte: P3025]).
2. **Le piattaforme principali non lo fanno dentro il turno.** E2B: la pausa costa ~4 s per GiB più ~1 s di ripresa [fonte: P3017] → 17 s per una sandbox da 4 GiB [calcolo P3_ram_ferma], più lunga della maggior parte delle attese del modello (preavviso mediano 1,2 s, `lab/exp8-tracce`). Fly: ~30 s [fonte: P3018]. Daytona: 60 min di default [fonte: P3021]. Cloudflare: memoria pagata finché l'istanza gira, niente pausa della memoria [fonte: P3027]. Modal: lo snapshot di memoria chiude la sandbox, è alpha [fonte: P3030]. Substrate: solo a fine turno [fonte: P3042]. OpenAI Agents API: dice "un evento di idle da solo non è un segnale sicuro per spegnere" e lascia tutto all'applicazione [fonte: P3048] — cioè serve proprio un pezzo che sappia quando è sicuro.
3. **Il limite di Blaxel.** Conta le connessioni [fonte: P3035]: se l'agente gira dentro la sandbox, la sua connessione verso il modello la tiene "attiva" [deduzione, non verificato con una prova]. E le attese sotto ~5 s non sono coperte.
4. **La memoria è la parte grossa della bolletta.** Esempio ufficiale Vercel: memoria 76,8% del costo [fonte: P3022; calcolo P3_ram_ferma]; Fly: "memory dominates almost everywhere" [fonte: P3008].
5. **Chi paga davvero la RAM ferma e quindi può comprare:** chi la regala o la vende a consumo — Upstash Box dà la memoria gratis e fa pagare la CPU attiva [fonte: P3009]; Fly Sprites e AgentCore V2 fanno pagare la memoria usata [fonte: P3008, P3038] — e chi fa girare le sandbox sui propri server (app builder, agenti di codice). Per loro ogni GiB liberato è costo in meno [deduzione].

### Quanto vale (calcolo, `calcoli/P3_ram_ferma.*`, rifatto in awk)
Cosa si conta: prezzo di listino della memoria di una sandbox da 4 GiB × quota attese modello (15-26%). Sono **prezzi di listino**, non il costo vero del server della piattaforma (più basso; non trovato).

| Listino | 4 GiB/ora | 26% attese | 1000 sandbox accese 730 h/mese, 26% |
|---|---|---|---|
| Cloudflare | $0,036 | $0,009 | $6.833 |
| E2B | $0,065 | $0,017 | $12.299 |
| Vercel | $0,085 | $0,022 | $16.095 |
| Modal | $0,096 | $0,025 | $18.221 |
| Blaxel (attiva) | $0,166 | $0,043 | $31.431 |

Lettura: per 1000 sandbox sempre accese la nicchia vale ~$7-31 mila/mese a prezzi di listino; meno al costo vero. Controllo Google: 16 → 9 nodi = 43,8% [calcolo], coerente con "~40%" [fonte: P3003].

---

## Risposte 1-7

1. **Concorrenti:** ACE (Google, anteprima annunciata nei prossimi mesi, fa la nicchia esatta dentro Google) [G3018]; AgentCore V2 (AWS, minuti, default da dicembre) [P3037, P3039]; Blaxel/Baseten (~5 s, 25 ms) [P3031]; ScaleOps (EKS, nessuna novità, $4.167/mese + $9/unità da G1). Prezzi della RAM: tabella sopra.
2. **In casa:** sì per i giganti (Google, AWS) e per Blaxel; Google pubblica la ricetta Kubernetes [P3003]. Per un'azienda media nessuno strumento pronto trovato.
3. **Chi paga:** il responsabile infrastruttura di chi ospita sandbox sui propri server, o piattaforme che fanno pagare la memoria usata. Valore: tabella sopra (prezzi di listino, da rifare con i costi del cliente).
4. **Difendibile contro "lo rifaccio con Claude e open source"?** Debole: la tecnica (checkpoint, reclaim) è nota e Google la descrive [G3018]. Resta difendibile solo con numeri misurati di densità a latenza bassa (prova 6) e con l'integrazione con i segnali dell'harness [deduzione].
5. **Domande da investitore:** "Google e AWS lo danno già incluso: perché un cliente compra voi?"; "le attese sotto 5 s valgono davvero, visto che Blaxel copre sopra 5 s?"; "quanto vale al costo vero dei server, non a listino?".
6. **Da testare:** (a) distribuzione delle durate delle attese del modello (oggi in `tracce.txt` c'è solo la quota) — quanto tempo cade sotto 5 s e sotto 30 s; (b) se una sandbox Blaxel con agente dentro va in standby durante un'attesa del modello (non verificato: serve un account, non fatto per le regole); (c) prova 6: densità con ripresa sotto ~100 ms.
7. **Verdetto: regge con condizioni (più debole di prima).** Condizioni: clienti con server propri (non Google/AWS gestiti), attese del modello sotto ~5-30 s, ripresa sotto ~100 ms misurata in prova 6. Non "cade": nessuno vende la nicchia come componente per server propri, e le piattaforme principali (E2B, Daytona, Cloudflare, Vercel, Modal, Fly) non la coprono [fonti sopra].

## Correzioni alle schede esistenti
- G3: Blaxel standby ~15 s → la pagina prezzi ora dice ~5 s [P3031].
- Memo sezione 4 / J5: aggiungere ACE come concorrente diretto della nicchia "attese del modello" [G3018]; AgentCore V2 ora default [P3039].
- J5 "Substrate sospende a fine turno": confermato [P3042].

## Cosa non ho potuto verificare
- Costo vero del server per GiB delle piattaforme (solo listini pubblici trovati).
- Se l'agente dentro una sandbox Blaxel blocca lo standby (servirebbe una prova con account).
- Data dell'anteprima di ACE (annunciata "in the coming months", G3018 r.240): cercata, non trovata (P3047 bloccata).
- Distribuzione delle durate delle attese del modello: non esiste nei dati del progetto.
