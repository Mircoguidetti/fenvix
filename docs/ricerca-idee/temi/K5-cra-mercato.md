# K5 (giro 4, 13/12/2026 sera): seconda passata su I5 (CRA, CVE del kernel embedded): mercato, spesa, chi firma, concorrenti, lavoro manuale che resta

**Cosa vendiamo e a chi (una riga, dopo questa passata):** ai produttori europei di dispositivi con Linux embedded
costruito sul kernel del fornitore del chip (BSP di NXP, ST, Rockchip...), le **correzioni** delle CVE del kernel già
portate nel loro albero (backport e rebase fatti da agenti, compilati e provati nella loro CI, con il record VEX), che
un loro ingegnere rivede e firma. Non solo il giudizio "ci tocca / non ci tocca" (I5), che oggi vendono già altri.

## Pagine

**Lette per intero, nuove (46):** K5001, K5002, K5003, K5004, K5005, K5006, K5007, K5008, K5009, K5010, K5011, K5013,
K5014, K5015, K5016, K5017, K5019, K5020, K5024, K5026, K5027, K5028, K5029, K5030, K5031, K5035, K5037, K5041, K5042,
K5044, K5047, K5048, K5051, K5052, K5054, K5056, K5057, K5058, K5060, K5061, K5062, K5065, K5070, K5072, K5075, K5078.

**Fonti di I5 rilette per intero (8):** I5007, I5013, I5015, I5025, I5034, I5049, I5068, I5069. **Totale: 54.**
Altri ID I5 citati sotto (I5001, I5016, I5017, I5020, I5042, I5045, I5052, I5059-I5061, I5063, I5064, I5075) sono
ripresi da quanto scritto in `temi/I5-cra-vex.md`, non riletti in questa passata.

Metodo di lettura: tutto il testo; per le pagine HTML ho tolto le righe di menu ripetute (filtro sulla lunghezza e sui
duplicati), come in I5 e F. Il rapporto della Linux Foundation (K5011, 1.689 righe) è letto tutto, appendici comprese.

**Lette solo in parte (non contate):** K5036 (articolo PortGPT, 15.600 parole: letto il metodo; i risultati li prendo
da K5037 letto per intero), K5038 (BackportBench, solo titolo), K5045 (articolo sul "kernel lock-in" dei dispositivi
SOHO: letto il riassunto), K5059 (contratto CIP: letta la tabella delle quote), K5023 e K5071 (articoli italiani: il
corpo non si scarica, solo titolo e cappello), K5046 (Ezurio, non letta), I5037 (valutazione d'impatto: lette le
tabelle delle imprese, pp. 37-41).

**Bloccate o vuote (20):** K5012 e K5018 (PwC, 403), K5022 (ECSO, vuota), K5025 (prezzi ONEKEY su ITQlick, 403), K5033
(NetRise, 403), K5034 (403), K5039 e K5040 (TuxCare, 403), K5043 (forum Toradex, vuoto), K5049 (The New Stack, 403),
K5050 (lista Linaro, 404), K5053 (PDF NXP, 404), K5055 (forum OpenEmbedded chiuso), K5063 (forum NXP, 403), K5069
(sched, 403), K5073 (salari jobvector, 403), K5076 (element14, nessuna risposta), K5077 (Substack, 404), K5079 (403).
Scartate perché doppie o fuori tema (cancellate, non contate): K5021 (= F010), K5032 (= K5035), K5064 (= K5002),
K5066-K5068 (avvisi Ubuntu), K5074 (articolo sbagliato).

**Ricerche web usate:** 27 su 40.

**Calcolo:** `docs/ricerca-idee/calcoli/K5_mercato_backport.py` (uscita `.out`), rifatto da capo in awk
(`K5_mercato_backport.awk`, uscita `_awk.out`): stessi numeri.

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore (non ho le skill gstack né un modo per lanciare
un'altra istanza di Claude). Va fatta dalla sessione principale prima di usare questo file.

---

## 0. In breve (le cose che cambiano rispetto a I5)

1. **Il "metodo diverso" di I5 lo vende già Finite State.** Sulla sua home (K5030, letta per intero, dicembre 2026):
   "Every finding gets four checks, automatically. Your engineers work the handful that pass; the rest close on their
   own, each with a VEX record that says why", con agenti che "cercano di smentire" ogni risultato, bozze automatiche
   delle notifiche CRA a 24 h/72 h/14 giorni "reviewed and signed by your team", e un servizio gestito "We run your
   product security program". È quasi esattamente la proposta di I5 (prova per ogni "non affected", l'ingegnere firma).
   Exein dichiara "LLM-powered filtering" e "AI-driven remediation" dentro Yocto (K5002). ONEKEY ha una roadmap
   "Decision Intelligence" in 4 fasi (K5031). **Quindi "triage + VEX con Claude" da solo non è più un modo diverso.**
   Non dico che I5 cade: non ho prove che il prodotto di Finite State funzioni come dice (numeri del venditore). Dico
   che come vantaggio non regge davanti a un investitore.
2. **Il lavoro caro che resta è la correzione, non il giudizio.** Le pagine dei venditori di manutenzione lo dicono da
   sole: "A dashboard … cannot patch a BSP, maintain a release branch, backport a fix" (Lynx, K5026); "Finding CVEs is
   only a part of the process … resolving conflicts requires a deep understanding of how the driver works. This is a
   highly specialized skill-set that is not widespread among end-customers" (Timesys/NXP, K5047); il kernel NXP 4.14.98
   aveva **~6.659 patch del fornitore** sopra il kernel ufficiale, da riportare a ogni aggiornamento (K5047).
3. **Questo lavoro si paga già, a mano, ed è lento:** Lynx/Timesys vende la manutenzione del BSP a "meno di metà del
   costo di un ingegnere junior" all'anno, con 1-4 rilasci all'anno e una sola emergenza inclusa (K5051, numero del
   venditore); ICS uguale, 1-4 aggiornamenti l'anno (K5054); Wind River "quarterly updates" (K5060); CIP fa pagare
   **20.000 $ l'anno per scheda** e 100-220 mila $ l'anno ai membri Gold/Platinum per un kernel a 10 anni che però
   **non contiene le patch dei fornitori** (K5058, K5065).
4. **Gli agenti per il backport funzionano già, ma solo dentro i grandi:** Microsoft (Azure Linux) usa agenti per il
   backport e il ciclo "compila e prova" ha portato il successo dal ~50% all'~80% (I5007); Red Hat ha presentato a LPC
   2026 l'automazione dei backport delle CVE del kernel "possibly with AI coding assistance" (K5062); i manutentori
   stable del kernel usano più LLM che votano per scegliere i backport (K5048); PortGPT: 9 backport su 18 accettati
   dalla comunità sul ramo 6.1 (K5037). Nelle pagine lette dei venditori embedded (Lynx, Wind River, ICS) **non c'è
   nessuna menzione di AI nel backport**.
5. **Il nuovo "metodo diverso":** stesso mercato (obbligo CRA di gestire le vulnerabilità e dare aggiornamenti di
   sicurezza per tutto il periodo di supporto), stessi clienti, stessi soldi che oggi vanno a Lynx/Timesys, Wind River,
   ICS, consulenti; ma il lavoro di porting lo fanno agenti con ciclo compila-e-prova, e il cliente paga a correzione
   accettata. Verdetto: **regge con condizioni** (sezione 7). È un cambio di direzione del candidato: decisione di Mirko.

---

## 1. Quanti produttori sono soggetti al CRA, in Europa e in Italia; quanti con Linux embedded

| Dato | Valore | Fonte |
|---|---|---|
| Imprese di manifattura ICT nell'UE (2019) | **22.773**, di cui 97,13% PMI e l'82% delle PMI micro (<10 addetti); le grandi sono il 2,87% ma fanno il 78,1% del fatturato | I5037 (valutazione d'impatto della Commissione, pp. 37-41) |
| Con la definizione larga (macchine e apparecchi) | **249.513** imprese | I5037 |
| Imprese ICT manifatturiere in Italia (2019) | **3.303** (Germania 4.423, Francia 1.416) | I5037, tab. 22 |
| Costruttori europei di macchine utensili | ~1.500 imprese, oltre l'80% PMI, 25,8 mld € | K5020 (CECIMO) |
| Costo totale del CRA per i produttori (stima Commissione 2022) | "fino a **29 miliardi** €" aggregati | I5034 |
| Costo dichiarato dall'industria elettrica tedesca | regolamenti cyber (soprattutto CRA e NIS2) fino al 2030 = **~1,4% del fatturato previsto** | K5014 (ZVEI) |
| Prodotti nei portafogli ZVEI | 65% categoria base, ~21% "importanti classe I" | K5014 |

**Stima (calcolo K5, due modi, stessi numeri):** imprese ICT con almeno 10 addetti ≈ **4.600 nell'UE** e **≈ 670 in
Italia** (Italia: applico la stessa quota di micro imprese della media UE, ipotesi). Con le macchine utensili ≈ 5.400.
Quante hanno un proprio Linux embedded: **il dato non esiste** nelle fonti lette (cercato in I5037, K5011, K5014,
K5013, K5019). Uso un'ipotesi 30-60% (JetBrains: 58% degli sviluppatori embedded usa Linux, ma sono persone, I5042).
Risultato: **~1.600-9.700 kernel/BSP da mantenere nell'UE, ~200-1.200 in Italia** [deduzione, calcolo].

Associazioni italiane (ANIE, Anitec-Assinform): **nessun numero trovato** (una ricerca, nessuna pagina con dati;
Assolombarda K5024 ha solo la guida e il bando). Dato italiano utile: il bando europeo SECURE (coordinato da ACN) dà
fino a **30.000 € a fondo perduto al 50%** per la conformità CRA delle PMI (K5024); nella prima chiamata **259 proposte
in tutta Europa**, 11 vincitrici italiane, quasi tutte software house e consulenti, non costruttori di dispositivi
(K5027). [deduzione] Le PMI italiane che fanno dispositivi non si sono mosse in massa.

## 2. Quanto spendono oggi e quanto prevedono di spendere

- **Bitkom** (1.003 imprese tedesche ≥10 addetti, aprile-giugno 2026): il CRA è noto al 67%, ma solo il **29%** sa cosa
  significa per sé; il 28% non lo conosce (K5009). Non chiede la spesa.
- **ONEKEY** (300 industrie tedesche, 2025): solo il **14%** ha misure estese; 38% primi passi; 38% niente; sfide: 24 h
  (37%), secure by design (35%), SBOM (29%), gestione continua delle vulnerabilità (~29%) (K5016).
- **Linux Foundation 2026** (843 risposte, moduli produttori n=194-219): solo il **41%** dei produttori pensa di essere
  conforme entro dicembre 2027, il 39% non sa; SBOM per tutti i prodotti 32%; il **51%** si limita ad aspettare la
  correzione dal progetto a monte e solo il 23% corregge da sé; il **40%** passerà i costi sui prezzi (media +4%), PMI
  47%; il 39% non ha ancora deciso (K5011, pp. 13-16 e appendici A7-A11). Mantenere fork privati costa in media 86 fork
  × 60 ore = 5.160 ore ≈ 258.000 $ a ciclo di rilascio (stima LF a 50 $/h, K5011 p. 14).
- **Costruttori industriali nordici** (12 aziende, KONE e altri, intervista di un'ora): il 50% prevede un aumento dei
  costi di sviluppo sotto il 20%, il 25% tra 20 e 40%, il 25% nessun aumento (K5019).
- **ZVEI**: 1,4% del fatturato fino al 2030; 61% delle imprese UE fatica ad assumere esperti cyber (K5014).
- **Bitkom (agosto 2026, 15 scenari)**: mancano criteri chiari per "la valutazione della sfruttabilità delle
  vulnerabilità"; standard armonizzati attesi tra ottobre 2026 e ottobre 2027 (K5013).
- **Spesa per la manutenzione del kernel/BSP oggi (prezzi letti):** CIP 20.000 $/scheda/anno, Gold 100-120 mila $,
  Platinum 200-220 mila $ (K5058); Lynx "< ½ ingegnere junior" per BSP (K5051, venditore); un commento sotto l'intervista
  NXP/Timesys: "Cost is about same for one board as one engineer" (K5047, commento anonimo, non verificabile); Exein
  Analyzer 50.000 $/anno (I5068); Canonical SmartStart 25.000 $ (I5045); bando SECURE: progetti da 40-60 mila € (K5027).

**Valore per un cliente tipo (calcolo K5):**
- Modo B (dall'alto, prezzi pagati oggi): **18.000-40.000 € per BSP all'anno** (dalla quota CIP al servizio gestito;
  il costo dell'ingegnere junior, 55-80 mila €, è un'ipotesi: la fonte sui salari era bloccata, K5073).
- Modo A (dal basso, ore): da 12.700 € a 620.000 € per BSP all'anno; tutte le ore sono ipotesi (nessuna misura
  pubblica delle ore per backport trovata). Come in I5, il modo A alto è molto sopra quello che il mercato paga:
  [deduzione] la maggior parte oggi **non fa** il lavoro (LF: 51% aspetta il fix a monte), e il valore vero è il
  prezzo dell'alternativa (servizio gestito o assunzione), non le ore teoriche.
- Tetto del mercato servibile (BSP × prezzo modo B): **30-390 M€/anno nell'UE, 4-48 M€/anno in Italia** [deduzione;
  la quota "con Linux proprio" e i "BSP per azienda" sono ipotesi].

## 3. Chi firma e come comprano

- **Chi firma il giudizio tecnico:** nelle 12 aziende industriali intervistate ha risposto "un senior technical
  cybersecurity manager"; la **dichiarazione di conformità e la marcatura CE le firma il team qualità**, che teme di non
  avere le competenze cyber (K5019). Exein scrive per tre ruoli: ingegneri firmware, team di sicurezza prodotto, team
  compliance (K5003). Finite State: "your team reviews and signs" (K5030). VDE: la conformità coinvolge sviluppo,
  qualità, compliance e acquisti (K5017).
- **Esempi di chi ha comprato:** OPEX (1.600 addetti) ha comprato l'assessment "CRA Fast Start" di ONEKEY; firma il
  "Director of DMA Design Engineering" (K5035). Clienti citati da Exein: DB Systemtechnik (Head of IT Process…, IoT &
  Edge), AAEON Europe (Senior Engineering Manager), SECO (Chief Sales Officer, come partner), MediaTek (K5001).
- **Come comprano (modelli letti):** (a) assessment a progetto (ONEKEY Fast Start, VDE, K5035, K5017); (b) piattaforma
  in abbonamento annuo fisso, senza posti, con moduli aggiuntivi (Finite State K5029; Exein 50.000 $ tutto incluso,
  I5068; Exein anche "Pay-Per-Scan" tramite rivenditore, I5069); (c) **servizio gestito di manutenzione del BSP** a
  cadenza scelta 1-4 rilasci/anno (Lynx K5051, ICS K5054, Wind River K5060-K5061, NXP tramite Timesys K5047); (d)
  consorzio (CIP, K5058); (e) consulenti (emlix, ByteSnap, I5059-I5061; Collabora K5042); (f) contributi pubblici
  (SECURE, K5024).

## 4. I concorrenti

**Exein (Roma)** — pagine lette: home, Analyzer, piattaforma, chi siamo, partner, sito CRA, due blog su Ray (K5001-K5008),
più I5068, I5069, I5013, I5025, I5015, K5070, K5072.
- *Cosa vende:* **Analyzer** (analisi del firmware binario o dell'SBOM, "senza codice sorgente"; Linux, RTOS, Docker,
  UEFI, Android; "Reachability scoring and LLM-powered filtering prioritize the CVEs that are actually exploitable";
  "AI-driven remediation runs directly inside Yocto and CI/CD pipelines"; "AI-powered CRA evidence mapping") (K5002);
  **Runtime** (protezione sul dispositivo, il cuore dell'azienda: "the only global player offering dedicated runtime
  security for Physical AI", K5004); **Ray** (beta, novembre 2026, gratis per i clienti Analyzer: chat sopra i dati
  dell'Analyzer; "a starting point, not a final verdict", "never acts on its own", non manda il firmware al modello)
  (K5003, K5008); "AI Compliance Tool" (premio Embedded World 2026, K5004).
- *Prezzi:* Analyzer **50.000 $ / 12 mesi**, tutta l'organizzazione, scansioni illimitate (I5068); anche abbonamento o
  pagamento a scansione tramite rivenditore francese (I5069). Runtime: non pubblico.
- *Clienti e numeri:* DB Systemtechnik, AAEON, SECO, MediaTek, Kontron (K5001, K5015); livello Yocto "di default da
  Scarthgap" e integrazione in MediaTek Genio (K5006); ~100 dipendenti, ricavi ×5 nel 2025, **50% dei ricavi in
  Asia-Pacifico, 30% Europa, 20% USA**, contratti di 5-10 anni con i grandi fornitori (K5070); 170 M€ raccolti nel 2025
  (I5013), poi 270 M$ nel 2026 a 1,7 mld $ di valutazione (K5072).
- *Come usa l'AI:* filtro con LLM, chat Ray, rimedio guidato, documenti CRA. [deduzione] Il suo motore di soldi è il
  runtime venduto tramite fornitori di chip e moduli, non il lavoro sul kernel del cliente.

**Finite State (USA)** (K5028-K5030, I5020, I5064): analisi del firmware compilato; quattro controlli automatici per
risultato (codice presente e chiamato? sfruttata? esposta? attivabile dagli agenti?) con chiusura automatica e record VEX;
"Proving Ground" che attacca ogni build "for less than one manual pen test per product, per year"; bozze delle notifiche
CRA; servizio gestito; MCP per gli agenti del cliente. Prezzo: canone annuo fisso per livelli, senza posti, moduli à la
carte, non pubblico (K5029). 27 M$ di Series C (I5020).

**ONEKEY (Düsseldorf, portafoglio PwC)** (K5031, K5035, K5016, I5016, I5017, I5063): analisi binaria "in minuti",
"Digital Cyber Twins" per il monitoraggio 24/7, Compliance Wizard, priorità automatica per il PSIRT; assessment "CRA Fast
Start"; roadmap AI in 4 fasi dove "la valutazione finale resta all'uomo". Prezzi: non pubblici (ITQlick bloccata, K5025).

**Cybellum (LG)**: nulla di nuovo trovato in questa passata (una ricerca, nessun risultato pertinente); resta quanto in
I5 (VM CoPilot, "Ask Roman", clienti JLR, Rolls Royce, I5075).

**NetRise (USA)**: 24,8 M$ raccolti in totale, analisi del codice compilato, gestione SBOM, monitoraggio KEV/NVD,
"NetRise Trace" per ricerche in linguaggio naturale (I5049). Nuove pagine bloccate (K5033).

**Chi vende la correzione (il segmento proposto):** Lynx/Timesys (manutenzione OS/BSP, board farm con l'hardware del
cliente, 1-4 rilasci/anno, una emergenza inclusa, "less than ½ the cost of a junior engineer", K5051; per NXP vende
direttamente NXP, K5047); Wind River (aggiornamenti trimestrali, VEX CycloneDX, K5060-K5061); ICS (1-4 aggiornamenti
l'anno, "triaging CVEs to fix only the vulnerabilities that impact your OS", K5054); Canonical (I5045); Collabora (porta i
clienti dal BSP del fornitore al kernel ufficiale, K5042); CIP (consorzio, solo kernel senza patch dei fornitori, K5065).
**Nessuna di queste pagine parla di AI per il backport.**

## 5. Dove resta lavoro manuale caro (prove)

1. **Riportare le patch del fornitore su un kernel più nuovo.** NXP 4.14.98: ~6.659 patch NXP; "This typically results
   in many conflicts … resolving conflicts requires a deep understanding of how the driver works" (K5047). Promwad: il
   kernel del fornitore "may lag the upstream LTS by several sub-versions", il ritardo è "weeks for critical CVEs and
   months" per le altre; la scelta è aspettare il fornitore o fare il backport da sé (K5041). Collabora: i fornitori
   smettono di aggiornare i chip vecchi; spostare il codice fuori albero è "a time consuming task" (K5042). Studio su 306
   dispositivi SOHO: tutti e 5 i fornitori di chip usavano kernel già a fine vita da più di un anno (K5045, riassunto).
2. **Backport sui rami vecchi.** Il 16/9/2026 il ramo 5.10 aveva 1.709 CVE note non corrette contro 229 del 6.18; dal
   fix in mainline al rilascio LTS servono in mediana 31,8 giorni sul 5.10; chi non porta anche i commit prerequisiti
   resta vulnerabile (I5007). I manutentori stable rivedono ~100 patch al giorno; il 5.10 ha ricevuto oltre 31.000
   commit dopo il rilascio (K5048).
3. **Il giudizio documentato.** Yocto cve-check fa la parte automatica, ma "the engineering judgment about which CVEs
   require backporting … still requires manual review"; ogni CVE ignorata va documentata "defensible if challenged by a
   security audit" (K5041). La procedura Yocto: leggere la CVE, seguire i commit, "can the fix be backported easily?
   … cherry-pick … Signed-off-by, CVE: tag, Upstream-Status: Backport" (K5056). Ericsson: -70% falsi positivi con i
   metadati, ma serve il resto (K5057).
4. **La prova su hardware.** "The absence of a hardware test farm is the single factor that most consistently makes
   long-term BSP maintenance unsustainable" (K5041); Lynx e Timesys tengono le schede del cliente nella loro board farm
   (K5051, K5047); un fix "may affect timing, interfaces, drivers, boot behavior" (K5078).
5. **Il CRA lo rende obbligatorio e lungo:** aggiornamenti di sicurezza gratuiti per il periodo di supporto, almeno 5
   anni (K5024, I5001); ZVEI chiede di separare la vita fisica (10+ anni) da quella digitale (K5014); i costruttori di
   macchine chiedono più tempo perché i componenti arrivano tardi (K5020).

Mailing list CIP/Yocto/OpenEmbedded: il forum OpenEmbedded è chiuso (K5055) e le liste kernel su Linaro davano 404
(K5050). Le prove sul lavoro manuale vengono quindi da wiki Yocto, talk Ericsson, CIP, LPC e dai venditori; **post di
singoli ingegneri non ne ho trovati** (element14 e Substack non rispondevano).

## 6. Perché i concorrenti non fanno la correzione (con prove), e il metodo diverso

**Perché gli scanner (Exein, ONEKEY, Finite State, NetRise) non fanno il backport:** vendono proprio il non avere il
sorgente: "No source code access" (I5068), "without source code, device, or network access" (K5035), "the compiled
firmware itself, not the manifest or the source tree" (K5030). Il backport richiede il sorgente del cliente, il suo
build e la prova su hardware. È una scelta di modello (prodotto software scalabile, nessun hardware del cliente), **non
mancanza di soldi**: la correzione si vende, a Lynx, Wind River, ICS, NXP, Canonical, CIP (sezione 4).

**Perché chi vende la correzione è lento e caro:** è lavoro di ingegneri esperti ("highly specialized skill-set", K5047)
più una board farm; da qui 1-4 rilasci l'anno e una sola emergenza inclusa (K5051, K5054, K5060). Nelle loro pagine non
risulta l'uso di agenti. **Non so perché** non lo usino ancora (non c'è scritto); [deduzione] è un'azienda di servizi
pagata a canone, e le stesse tecniche sono uscite in pubblico solo nel 2025-26 (K5048, K5062, I5007).

**Il metodo diverso (stile Olix), stesso mercato:** stessa spesa che oggi va al servizio gestito di manutenzione del BSP,
ma:
1. **Agenti di backport con ciclo compila-e-prova** sul ramo del cliente (metodo pubblico: PortGPT, Microsoft 50→80%,
   Red Hat), invece di ingegneri a giornata.
2. **Il cliente tiene il suo hardware**: le patch passano nella sua CI e sul suo banco prova; noi consegniamo serie di
   patch con build verificata, test automatici (kselftest, test dei driver del cliente) e il record VEX con la prova.
   Niente board farm da parte nostra (vincolo: niente hardware).
3. **Libreria condivisa per BSP del fornitore** [deduzione]: le ~6.659 patch NXP sono le stesse per tutti i clienti
   i.MX; un conflitto risolto e confermato una volta serve a tutti. Il CIP fa questo lavoro in comune ma **esclude** le
   patch dei fornitori (K5065): è lo spazio libero.
4. **Cadenza a evento invece che trimestrale**: la correzione esce quando esce la CVE, non al rilascio successivo.
5. **Prezzo**: pilot fisso su un BSP, poi una parte del risparmio rispetto al preventivo che il cliente ha già (servizio
   gestito, consulente) o alle ore interne misurate.

**Domande da investitore:**
- *Perché noi e non Exein?* Exein trova e spiega; non porta il fix nel kernel del cliente (le sue pagine non lo dicono).
  Siamo un'aggiunta: prendiamo i suoi risultati (o quelli di sbom-cve-check) e consegniamo la patch.
- *Perché noi e non Lynx/Timesys o Wind River?* Stesso lavoro, a evento invece che 1-4 volte l'anno, a prezzo legato al
  risultato. **Da dimostrare** con la prova (sezione 8).
- *Cosa facciamo in più?* La patch pronta, compilata e provata, con la motivazione per il fascicolo CRA.
- *Perché saremmo più forti?* Oggi no. Lo diventeremmo con: tasso di successo misurato in pubblico; la libreria dei
  conflitti risolti per ogni BSP di fornitore; l'integrazione nelle CI Yocto dei clienti.
- *Difendibile contro "lo rifaccio con Claude e open source"?* **Debole-medio.** I grandi lo rifanno (Microsoft, Red
  Hat, AWS). Le PMI con 1-3 BSP no: non hanno l'esperto dei driver (K5047, K5019) e il 61% delle imprese UE fatica ad
  assumere esperti cyber (K5014). Non si copia in fretta: la libreria condivisa per BSP e i numeri misurati. Lynx/Timesys
  potrebbe aggiungere agenti: è il rischio principale.

## 7. Verdetto

- **I5 come scritto (solo triage + VEX con Claude): candidato debole.** Prova: Finite State dichiara già lo stesso
  metodo (K5030); Exein e ONEKEY usano già LLM per filtrare e spiegare (K5002, K5031). Non lo ritiro: non ho prove che
  quei prodotti funzionino davvero, e il mercato c'è.
- **Direzione nuova (backport e rebase del kernel del BSP fatti da agenti, firmati dal cliente): regge con condizioni.**
  Soldi veri e già spesi a mano (CIP, Lynx, Wind River, ICS, Canonical), obbligo CRA di aggiornare per anni, lavoro
  caro documentato, tecnica provata dai grandi e assente nei venditori embedded letti.
  Condizioni:
  1. **Qualità**: nella prova pubblica (sezione 8) almeno ~80% di backport corretti e **zero patch sbagliate che passano
     come buone**; il resto deve finire come "da fare a mano", dichiarato.
  2. **Prova su hardware dal cliente**: serve un cliente con CI e banco prova automatici, o un partner con board farm.
     Promwad dice che molti non li hanno (K5041): questo restringe il mercato iniziale.
  3. **Prezzo contro il preventivo esistente** (Lynx/Timesys, Wind River): da decidere con Mirko (decisione grande).
  4. **Velocità**: se Lynx/Timesys o Wind River annunciano agenti di backport, il vantaggio si riduce al prezzo.
  5. **Responsabilità**: firma l'ingegnere del cliente (come Finite State, K5030; Exein, K5003).
  Cambiare il candidato da "triage" a "backport" è una decisione grande: la prende Mirko.

## 8. Cosa va testato (gratis dove possibile; il prodotto non esiste dopo la ricerca)

1. **Rifare backport già fatti da umani, su dati pubblici (verità nota):** il tracker CIP (`cip-kernel-sec`) e i rami
   4.19-cip e 5.10-cip contengono backport fatti a mano (I5052, K5065); il ramo NXP `lf-*` è pubblico. Si prende l'albero
   prima del fix, si fanno lavorare gli agenti, si confronta con il backport umano. Misure: compila? stessa semantica?
   quanti "non so" onesti? quante patch sbagliate ma plausibili? Costo: chiamate API, **serve il sì di Mirko**.
2. **Rebase delle patch del fornitore:** portare un ramo NXP pubblico su un punto LTS più nuovo; contare conflitti
   risolti, build che passano, minuti di revisione per conflitto.
3. **Test automatici senza hardware:** build per le configurazioni pubbliche, boot in QEMU dove possibile, kselftest.
   Dichiarare che i driver del chip non si provano senza la scheda.
4. **Tempo di revisione di un ingegnere vero** e **disponibilità a pagare** contro un preventivo Lynx/Wind River: servono
   persone (non disponibili ora; contattare terzi richiede il sì di Mirko).

## Cosa non ho potuto verificare

- Quante aziende europee/italiane hanno un proprio Linux embedded e quanti BSP mantengono: il dato non esiste nelle
  fonti lette; nel calcolo è un'ipotesi (30-60%, 1-3 BSP).
- Numeri di ANIE, Anitec-Assinform, Orgalim: nessuna pagina con dati trovata; PwC (K5012, K5018) bloccata.
- Ore per backport e per rebase: nessuna misura pubblica (cercato in AWS I5007, Timesys K5047, PortGPT K5037).
- Prezzi veri di Lynx/Timesys, Wind River, ICS, ONEKEY, Finite State, Cybellum: non pubblici; "metà di un junior" è
  un numero del venditore; il salario di riferimento è un'ipotesi (fonte bloccata K5073).
- Se Finite State, Exein o ONEKEY facciano davvero quello che scrivono: sono pagine dei venditori.
- Se Lynx/Timesys o Wind River usino già agenti internamente: non scritto nelle pagine lette.
- Le liste CIP/Yocto/OpenEmbedded e i forum di ingegneri: chiusi o bloccati (K5050, K5055, K5076, K5077).
