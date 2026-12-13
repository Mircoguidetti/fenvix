# I2 – Modelli piccoli addestrati al posto dei modelli di punta, pagati sul risparmio (candidato H1-A)

Ricercatore I2, 13/12/2026 sera. Istruzioni: `istruzioni-giro4.md` + `istruzioni-ricercatori.md`.
**Non passato da gstack né dal revisore esterno**: non vale come risultato finché la sessione principale non lo fa
passare (regola del CLAUDE.md). Ruolo: avvocato del diavolo, poi difensore.

## Pagine

**Lette per intero (43):** I2001 TechCrunch CoreWeave-OpenPipe, I2002 Sacra OpenPipe, I2003 SiliconANGLE Rubrik-Predibase,
I2004 Distil Labs "10x inference tax", I2005 OpenAI Model Distillation (2024), I2006 Cerebrium caso Distil Labs,
I2007 Latent Space wiki OpenPipe, I2009 Latent Space podcast "Why RL Won", I2010 Latent Space riassunto "Why OpenPipe
bet on RL", I2013 a16z LLMflation, I2015 Caplight Lamini, I2016 AWS Bedrock Model Distillation, I2018 catalogo prezzi
Inference.net, I2019 Inference.net caso Wynd Labs, I2022 YC Orchestra (ex Understudy), I2023 Distil Labs prezzi,
I2024 Distil Labs "how we work", I2025 Inference.net caso Gravity, I2026 Fireworks prezzi, I2027 Together prezzi,
I2028 Bedrock scheda Claude Haiku 5.5, I2029 Alhena "2B batte GPT-6", I2030 dev.to SLM in produzione 2026,
I2031 Wavect su Airbnb, I2032 Ertas margini lordi, I2034 Airbnb Tech Blog classificatori, I2035 Wavect recensione Jev,
I2036 Wavect OpenAI Decisions API, I2037 Ertas "Is fine-tuning dead?", I2038 Ertas spesa OpenRouter per compiti
strutturati, I2041 Ertas "Can you fine-tune Claude?", I2047 SiliconANGLE Applied Compute $350M, I2049 Toloka
self-serve, I2050 Oumi blog costi, I2051 ZenML/Modal da API a modelli addestrati, I2052 Orchestra risultati,
I2053 Orchestra "why", I2055 Orchestra llms.txt, I2056 Orchestra caso Cedar, I2057 TNW Google raddoppia i prezzi,
I2058 Forkast prezzi Gemini Flash 2027, I2059 24/7 Wall St su sondaggio CIO a16z, I2060 Data Phoenix Malted AI,
I2061 AWS Bedrock costo Custom Model Import.

**Lette in parte (dichiarato):** I2011 Epoch AI prezzi (letto tutto il testo dell'articolo e il metodo; le ~22.000
righe di dati del grafico no); I2040 OpenAI deprecations (letta la sezione fine-tuning e la tabella delle funzioni);
I2043 Anthropic Usage Policy (letta la data e la sezione "Do Not Abuse Our Platform"); I2044 OpenAI Terms (solo la
riga sui modelli concorrenti); I2045 OpenAI Services Agreement (clausola sugli usi vietati e definizione di
"Permitted Exception"). Non contano nel totale.

**Totale lette per intero: 43.** Ricerche WebSearch usate: 19 su 40.

**Bloccate (7):** I2014 Lamini blog (HTTP 000), I2017 AWS Builder "14x cheaper" (404), I2020 RuntimeWire su
Orchestra (paywall: letto solo l'attacco), I2021 Dealroom seed Orchestra (403), I2042 Mistral fine-tuning (404),
I2046 home Lamini (errore TLS), I2048 Predibase caso Checkr (403), I2054 Orchestra Cedar .md (404; letta la
versione HTML I2056).
**Scaricate e non lette (non contano):** I2008 arXiv LinkedIn "Efficient AI in Practice" (2.620 righe), I2012
(duplicato di I2011), I2033 CRV, I2039 Ertas guida migrazione.

Calcoli: `calcoli/I2_risparmio.py`, uscita `calcoli/I2_risparmio.out` (due metodi indipendenti).

---

## Cosa vendiamo e a chi (una riga)

A un'azienda che manda ogni giorno un compito ripetitivo (classificare, estrarre, instradare, rispondere in un formato
fisso) a un modello di punta, vendiamo un modello aperto piccolo addestrato su quel compito, servito su GPU pagate dal
cliente nel suo account, con un pilot a prezzo fisso e poi una percentuale del risparmio verificato.

---

## Parte 1 – Avvocato del diavolo: le prove che lo fanno cadere

**D1. Il fondatore di OpenPipe dice che proprio questo affare si è consumato.** OpenPipe faceva esattamente H1-A
("workflow-specific distillation") e i primi tre clienti arrivarono in un mese. Poi: "frontier-model prices kept
falling. Corbitt recalls repeated three- to fivefold reductions that eroded the savings argument" [fonte: I2010].
OpenPipe è passata all'apprendimento per rinforzo a gennaio 2025 ed è stata comprata da CoreWeave (10 dipendenti,
seed $6,7M) [fonte: I2007, I2001]. Nel podcast: "The rise and fall of fine-tuning as a business model" [fonte: I2009].
Il giudizio riportato: senza un vincolo che obbliga a un modello piccolo (voce in tempo reale, una GPU sola, cloud del
cliente) "fine-tuning remains a poor investment for most applications" [fonte: I2010].

**D2. I modelli piccoli chiusi sono crollati di prezzo: il risparmio "facile" se lo prende un cambio di modello,
senza addestrare nulla.** Haiku 5.5 costa $0,10 / $0,50 per milione di token, contro $1 / $5 di Haiku 4.5 [fonte:
E047]: 10 volte meno in una generazione. GPT-6 Luna $0,10 / $0,50 [fonte: I2018]. Menlo: "Frontier labs have cut
small-model prices by 80% or more" [fonte: H011]. OpenAI ha messo in vendita dal 22/10/2026 la Decisions API (classifica
e instrada) a $0,10 per milione di token in ingresso, uscita gratis [fonte: I2036]; Jev di TypeSafe $0,042, uscita
gratis [fonte: I2035]. Calcolo (`I2_risparmio.out`, metodo 1): su un compito da 1.200 token in / 150 out, un modello
nostro su 2 GPU H100 ($6.570/mese) batte Haiku 5.5 solo sopra ~2,1 milioni di richieste al giorno. Sotto, se Haiku 5.5
passa la soglia di qualità, il cliente risparmia di più cambiando modello gratis.

**D3. Le aziende serie se lo fanno in casa, e costa poco.** Airbnb ha uno strumento interno (GLOWC) per addestrare
classificatori: un modello da 2B pareggia i modelli di punta "at roughly 1% of the cost" [fonte: I2034]. Alhena ha
addestrato un 2B in 13-23 minuti su una H100, "one fine-tuning run cost under $2 of
GPU time" [fonte: I2029]. Toloka lo ha fatto per sé: da $15 a $0,80 per 1.000 CV [fonte: I2049]. Intercom "beating
frontier API performance at one-fifth the cost" [fonte: I2051]. Modal: l'addestramento supervisionato si fa in "300
lines of Python" [fonte: I2051]. Il mio calcolo: 20.000 esempi × 3 epoche costano $28 di addestramento LoRA su
Together (`I2_risparmio.out`).

**D4. Per classificare basta spesso un modello lineare, senza GPU.** Alhena: un TF-IDF + regressione logistica "recovers
70% to 72% of the improvement" e batte tutti i GPT-6 interrogati con prompt [fonte: I2029]. Wavect: 91,3% su Banking77
con un modello lineare addestrato in 10 secondi su un portatile [fonte: I2031]; Distil riporta 90,7% per Opus 4.6 sullo
stesso dataset [fonte: I2004] (set di test diversi: confronto indicativo). La parte "classificare" del candidato è la più
facile da rifare in casa.

**D5. La spesa delle aziende va ai modelli chiusi, non a quelli aperti.** Menlo: aperti "19% of usage" ma "4% of
spend" [fonte: H011]. Sondaggio CIO a16z (letto solo tramite 24/7 Wall St): quota aperti della spesa dal 19% all'11%,
budget LLM medio $7M l'anno [fonte: I2059]. "Model capability—not price—is proving to be the decisive competitive
advantage" e i compratori "trading up" [fonte: H011].

**D6. Distillare dalle risposte di Claude è vietato, e Claude è il 55% della spesa API.** Usage Policy Anthropic in
vigore dall'8/12/2026: vietato "Use outputs to train an AI model (e.g., 'model scraping' or 'model distillation')
without prior authorization from Anthropic" [fonte: I2043]. Anthropic ha il 55% della spesa API delle aziende [fonte:
H011]. OpenAI vieta di usare le risposte per "develop artificial intelligence models that compete with OpenAI" salvo
modelli "primarily intended to categorize, classify, or organize data", non distribuiti a terzi [fonte: I2045].
Quindi il metodo "il modello grande fa da maestro" è legale solo per classificatori su OpenAI, o con maestri aperti.

**D7. Molti concorrenti con molti soldi** (dettagli nella Parte 3): Applied Compute $100M di ricavi annui, valutazione
$3,25 mld [fonte: I2047]; CoreWeave, Fireworks, Together, Inference.net, AWS Bedrock, Distil Labs, Orchestra, Ertas,
Oumi, Toloka, Predibase/Rubrik, Malted AI.

**D8. Noi non abbiamo GPU.** Ogni prova vera di addestramento richiede GPU a pagamento (vedi Parte 6): serve il sì di
Mirko.

## Parte 2 – Difensore: le prove che lo tengono in piedi

**F1. I soldi ci sono e crescono, anche dopo il "fallimento" di OpenPipe.** Applied Compute (addestramento + inferenza
per aziende, con ricercatori che aiutano i clienti) ha passato $100M di ricavi annui in meno di 18 mesi, clienti
Microsoft e DoorDash [fonte: I2047]. Fireworks e Modal oltre $1 mld di ricavi annui ciascuno [fonte: H011]. Post-training
dal 6% al 10% dei costruttori, "91% of those who post-train" usano partner esterni [fonte: H011]. YC lo chiede
("Own Your Intelligence") [fonte: H002]. Il "fallimento" di OpenPipe è del 2024-25, con prezzi di punta in discesa;
la situazione dei prezzi del 2026 è diversa (F2).

**F2. In cima la curva dei prezzi non scende più, e in parte sale.** (risposta alla domanda sui prezzi 2024-2026)
- Discesa generale a parità di capacità: "10x every year" (a16z, 2021-2024) [fonte: I2013]; Epoch: da 9x a 900x
  l'anno, mediana 50x, accelerata dopo gennaio 2024 [fonte: I2011]; Ramp: prezzo medio per token -41% da marzo a
  settembre 2026 [fonte: E027].
- Ma il prezzo del modello **che le aziende usano davvero** non scende allo stesso modo: i più usati erano Sonnet 4.5
  ($3/$15) e GPT-5 ($1,25/$10), oggi sono Opus 5.5 ($4/$20) e GPT-6 Astra ($10/$60 secondo Menlo) [fonte: H011].
  Anthropic: Opus 4.5 / 4.6 / 4.8 / 5 a $5/$25, Opus 5.5 a $4/$20 [fonte: E047]: -20% in un anno.
- Aumenti veri: Google raddoppia Gemini 4 Carbon/Argon (da $2/$10 a $4/$20) e dal 1/1/2027 Gemini 3.8 e 3.6 Flash
  (da $0,75/$3,75 a $1,50/$7,50) [fonte: I2057, I2058]. "A doubling on the same model is a different signal" [fonte:
  I2057].
- Conclusione [deduzione]: la distanza di prezzo tra il modello di punta usato e un modello piccolo proprio si allarga:
  Distil stima Opus 5.5 a $8 per milione di token misti contro $0,04 di un 4B proprio [fonte: I2023] = 200 volte. Il
  rischio di D1 resta vero per il **gradino basso** (Haiku 5.5 -90%, D2), non per il gradino alto.

**F3. I modelli piccoli chiusi spesso non passano la soglia di qualità: lì l'addestramento serve.** Airbnb: "GPT-6
Luna ... is both slower and less accurate than Gemma4-31B"; il 2B addestrato passa da F1 0,563 a 0,902, al livello dei
modelli di punta, a 35 ms [fonte: I2034]. Alhena: 2B addestrato AUC 0,759 contro 0,634 di GPT-6 Luna e 0,625 di
GPT-6.2 Sol; un prompt migliore non chiude il distacco [fonte: I2029]. Distil: modelli 0,6-8B primi in 4 compiti su 8,
rango medio 3,2 contro 2,5 di Opus 4.6 [fonte: I2004] (benchmark del venditore). Toloka: F1 0,94 contro 0,93 del modello
di punta [fonte: I2049] (caso interno). È qui che il cliente non può "cambiare modello gratis".

**F4. I laboratori se ne sono andati: non lo regalano, l'hanno chiuso.** (risposta alla domanda "perché i fornitori di
modelli non lo fanno gratis")
- OpenAI: dal 15/12/2026 "will stop accepting new self-serve fine-tuning jobs"; dal 7/5/2026 chi non l'aveva mai usato
  non può più cominciare [fonte: I2040, pagina ufficiale]. Mistral: API di fine-tuning "deprecated"; Google: tolta
  dall'API Gemini a maggio 2025, resta su Vertex/Agent Platform [fonte: I2037, non verificato sulle pagine di Mistral
  e Google (I2042 bloccata)]. Claude: nessun fine-tuning; l'unica via (Claude 3 Haiku su Bedrock) è chiusa nel 2026
  [fonte: I2041]; la scheda Bedrock di Haiku 5.5 non elenca personalizzazione tra le funzioni [fonte: I2028].
- Perché: "Every fine-tune is a separate model the provider has to serve, version and eventually retire for one
  customer's traffic" [fonte: I2037, deduzione di Ertas]; OpenAI non dà un motivo [fonte: I2037]. In più Anthropic vieta
  la distillazione dalle sue risposte (D6): il laboratorio protegge il suo prezzo. [deduzione] Il motivo non è "non
  ci sono soldi": è che a un laboratorio conviene vendere token del modello grande.
- Chi invece lo fa quasi gratis: le **nuvole di inferenza**, perché guadagnano sulle GPU. CoreWeave: "Model
  Distillation has no separate fee", addestramento $2,70/ora GPU [fonte: E038]; Fireworks: addestramento gratis su due
  modelli fino al 7 gennaio [fonte: I2026]; AWS Bedrock Model Distillation "up to 75% less expensive ... less than 2%
  accuracy loss" (numero del venditore) [fonte: I2016]. Legano il cliente alle loro GPU: "sandboxes, serverless
  reinforcement learning and inference are CoreWeave-only services" [fonte: E038].

**F5. Il cliente può pagare le GPU nel suo account, senza GPU nostre.** AWS Bedrock Custom Model Import: il modello del
cliente gira nel suo account AWS, pagato a minuti per "Custom Model Unit", fatturato a finestre di 5 minuti [fonte:
I2061]. Fireworks Sovereign gira "on GPUs in your cloud account" [fonte: I2026]; Fireworks spegne le istanze ferme dopo
un'ora [fonte: I2026]. Distil e Ertas offrono anche "your cloud, your VPC, on-premises" [fonte: I2023, I2037]. Quindi
(risposta alla domanda "chi paga le GPU"): il cliente, nella sua bolletta cloud, che spesso è già un impegno di spesa
(Fireworks conta nell'impegno Azure [fonte: I2026]). Noi vendiamo solo software e lavoro.

**F6. La legge sui dati crea un metodo diverso utile (vedi Parte 5).** Alhena ha battuto GPT-6 addestrando sugli
**esiti** (il cliente è tornato a scrivere o no), senza etichette umane e senza un modello maestro [fonte: I2029].
Questo metodo è pulito rispetto al divieto di Anthropic (D6) e dà qualità che il modello di punta non ha: "The frontier
models are not short of intelligence. They are short of information" [fonte: I2029].

---

## Parte 3 – Domanda 1: chi lo vende già (pagine lette)

| Chi | Cosa fa davvero | Soldi / clienti | Prezzo e modello di prezzo |
|---|---|---|---|
| **Orchestra** (ex Understudy, YC S26) | "Orchestra is an inference cloud": il traffico del cliente passa da loro verso i laboratori, costruiscono prove in background, addestrano un modello aperto e lo promuovono quando batte il modello di punta [fonte: I2022] | $125.000 di YC (Dealroom, citato da I2020); caso Cedar: da $76,69 a $1,96 per 1.000 chiamate, -71% il primo giorno (con instradamento, prima di addestrare) e -83/-97,5% dopo [fonte: I2056] | Non pubblico. Guadagna sul traffico che passa da loro [deduzione da I2022]. Ha reso open source (MIT) lo strumento che crea prove locali dalle tracce [fonte: I2055] |
| **Distil Labs** (Berlino) | Piattaforma: descrizione del compito + 10-50 esempi, dati sintetici da **maestri aperti** ("we don't train on outputs from closed models"), modello 0,6-8B in meno di 12 ore [fonte: I2004, I2023] | Caso via Cerebrium: costo -50%, accuratezza da 83% a 92% [fonte: I2006]. Raccolta fondi non trovata | Self-service a consumo (SFT $0,10-0,50 per milione di token), PoC "per use case" di 3-4 settimane con ingegneri in sede, self-hosted con canone annuo; GPU dedicata H100 $4,50/ora [fonte: I2023, I2024] |
| **Inference.net** | Gateway + addestramento + servizio; "we didn't have to commit to anything" (Gravity) [fonte: I2025] | Wynd Labs: 17 volte meno [fonte: I2019]; Gravity: da 70B a 1B, costo ~10 volte meno, in meno di una settimana [fonte: I2025] (numeri del venditore) | Token a "0% markup" e abbonamenti [fonte: I2018] |
| **CoreWeave** (con OpenPipe e W&B) | Model Distillation dentro Forge: tracce → modello piccolo → traffico spostato a poco a poco [fonte: E038] | Società quotata; caso Method: 57,5% di vittorie testa a testa [fonte: E038] | Nessun costo separato; SFT $2,70/ora GPU; il resto a consumo sulle loro GPU [fonte: E038] |
| **Applied Compute** | Piattaforma di addestramento (RL asincrono, autodistillazione) + inferenza + ricercatori a disposizione + router Shift-1 [fonte: I2047] | $350M a $3,25 mld, >$100M di ricavi annui, Microsoft e DoorDash [fonte: I2047] | Non pubblico |
| **Fireworks / Together** | Addestramento + servizio. Fireworks Labs: "Forward-deployed researchers ... priced per engagement" [fonte: I2026]. Together LoRA da $0,34/M (4B) [fonte: I2027] | Fireworks >$1 mld di ricavi annui [fonte: H011] | Addestramento a token o GPU-ora; promozioni gratuite [fonte: I2026] |
| **AWS Bedrock** | Distillazione maestro → allievo, anche dai log di produzione [fonte: I2016]; Custom Model Import [fonte: I2061] | — | A consumo AWS |
| **Ertas AI** (Melbourne) | "Adaptive model endpoint": parte coi modelli di punta, passa al modello addestrato quando supera le prove, i casi difficili restano ai modelli di punta; modello di proprietà del cliente, nel suo cloud o on-premise; si addestra su "your team's feedback" [fonte: I2037, I2041] | Solo invito [fonte: I2037] | "Free audit", poi "A managed build is a fixed fee" [fonte: I2037] |
| **Oumi** | Piattaforma con agente che automatizza l'addestramento; inferenza gestita [fonte: I2050] | — | Non letto |
| **Toloka** | Self-service: carichi un JSONL e un budget, ricevi l'adattatore LoRA; anche "gisting" del prompt [fonte: I2049] | Caso interno -94% (da $15 a $0,80 per 1.000 CV) [fonte: I2049] | GPU-secondi effettivi [fonte: I2049] |
| **Predibase** (Rubrik) | Fine-tuning LoRA, LoRAX per migliaia di adattatori su una GPU [fonte: I2003] | Comprata per $100-500M (CNBC citata) dopo ~$28M raccolti [fonte: I2003] | Non letto (I2048 bloccata) |
| **Malted AI** | Piattaforma di distillazione per modelli di dominio [fonte: I2060] | £6M seed (2024) [fonte: I2060] | Non letto |
| **Lamini** | Piattaforma per addestrare modelli in casa | $25M, ultimo round maggio 2024 [fonte: I2015]; sito irraggiungibile oggi (I2046): stato attuale non verificato | — |
| **Decisioni tipizzate** (OpenAI Decisions API, Jev, Cloudflare Clef) | Non addestrano: un modello unico che restituisce scelte e probabilità [fonte: I2035, I2036] | OpenAI generale dal 22/10/2026 [fonte: I2036] | $0,10/M (OpenAI), $0,042/M (Jev), uscita gratis [fonte: I2035, I2036]. Concorrente diretto per la parte "classificare/instradare" |

**Chi si fa pagare a percentuale del risparmio in questo settore:** non trovato (cercato con una ricerca apposta e nelle
pagine prezzi di Distil, Fireworks, Together, Toloka, Ertas, Orchestra). LeanLM cita il modello "percentage of realized
savings" senza nomi [fonte: E018]. Non trovato ≠ non esiste.

Nota su H1: H1 diceva "Fireworks/Together lo regalano per vendere inferenza [non verificato]". Ora **verificato in parte**:
CoreWeave senza costo separato, Fireworks gratis in promozione [fonte: E038, I2026].

## Parte 4 – Domanda 2: i clienti se lo fanno in casa?

Sì, quelli grandi e tecnici: Airbnb (strumento interno GLOWC) [fonte: I2034]; Alhena [fonte: I2029]; Toloka [fonte:
I2049]; Intercom [fonte: I2051]; Ramp e Notion lo hanno fatto per compiti stretti (secondo Sacra) [fonte: I2002]; Uber
cambia modelli da sola [fonte: E024]. Costo dell'addestramento trascurabile (da <$2 a decine di $) [fonte: I2029,
`I2_risparmio.out`].
Ma: "Setting up training is estimated to take at least a couple of weeks from a competent engineer" [fonte: I2010]; la
migrazione a una base nuova è "a quarter of work, not a sprint" [fonte: I2030]; il modello va riaddestrato quando i dati
cambiano, altrimenti "slow drift" [fonte: I2030]; Semafor: le grandi aziende lo fanno da sole, startup e PMI no [fonte:
B022]. Il 91% di chi fa post-training usa partner esterni [fonte: H011].
[deduzione] Il cliente giusto non è Airbnb: è un'azienda nata sull'AI con margini bassi e senza squadra ML (Cedar
"basically margin negative" con Opus [fonte: I2056]).

## Parte 5 – Domande 3, 4, 5: chi paga, quanto vale, difendibilità, perché noi

**Chi paga e chi firma.** Il fondatore/CTO di un'azienda nata sull'AI con la bolletta dei token come prima voce di
costo. Esempi letti: Cedar avrebbe speso "upwards of $2.5M per month on inference" [fonte: I2056]; Polsia $1,2M al mese
[fonte: B022]; margine lordo medio dei prodotti AI 45% nel 2025 (ICONIQ, citato) [fonte: I2032].

**Quanto vale (calcolo `calcoli/I2_risparmio.py`, due metodi, $/mese, compito tipo 1.200 token in / 150 out):**

| Richieste/giorno | Opus 5.5 (M1) | Opus 5.5 (M2) | Haiku 5.5 (M1) | Modello nostro, 2 H100 | Risparmio vs Opus | 20% a noi |
|---|---|---|---|---|---|---|
| 100.000 | 12.000 | 14.978 | 315 | 6.570 | 5.430 | 1.086 |
| 1.000.000 | 120.000 | 149.784 | 3.150 | 6.570 | 113.430 | 22.686 |
| 10.000.000 | 1.200.000 | 1.497.840 | 31.500 | 6.570 | 1.193.430 | 238.686 |

- I due metodi danno lo stesso ordine di grandezza (M2/M1 = 1,25 su Opus; compiti diversi).
- Pareggio contro Opus 5.5: ~55.000 richieste/giorno. Contro Haiku 5.5: ~2,1 milioni/giorno.
- [deduzione] Il prodotto vale **solo** dove Haiku 5.5 / Luna / Decisions API non passano la soglia di qualità e il
  cliente oggi paga un modello di punta. Lì, a 1 milione di richieste al giorno su un solo compito, il 20% del
  risparmio vale ~$22.700 al mese per cliente. Dove Haiku basta, il risparmio lo prende un cambio di modello gratuito
  (e quello è il candidato E-7 del tema E).
- Limiti: prezzi di listino senza sconti; capacità GPU misurata dal venditore su un altro compito (222 richieste/s
  [fonte: I2004]); 2 GPU sempre accese (con spegnimento automatico o Bedrock a minuti il costo fisso scende [fonte:
  I2026, I2061]).

**Quanto è grande il mercato giusto** (solo la riga sopra). Su OpenRouter classificare + estrarre + trasformare =
20,8% della spesa classificata, con 75-87% della spesa dei primi 10 modelli su modelli chiusi di punta, minimo
$12,1M in 30 giorni sul solo OpenRouter [fonte: I2038]. Non ho trovato quante aziende spendono oltre ~$10.000 al mese
su un solo compito ripetitivo: [non trovato, cercato in Menlo, a16z, Ramp, ICONIQ citato].

**Difendibile contro "lo rifaccio con Claude e open source"?** Debole sulla tecnica (D3, D4). Cosa non si copia
facilmente [deduzione]: (a) la pipeline che trasforma gli **esiti** del cliente (ticket chiuso, campo corretto
dall'utente, CRM aggiornato giusto) in etichette, che richiede accesso ai suoi sistemi; (b) il lavoro continuo: rifare
prove e modello a ogni nuova base, il compito che YC descrive "carry all of it forward with each new base model"
[fonte: H002]; (c) il rischio preso su di sé (si paga solo se la bolletta scende).

**Domande da investitore.**
- *Perché un'azienda compra noi e non Orchestra/Distil/Inference.net?* Risposta onesta di oggi: tutti loro guadagnano
  sulle GPU o sul traffico che passa da loro (Orchestra è "an inference cloud" [fonte: I2022]; Distil fattura le ore GPU
  [fonte: I2023]; CoreWeave lega alle sue GPU [fonte: E038]). Noi non vendiamo calcolo: consigliamo anche "resta su
  Haiku 5.5" quando basta, e prendiamo solo una parte del risparmio. **Ma Ertas fa quasi lo stesso** (cloud del
  cliente, modello del cliente, casi difficili ai modelli di punta, prezzo fisso) [fonte: I2037]: la differenza con Ertas
  è solo il prezzo a percentuale. Non basta da sola (lo diceva già E-7).
- *Cosa facciamo in più (metodo diverso, stile Olix)?* Proposta da provare, non provata:
  1. **Addestrare sugli esiti del cliente, non sulle risposte del modello grande.** Pulito rispetto al divieto di
     Anthropic (D6), e dà più qualità del modello di punta su quel compito (Alhena AUC 0,759 contro 0,625-0,654 dei GPT-6 [fonte:
     I2029]). Chi distilla dalle risposte di Claude senza autorizzazione espone il cliente a una violazione della Usage
     Policy [deduzione; non so se Orchestra o altri abbiano un'autorizzazione].
  2. **Ottimizzatore neutrale per compito**: per ogni compito sceglie la cosa più economica che passa la soglia tra
     modello lineare, Decisions API/Haiku, modello aperto addestrato. Gli altri hanno interesse a far addestrare e
     ospitare da loro.
  3. **Zero GPU nostre, bolletta nel cloud del cliente** (F5), pagati solo sul risparmio misurato dalla sua fattura.
- *Perché saremmo più forti?* Oggi non lo siamo: 13 concorrenti con soldi e clienti. Un vantaggio possibile [deduzione]:
  un verticale dove gli esiti stanno in sistemi standard (helpdesk o CRM), così la pipeline degli esiti si riusa da un
  cliente all'altro. Da provare.

## Parte 6 – Domanda 6: cosa va testato (il prodotto non è finito con la ricerca)

1. **Gratis, su questa macchina (CPU):** su 3-4 dataset pubblici di classificazione/estrazione, misurare dove un modello
   lineare o un piccolo encoder arriva vicino ai punteggi dei modelli di punta pubblicati da Distil [fonte: I2004].
   Serve a sapere quali compiti NON vale la pena vendere (quelli che il cliente rifà in 10 secondi).
2. **Gratis:** ripetere il conto di `I2_risparmio.py` con i token reali di 2-3 casi pubblici (Cedar, Gravity, Wynd)
   per vedere in quanti casi Haiku 5.5 renderebbe inutile l'addestramento.
3. **Con spesa (serve il sì di Mirko, ordine di $50-200):** addestrare un modello aperto 2-4B con LoRA su 2 compiti dove
   Luna/Haiku perdono qualità, con etichette da esiti o da maestro aperto; confronto con Haiku 5.5 e Opus 5.5 via API
   sullo stesso test. Ipotesi da provare: stessa qualità di Opus al costo previsto dal calcolo.
4. **Con un cliente vero (serve il sì di Mirko):** pilot in ombra su un compito, base di confronto scritta prima nel
   contratto (cosa si paga oggi e quale modello alternativo gratis il cliente potrebbe usare), poi percentuale.
5. **Rischio legale:** leggere per intero i termini commerciali di Anthropic e OpenAI (qui letti solo in parte) per
   capire cosa è permesso al cliente e a noi.

## Parte 7 – Verdetto: **regge con condizioni**

Non cade: il mercato è provato con soldi veri (Applied Compute $100M di ricavi annui [fonte: I2047], Fireworks e Modal
>$1 mld [fonte: H011], Cedar e Polsia con bollette da milioni [fonte: I2056, B022]), i laboratori hanno lasciato il
campo (F4), e in cima i prezzi non crollano più (F2). Il caso OpenPipe (D1) colpisce il gradino basso, non quello alto.

Condizioni (tutte da provare):
1. Solo compiti dove Haiku 5.5 / GPT-6 Luna / Decisions API **non** passano la soglia di qualità, con volume sopra il
   pareggio (~55.000 richieste/giorno contro Opus 5.5; il calcolo va rifatto per ogni compito).
2. Addestramento su esiti del cliente o con maestri aperti, mai sulle risposte di Claude senza autorizzazione (D6).
3. GPU pagate dal cliente nel suo account (F5); noi software e lavoro.
4. Base di confronto per la percentuale scritta nel pilot, onesta (D2): altrimenti il cliente contesta la quota.
5. Serve un modo diverso più forte del solo prezzo a percentuale, perché Ertas fa già quasi tutto il resto. Il
   candidato più promettente è "addestrare sugli esiti" in un verticale: **da provare con il test 3**.

Rischio principale che resta: il prossimo taglio di prezzo dei modelli medi (come Haiku -90% [fonte: E047]) sposta
altri compiti nella zona "basta cambiare modello", dove noi non serviamo.

## Cosa non ho potuto verificare

- Quante aziende spendono più di ~$10.000 al mese su un solo compito ripetitivo: nessun dato pubblico trovato.
- Tutti i risparmi dei venditori (Cedar -83%, Gravity 10x, Wynd 17x, Toloka 18x, Distil 100x, Bedrock -75%, Intercom
  1/5): numeri dei venditori o casi interni, non verificabili.
- Il sondaggio CIO a16z (19% → 11%, $7M di budget medio): letto solo tramite 24/7 Wall St (I2059).
- Mistral e Google che lasciano il fine-tuning: solo da Ertas (I2037); la pagina Mistral (I2042) dava 404. OpenAI invece
  è verificato sulla pagina ufficiale (I2040).
- Se Orchestra, Inference.net o CoreWeave abbiano autorizzazioni di Anthropic/OpenAI per distillare: non verificabile.
- Prezzi e clienti di Orchestra, Applied Compute, Oumi, Malted: non pubblici.
- Stato attuale di Lamini: sito irraggiungibile, nessuna notizia dopo il 2024 trovata.
- Errore in una fonte: Oumi (I2050) ripete "$3.4 billion" di budget R&D di Uber, già segnato come sbagliato nel tema E
  (era il 3,4%) [fonte: E023]. Oumi non è affidabile su quel punto.
- Capacità GPU (222 richieste/s) misurata da Distil su Text2SQL: per altri compiti va misurata.
- Nessuna prova fatta da me: niente GPU né chiavi API (spese, servono il sì di Mirko).
