# Tre idee sulla scarsità di RAM: quale scegliere (14/12/2026)

Lavoro chiesto da Mirko il 14/12 ("vai" al piano del coordinatore). Fatto con gstack: office-hours (modo startup)
all'inizio, poi revisore esterno sul verdetto (registro in fondo). Le scelte ai punti di approvazione le ho prese io:
sono segnate **deciso da Claude, da rivedere**. Nessun cliente contattato (escluso da Mirko). Nessuna prova fatta: le
prove della sezione 5 aspettano il "sì".

Fonti nuove scaricate intere in `docs/ricerca-idee/fonti/tre-idee-14-12/` (ID A.., B.., C..). Fonti già nel repo citate
con il loro ID (K2062, M1, R2, ...). Pagine lette: per i PDF lunghi (A02 EDEN, A03, A05) ho letto riassunto,
introduzione, conclusioni e le righe citate, non tutto il testo; lo dico per ogni numero. Etichette come in
`docs/handoff.md`: [fonte], [calcolo], [codice], [misurato], [stima], [non verificato].

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 19 fonti nuove scaricate intere in `docs/ricerca-idee/fonti/tre-idee-14-12/`. 8 tentativi bloccati o vuoti, tolti:
  guida GRUB, documento del kernel su Debian, assistenza SpecTek, white paper AMD (404), TechPowerUp, SlideShare,
  eBay due volte (403). Ogni fatto ha l'ID della fonte e le righe. A04, A05, A13 e C06 sono scaricate ma non usate nel testo.
- Calcolo T1 (DDR4 usata contro DDR5 nuova) fatto con `calcoli/T1_ddr4_cxl.py` e rifatto con `T1_ddr4_cxl.awk`:
  uscite uguali (`diff` vuoto).
- Le misure di Linux da solo per (b) le ho lette nel ramo `claude/festive-planck-nqs3n9` (`lab/pool-misura/README.md`),
  non le ho rifatte.
- Il repo è privato (`gh api` → `private: true`).

**NON verificato (con cosa ho cercato):**
- Prezzi dei chip declassati SpecTek: non pubblici (la guida ufficiale non li ha [A01]). Prezzi dei moduli DDR4
  difettosi su eBay: le pagine di eBay hanno risposto 403 (due tentativi); non lo so.
- Prezzo delle schede CXL: non pubblico (Penguin "for qualified customer opportunities"; Innodisk senza prezzo [C04]).
- Noleggio di un server con CXL: nel listino phoenixNAP la parola CXL non compare [C09]; altri fornitori non cercati.
- Che i clienti finali vogliano la RAM elastica scontata: si sa solo parlando con loro, e Mirko ha escluso le
  interviste.
- Le misure di pool-misura sono su runner di GitHub (2 CPU, disco virtuale, VM dentro una VM), non su server veri.

Regola usata (Mirko, 14/12): un concorrente non chiude un'idea. La chiude solo l'assenza di un motivo per essere scelti
in un mercato con soldi, e il motivo non è il prezzo: è un modo diverso di fare la cosa per un tipo preciso di cliente
(Bumble con Tinder, Olix con Nvidia).

## 1. Verdetto

1. **Scelta: (b) più VM sulla stessa RAM per hosting medi su KVM (Proxmox, Virtualizor).** Il modo diverso proposto:
   **"RAM elastica scelta dal cliente finale"**. Oggi il provider medio o vende RAM garantita, o fa overcommit di
   nascosto. Noi gli diamo un piano nuovo da mettere a listino: "VPS 8 GB, di cui 4 garantiti, a prezzo scontato",
   scelto apertamente dal cliente finale, con il rallentamento misurato e mostrato VM per VM. Chi decide è il cliente
   finale, come in Bumble decidono le donne. Motivi: è solo software (regola del CLAUDE.md), i soldi ci sono e sono
   detti in pubblico, la prova costa 0 € e dà un numero vero.
2. **Seconda: (c) DDR4 dismessa su schede CXL.** Soldi veri e domanda provata (DDR4 usata 4,3-11,6 volte meno cara
   al GB della DDR5 nuova [calcolo T1]), ma è soprattutto hardware: la parte software (spostare i dati tra RAM e CXL) la fanno
   già il kernel o la CPU stessa (Intel Flat Memory mode [C02 r.240-253]). Diventa utile come **secondo livello di (b)**,
   quando i provider avranno server con CXL.
3. **Terza: (a) chip DRAM difettosi resi utili dal software.** Il mercato dei chip "parzialmente buoni" esiste (SpecTek,
   marchio di Micron, li vende con resa ~50% e "Customer must test" [A01 r.277-282]), ma la mappa delle celle deboli non
   resta ferma nel tempo (VRT: "even a safety margin of 2x may not suffice" [A03 r.92-93]) e il software che esclude le
   pagine rotte è già gratis in Linux (BadRAM [A09 r.60-62]). Prova lunga, cliente non trovato.

Nessuna delle tre è "da chiudere": l'ordine dice solo da dove partire.

## 2. Office-hours (gstack, modo startup) in breve

- **Prova di realtà:** nessun utente, nessun pagante, per nessuna delle tre. Interviste escluse da Mirko. Quindi:
  sessione "memo", si decide su fonti e su una prova piccola.
- **Q2 Status quo (cosa fanno oggi):**
  - (b) il provider medio vende "RAM garantita" (Space-Node: "KVM virtualisation with dedicated RAM = guaranteed RAM"
    [B01 r.72]) oppure fa overcommit con ballooning o KSM senza dirlo [R2, M1]. La RAM "burstable" esisteva sui
    container OpenVZ [B01 r.82-84] e qualcuno la vende ancora (Falconcloud [B02 r.166-167]).
  - (c) chi ha DDR4 la rivende o la butta; i grandi la riusano in casa (Meta) o tramite Sims e Penguin [memo
    `ram-ddr4-cxl-14-12.md`].
  - (a) i produttori di moduli economici comprano i chip declassati e li testano con MemTest [A01 r.279-280].
- **Q3 Chi ne ha più bisogno (ruolo, non nome):** (b) il fondatore o COO di un provider medio che non riceve server
  nuovi o li paga 10 volte (Hetzner blocca la creazione di server dal 26/6/2026 [K2005]; Hostinger: 64 GB DDR5 da
  300-400 € a oltre 3.000 € [K2062 r.102]). (c) chi compra server nuovi Xeon 6 o EPYC con CXL e ha DDR4 vecchia.
  (a) un produttore di moduli o di dispositivi a basso costo; per i server non l'ho trovato.
- **Premesse (deciso da Claude, da rivedere):**
  1. Si sceglie una sola idea da provare per prima; le altre restano aperte.
  2. Il criterio è: soldi del cliente + modo diverso + solo software + prova economica che dà un numero vero.
  3. Il concorrente gratuito di (b) è Linux tarato a mano: la prova deve batterlo, non lo swap di default.
- **Seconda opinione di office-hours:** in fondo, sezione 6.

## 3. Le tre idee, una per una

### (a) Chip DRAM difettosi o declassati

**Cosa vendiamo e a chi (una riga):** un software che mappa ed evita le celle deboli di chip DRAM declassati, venduto a
chi assembla moduli o dispositivi con quei chip, per carichi che tollerano errori.

- **Soldi.** Il mercato dei chip declassati esiste ed è venduto da Micron stessa: SpecTek, grado "PG", "Partially Good
  components", resa ~50% misurata con MemTest, "No RMA", "Customer must test the product before assembly" [A01
  r.277-282]; grado XCB su modulo, resa ~75% [A01 r.267-271]. I prezzi non sono pubblici: **non so quanto costano
  meno**, quindi nessun numero di risparmio. Segnale indiretto: con la scarsità si riusano anche chip DDR4 dissaldati
  dai server e rimessi in kit nuovi [A06 r.574-584].
- **Modo diverso (inventato, da provare):** non "tollerare gli errori" (serve riaddestrare il modello: EDEN, ETH
  Zurigo, ricerca con errori presi da chip veri [A02 r.31-49]; SAVE, ricerca 2025 sulla memoria delle GPU: protegge i bit
  "vulnerabili" con meno del 9% di rallentamento [A12 r.40-53]), ma **mettere sulla RAM di seconda scelta solo dati che
  si possono rileggere dal disco**: pesi dei modelli, cache dei file. Il software tiene un controllo (checksum) per
  pagina e, se trova un errore, rilegge la pagina dal disco. Per chi: chi fa inferenza su CPU con i pesi in RAM.
  Cercato (una ricerca sul web): trovati solo lavori di ricerca vicini (EDEN, SAVE), nessun prodotto venduto. SAVE è
  già vicino al "modo diverso": il nostro si distingue solo perché usa la rilettura dal disco invece della memoria
  affidabile della GPU.
- **Cosa la può rendere impossibile:**
  - La mappa non è stabile: le celle cambiano tempo di ritenzione a caso (VRT), "even a safety margin of 2x may not
    suffice to guarantee correctness" [A03 r.92-93]; dipende anche dai dati scritti nelle celle vicine [A03 r.43-55].
    Questo colpisce l'idea "mappo una volta e poi evito".
  - Escludere pagine note è già gratis: Linux BadRAM con GRUB, e MemTest86 genera da solo la stringa [A09 r.60-78].
  - Non è solo software: qualcuno deve comprare chip e montare moduli. Nei server serve ECC e moduli qualificati
    (SpecTek per gli RDIMM vende chip pienamente testati, non i PG [A01 r.253-256]).
- **Prova più piccola:** comprare 4-8 moduli DDR4 usati segnalati come difettosi, mapparli con MemTest86 su un PC con
  DDR4, ripetere la mappa ogni giorno per 2-4 settimane e contare quante celle nuove compaiono. Numero vero: quota di
  errori fuori dalla mappa nel tempo. Costo: non lo so (eBay ha bloccato le pagine, 403); i moduli usati funzionanti da
  32 GB stanno a 140-375 $ [`cxl-ddr4-14-12/ebay_ddr4_rdimm.txt`], quelli difettosi dovrebbero costare meno [stima].
  In più serve un PC con DDR4 e 2-4 settimane. Serve il sì.

### (b) Più VM sulla stessa RAM per hosting medi

**Cosa vendiamo e a chi (una riga):** un software per host KVM (Proxmox, Virtualizor) che decide quanta RAM togliere e
ridare a ogni VM con un rallentamento garantito, venduto ai provider medi di VPS; pagato con una quota delle VM in più.

- **Soldi.** Detti in pubblico dai provider: Hostinger, 64 GB DDR5 oltre 3.000 € e consegne a ~30 settimane [K2062
  r.70, 102]; Infomaniak, RAM al 61% del costo di un server, listino sopra 16 GB fino a 3 volte dall'1/1/2027 [R2015];
  Hetzner limita i server nuovi [K2005]. Valore per noi già calcolato in due modi nel repo: 172-3.773 € l'anno per host
  dopo i costi [calcolo M1, `calcoli/M1_ricavo_host.py` e `.awk`]; host KVM dei provider medi UE27: 35.700-134.000
  [calcolo R2, ipotesi pesanti non verificate].
- **Concorrenti:** AMD MEXT (dentro ogni VM, solo VM da 64 GB in su, solo EPYC o Threadripper, venduto da partner
  [M2006]); Red Hat (solo OpenShift [M2072, M3043]); Linux tarato a mano (vedi sotto); RAM "burstable" di alcuni
  provider [B01, B02].
- **Il dato più importante, misurato (ramo `claude/festive-planck-nqs3n9`, `lab/pool-misura/README.md`, solo
  letto):** Linux da solo (`memory.high` + swap) sposta il 41,8% (Redis) e il 32,1% (memcached) della RAM di una VM
  con un rallentamento entro il 5% [misurato lì, rifatto con awk lì]. Quindi **il meccanismo non è il prodotto**: è
  gratis. Quello che quelle misure non hanno provato è "chi decide quanto togliere a ogni VM" (lì il limite lo fissava
  lo script, README r.135-137).
- **Modo diverso (inventato):** "RAM elastica scelta dal cliente finale".
  - Oggi: overcommit nascosto (il cliente non lo sa) o RAM garantita (il provider non guadagna niente dalla RAM ferma).
  - Noi: un piano nuovo a listino, venduto apertamente. Il cliente finale sceglie "4 GB garantiti + 4 GB elastici" a
    prezzo più basso. Il nostro "cervello" decide ogni minuto quanto togliere a ogni VM elastica, non tocca mai la
    parte garantita, e pubblica per ogni VM il rallentamento misurato (la promessa diventa un numero, non una parola).
  - È quello che Microsoft propone per Azure ("CoachVMs can be opt-in and discounted" [B03 r.360, 1699]) ma non vende
    ad altri; la RAM "burstable" di OpenVZ era la stessa idea sui container, senza misura e senza garanzia [B01
    r.82-103].
  - Per chi: provider medi che vendono già RAM non garantita o la vorrebbero vendere (netcup, ZAP-Hosting, HostSlim,
    First2Host, Prepaid-Host [R2]). Non per chi vende "RAM garantita" come pregio (Seeweb, Aruba, Space-Node [R2, B01]).
  - Perché non MEXT: si installa dentro ogni VM e solo sopra 64 GB [M2006]; qui le VM sono da 2-16 GB.
- **Cosa la può rendere impossibile:**
  - Il cervello non batte Linux tarato a mano (stesso numero di VM allo stesso rallentamento): allora il prodotto è
    solo "listino + misura", facile da copiare.
  - I clienti finali non vogliono RAM elastica nemmeno scontata (non verificabile senza clienti; Mirko ha escluso le
    interviste).
  - La CPU dell'host finisce prima della RAM: in Azure la CPU blocca le VM nuove nel 69% dei casi [M1042 r.600].
- **Prova più piccola (gratis):** sul banco KVM (GitHub Actions come in `lab/pool-misura`, o il banco KVM di Mirko):
  4-8 VM piccole con carichi diversi (Redis, memcached, un sito PHP con database). Tre modi a confronto, stesso host:
  RAM fissa; Linux tarato a mano (`memory.high` fisso per VM, come pool-misura); il cervello (regola ogni VM elastica
  ogni 10-60 s guardando i fault). Numero vero: **quante VM in più entrano a parità di rallentamento (p99 entro il 5%)**,
  il cervello contro Linux tarato. Soglia proposta (deciso da Claude, da rivedere): almeno il 20% di VM in più rispetto
  a Linux tarato. Costo: 0 € (minuti di Actions) e lavoro di Claude. Serve il sì.

### (c) DDR4 dismessa su schede CXL

**Cosa vendiamo e a chi (una riga):** un software che collauda la DDR4 dismessa e la fa usare bene come RAM in più su
schede CXL, venduto a chi ha server nuovi con CXL e DDR4 vecchia in magazzino.

- **Soldi [calcolo T1, `calcoli/T1_ddr4_cxl.py`, rifatto con `T1_ddr4_cxl.awk`, uscite uguali]:** 9 inserzioni eBay di
  DDR4 server usata da 32 GB in su [fonte `cxl-ddr4-14-12/ebay_ddr4_rdimm.txt`]: 4,37-11,72 $/GB, mediana 5,47 $/GB.
  DDR5 nuova: oltre 3.000 € per 64 GB [K2062 r.102], cioè almeno 46,88 €/GB = 50,88 $/GB al cambio BCE del 10/12/2026
  (1,0855 [C10 r.194-195]). Rapporto: 4,3-11,6 volte (mediana 9,3). Una scheda da 512 GB pareggia la DDR5 nuova se
  costa meno di circa 20.000-23.800 $. Il prezzo vero delle schede non è pubblico (Penguin: "for qualified customer opportunities"
  [`cxl-ddr4-14-12/penguin2.txt` r.98]). Attenzione: 9 inserzioni, prezzi chiesti e non pagati.
- **Concorrenti:** Penguin Solutions (scheda + recupero + collaudo Zefr [penguin2.txt r.94-96]); Sims Lifecycle (10.000
  moduli al giorno per un hyperscaler [sims1.txt r.82]); Meta in casa; Marvell vende il controller.
- **Modo diverso (cercato):** il pezzo software possibile è il collaudo (Penguin lo fa già, Zefr) e lo spostamento
  dei dati tra RAM e CXL. Ma lo spostamento lo fa già la CPU: Intel Flat Memory mode "completely managed at the
  hardware level without any OS intervention" [C02 r.240-253], con prestazioni entro l'1-3% (fino all'11% nel caso più
  grande) in una prova di Intel su MongoDB [C08 r.231-235, numero del venditore]; oppure il sistema operativo (modo "memory tiering",
  C02 r.214-222). Il modo diverso vero sarebbe **usare la DDR4 su CXL come livello lento del cervello di (b)**, al posto
  del disco NVMe: stessa idea, secondo livello più veloce.
- **Cosa la può rendere impossibile:**
  - Servono server nuovi con CXL 2.0 (Lenovo: server V4 con Xeon 6 [C03 r.49-50]). I provider medi che oggi non
    ricevono server nuovi non hanno nemmeno questi.
  - È hardware: scheda, controller, collaudo fisico. Il CLAUDE.md chiede "solo software".
- **Prova più piccola:** senza scheda CXL non c'è un numero vero. Noleggio: nel listino di phoenixNAP (che noleggia
  Xeon 6) la parola CXL non compare [C09]; altri non cercati. Comprare scheda e server: prezzo della scheda non
  pubblico.
  In emulazione (QEMU emula CXL) si ha solo un numero finto. Serve il sì e un preventivo.

## 4. Perché quest'ordine (sintesi)

| | Soldi | Modo diverso | Solo software | Prova che dà un numero vero |
|---|---|---|---|---|
| (b) VM in più | detti dai provider [K2062, R2015] | RAM elastica scelta dal cliente, misurata VM per VM | sì | gratis, settimane |
| (c) DDR4 su CXL | 4,3-11,6 volte meno al GB [T1] | debole: lo spostamento lo fa la CPU [C02, C08] | no (scheda) | scheda + server Xeon 6, prezzo non pubblico |
| (a) chip difettosi | prezzi non pubblici [A01] | dati rileggibili dal disco; ricerca vicina (SAVE [A12]) | no (moduli) | moduli difettosi (prezzo non trovato) + 2-4 settimane |

## 5. Prima prova proposta

La prova di (b) della sezione 3: 4-8 VM su un host, Linux tarato contro il cervello, VM in più a parità di p99.
Costo 0 €. Serve il "sì" di Mirko a questo passo preciso.

## 6. Registro gstack

(si completa sotto: seconda opinione di office-hours e giri del revisore esterno)
