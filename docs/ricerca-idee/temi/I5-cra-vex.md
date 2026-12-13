# I5 (giro 4, 13/12/2026 sera): triage delle CVE del kernel con Claude + VEX per il CRA (candidato F1)

**Cosa vendiamo e a chi (una riga):** per i produttori europei di dispositivi con Linux embedded (industria, IoT,
automazione, medicale) che dal 2026-27 devono gestire le vulnerabilità per il CRA, la valutazione scritta di ogni CVE
del kernel che resta dopo i filtri automatici ("tocca il nostro prodotto? sì/no, perché, con la prova"), in formato VEX
e con motivazione per il fascicolo tecnico.

## Pagine

**Lette per intero (38).** Per le pagine HTML ho letto tutto il testo dei contenuti; i menu ripetuti (righe corte di
navigazione) li ho saltati con un filtro sulla lunghezza delle righe, come fatto in F per F012. Nuove (33):
I5002, I5007, I5011, I5012, I5013, I5015, I5016, I5017, I5018, I5020, I5022, I5023, I5025, I5026, I5029, I5032,
I5033, I5039, I5042, I5045, I5047, I5048, I5051, I5052, I5056, I5058, I5059, I5060, I5062, I5063, I5064, I5072, I5075.
Già salvate e rilette intere dalla scheda F (5): F008, F009, F010, F011, F038.

**Lette solo in parte (dichiarate, non contate):** I5001 (testo del CRA, 52.000 parole: letti art. 13, 14, 64(2),
Allegato I parti I e II, definizioni 39-41, e cercato "VEX" in tutto il testo); I5008 (oss-security: metodo, costo,
prime conclusioni e coda, non tutte le 481 voci); I5036 (slide CEN-CENELEC 26-30); I5037 (valutazione d'impatto CRA:
tabelle del mercato); I5034 (cercato); I5041 (Chainguard, prima metà); I5061 (ByteSnap, 45 righe su 62); I5068 (AWS
Marketplace: sezione prezzi e descrizione); I5069; I5078 (README di BitVex, parte principale); I5050 (Wind River);
I5044 (articolo vecchio senza data, poco utile); I5006, I5057 (cercato); I5009, I5010, I5030, I5040, I5070, I5071 (solo
riassunto: articoli scientifici, I5070 e I5030 non pertinenti). F012, F013, F029, F040 riguardati in parte.

**Bloccate o vuote (21):** I5003 (GitLab, solo JavaScript), I5004 e I5031 (BSI TR-03183, connessione fallita), I5005
(linee guida della Commissione su EUR-Lex, pagina vuota 202), I5014 (Exein CRA, 404), I5019 (BusinessWire, 403), I5021
(datasheet Finite State, 404), I5024 (403), I5027 (PDF NXP, 404), I5028 (410), I5035 (Medium, 403), I5038 e I5053
(GitHub, 403), I5054 (direttiva responsabilità prodotti su EUR-Lex, 202 vuota), I5055 (000), I5065 (kernel.org, muro
anti-robot), I5067 (Payscale, 410), I5073 (Destatis, 403), I5074 (LG, solo cookie), I5076 e I5077 (sched, 403).
Per i fatti cercati lì ho usato altre fonti (es. I5056 per le linee guida della Commissione, I5058 per la direttiva).

**Ricerche web usate:** 28 su 40.

**Calcolo:** `docs/ricerca-idee/calcoli/I5_valore_triage.py` (uscita in `I5_valore_triage.out`), fatto in due modi
(dal basso e dall'alto).

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore (non ho uno strumento per lanciare un'altra
istanza di Claude né le skill gstack in questo giro). Va fatta dalla sessione principale prima di usare questo file.

---

## 0. In breve

- **Il mercato c'è ed è pagato:** Exein (italiana) ha raccolto oltre 170 M€ nel 2025 e vende l'Analyzer a **50.000 $
  l'anno** a listino [I5013, I5068]; Finite State 27 M$ di Series C [I5020]; ONEKEY nel portafoglio di PwC [I5016];
  Cybellum comprata da LG, clienti Jaguar Land Rover, Rolls Royce, Danaher, Supermicro [I5075]; consulenti tedeschi e
  inglesi vendono proprio "la valutazione esperta di ogni CVE" (emlix, ~50 esperti; ByteSnap) [I5059, I5060, I5061].
- **L'idea "i concorrenti non usano l'LLM" è falsa:** tutti hanno aggiunto un'AI nel 2024-26 (Cybellum "VM CoPilot" e
  "Ask Roman" [I5075], ONEKEY AI Agent da settembre 2026 [I5016], Exein Ray da novembre 2026 [I5025], ArmorCode
  [I5022]). Ma la usano come **assistente che spiega** i risultati della loro analisi del binario, non come chi decide
  "non affected" [I5016, I5025]. Il motivo provato è l'errore: AWS stima che il **5-10%** delle decisioni del suo agente
  sul kernel siano problematiche e tiene due ingegneri a rivedere [I5007].
- **Farlo in casa è già possibile e costa poco:** un ingegnere di CIQ ha triato 481 CVE del kernel con Claude in 5
  livelli per **192 $** [I5008]; AWS e Microsoft lo fanno internamente [I5007]; NVIDIA ha pubblicato il suo agente
  [I5039]; ci sono strumenti aperti (CIP, Bootlin/Yocto, BitVex) [I5051, F038, I5078].
- **Il VEX non è obbligatorio per legge:** il testo del CRA non nomina mai il VEX (cercato in tutto I5001). Obbliga a
  vendere "senza vulnerabilità sfruttabili note", a fare l'SBOM e a documentare le vulnerabilità [I5001].
- **Verdetto: regge con condizioni** (sezione 7). Non cade: soldi veri, obbligo di legge, volume che cresce. Ma il
  vantaggio non può essere "usiamo Claude": deve essere **ridurre il tempo di revisione dell'ingegnere con prove
  controllabili**, e va dimostrato con una prova sui dati pubblici prima di qualsiasi vendita.

---

## 1. Chi lo vende già (concorrenti, pagine lette)

| Chi | Cosa fa davvero | Soldi / clienti | Prezzo |
|---|---|---|---|
| **Exein** (Roma) | Analyzer: analisi del firmware binario senza sorgente, SBOM, controllo CRA, "AI Compliance Tool" per i documenti [I5068]; Ray (nov. 2026): agente AI conversazionale sopra i risultati, usa "CVE reachability data" per dire cosa conta [I5025]; runtime security Photon [I5025] | >170 M€ raccolti nel 2025 (100 M€ + 70 M€ Series C) [I5013]; "più di due miliardi di dispositivi" (numero del venditore) [I5025] | **50.000 $ / 12 mesi**, tutta l'organizzazione, scansioni illimitate (listino AWS) [I5068] |
| **Finite State** (USA) | Analisi binaria e del firmware, SBOM, VEX, "signed compliance packages", reachability con EPSS [I5020, I5064] | 27 M$ Series C; clienti: reti elettriche, laboratorio USA, case auto, dispositivi medici (senza nomi tranne JET Optoelectronics) [I5020] | non pubblico (datasheet 404, I5021) |
| **ONEKEY** (Düsseldorf, PwC) | Analisi del binario, "Automated Impact Assessment" a regole per vulnerabilità con punteggio, marca "not affected" sotto una soglia, VEX [I5017, I5063]; AI Agent (set. 2026): domande in linguaggio naturale sui risultati, "evidence first" e "non sostituisce l'analisi tecnica" [I5016] | non trovato | non pubblico |
| **Cybellum** (Israele, LG) | Piattaforma di sicurezza prodotto, SBOM, VEX/CSAF, triage con "VM CoPilot" e AI "Ask Roman" dal 2024 [I5018, I5075] | clienti JLR, Supermicro, Danaher, Rolls Royce, Hyundai, ASUS [I5075] | non pubblico |
| **Lynx Vigiles** (ex Timesys) | SBOM + database CVE curato a mano per Yocto/Buildroot, filtro Kconfig, VEX [I5026, F010] | >90.000 SBOM elaborati (numero del venditore) [I5029] | non pubblico |
| **ArmorCode** | Piattaforma "agentic AI" generica con flussi CRA, SBOM/VEX, scadenze di notifica [I5022] | non letto | non letto |
| **MontaVista** | Distribuzione CGX + servizio MVSecure: "tracciamo le CVE, valutiamo l'applicabilità" sulla loro distribuzione [I5023] | non letto | non letto |
| **Canonical** | Ubuntu Core/Pro per dispositivi: correzioni testate sulla scheda del cliente [I5045] | — | SmartStart da 25.000 $, consulenza **2.400 $/giorno** [I5045] |
| **Wind River** | Linux Yocto in abbonamento con monitoraggio vulnerabilità e PSIRT [I5050] | — | non letto |
| **Consulenti**: emlix (DE), ByteSnap+Digi (UK), Bootlin (FR) | emlix: SBOM, monitoraggio, "ogni finding valutato da esperti emlix" nel contesto del prodotto, report VEX [I5059]; ByteSnap: filtro per la configurazione e patch, report mensili, su NXP i.MX e ST [I5061]; Bootlin: sbom-cve-check (aperto) [F038] | emlix ~50 esperti [I5060] | ByteSnap: in casa costa "£25.000+ per linea di prodotto" (numero del venditore) [I5061] |
| **Aperti / gratis** | CIP kernel-cve-triage (Siemens) [I5051]; sbom-cve-check ufficiale in Yocto 6.0 [F038]; classe Yocto di Ericsson -70% falsi positivi [I5048]; BitVex (SBOM + .config + device tree → OpenVEX) [I5078]; Linux CVE workgroup (Google, Microsoft, Canonical, Oracle, Red Hat, SUSE, Amazon), 704 CVE analizzate [I5047]; agente NVIDIA [I5039] | — | gratis |

Non letti (nessuna pagina letta, quindi nulla da dire): NetRise, Binarly, Sternum, CRACI oltre a F002, Siemens prodotti
commerciali. NetRise e Binarly risultano nelle ricerche con raccolte di 10 M$ e 10,5 M$ (solo titoli, non letti).

## 2. I clienti se lo fanno in casa?

**Sì, i grandi; e lo fanno già con gli LLM.**
- AWS (kernel di EC2): filtro senza AI che toglie ~70% (versione e file compilati, dal JSON delle CVE del kernel),
  poi un agente AI riceve sorgente, configurazione, modello di minaccia e produce una tabella; 3,4 secondi per CVE
  contro "minuti" per una persona; due ingegneri rivedono; "la revisione è ora il passo più lento"; 5-10% di decisioni
  problematiche (stima informale) [I5007].
- Microsoft Azure Linux: verdetti da una tabella di regole, l'AI suggerisce solo gli ingressi [I5007].
- CIQ: 481 CVE del kernel (1-23 luglio 2026) in 5 livelli di Claude; i passaggi avversari hanno corretto 3 errori dei
  primi livelli; "una sola passata non è affidabile"; costo 192 $ [I5008].
- Siemens/CIP, Schneider (finanzia Bootlin), Ericsson: strumenti aperti [I5051, F038, I5048].
- I piccoli no: ONEKEY su 300 aziende tedesche, solo il 14% ha misure estese per il CRA [F013]; ENISA: nelle PMI la
  gestione delle vulnerabilità è "informale o reattiva" [F041, scheda F].

## 3. Quanti CVE restano, quanto tempo, chi paga, quanto

**Numeri veri sul residuo (domanda specifica):**
- CIP, kernel 4.19 + configurazione CIP, CVE del 2024: filtrate **2.658 su 2.953 (90,01%)**, ne restano **295** [I5051].
  Sullo stesso 4.19 a fine vita, delle ~1.000 CVE non corrette se ne esclude solo il 56% [F011].
- AWS: il filtro semplice toglie ~70%, quindi ne resta ~30%, e "dipende molto dalla configurazione" [I5007].
- Ericsson con i metadati Yocto: -70% falsi positivi [I5048].
- Volume: 3.529 CVE del kernel nel 2024 [I5011]; 2.308 nel primo semestre 2026 [F032]; ~16 al giorno nel 2026, 848
  pubblicate il solo 15 agosto 2026 [I5007]; 481 in 23 giorni di luglio 2026 [I5008].
- [deduzione, calcolo I5] Per **una** configurazione, nel 2026: **460-1.750 CVE l'anno** da guardare dopo il filtro
  (10% con il filtro forte CIP, 30% con quello semplice).

**Tempo per CVE (fonti):** AWS: "minuti per una persona" per la classificazione [I5007]; Chainguard: circa **3 ore**
per un'analisi completa di sfruttabilità in un container [I5041]; NVIDIA: "da ore o giorni a secondi" [I5039]; Pixee
2-4 h (venditore AppSec, scheda F, F035). **Nessuna misura sul kernel embedded**: è il dato più debole.

**Valore per un cliente tipo (calcolo `I5_valore_triage.py`, due modi):**
- Modo 1 (dal basso, CVE × residuo × ore × costo): da **14.000 a 525.000 €/anno per linea di prodotto**, caso medio
  ~88.000 €. Le ore (0,5-3 h) e il costo orario (60-100 €/h) sono ipotesi; l'unico dato pubblico sul costo è la media
  UE di tutta l'economia, 34,9 €/h nel 2025 [I5072].
- Modo 2 (dall'alto, spesa dichiarata): 13.500 €/anno (mantenimento CRA prodotto base) e 37.000 € (prodotto critico)
  [F040]; ByteSnap £25.000+ per linea di prodotto [I5061]; Exein 50.000 $/anno a listino [I5068].
- **Lettura onesta:** il modo 1 (quanto servirebbe) è più alto del modo 2 (quanto dicono che si spende). Vuol dire che
  oggi molti non fanno davvero il lavoro: il "risparmio" per loro è rispetto a un costo che il CRA impone, non rispetto
  a una spesa che c'è già. Questo pesa sul modello "percentuale del risparmio verificato" (vedi 5 e 7).
- Costo del modello AI: ~0,40 $ per CVE nella pipeline CIQ [I5008] → 180-700 $/anno per linea. Trascurabile rispetto al
  valore; il costo vero è la revisione umana.

**Chi firma:** [deduzione dalle pagine dei venditori] il responsabile della sicurezza di prodotto (PSIRT) o il capo
dell'ingegneria/CTO nelle aziende medie; le pagine si rivolgono a "product security managers" [I5018] e a "engineering
teams" [I5061]. Non ho trovato un dato su chi firma davvero.

**Quanti produttori europei:** la valutazione d'impatto del CRA conta **22.773** imprese di manifattura ICT nell'UE
(2019), o **249.513** con la definizione larga dell'hardware; il 97,1% sono PMI [I5037]. Il 58% degli sviluppatori
embedded usa sistemi basati su Linux (JetBrains 2025, persone e non aziende, include hobbisti) [I5042]. Tetto grezzo:
13.000-145.000 imprese [deduzione, calcolo]. Quante hanno un proprio kernel/BSP e almeno 10 dipendenti: **non lo so**
(cercato nella valutazione d'impatto e nei sondaggi; il dato non c'è).

## 4. Cosa chiede davvero il CRA (domanda specifica)

- **VEX obbligatorio? No.** La parola non compare nel regolamento [I5001, ricerca nel testo intero]. Il prEN 40000-1-3
  (lo standard sulla gestione delle vulnerabilità) chiede SBOM, monitoraggio, valutazione, priorità e informazioni sulle
  vulnerabilità corrette "in un formato leggibile a macchina ampiamente riconosciuto, dove appropriato" [I5033]; non ho
  trovato il VEX nominato nel riassunto. Lo standard ha **mancato la scadenza del 30/11/2026** ed è ancora bozza finale
  [I5032]. KU Leuven: il VEX "non è ancora richiesto esplicitamente dalla maggior parte delle norme" ma è la pratica
  migliore [F009]. BSI TR-03183 (che si dice tratti VEX/CSAF): **bloccata, non verificato** [I5004, I5031].
- Cosa è obbligatorio: vendere "senza vulnerabilità sfruttabili note" in base alla valutazione dei rischi; SBOM almeno
  delle dipendenze di primo livello; correggere "senza ritardo"; documentare sistematicamente le vulnerabilità note
  [I5001, Allegato I e art. 13(7)]. FAQ della Commissione: non serve essere privi di tutte le vulnerabilità, "non tutte
  sono sfruttabili in condizioni operative pratiche" [I5036, slide 29]. Multe fino a 15 M€ o 2,5% del fatturato [I5001,
  art. 64(2)]. Supporto di almeno 5 anni [I5001, art. 13(8)].
- **Punto che rafforza l'idea:** linee guida finali della Commissione: una vulnerabilità sfruttata in un componente di
  terzi va notificata (24 h) **solo se è davvero sfruttabile ed è stata sfruttata nel prodotto del produttore** [I5056].
  Quindi decidere in fretta "il nostro dispositivo è colpito?" è un obbligo pratico, non un lusso. Esempio: Copy Fail
  (CVE-2026-31431, kernel) è entrata nel catalogo CISA degli sfruttamenti attivi il 1/5/2026 [I5050].

## 5. Responsabilità legale se il VEX sbaglia (domanda specifica)

- Gli obblighi e le multe restano del **produttore** [I5001, art. 13-14, 64]. Chi fa solo una parte del lavoro non è
  "produttore" del dispositivo [F008: definizione art. 3(13)] [deduzione].
- Direttiva 2024/2853 sulla responsabilità per prodotti difettosi, in vigore dal 9/12/2026: il software (anche
  embedded) è un prodotto; non correggere vulnerabilità note può essere un difetto; il giudice può presumere il difetto
  se il produttore non dimostra i processi; la responsabilità verso i danneggiati non si può escludere per contratto
  [I5058]. Testo ufficiale bloccato [I5054].
- [deduzione] Un nostro "non affected" sbagliato diventa un rischio del cliente; il cliente vorrà che un suo ingegnere
  firmi. Un fondatore solo non può assumersi la responsabilità del verdetto: il prodotto deve **preparare** la decisione
  con prove, non firmarla. Limitare la nostra responsabilità nel contratto B2B: **non verificato** (serve un avvocato,
  fuori dai vincoli).

## 6. Perché i concorrenti non lasciano decidere l'LLM (domanda specifica), e il modo diverso

**Prove:**
- Lo fanno come assistente, non come giudice: ONEKEY "non sostituisce l'analisi tecnica", "evidence first" [I5016];
  Exein Ray "interfaccia conversazionale" sopra i risultati dell'Analyzer [I5025]; Microsoft: verdetti da regole, l'AI
  suggerisce [I5007].
- Il motivo è l'errore e la responsabilità, non la mancanza di soldi: AWS 5-10% problematiche, "non vogliamo legare la
  sicurezza all'uscita di un agente" [I5007]; chiedere a un LLM "è un vero bug?" dà risultati "molto inaffidabili"
  senza un metodo guidato (BugLens, kernel: precisione da 0,10 a 0,72 solo con passi strutturati) [I5071]; CIQ: una
  passata sola sbaglia, servono livelli avversari [I5008].
- I grandi (Finite State, ONEKEY, Exein) vendono "senza sorgente": analizzano il binario [I5020, I5068, I5017]. È una
  scelta di prodotto (funziona anche sui fornitori), ma senza sorgente e senza la configurazione del build la prova
  "file non compilato / funzione non raggiungibile" è più debole [F009: "il build system è la fonte di verità"].
- I consulenti (emlix, ByteSnap) vendono ore di esperti [I5059, I5061]: [deduzione] automatizzare riduce il loro
  fatturato.

**Il modo diverso (stile Olix), nello stesso mercato:** non "Claude decide", ma **Claude produce per ogni CVE una prova
che si controlla a macchina e un ingegnere conferma in un minuto**:
1. filtro deterministico già noto (versione, file compilati, Kconfig: CIP/Yocto) [I5051, I5048];
2. sul residuo, analisi a livelli con passaggio avversario (metodo CIQ) [I5008], sul **sorgente e la configurazione
   del cliente** (non sul binario), con le patch del BSP del fornitore (NXP, Rockchip...) [F010];
3. ogni "non affected" esce con una giustificazione VEX standard e una **prova verificabile da un programma** (il file
   non è nel build, l'opzione è disattivata, la funzione non ha chiamanti nel kernel compilato, la patch è già
   presente): ciò che non si può provare va all'ingegnere come "da valutare", mai come "non affected";
4. si misura il tempo di revisione, che per AWS è ora il collo di bottiglia [I5007].
Perché funzionerebbe: attacca il costo che resta (la revisione) e il rischio che blocca tutti (il falso negativo).

**Domande da investitore:**
- *Perché comprano noi e non Exein/ONEKEY?* [deduzione] Perché loro danno un punteggio e una chat sul binario; noi
  diamo la decisione già pronta con la prova, sul loro build Yocto, e un numero misurato di falsi negativi. Si compra
  insieme a loro (usano già un SBOM), non al loro posto. **Da dimostrare** con la prova (sezione 8).
- *Cosa facciamo in più?* Le prove controllabili per ogni CVE e il residuo che i filtri lasciano.
- *Perché saremmo più forti?* Oggi non lo siamo. Lo diventeremmo solo con: (a) un tasso di falsi negativi misurato e
  pubblicato; (b) un archivio di valutazioni confermate dagli ingegneri, riusabili tra clienti con lo stesso BSP
  [deduzione: il Linux CVE workgroup mostra che l'analisi di base è condivisibile tra aziende, ma soffre di ritardo e
  poca copertura, I5047].

**Difendibile contro "lo rifaccio con Claude e open source"?** **Debole.** CIQ l'ha fatto per 192 $ [I5008], BitVex e
CIP sono aperti [I5078, I5051]. Quello che non si copia subito: la misura dei falsi negativi su molti casi, l'archivio
delle conferme, l'integrazione con i BSP dei fornitori. Non è un fossato forte.

## 7. Verdetto: **regge con condizioni**

Non cade: soldi veri e provati (Exein 50.000 $/anno a listino, 170 M€ raccolti [I5068, I5013]; consulenti che vendono
la stessa valutazione [I5059, I5061]); obbligo di legge con date [I5001]; volume in crescita [I5007, I5011].

Condizioni (ognuna da verificare):
1. **Falsi negativi:** la prova (sezione 8) deve mostrare zero "non affected" sbagliati sui casi noti. Il dato AWS
   (5-10% problematiche, informale) dice che non è scontato [I5007].
2. **Il cliente firma, noi prepariamo:** niente responsabilità del verdetto su un fondatore solo (sezione 5).
3. **Modello di prezzo:** "percentuale del risparmio verificato" funziona solo dove il cliente spende già ore misurabili
   (aziende medie con PSIRT o con un consulente). Per chi oggi non fa nulla, il riferimento deve essere il preventivo
   dell'alternativa (consulente o assunzione): da decidere con Mirko (decisione grande, punto 3 dell'Autorizzazione).
4. **Posizione:** venduto come aggiunta a Yocto/sbom-cve-check e alle piattaforme esistenti, non contro di loro.
5. Il CRA **non** obbliga al VEX: si vende "la valutazione documentata", il VEX è il formato.

## 8. Cosa va testato (il prodotto non è finito con la ricerca)

1. **Prova di verità sui dati pubblici (gratis da scaricare):** il repository CIP ha casi di test con il risultato atteso
   per CVE, kernel e configurazione [I5051] e il tracker cip-kernel-sec in YAML [I5052]; le CVE del kernel nel catalogo
   CISA (es. Copy Fail [I5050]) sono casi "sicuramente affected se il modulo c'è". Misura: falsi negativi (devono essere
   0), quante CVE del residuo chiudiamo con prova, quante restano "da valutare".
2. **Prova su un build Yocto pubblico** (es. una BSP aperta con il suo .config): residuo vero dopo sbom-cve-check e CIP.
3. **Tempo di revisione:** quanto ci mette un ingegnere a confermare una nostra prova rispetto a valutare da zero (serve
   un ingegnere vero: oggi non disponibile).
4. **Costo:** il dato 0,40 $/CVE [I5008] è senza sorgente del cliente; va rimisurato. **Le chiamate all'API costano:
   serve il sì di Mirko** (regola Autorizzazione 1).

## Cosa non ho potuto verificare

- Ore per CVE del kernel in un'azienda europea: nessuna misura pubblica trovata (solo Chainguard sui container, AWS
  "minuti", venditori). Il calcolo resta un ordine di grandezza.
- Costo orario di un ingegnere embedded in Germania/Italia: Payscale (410) e Destatis (403) bloccate; uso ipotesi.
- Prezzi di Finite State, ONEKEY, Cybellum, Vigiles: non pubblici. Solo Exein ha un listino [I5068].
- BSI TR-03183 (VEX/CSAF): bloccata due volte; non so cosa chieda.
- Testo delle linee guida della Commissione (EUR-Lex vuota): uso il riassunto di uno studio legale [I5056].
- Quante aziende europee hanno un kernel proprio: il dato non esiste nelle fonti lette.
- Se si può limitare la nostra responsabilità nel contratto: domanda legale, non verificata.
- NetRise, Binarly, Sternum, CRACI: nessuna pagina nuova letta.
