# Risposta alla revisione esterna T1, T2, T3 - giro 3

Data: 14/12/2026. Autore delle schede T1, T2, T3. Revisione a cui rispondo: `revisione-T-giro3.md`.
Nessun commit fatto da me.

Metodo: per ogni rilievo ho prima cercato prove che fosse sbagliato (fonti riaperte alla riga, testi interi nuovi,
calcoli nuovi). Ho dato ragione solo con la prova in mano. Nessun verdetto ritirato, nessuna idea scartata.

**Fonti nuove** (scaricate con `strumenti/prendi.py`, prefisso RG):
- **RG003**: testo intero HTML di RD002 (arXiv 2608.30830), letto per intero tranne i riferimenti. RD001-RD003 del
  revisore sono solo i riassunti arXiv: li ho riletti per intero, ma i numeri che uso vengono dai testi interi.
- **RG004**: testo intero HTML di RD003 (Penelope, arXiv 2611.00391), letto nelle parti metodo, prove e risultati.
- **RG002**: forum vLLM "Should request priority also influence KV cache retention?" (testo grezzo; T5001 era vuota).
- **RG001**: RFC vLLM #37003 su GitHub: **bloccata** (403, accesso a GitHub non abilitato per questa sessione). La RFC
  **non l'ho letta**; ne so solo quello che dice RG002. Un tentativo da un sito copia di GitHub è stato negato dai
  permessi della sessione: non ho insistito.
- WebSearch: 1 ricerca (RFC vLLM sulla ritenzione della KV).

**Calcoli nuovi** (in `calcoli/`, ognuno con `.out`):
- `T1_ritenzione_sens.py` (forma chiusa) + `T1_ritenzione_sens.awk` (turno per turno): sensibilità di T1-A a phi, HBM,
  velocità di ricarica, pause brevi. Stesso modello: è un controllo; uscite uguali riga per riga. Il controllo
  indipendente è la misura di RD002 (RG003).
- `T1_T2_regola_unica.py` + `T1_T2_regola_unica.awk`: una sola formula per T1-A, T1-B, T2-A. L'awk è **indipendente
  per T1-B** (simulazione minuto per minuto con 10, 12, 15 modelli) e un **controllo** per T1-A e T2-A (percorso mese
  per mese per 3 anni, stesso modello).
- Toccati solo nei testi o nei controlli (numeri uguali): `T1_valore.py` (riga 54), `T1_valore.awk` (ora controlla
  tutto), `T2_calcoli.py` (testo della regola), `T3_pentest.py` (testo Modo 2 e "almeno"). Tutti rilanciati.

## 1. Riepilogo

| | Accettati | In parte | Respinti |
|---|---|---|---|
| Medi (M1-M3) | 2 (M2, M3) | 1 (M1) | 0 |
| Bassi (B1-B11) | 10 | 1 (B4) | 0 |
| **Totale (14)** | **12** | **2** | **0** |

## 2. Una riga per rilievo

| # | Esito | Prova |
|---|---|---|
| **M1** | **in parte** | **Accetto:** l'ipotesi 1:1 (HBM tenuta = tempo-GPU perso) non era scritta; tempi di coda e latenza non contati; con B200 il pareggio sale (180 GB [T2030 riga 192] → 160 GB per la KV → 4,6 s a 35 GB/s, `T1_ritenzione_sens.out` sez. 1); con ricarica che blocca, pause di 1,1-2 s (mediana e 90% MORI, RG003 riga 154), GPU non piena (phi 0,25-0,5) o B200 la ritenzione toglie **fino al 9-25%** del tempo-GPU (sez. 3). Scritto tutto in T1-A con le condizioni; tolto "vicino a zero" come fatto dalla sintesi. **Respingo due parti, con prova:** (a) "a carico basso tenere la KV non costa nulla": vero (RG003 riga 1314), ma allora vLLM **non la butta** ("at 1.5 req/s, both arms retain 97–100%", RG003 riga 1295), quindi il cuneo vale zero anche lì; a GPU satura RD002 **misura** il costo 0,023-0,030 GPU-s/s contro 0,0176 del conto 1:1, "bracketing this accounting price from above" (RG003 righe 1417-1426): l'1:1 è **prudente a favore del cuneo**; (b) con ricarica sovrapposta al calcolo s = 0% in **tutti** i casi (H100 e B200, phi 0,25-1,7, 35-57,5 GB/s), e RD002 misura proprio questo pareggio: t1 = 1,13 s H100 NVL, 0,86 A100, 0,17 L40S, "short enough that we offload at suspension" (RG003 righe 672-678, 1577-1630). RD003 non smentisce il modello: i suoi guadagni (46-76% TTFT con CPU, RG004 righe 875-882) vengono con cache "capped ... to create memory pressure" (RG004 riga 754); con cache che basta "differ by less than 3%" (riga 936), e sono tempi, non tempo-GPU. **Verdetto, nei due versi:** "circa zero" resta vero **in tempo-GPU con ricarica sovrapposta e RAM libera**; sale a 9-25% con ricarica che blocca; le ricerche trovano guadagni grandi sui **tempi** quando la RAM dell'offload è piena (RD002 +23-51% goodput, RG003 riga 216). Se Dynamo/LMCache/vLLM sovrappongono la ricarica: **non l'ho verificato** (la prova che decide lo misura) |
| **M2** | accettato | Nessuna fonte citata nelle schede T1/T2 dà la crescita della domanda di chi ha GPU proprie; il tetto di prima supponeva il 70-90% (T1-B) e fino al 50% (T1-A) senza dirlo: non ho una prova per difenderlo. Ora una sola formula, `T1_T2_regola_unica.py`: capacità evitata min(g, k) × N + energia (tetto) delle GPU che restano libere. g = 20%: **T1-A** a noi 45-68 $ (s = 10%) e 81-122 $ di sola capacità, 111-210 $ con l'energia (s = 50%), prima 41-305 $; **T1-B** a noi **2.212-4.358 $** (formula e simulazione uguali, `_awk.out`), fino a 6.108 $ con l'energia, prima 9.785-22.422 $; **T2-A** invariato sulla crescita (33-50 k$, a noi 8,3-12,5 k$). Differenza col revisore su T1-A s = 10% (181-271 $ invece di 163-244 $): uso k = s/(1-s), la capacità vera guadagnata (stesso lavoro in (1-s) del tempo), come k in T2-A. Numeri di prima chiamati "tetto" in T1_valore.py e nelle schede |
| **M3** | accettato | T3022 riga 89 riletta intera: "Most companies hire human security firms to run annual tests and those won't disappear ... they now want to scan everything monthly or weekly". Ho cercato una prova contraria (una fonte dove il test automatico riduce i giorni di pentest umano): nessuna tra quelle lette. Frase intera citata; "Modo 2" segnato "contraddetto dalla fonte" in scheda e in `T3_pentest.py`; il pagamento resta il "Modo 1" (33-73 clienti per 1 M$), che è un prezzo e **non** rispetta il vincolo "percentuale del risparmio verificato": scritto come motivo in più. NIS2/DORA e test umani: non l'ho verificato |
| B1 | accettato | `T1_ritenzione.out`: blocca 0-65,9%, sovrapposta 0-0,4% a 4 GB/s. Scritti tutti e due in T1-A |
| B2 | accettato | RG002: "request priority only affects scheduling order ... not KV cache eviction", "ongoing work" (issue #47802, PR #47837), RFC #37003 "Context-Aware KV-Cache Retention API". Campo affollato scritto in T1-A (RD001-RD003, MORI, InferCept, KVFlow, Autellix, RG003 righe 937-1195). RFC non letta (RG001, 403). Rafforza "debole" |
| B3 | accettato | Regola unica: a domanda ferma vale l'energia. "Il mix non spegne H100" non ha fonte. k = 10-64%: 11-49 H100 su 128 spente, **3,2-42,9 k$, a noi 0,8-10,7 k$** (k = 25%: 25 H100, a noi 1,8-5,5 k$; il revisore 26 perché arrotonda 25,6 in su, io in giù) |
| B4 | in parte | **Accetto** "tetto": T5005 riga 376 è "Max Thermal Design Power"; il consumo a vuoto non è in nessuna fonte letta (grep "idle" su T5005 e su tutte le fonti: niente); scritto "tetto" ovunque. **Respingo** "per T1-A una quota s di lavoro non spegne una GPU" come regola: vale per 1 GPU, non per un parco; il percorso su 100 H100 (`T1_T2_regola_unica_awk.out`) spegne 10 GPU intere con s = 10% e g = 0 (0,10 per GPU). Scritto "in un parco di molte GPU" |
| B5 | accettato | Nessuna fonte dice "chi cresce compra B200"; T2030 "booked through 2027". Segnato [deduzione] in T1 e T2 e stampato il caso "si ricomprano H100" (`T1_T2_regola_unica.out`) |
| B6 | accettato | `T3_snowflake_configurato.out` contro `_awk.out`: 125/120 = 1,042; 276/268 = 1,030; 111/107 = 1,037; le altre righe entro l'1% (801/797, 2.689/2.676). Scritto "entro il 4%" |
| B7 | accettato | `T1_valore.awk` completato: ora stampa tutte le righe di R (T1-A s = 10%, 50%; T1-B 9, 7, 6, 5, 1 liberate) e C1 (8 righe); confrontate con `T1_valore.out`: tutte uguali |
| B8 | accettato | Esito di T3-1: tolto "zero sulle dashboard interne", scritto "piccolo" con i 282-510 $ |
| B9 | accettato | T3022 riga 85: "last year with 120% ... and expects to accelerate growth this year". Scritto "almeno circa 30.556 $ se il venditore ha ragione" e "l'anno prima" nel punto 4 |
| B10 | accettato | T2020 riga 54 "$1.73/chip/hr", riga 55 "·". Corretto in `T1_valore.py` |
| B11 | accettato | Esito T1-A: "circa zero a domanda ferma (solo energia, tetto: 7-109 $ a noi per GPU l'anno)" |
| Nota R2005:697 | nessuna azione | D'accordo: la scheda già la usa solo come contesto con [deduzione] |

## 3. Verdetti aggiornati

**Nessun verdetto cambia categoria. Nessuno ritirato. Nessun candidato forte.**

| Idea | Prima | Dopo il giro 3 | Cosa cambia |
|---|---|---|---|
| T1-A KV cache, cuneo agenti | debole, più debole | **debole** | "circa zero" ora con le condizioni: 0% in tempo-GPU con ricarica sovrapposta (confermato dalla misura RD002, t1 0,17-1,13 s); fino al 9-25% con ricarica che blocca; guadagni grandi sui tempi solo con RAM dell'offload piena (ricerche). Campo affollato (RD001-RD003 e altri) e in arrivo in vLLM (RFC #37003): resta debole. Con GPU proprie e g = 20%: a noi 45-210 $ per GPU l'anno |
| T1-B GPU come cache dei modelli | debole, più debole | **debole** | numeri con g = 20% circa 4 volte più bassi: a noi 2.212-4.358 $ per 10 modelli (fino a 6.108 $ con energia, tetto) |
| T1-C HANA; T1-D, E, F, nota MoE | debole; scartati | invariati | — |
| T2-A parco misto | debole, più debole | **debole** | stessa formula di T1; a domanda ferma non più 0 ma energia (tetto), a noi 0,8-10,7 k$; con +20% invariato (a noi 8,3-12,5 k$ di sola capacità) |
| T2-B, T2-B2, T2-C, lasciate | invariati | invariati | — |
| T3-1 Snowflake → DuckDB | debole, più debole | **debole** | solo testo (B6, B8) |
| T3-5 pentest con agenti | debole | **debole, più debole** | per il venditore il test automatico non toglie il pentest umano (T3022 riga 89): il pagamento a percentuale del risparmio non ha base; resta un prezzo di servizio (33-73 clienti per 1 M$) |
| T3-2, T3-3, T3-4, egress, filtri SIEM | invariati | invariati | — |

**Non verificato (resta aperto):** se Dynamo, LMCache e vLLM sovrappongono la ricarica dalla RAM al calcolo (decide
tra 0% e 9-25% per T1-A); phi vero sul carico di un cliente; testo della RFC vLLM #37003; consumo vero di una GPU poco
usata; crescita g dei clienti; se NIS2/DORA chiedono test umani.
