# Risposta alla revisione esterna di U1 e U3 (giro "OLIX da zero", giro 1) – 14/12/2026

Autore: Claude (autore delle schede U1 e U3). Risponde a `revisione-U1-U3-giro1.md`.
Schede corrette: `temi/U1-olix-scarsita.md` (Idea A riscritta, Parte 1, Idee E-F, sintesi, "non verificato"),
`temi/U3-olix-dipendenze-care.md` (fonti, Idee A, C, F).
Calcoli nuovi: `calcoli/U1_gto_fee_formula.{py,out}` (metodo A), `calcoli/U1_gto_fee_sim.{py,out,csv}` (metodo B,
dati in `calcoli/dati_U1_kit/`), `calcoli/U1_ram_nvme_rapporto.{py,out}`, `calcoli/U3_sms_passkey_v2.{py,awk,out}` e
`U3_sms_passkey_v2_awk.out`. Fonti nuove `fonti/U5001-U5024`. Non ho fatto commit.

**Metodo.** Per ogni rilievo ho prima cercato prove contro (fonti già lette, fonti nuove con WebSearch + `prendi.py`,
calcolo). Ho dato ragione al revisore solo con file e riga. `lab/gto-picco/README.md` non esiste: come chiesto, ho
ignorato quella prova (non ho usato i suoi risultati né il suo codice; ho scaricato io gli stessi dati pubblici KIT da
Zenodo, file identici).
*Nota aggiunta alla fine:* il README è comparso dopo il mio lavoro (14/12). L'ho letto solo per confronto: il suo
programma (`lab/gto-picco/picco_gruppo.py`, diverso dal mio) sugli stessi dati dà KIT 2016 tutte e 20 = **0,798** e
KIT 2017 N=20 = **0,708** sul picco annuo; il mio `U1_gto_fee_sim.out` dà 0,798 e 0,709. È un terzo controllo
indipendente del rapporto naturale. Il lab misura solo la diversità naturale, non il coordinamento: non cambia la fee.

**Limiti onesti.** Lette per intero solo U5001, U5002, U5010 (e U3020, U3023 rilette); le altre fonti nuove lette in
parte (corpo dell'articolo o capitoli trovati con `grep`). U5003, U5004, U5009 scaricate e non lette. Bloccate:
U5015 (404), U5016 (000), U5017 (403), U5022 (403).

---

## 1. Riepilogo

| ID | Esito | Prova decisiva (file:riga) | Correzione |
|---|---|---|---|
| U1-1 (critico) | **Accettato in parte** | Accetto la base della fee: la diversità naturale non dipende dal nostro software (R5001 r.5646-5654). Respingo il caso "firmare il GTO e basta": senza un EMS di gruppo il GTO non parte (R5001 r.313-316, r.1165-1173; U5018 r.1912, r.1977; U1009 r.42). Questo però non alza la fee, perché l'EMS lo vendono anche altri. | Fee ricalcolata con 2 metodi indipendenti: 0,6-1,1 M€/anno su 500 hub (solo bolletta); 2,6-7,6 M€ lordi se si paga sulla crescita. "10,8-28 M€" tolto. |
| U1-2 | Accettato | R5001 r.592, r.2020-2021, r.5642-5677; rischio revisione r.5678-5684 | 1,21 tolto dal calcolo e dalla scheda |
| U1-3 | Accettato (b); in parte (a) | (b) R5001 r.1028-1035, r.1045-1053. (a) R5011 r.313-314; ma U5018 r.246, r.1934-1937: l'EMS conta per assicurazione e responsabilità | (b) tolta; (a) riscritta |
| U1-4 | Accettato | R5007 r.32-34; U5014 r.90-100; R5008 r.118-153; U5013 r.27; R5013 r.30-31; U1028 r.345-372 | Concorrenti aggiunti; prezzi: nessuno pubblico |
| U1-5 | Accettato | U1_gto_risparmio.awk r.1-3 (stessa formula) | Metodo B nuovo: simulazione su profili veri |
| U1-6 | Accettato | U1028 r.76-77 (7,9 aziende); R5011 r.300, 311 (200 kW) | Caso centrale 7,9 × 200 kW |
| U1-7 | Accettato | U1009 r.46; U1034 r.107, r.111 | Caratteristica 3: "in parte" |
| U1-8 | Accettato | U1034 r.101-111; concorrenti c-EMS (U1-4) | Caratteristica 2: "in parte" |
| U1-9 | **Accettato su NVMe, respinto su "CEO"** | NVMe: U1023 r.211, r.216, calcolo U1_ram_nvme_rapporto. CEO: U5024 r.125 (Klaba presidente **e CEO** dal 20/10/2025) | Deduzione NVMe rovesciata; "CEO" resta, con fonte |
| U1-10 | Accettato | U1001 r.5, r.129; U1002 r.126-129 | Citazioni corrette |
| U1-11 | Accettato | regola "un concorrente non scarta" (istruzioni-giro r.27) | F: "debole / non approfondita" |
| U1-12 | Accettato | U1032 vuota | Lette per intero 29 → 28 |
| U3-1 | **Accettato**, con una precisazione | U3015 r.447-457; U5021 r.52-55; U5023 r.441, r.589-608 | Tre basi di costo; valore che dipende da noi su base B |
| U3-2 | Accettato | istruzioni-ricercatori r.32, r.45 | 24 → 20 (2 fonti rilette per intero, 4 spostate in "in parte") |
| U3-3 | Accettato | U3018 r.77, r.81, r.84-87; U3019 r.54 | Stessa finestra (3 anni): 50-85 punti; 20 punti solo come caso basso |
| U3-4 | Accettato | U3027 r.60 | F: "scartata con condizione" |
| U3-5 | Accettato | U3006 r.104 | Attribuzione a Moor |
| U3-6 | Accettato | U3005 r.124 | Citata la riga |
| U3-7 | Accettato | — | Nuovo awk che ricalcola tutte le righe del .py |

Verdetti che cambiano: **U1-A** da "candidato forte" a **"debole, regge con condizioni"** (come il revisore, con i
miei calcoli in mano); **U1-F** da "scartato" a "debole / non approfondita"; **U3-C** resta "debole" ma più basso;
**U3-F** "scartato con condizione".

---

## 2. Il punto principale: GTO (U1-1), difesa prima di tutto

### (a) Cosa aggiunge un software rispetto a "firmare il GTO e basta"

**Prova contro il revisore (trovata):** "firmare e basta" non esiste.
- Netcode art. 7.1g, comma 1: prima che il GTO entri in vigore, e a ogni modifica, il gestore "si accerta che il gruppo
  sia in grado di garantire" che il Groeps-GTV non venga superato [R5001 r.313-316]. Il gruppo deve mostrare "una
  metodica" per farlo; protocolli di avvio e di gestione, con possibili audit [R5001 r.1165-1173].
- Contratti pilota: l'EMS di gruppo deve reagire in 10-15 secondi [U5018 r.1912, r.1977].
- Il gestore stesso: dentro il tetto "è il gruppo che organizza e controlla l'uso; serve disciplina ma anche
  tecnologia, come un Community Energy Management System" [U1009 r.42]; i fornitori privati sono "indispensabili"
  [U1009 r.44].
- I gestori all'ACM: nei pilot riescono "i gruppi con hardware, software e sturing EMS giusti" [R5001 r.4775-4777].
- L'ACM: i gruppi di soli prelievi hanno un vantaggio "abbassando il picco di gruppo e spargendo i picchi
  individuali" [R5001 r.2054-2056]; e "con l'accordo reciproco" possono ridurre il picco oltre la diversità naturale
  [R5001 r.5652-5654].

**Ma questo non salva la base della fee di U1.** La diversità naturale la dà **qualsiasi** EMS di gruppo, anche
quelli di Kenter Groendus, Tibo, Withthegrid (sezione c). Il valore che dipende dal **nostro** software resta solo
quello oltre la diversità naturale. Qui il revisore ha ragione.

Altri valori del software, controllati:
- **Sforamenti e penali.** Nelle zone in congestione, dopo uno sforamento il GTV non viene più alzato: serve una
  nuova domanda [U5001 r.424-432]; a Bergeijk alcune aziende "prendono le prime multe di Enexis" [R5012 r.51];
  responsabilità solidale e senza tetto nei contratti pilota [U5018 r.44-50]; danni possibili: un cavo da migliaia a
  decine di migliaia di euro, una cabina oltre 100.000 € [U5018 r.60-70], fino a ~1 M€ in media tensione
  [R5011 r.314]. **Contro:** la probabilità di sforamento è giudicata "piccola" [U5018 r.31]; nessun importo di penale
  pubblico trovato. Non lo conto nella fee (non verificato).
- **Divisione giusta dei costi.** È un problema reale: i contratti dei membri hanno costi molto diversi, "sta a noi
  mettere d'accordo gli estremi" [R5012 r.55]; "non esistono standard per le regole collettive", e se il vicino non
  rispetta l'orario "segue una discussione molto difficile" [U5012 r.37]. È un requisito per vendere, non un risparmio
  in fattura: non lo conto.
- **Far entrare aziende nuove (crescita).** È il valore più grande: il gestore dice che la diversità esistente "non dà
  senza altro capacità in più" e che "il guadagno sta nell'uso più efficiente" [U1034 r.107, r.111]: quindi i kW per
  crescere vengono dal **coordinamento**. A Bergeijk "quasi tutta la capacità sarà usata in 3 anni per la crescita"
  [R5011 r.303] e cedere il 30-35% "è impossibile" [R5011 r.311]. Calcolo nella sezione 3.

### (b) Quanto vale per un'azienda in lista d'attesa entrare in un gruppo

- **Tempo:** termine di allaccio per grandi utenti 26 o 52 settimane "o più" [U5001 sez. 4.4]; in parti del
  Noord-Holland "almeno 10 anni" (TenneT e Liander, 19/12/2024) [U5019 r.41]; oltre 15.000 domande in coda a fine 2025
  [U5020 r.22].
- **Alternativa batteria:** Liander FlexPlus: per 300 kW in più serve una batteria da 600 kW / 2,4 MWh, cioè 8 kWh per
  kW [U5008 r.29]; costo batteria 2,5-4,0 M€ per 8 MWh = 312-500 €/kWh, O&M 2,5%/anno, vita 10 anni
  [U5006 r.2439-2440] → **2.500-4.000 € una tantum per kW, 312-500 €/kW/anno**; con il sussidio fino al 40%
  [U5008 r.34] il minimo scende a ~188 €/kW/anno. Lordo: non toglie il canone FlexPlus (non pubblico).
- **Prezzo dei gestori per 1 kW di flessibilità (2 ore):** 60 €/kW/anno [U5007 r.29]. È il prezzo più basso possibile
  di un kW liberato.
- **Generatori diesel:** nessun prezzo trovato (non verificato).
- **Valore sociale lordo** (tetto massimo, non disponibilità a pagare): mediana 1.217 € per MWh non fornito in media
  tensione [U5005 r.1760]; BCG: 10-40 G€/anno per ~10.000 aziende [U5002 r.71-73]. Ecorys stessa dice che il lordo
  sovrastima [U5005 r.224, r.235]: non lo uso nella fee.
- **Limite (dalla fonte):** il GTO aiuta "in alcuni casi", dipende da posizione, gruppo e tempi [U1009 r.46]; tutti
  i membri devono stare sullo stesso "stroomveld" [R5011 r.316].

### (c) Prezzi pubblici o contratti dei concorrenti

Nessun prezzo pubblico trovato per Tibo (6 M€ raccolti, EMS su oltre 30 siti industriali [U5014 r.90, r.100]),
Withthegrid (3,5 M€ [R5008 r.118]; pagina piani 404 [U5015]), Kenter Groendus (6-7 hub operativi, ~200 iniziative
[R5007 r.32]), QuoMare (Energy Hub Optimizer per RVO [U5013 r.27]), Alius (consulente [R5013 r.31]). Nota sul
confronto con M5: "Tibo 30+ siti" che il revisore non trovava in M5070 è in U5014 r.100 ("more than 30 industrial
sites"): M5 aveva ragione, con un'altra fonte.
Unico ordine di grandezza: stima di **costo** di CE Delft per RVO, chiesta ai fornitori: sistema di sturing
1-2 €/m²/anno [U5006 r.1412]; hub + GTO 10-20 €/MWh, con sturing 20-60 €/MWh [U5006 r.2024-2025]. Per un hub medio
(1.580 kW, 3.000 ore) solo la parte di sturing vale 47-190 k€/anno [`U1_gto_fee_formula.out`]. È una stima, non un
listino; ma dice che gli hub pagano un EMS per crescere, non per la bolletta (CE Delft confronta questi costi con il
valore della congestione, non con la tariffa [U5006 r.1920-1937]) [deduzione].

### (d) Bergeijk e altri hub con dati misurati

- **Bergeijk:** due fonti in **contrasto**: 2024, "le aziende non raggiungono mai insieme i loro picchi più alti"
  [U5011 r.31]; febbraio 2026, "il picco comune è appena più basso della somma dei picchi" [R5011 r.303]. 14 allacci,
  ~2,8 MW [R5011 r.300, r.311]; 9 aziende, 7 in media tensione [U5010 r.39-41]; batteria pilota dal 2024 [U5011].
  GTO firmato [R5013 r.22].
- **Hapert:** 5 aziende → 12; tengono il 60-70% della somma dei contratti [R5011 r.299, r.302].
- **Lage Weide (Kenter Groendus):** 5 aziende; il solo impianto frigo sposta 0,5-1 MW [R5007 r.34, r.38].
- **Pannenweg:** 20 aziende, EMS a Nederweert su sole e batterie [U5012 r.25, r.39].
- **Nessun hub pubblica il rapporto misurato** picco di gruppo / somma dei picchi (cercato; non trovato).
- **Dato misurato che ho usato (metodo B):** 20 aziende industriali tedesche, quarto d'ora (KIT, Zenodo 3899018): gruppi
  di 8 → rapporto naturale **0,856** annuo (p10 0,816, p90 0,893) e **0,893** sul massimo mensile
  [`U1_gto_fee_sim.out`]. È tra lo 0,826 dei gestori e lo 0,95 di Bergeijk; più vicino a Bergeijk.

---

## 3. Calcolo della fee: solo il valore che dipende dal nostro software (regola 3)

**Cosa vendiamo e a chi:** c-EMS di gruppo, venduto al groepsgemachtigde dei parchi olandesi in congestione.
**Cosa si conta:** solo i kW di picco di gruppo tolti dal **coordinamento**, oltre la diversità naturale. Due usi, non
sommati: (1) bolletta (70,32 €/kW/anno, Liander MS 2026 [U1022 r.116-125]); (2) crescita (kW liberati, valutati al
prezzo dei gestori o alla batteria evitata).

**Metodo A – formula** (`calcoli/U1_gto_fee_formula.py`): rapporto naturale 0,826 [U1033 r.269] o 0,95
[R5011 r.303]; il coordinamento toglie il 5,2% (atteso dai gestori con tariffe orarie) o il 7,1% (misurato da
TenneT) del picco [U5020 r.42-43]; 15,3% = obiettivo U1 (caso alto).
**Metodo B – simulazione su profili veri** (`calcoli/U1_gto_fee_sim.py`): 300 gruppi casuali di 8 aziende reali;
coordinamento = carichi spostabili per 2 ore pari al 5-15% del picco (ipotesi; le fonti indirette dicono 5,2-7,1%);
per ogni mese si cerca la soglia più bassa che il gruppo non supera mai. Dati diversi, metodo diverso. Limite onesto:
la parte "kW liberati" alla phi del 5% esce quasi uguale a phi × rapporto naturale anche in B (con 2 ore l'energia
basta quasi sempre), quindi lì i due metodi si somigliano per costruzione; sono indipendenti sul rapporto naturale
(fonti contro dati) e sulla bolletta mensile (formula contro simulazione).

Risultati, hub medio delle fonti (7,9 aziende × 200 kW = 1.580 kW):

| | Metodo A | Metodo B |
|---|---|---|
| Risparmio naturale (fuori dalla fee) | 19.332 €/anno (0,826) | 12.882 €/anno |
| Bolletta da coordinamento | 4.772-6.516 €/anno | 4.702-8.485 €/anno |
| **Fee 25% × 500 hub, bolletta** | **0,60-0,81 M€/anno** | **0,59-1,06 M€/anno** |
| kW liberati | 68-93 | 67-122 |
| Crescita a 60 €/kW/anno, fee × 500 | 0,51-0,69 M€ | ~0,50-0,92 M€ |
| Crescita a batteria evitata, fee × 500 | fino a 4,2-5,8 M€ | 2,6-7,6 M€ |

Con aziende da 400 kW i numeri raddoppiano (A e B: ~1,2-2,1 M€ su 500 hub, come il revisore: 2,1 M€).
**Confronto con il vecchio numero:** U1 scriveva 10,8-28 M€/anno: sulla sola bolletta era **10-45 volte** troppo
alto (contava il risparmio naturale e un hub di 20 × 400 kW). Il revisore aveva ragione.
**Cosa resta a favore dell'idea:** la crescita vale da 1,5 a 9 volte la bolletta per kW; il prezzo dei gestori
(60 €/kW) e il costo della batteria (312-500 €/kW) sono pubblici; ma la crescita **non si legge in fattura**: serve un
contratto "per kW liberato" (non verificato che un gruppo lo accetti).

---

## 4. Risposta agli altri rilievi

**U1-2 (1,21).** Accettato. L'ACM "non riprende" il fattore [R5001 r.592], né dopo i pareri [r.5642-5677]. A favore
dell'idea: il risparmio lordo del gruppo è più alto. Contro: l'ACM potrà intervenire su "vantaggi tariffari
sproporzionati", valutazione entro 2 anni [r.5678-5684]. Scritto nella scheda.

**U1-3 (difese).** (b) Accettato: basta la procura art. 3:60 BW, il gestore non può chiedere altro
[R5001 r.1028-1035, r.1045-1053]. Tolta. (a) In parte: la copertura si fa con cooperativa + assicurazione
[R5011 r.313-314], **ma** RVO propone di dividere la responsabilità "tra aziende e la parte EMS" [U5018 r.246] e
scrive che la fiducia nell'EMS incide su assicurabilità, premio e tetto della responsabilità [U5018 r.1934-1937].
Riscritta: l'EMS conta, ma non è un fossato nostro.

**U1-4 (concorrenti).** Accettato. Elenco e soldi raccolti nella sezione 2(c) e nella scheda. Restano prove di
domanda, non motivi di scarto.

**U1-5 (secondo modo non indipendente).** Accettato. Il vecchio `.awk` rifaceva la stessa formula. Ora c'è il metodo B
(simulazione su dati veri). `U1_gto_risparmio.*` resta come storico.

**U1-6 (hub gonfiati).** Accettato: caso centrale 7,9 aziende [U1028 r.76-77] × 200 kW [R5011 r.300, r.311]; 20 ×
400 come caso alto.

**U1-7 e U1-8.** Accettati: caratteristiche 2 e 3 da "sì" a "in parte", con U1009 r.46 e U1034 r.107, r.111.

**U1-9 (NVMe e "CEO").**
- *NVMe:* accettato. Dato: indice giugno 2026 memoria 604, SSD 323 [U1023 r.211]; RAM 9× a settembre [r.212]; NVMe 7×
  senza data [r.216]. Calcolo [`U1_ram_nvme_rapporto.out`, due modi]: RAM/disco **1,87×** (giugno, indici datati),
  **1,29×** (RAM 9× / NVMe 7×); solo 0,86× se NVMe 7× fosse già di giugno con RAM 6×, che contraddice la riga 211.
  Conclusione: tenere solo i dati caldi in RAM vale **più** di prima. La mia frase "spostare i dati freddi su disco
  costa più di prima" era sbagliata come conclusione: me ne prendo la responsabilità.
- *"CEO":* **respinto.** Il comunicato OVHcloud del 21/10/2025: il consiglio nomina Octave Klaba "Chairman of the Board
  and Chief Executive Officer", in vigore dal 20/10/2025 [U5024 r.124-125]. La pagina InfoQ dice "founder" [U1023
  r.207], ma lui è anche CEO. Nella scheda ora: "fondatore, presidente e CEO".

**U1-10, U1-11, U1-12.** Accettati e corretti nella scheda (citazioni DRAM; F "debole / non approfondita"; U1032 tra
le non utili).

**U3-1 (Verify contro solo SMS).** Prima difesa cercata: un cliente su Verify che sposta login su passkey fatte in
casa risparmia davvero 0,0583 $/login; e le passkey dentro Twilio Verify sono un pilota senza prezzo pubblico
[U3015 r.479] (se Twilio tenesse la base 0,05 $ anche sulle passkey, il risparmio per login sarebbe solo l'SMS: non
verificato). **Ma** lo stesso cliente può togliere la tariffa Verify **senza passkey**: Plivo "$0 Verification fee",
protezione frodi inclusa [U5021 r.52-55]. Quindi il valore che dipende da noi va calcolato sul costo che resta:
**B = 0,0083 $ SMS [U5023 r.441] + 0,0044 $ media semplice dei sovrapprezzi operatori long code [U5023 r.589-608] =
0,0127 $/OTP**. Accettato. Numeri [`U3_sms_passkey_v2.out`, verificati in awk]: 1 M OTP/mese, quota 20%:
- base A (Verify, non dipende da noi): 27.984 $ (20 punti) – 118.932 $ (85 punti);
- **base B (quello che paga chi cambia fornitore): 6.115 $ (20 punti) – 15.288-25.990 $ (50-85 punti, 3 anni)**;
- base C (solo SMS, calcolo del revisore): 3.984 $ (20 punti).
Il mio numero sta tra quello del revisore (C) e il vecchio (A) perché aggiungo i sovrapprezzi degli operatori, che il
revisore non contava (se Verify li includa già: non verificato). "Il migliore del giro" tolto.

**U3-2 (conteggi).** Accettato. Ho riletto per intero con `sed -n` U3020 (253 righe) e U3023 (236 righe); U3015,
U3021, U3022, U3030 passano in "lette in parte". Totale lette per intero: 20 (la soglia di 20 è rispettata solo così).

**U3-3 (periodi diversi).** Accettato. Corbado: adozione e login "3 yrs" [U3018 r.77, r.81]; risparmio SMS fai-da-te
5-10% contro 60-90% [r.84-87] (riga senza finestra scritta, accanto a righe a 3 anni). VicRoads: 30% a **7 settimane**
[U3019 r.54]. Ora uso la stessa finestra: 50-85 punti (numeri del venditore); i vecchi 20 punti restano solo come caso
basso, segnalato come confronto tra finestre diverse.

**U3-4, U3-5, U3-6, U3-7.** Accettati e corretti (F con condizione; Moor [U3006 r.104]; U3005 r.124; nuovo awk che
ricalcola tutte le righe del `.py` con somma mese per mese).

---

## 5. Verdetti dopo la risposta

| Idea | Prima | Dopo | Motivo (dato) |
|---|---|---|---|
| U1-A GTO NL | candidato forte | **debole, regge con condizioni** | Fee sulla bolletta 0,6-1,1 M€/anno su 500 hub (metodi A e B). Condizioni: prezzo sulla crescita (2,6-7,6 M€ lordi), dati olandesi, quota di carico spostabile reale. Non scartata: domanda provata, nessuna prova che cada. |
| U1-E memoria | non valutato | non valutato | I dati **aiutano** l'idea Java (RAM/disco 1,29-1,87×). |
| U1-F studi connessione | scartato | debole / non approfondita | Il concorrente non scarta. |
| U3-C SMS → passkey | debole | debole, più basso | Pedaggio vero 0,0127 $/OTP, non 0,0583. |
| U3-F Kafka | scartato | scartato con condizione | Vale quando Diskless è in una release. |
| Altre | — | invariate | — |

## 6. Cosa non ho verificato

- Testo dei protocolli di verifica art. 7.1g (pubblicazione prevista entro 1/7/2026 [R5001 r.318-321]): non trovato;
  non so se chiedono un EMS in modo esplicito (i 10-15 secondi sono dei contratti **pilota** [U5018 r.1977]).
- Prezzi dei c-EMS (Tibo, Withthegrid, Kenter Groendus, QuoMare, Alius): nessuno pubblico.
- Canone FlexPlus di Liander; prezzo di un generatore diesel; importo delle penali per sforamento.
- Quota di carico spostabile per 2 ore nelle PMI di un parco olandese (phi del metodo B); dati misurati di un hub
  olandese; quale delle due fonti su Bergeijk sia giusta.
- Se un gruppo accetta di pagare "per kW liberato" (richiede parlare con un hub: non gratis, non fatto).
- U3: prezzo delle passkey in Twilio Verify; prezzi SMS USA di Plivo e Vonage (U5022 bloccata); se il canone Verify
  includa i sovrapprezzi degli operatori; data dell'"NVMe 7×" di OVHcloud.
