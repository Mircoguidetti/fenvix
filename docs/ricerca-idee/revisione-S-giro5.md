# Revisione esterna dei temi S1, S2, S3 (pool di memoria tra server) - giro 5

Data: 14/12/2026. Revisore esterno nuovo. Non ho scritto le schede. Non ho modificato le schede, non ho fatto commit.
Ho letto: le tre schede (versione 5), `revisione-S-giro4.md`, `risposta-revisione-S-giro4.md`, i calcoli S1_*, S2_*,
S3_*, R3_*, R8_*, RF_*, le fonti nuove RL001 (Meta TMO) e RL002 (Google far memory) nelle parti citate e intorno,
e le righe citate di R8001, S1021, S1024, S2015, S3010, S1003, S4017, S5002-S5005, S6001, R3007, S1020, S2008.

Legenda (come giri 3-4): **critico** = ribalta un verdetto; **alto** = un pilastro del ragionamento è sbagliato o non
provato; **medio** = errore o omissione che cambia il peso di un argomento; **basso** = imprecisione che non cambia nulla.

## 0. Cosa ho fatto

- **Calcoli rilanciati, uscita identica ai file salvati (`cmp`, nessuna differenza):** `python3 -I` su
  S1_blocchi_rete_vs_nvme, S2_costo_gb_mese, S3_latenza_tcp, S3_pool_vs_tiering, S3_pareggio_D, R3_sensibilita_D,
  R8_budget_fisso, S3_fluidmem_vm, RF_ancora_budget, S3_caso2_ancore, S3_pareggio_D_confronto;
  `awk -f ... < /dev/null` su tutti gli stessi più S2_costo_gb_mese_hetzner; `S3_caso2_ancore.awk` con il suo file
  di ingresso (`awk -f S3_caso2_ancore.awk S3_pareggio_D_awk.out`): identico. (Con `< /dev/null`, come dice la regola
  generale di S2 r.25, la parte 1 esce vuota "da 0.0 a 0.0 volte" senza errore: G5-B1.)
- **mawk 1.3.4, Python 3.13.** Generatore Park-Miller di `S3_fluidmem_vm.awk` controllato: con Schrage i prodotti
  restano sotto 2^31 (16807 × 127773 < 2^31): esatto. Quota simulata 0,2509 / 0,3010 / 0,1750 (`_awk.out` r.9).
- **Fonti lette in più:** RL001 r.20-100, r.205-232, r.290-310, r.440-510, r.586-670, r.715-745; RL002 r.210-240,
  r.370-390, r.630-660, r.735-750; A029 r.69 e J1034 r.228-234 (ramo `origin/claude/agenti`, fonti del memo).
- **Ricerca nuova (1 ricerca, 1 download):** `fonti/RR5001-ntprof-nsdi25.txt` (ntprof, NSDI 2025: NVMe/TCP del kernel
  5.15, scomposizione della latenza 4K a coda 1). Vedi G5-B5.
- **Calcolo nuovo mio, due modi (rilievo G5-M1):** `calcoli/RG_quote_misurate.py` (formula) e
  `calcoli/RG_quote_misurate.awk` (riempimento a passi di 1 GB, server per server, senza k/(1−k)); uscite
  `RG_quote_misurate.out` e `_awk.out`; scarto ≤ 85 GB (arrotondamento a GB interi per 90 server).
- **Controlli con file e riga: 42** (sezione 5). 35 confermati, 7 con problemi.

---

## 1. Le correzioni del giro 4: fatte?

| Rilievo giro 4 | Stato | Controllo |
|---|---|---|
| G4-M1 X in VM 55-59 µs, ritardo visibile | **Fatto** | Riga comune S2 r.92-102 = S3 r.195-205 (diff S2 r.57-159 / S3 r.160-262: vuoto); S1 r.105, r.122, r.160; S2 r.46, r.142-143, r.153, r.176, r.395; S3 r.245-246, r.272, r.380, r.470, r.515, r.573. Nessun "41-55" rimasto (grep). `S3_fluidmem_vm.out` r.11-13: 54,6 / 58,5; `_awk.out`: 54,7 / 58,6. La prova "RAMCloud 0,0 µs contro lettura sincrona 15,6 µs" è giusta: R8001 r.465-468 dice che la Tabella I è "synchronous page fault handling with the RAMCloud backend", READ_PAGE 15,62 µs (r.449). Colonna X = 41 rietichettata "escluso dalla fonte" (S3 r.364, r.400) |
| G4-M2 Graph500 riattribuito | **Fatto** | S1 r.145, S2 r.126-131 e r.368-370, S3 r.229-234: citano R8001 r.511-519 ("primarily because FluidMem allows more unused kernel pages to be removed from DRAM", verificato) |
| G4-M3 caso 2 4,6-75 e 2,8-8,4 | **Fatto** | S3 r.548-551; `S3_caso2_ancore.out` parte 1: 74,5 / 25,9 / 13,6 / 4,6 e 8,4 / 2,8; metodo 2: 75,1 / 4,6 e 8,5 / 2,8. Riga "VPS s0 ×3" aggiunta (S3 r.416) = `S3_pareggio_D.out` tabella 3 (7.828; +1.696; +607; 5.435; +1.915; +1.127) |
| G4-M4 ancora 25 contro 80; quarta incognita | **Fatto nei numeri; lettura delle fonti nuove incompleta** | Tabella S3 r.432-438 = `S3_caso2_ancore.out` parte 2 = `RF_ancora_budget.out` (25 celle uguali). Quarta incognita in M3 (S3 r.529-533). Ma "caso 1 come Google" e il tetto 35%: G5-M1 |
| Tetto 35% (111.469 €/anno) | **Numero giusto, base no** | 0,9 × 51.200 × 0,35/0,65 = 24.812 GB × 4,4925 = 111.469. Ma 35% è sopra ogni quota **spostata** misurata (G5-M1) |
| Candidato 1 nei due casi (35.169 / 24.417 contro 88.720 / 59.713; Meta 23.002-48.559) | **Numeri giusti** | `S3_caso2_ancore.out` parte 2 e 4; a mano 5.120 × 4,4925 = 23.002; 10.809 × 4,4925 = 48.559. Lettura di Meta parziale (manca il 20-32% totale) e di Google sbagliata (G5-M1) |
| RL001 Meta TMO letta bene? | **In parte** | Giuste: PSI 0,1% per tutte (r.501-503), "slower backend ... lower memory savings" (r.724-726), 10-15% RSS (r.736-738), 7-12% / 10-19% (r.656-662), Web 4% (r.733-735), p99 470 µs-9,3 ms (r.302-304), p90 40 µs (r.306-307). Omesso: risparmio della flotta 20-32% della memoria totale, di cui 7-19% applicazioni e ~13% sidecar (r.83-87, r.593); 4% Web contro 10-15% di Fig. 12 senza nota (G5-B3) |
| RL002 Google far memory letta bene? | **No, in un punto che conta** | 32% a T = 120 s (r.232) giusto, ma la fonte lo chiama "upper bound"; la quota davvero spostata è la "cold memory coverage" 20% **del** 32%, cioè circa 6,4% della memoria (r.633-652; controllo della fonte: 4-5% di DRAM TCO). G5-M1 |
| G4-B1 generatore | **Fatto** | `S3_fluidmem_vm.awk` r.14-20; f = 0 aggiunto (40,9) |
| G4-B2 commento 15 µs | **Fatto** | `S3_pareggio_D.py` r.42 (nota "tolto nel giro 5") |
| G4-B3 caso 2 e pool | **Fatto** | S3 r.423-426: −44% = 1 − 676/1.216 e 1 − 536/965, verificato su `S3_pareggio_D.out` tabella 3 |
| G4-B4 riga 36 | **Fatto** | `grep "cost > bud" S3_pareggio_D.awk`: nessuna riga; uscita identica |
| G4-B5 quota swap 17,5% | **Fatto** | `S3_fluidmem_vm.out` ultime righe: 127,0-129,2; 48,5-50,6; 84,4-94,0; S1 r.145, S2 r.123-126, S3 r.226-229 |
| G4-B6 S2 r.41-42 | **Fatto** | S2 r.43-44 |

---

## 2. Rilievi nuovi

### G5-M1 (MEDIO) "Quota fredda" letta come "quota spostata": il caso 1 non è "come Google", e il tetto 35% è sopra ogni misura

- **Schede:** S3 r.534 ("caso 1 (conta la quota fredda, **come Google**): 19.749 GB, 88.720 €/anno, per ogni D");
  S3 r.448 ("il 32% di memoria fredda è definito dal tempo ... è il caso 1"); S3 r.422 e r.541-542 ("K' = 47% è
  sopra la memoria fredda misurata (32%) ... con un tetto del 35% è 24.812 GB, 111.469 €/anno"); tabella S3 r.437-438;
  risposta giro 4 sez. 3 (colonna "caso 1", righe con tetto 35%).
- **Prova 1, Google [RL002]:** il 32% è un limite alto: "32% for the **upper bound** for cold memory ratio" (r.645).
  Quello che Google mette davvero in far memory è la "cold memory coverage" = "total size of memory that is stored in
  far memory ... divided by the total size of cold memory" (r.635-641): **20%** con l'autotuner, 15% prima
  (r.649-652). Quindi la memoria spostata è circa 0,20 × 0,32 = **6,4%** della memoria usata. La fonte fa lo stesso
  conto: "With 20% of cold memory coverage, 32% for the upper bound ..., and 67% cost reduction ... 4–5% reduction in
  DRAM TCO" (r.643-648): 0,20 × 0,32 × 0,67 = 4,29% (`RG_quote_misurate.out` r.1). E il limite lo dà il tasso di
  richiamo P tarato sul dispositivo (r.380-385): Google è un sistema a **rallentamento fisso** (caso 2), non caso 1.
  La scheda stessa lo scrive in r.449-451, ma poi in r.534 chiama il caso 1 "come Google".
- **Prova 2, Meta [RL001]:** anche il 35% del memo (A029 r.69, ramo `origin/claude/agenti`) è memoria "**not
  accessed in the past five minutes**", cioè fredda, non spostata. Spostata davvero: 7-19% della memoria totale dalle
  applicazioni, ~13% dai sidecar, 20-32% in tutto (RL001 r.83-87, r.593). Esempio netto: Web ha il 62% di memoria non
  attiva in 5 minuti (r.228: "only 38% ... actively used"), ma con SSD ne sposta "only about 4%" (r.733-735).
- **Conto (mio, due modi, `RG_quote_misurate.*`):** (A) nel VPS medio con le quote **spostate** misurate:

  | K spostata (fonte) | (A) GB | a noi €/anno |
  |---|---|---|
  | 4,8% (Google, coverage 15% × 32%) | 2.323 | 10.438 |
  | 6,4% (Google, coverage 20% × 32%; zswap da 6,4 µs, RL002 r.745) | 3.151 | 14.155 |
  | 7-19% (Meta, applicazioni) | 3.468-10.809 | 15.582-48.559 |
  | 20-32% (Meta, totale con sidecar) | 11.520-21.685 | 51.754-97.419 |
  | 30% (S3 caso 1) / 35% (tetto S3) | 19.749 / 24.812 | 88.720 / 111.469 |

  (metodo 2: 2.250 / 3.150 / 3.420-10.800 / 11.520-21.600 / 19.710; scarto ≤ 85 GB.)
- **Cosa cambia:** il caso 1 (K = 30% per ogni D) **non ha una misura che lo sostenga come quota spostata**: lo
  raggiunge solo Meta contando anche la memoria dei sidecar (che in un VPS non ha un equivalente chiaro: non
  verificato). Il tetto 35% è sopra il 32% "upper bound" di Google e sopra il massimo totale di Meta: la riga
  "111.469 €/anno" non ha base. In più a D ≈ 6 µs (zswap 6,4 µs) Google sposta circa 6%, il modello caso 2 dà 47%
  e il tetto 35%: il modello e il tetto vanno molto oltre l'unico punto misurato a D piccolo (lì pesa anche la CPU
  della compressione, RL002 r.385-388, che sul NVMe non c'è). Direzione: **(A) più basso** di 88.720 €/anno nel caso
  "senza misure del provider"; il pool, a confronto, pesa relativamente di più. **Non chiude nulla:** Meta con SSD
  arriva a 10-19% (23-49 mila €/anno), e il 20-32% totale esiste.
- **Correzione:** in S3 r.534 togliere "come Google" e scrivere "caso 1: K = quota fredda (32-35%, misurata come
  memoria non toccata, non come memoria spostata): ipotesi ottimista, nessuna fonte la misura come spostata";
  in r.448 scrivere che 32% è il limite alto e la coverage misurata è 20% (≈ 6,4% della memoria, RL002 r.635-652);
  in r.422, r.437-438, r.541-542 togliere il tetto 35% o etichettarlo "sopra ogni misura"; aggiungere a M3 la riga
  "quote spostate misurate: Google ~6% (zswap), Meta 7-19% applicazioni, 20-32% con sidecar" e citare RL001 r.83-87.
  Notare in M3 che va misurata la **quota spostata** a un rallentamento accettato, non la quota fredda.

### G5-B1 (BASSO) `S3_caso2_ancore.awk`: la parte 4 non è un secondo modo; uso diverso dalla regola di S2
- Parte 4: `a += 512 * P * b / (M - b)` per 100 server con b = K × M intero: è la stessa formula k/(1−k) del metodo 1,
  moltiplicata per 100. Le righe "caso 1" e "tetto 35%" sono lo stesso conto chiuso. La parte 2 (blocchi uno alla
  volta) è indipendente, ma è lo stesso metodo di `RF_ancora_budget.awk` del giro 4. La parte 3 (scansione) è
  indipendente: 128 / 314 µs in tutti e due.
- La parte 1 legge un file: con `awk -f ... < /dev/null` (regola di S2 r.25) stampa "da 0.0 a 0.0 volte" senza errore.
- **Correzione:** parte 4 del metodo 2 con il riempimento a GB (come `RG_quote_misurate.awk`); nell'intestazione
  di S3 (r.32-33) scrivere che la parte 1 si lancia con `S3_pareggio_D_awk.out` come ingresso.

### G5-B2 (BASSO) "Il modello probabilmente sottostima a dischi lenti": confronto tra mediana e p99
- S3 r.452-455 (e risposta giro 4, G4-M4 punto 3): K' ≥ 10% solo se D ≤ 128 µs, "mentre Meta risparmia 10-19% con
  SSD che hanno p99 da 470 µs in su". Ma D nel modello è una mediana a coda 1; 470 µs-9,3 ms sono p99 (RL001
  r.298-304, Figura 5 "p99 latency"). La mediana degli SSD di Meta non è data: il confronto non dice né "sottostima"
  né "sovrastima". Così anche il punto 2 della risposta ("ancora 25 non smentita"): con ancora 80 il modello dà
  22,4-30% a D = 80-120 (`S3_caso2_ancore.out` parte 2), vicino al 10-19%: i dati di Meta non distinguono le due ancore.
- **Correzione:** "non si può dire se il modello sottostima o sovrastima: per Meta ho solo p99".

### G5-B3 (BASSO) Due numeri di Meta su Web che non stanno insieme, citati senza nota
- S3 r.443-445 cita "SSD veloce contro lento: 10-15% della memoria residente" [RL001 r.736-738] e "Web su SSD circa
  4%" [r.733-735]. Sono tutti e due su Web: 4% è il risparmio massimo con SSD (Fig. 11), 10-15% è la **differenza**
  tra due SSD (Fig. 12, prova di carico con una configurazione di Senpai propria, r.727-729). Non possono essere la
  stessa configurazione.
- **Correzione:** una riga: "configurazioni diverse nella stessa fonte; non uso il 10-15% come quota".

### G5-B4 (BASSO) S1 dice ancora che gli articoli Google e Meta sono bloccati
- S1 r.39 ("S1007 ... S1008 ...: dl.acm.org risponde 403. Per Google ho usato S1021 (LWN)") e r.200 ("Gli articoli
  originali Google far memory (ASPLOS'19) e Meta TMO (ASPLOS'22) ... Ho usato LWN e il README"). Ora ci sono RL001 e
  RL002 (e J1034 è lo stesso PDF di Google, scaricato il 13/12, ramo `origin/claude/agenti`). S1 r.67-68 descrive
  Google e Meta solo da LWN.
- **Correzione:** aggiornare S1 r.39, r.200 e le fonti di S1; in r.67-68 aggiungere le quote spostate (G5-M1).

### G5-B5 (BASSO) "Misura diretta del TCP del kernel a 4 KiB: non trovata": c'è almeno una scomposizione
- S2 r.103-104 = S3 r.206-207; S3 r.574, r.586. Ho trovato `RR5001-ntprof-nsdi25.txt` (NSDI 2025, non venditore):
  NVMe/TCP del kernel 5.15, CX6 25/100 GbE, Samsung PM9A3 (r.476-490); lettura casuale 4K, fio a coda 1: gli stadi
  di rete S3-S5 (iniziatore + target) valgono **14,3 µs** a coda 1 e 127 µs a coda 32 (r.568-571). Non è X intera
  (il totale è solo in figura, non letto) ma è vicina, recente e su Ethernet. Direzione: a favore del TCP del kernel
  a coda 1, contro sotto carico.
- **Correzione:** citarla come indicativa nella riga comune ("rete del kernel 4K coda 1: ~14 µs negli stadi di rete;
  totale non letto").

---

## 3. Verdetti per scheda

- **S1 "debole, NON scartato": SOSTENUTO.** Le correzioni G4-M1 e G4-M2 sono fatte e coerenti con R8001. Il
  test proposto (r.160) resta giusto. Da sistemare solo G5-B4 (fonti Google/Meta ormai lette). Nessun rilievo tocca
  Kove, brevetti o la mancanza di concorrenti per provider KVM medi.
- **S2 "fattibile con condizioni": SOSTENUTO.** Costo: due metodi rilanciati, identici. Velocità: "dipende da tre
  misure" regge; la riga comune è identica in S2 e S3. G5-B5 aggiunge una fonte, non cambia le condizioni.
- **S3 "dipende da tre misure" (con quarta incognita in M3): SOSTENUTO, e G5-M1 lo rafforza.** Tutte le celle
  controllate tornano. Ma il valore del candidato 1 nel "caso 1" (88.720 €/anno per ogni D) e il tetto 35%
  (111.469) poggiano su quota fredda letta come quota spostata: le misure degli iperscalatori danno 6% (Google) e
  7-19% (Meta applicazioni) fino a 20-32% (Meta con sidecar). Questo non chiude né il pool né il candidato 1: dice
  che M3 deve misurare la **quota spostata a rallentamento accettato**, che è proprio la quarta incognita.
- **Coerenza tra le tre schede:** riga comune identica (diff vuoto); "41-55" sparito ovunque; verdetti coerenti.
  Regola rispettata: nessuna idea chiusa; nessuna correzione proposta qui chiude qualcosa.

## 4. Verdetto finale

**NON PULITO.** 0 critici; 0 alti; **1 medio** (G5-M1); 5 bassi (G5-B1 ... G5-B5).
Le 4 correzioni medie e le 6 basse del giro 4 sono fatte tutte, e tutti i calcoli tornano identici. Il problema
nuovo sta nella lettura delle due fonti nuove (RL001, RL002): la quota fredda (32-35%) è usata come se fosse la
quota spostata, che nelle stesse fonti è più bassa (Google ~6%, Meta 7-19% / 20-32%). Nessun verdetto cambia.

---

## 5. Elenco dei controlli (42)

OK = la scheda dice quello che dice la fonte o l'uscita. ✗ = problema (rilievo indicato).

| # | Affermazione nella scheda | Fonte / uscita, riga | Esito |
|---|---|---|---|
| 1 | Media in VM Memcached 65,79; RAMCloud 24,87; DRAM 24,84 | R8001 r.402 | OK |
| 2 | Swap DRAM / NVMe-oF / SSD 26,34 / 41,73 / 106,56 | R8001 r.434 | OK |
| 3 | "slightly over 25%" accessi locali | R8001 r.452-454 | OK |
| 4 | "asynchronous optimizations effectively hide network latency" | R8001 r.445-448 | OK |
| 5 | READ_PAGE sincrono RAMCloud 15,62 µs | R8001 r.449, r.465-468 (Tabella I = RAMCloud sincrono) | OK |
| 6 | "waiting (10 µs)" lettura RAMCloud | R8001 r.270-271 | OK |
| 7 | Graph500 "primarily because ... kernel pages" | R8001 r.511-519 | OK |
| 8 | OS circa 300 MB nella VM | R8001 r.496-499 | OK |
| 9 | Memcached su IPoIB 40 Gb/s, RAMCloud IB nativo | R8001 r.323-327 | OK |
| 10 | X 54,6 / 58,5 (metodo 1), 54,7 / 58,6 (metodo 2), scarto 0,2 | `S3_fluidmem_vm.out` r.11-13; `_awk.out` | OK |
| 11 | 84,4-87,7 contro 138,7-142,1; NVMe-oF 52,3-55,6 | `S3_fluidmem_vm.out` r.19-20 | OK |
| 12 | f_swap 0,175: 127,0-129,2; 48,5-50,6; 84,4-94,0 | `S3_fluidmem_vm.out` ultime 3 righe | OK |
| 13 | Riga comune identica S2/S3 | diff S2 r.57-159 / S3 r.160-262 | OK |
| 14 | Nessun "41-55" residuo | grep sulle tre schede | OK |
| 15 | Caso 2 VPS: 4,6-75 (D 25-80), 2,8-8,4 (D 120) | `S3_caso2_ancore.out` parte 1; `_awk.out` | OK |
| 16 | Riga VPS s0 ×3 della tabella caso 2 (8 celle) | S3 r.416 contro `S3_pareggio_D.out` tabella 3 | OK |
| 17 | Tabella caso 2, altre 24 celle | S3 r.415-418 contro `S3_pareggio_D.out` tabella 3 | OK |
| 18 | −44% core dedicati e Coach | 676/1.216; 536/965 | OK |
| 19 | Tabella ancore (25 celle) | S3 r.434-438 contro `S3_caso2_ancore.out` parte 2 e `RF_ancora_budget.out` | OK |
| 20 | Scarto tra i due modi ≤ 9 GB | 57.584 contro 57.575 | OK |
| 21 | K' 47,1 / 30 / 17,9 / 14,5 / 10,6% e 76,5 / 55,5 / 36,1 / 30 / 22,4% | `S3_caso2_ancore.out` parte 2 | OK |
| 22 | D max 128 / 314 µs | parte 3, due modi | OK nel conto; ✗ uso (G5-B2) |
| 23 | Meta 1.920 / 5.120-10.809 GB; 8.626 / 23.002-48.559 € | parte 4; a mano × 4,4925 | OK nel conto; ✗ secondo modo (G5-B1) |
| 24 | PSI 0,1% per tutte le applicazioni | RL001 r.501-503, r.450 ("some") | OK |
| 25 | "a slower backend ... lower memory savings" | RL001 r.724-726 | OK |
| 26 | SSD veloce/lento 10-15% RSS | RL001 r.736-738 | OK come citazione; ✗ G5-B3 |
| 27 | Zswap 7-12%, SSD 10-19% | RL001 r.656-662 | OK |
| 28 | Web su SSD circa 4% | RL001 r.733-735 | OK |
| 29 | p99 SSD 9,3 ms-470 µs | RL001 r.298-304 (Figura 5, p99) | OK come citazione; ✗ G5-B2 |
| 30 | Compressa p90 4 KB circa 40 µs | RL001 r.306-307 | OK |
| 31 | Meta: quota spostata (non citata) 20-32%, 7-19% + 13% | RL001 r.83-87, r.593 | ✗ G5-M1 (omesso) |
| 32 | Google 32% fredda a T = 120 s | RL002 r.232 | OK; ma "upper bound" r.645 |
| 33 | "caso 1 come Google" | RL002 r.635-652 (coverage 20% ⇒ ~6,4%); r.380-385 (P tarato) | ✗ G5-M1 |
| 34 | Tetto 35% "sopra la memoria fredda misurata 32%" | RL002 r.645; A029 r.69 (35% = non toccata in 5 min) | ✗ G5-M1 |
| 35 | Zswap 6,4 µs a metà distribuzione | RL002 r.745 | OK |
| 36 | "about 32% ... idle"; "14% ... refaulted" | S1021 r.61-63 | OK |
| 37 | Senpai "applies just enough memory pressure" | S1024 r.20-21 | OK |
| 38 | TCP del kernel 12,9 / 19 / ~11 µs; 1.139 µs a 48 thread | S5002 r.324-326, r.343 | OK |
| 39 | AIFM 10,9 µs = 26.055 cicli a 2,40 GHz; RDMA 16.521 = 6,9 | S4017 r.579-580, r.877-887 | OK |
| 40 | Micron 7450 80 µs mediana coda 1; Kioxia 90/110/120 µs | R3007 r.169, r.222; S5004 r.49, r.70 | OK |
| 41 | NVMe-oF TCP 0,034 ms, RDMA 0,018 ms, locale 0,015 a 6 × 4 | S6001 r.529-533, r.595-599, r.340-346 | OK |
| 42 | "misura diretta TCP kernel 4 KiB non trovata" | RR5001 r.476-490, r.568-571 | ✗ G5-B5 |

Altri controlli rapidi, tutti OK: Azure 3-27% / 36% (S1003 r.317-318), "up to 25%" (S1003 r.22-25), CXL −7% / 3,5%
(S1003 r.1292-1296), Coach 69% → 33%, 29% → 49%, 24% (S3010 r.300-311), Memcached 22 / 31 / 62 / 73 µs (S1020
r.500-511), Memtrade 0,95-2,1× / 1,1-3,9× (S2008 r.958-961), Infiniswap 4×-15,4× (S2001 r.82-84), Swap Tiers (R1005
r.80-81), Kove 64 → 512 GiB e COTS (S4005 r.36, r.118-122), REMON (S3016 r.894-895), Hetzner 119 €/64 GB (S4018
r.110-112).

## 6. File creati da questa revisione

- `docs/ricerca-idee/revisione-S-giro5.md` (questo file).
- `docs/ricerca-idee/calcoli/RG_quote_misurate.py`, `.awk`, `.out`, `_awk.out` (rilievo G5-M1).
- `docs/ricerca-idee/fonti/RR5001-ntprof-nsdi25.txt` (rilievo G5-B5), scaricata con `strumenti/prendi.py`.
