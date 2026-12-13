# Ricerca di un prodotto da costruire: risultato del 13/12/2026 sera

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 7 giri di ricerca con 30 ricercatori (istanze di Claude): ogni pagina usata è scaricata intera con
  `docs/ricerca-idee/strumenti/prendi.py` e salvata in `docs/ricerca-idee/fonti/` (1.604 file, di cui 297 con risposta diversa da HTTP 200, cioè vuoti
  o bloccati). Ogni fatto qui sotto rimanda a una scheda in `docs/ricerca-idee/temi/`, dove c'è la fonte con l'ID.
- I calcoli dei candidati sono in `docs/ricerca-idee/calcoli/`, ognuno rifatto in un secondo modo (Python e awk).
- L'elenco di tutte le idee guardate, con l'esito, è in `docs/ricerca-idee/registro.md`.

**NON verificato:**
- Nessun prodotto è stato provato: le prove che decidono (sezione 6) costano o sono lavoro nuovo, quindi aspettano il
  sì di Mirko.
- Nessun cliente è stato contattato: se qualcuno paga una percentuale lo dice solo una conversazione (serve il sì).
- I numeri dei venditori (risparmi, clienti, ricavi) restano numeri dei venditori.
- Le pagine lette per intero sono circa 1.150: è la somma di quanto dichiarato dai ricercatori, comprese alcune
  riletture; non le ho ricontate una per una.

**Cosa vendiamo e a chi:** cambia per candidato; ogni sezione ha la sua riga.

Regole usate (dal CLAUDE.md e dai messaggi di Mirko del 13/12 sera): solo software costruito da Claude; pilot a prezzo
fisso poi percentuale del risparmio o del valore; un concorrente prova la domanda e non scarta; se diciamo "il
concorrente non lo fa" serve il perché, con prove; un'idea "cade" solo con prove, e la decisione di ritirarla resta a
Mirko.

## 1. Risposta breve

Nessun candidato è "da costruire domani": tutti reggono solo a condizioni che vanno provate. Ordine, dal più forte:

1. **Memoria a livelli per hosting e server KVM** ("più VM con la RAM che hai già"). È la scarsità del 2027 che Mirko
   aveva indicato, il mercato è validato e il motore è lo stesso che sappiamo fare con `fenvixd`.
2. **Correzioni del kernel (backport) per i produttori soggetti al Cyber Resilience Act.** Lavoro caro che oggi si
   paga a mano; gli scanner oggi danno indicazioni per correggere, non la patch del kernel del fornitore del chip
   provata nella CI del cliente (Exein però dice "AI-driven remediation" dentro Yocto: è il rischio da seguire).
3. **Fenvix contro ScaleOps**: debole ma non chiuso. Lo spazio che resta è "liberare RAM senza rallentare" nelle attese
   corte dentro il turno; va misurato.

Gli altri candidati sono più deboli o sono caduti con prove (sezione 5).

## 2. Candidato 1: memoria a livelli DRAM+NVMe per host KVM (hosting e MSP)

**Cosa vendiamo e a chi:** un componente software per host KVM (Proxmox, OpenStack, VPS) che tiene in RAM solo le
pagine calde delle VM e manda le fredde su NVMe, venduto a hosting provider e MSP; pagato con una quota delle VM in
più vendute sulla stessa RAM. Schede: `temi/A-memoria.md`, `temi/J1-memoria-livelli-kvm.md`,
`temi/K2-memoria-livelli-mercato.md`.

**(1) Chi lo vende già e quanto bene.**
- VMware lo include in VCF 9 (tiering su NVMe) e AWS lo rivende sui suoi bare metal [K2016].
- AMD ha comprato MEXT: oggi solo su CPU EPYC, licenza a pagamento venduta tramite partner (HPE è il primo), e dentro
  le VM chiede un core per VM [K2030, K2031]. Si installa anche su server e istanze cloud già esistenti ("no changes
  required to your existing infrastructure" [K2031]). Prima di AMD costava 3,99 $/GB/anno [K2035].
- Google (E2) e AWS (istanze T) fanno overcommit della memoria con software proprio [K2010, K2015]: la domanda è
  provata da chi lo fa in casa.
- Sangfor (su KVM) vende un tiering della memoria: **le sue pagine erano tutte bloccate**, so solo i titoli [K2053-K2056, K2059, K2061].
- Gratis: zswap, DAMON, MGLRU nel kernel; memtierd di Intel (open source) fa già "pagine ferme da N secondi → swap con
  limite di banda" per cgroup [K2044]. OpenShift (wasp-agent), Nutanix e OpenStack fanno solo swap con regole (J1).

**Perché MEXT non va sull'hosting** (regola di Mirko): non perché manchino i soldi (Hostinger compra migliaia di server
con la RAM a circa 47 €/GB; OVH ha 49,5 M€ di scorte di memoria e dischi per il 2027 [K2062, K2039]), ma per come è
fatto e venduto: un core per VM su host con decine di VPS piccole, solo EPYC, venduto tramite partner, swap disattivato [K2030,
K2031]. **Perché Proxmox non lo fa:** limite tecnico di QEMU e del kernel (migrazione live con pagine su disco; la
"promozione" delle pagine calde nel kernel è ferma) [J1, K2047].

**(2) I clienti se lo fanno in casa?** I giganti sì. Per i provider medi nessuna pagina ufficiale dà un rapporto di
overcommit; l'unica misura indipendente (Contabo, 6 mesi) dice "la RAM è reale" [J1015]. Nessun post di ingegneria di
Hetzner, OVH, Contabo, IONOS, Scaleway o Aruba sul tema (cercato) [K2].

**(3) Chi paga e quanto.** Firma il COO o il fondatore [K2062, K2063]. Il dolore 2026 è capacità oltre al prezzo:
Hetzner limita la creazione di server nuovi dal 26/6/2026 per scarsità di hardware [K2005]; Hostinger: 64 GB di DDR5
da 300-400 € a oltre 3.000 €, consegne a circa 30 settimane [K2062]. Calcolo J1 (due modi): circa 15.700 $ risparmiati
per host da 1 TB (10.500 $ con mirror), 31.000-70.000 $ per host da 2 TB; con host piccoli e NVMe caro (6,5 volte
l'anno prima) il risparmio può diventare negativo [J1]. Questo calcolo però conta la DRAM non comprata con i server nuovi. Il metodo
che proponiamo (VM in più sulla RAM che il provider ha già) si conta in un altro modo (calcolo
`calcoli/R1_vm_in_piu.py`, rifatto in `R1_vm_in_piu.awk`): host da 512 GB, quota fredda 25-35% [J1034, A029], prezzo
Hetzner CX23 5,99 €/mese per 4 GB [K2005] → al massimo circa **3.000-5.000 € l'anno di ricavo in più per host** (tetto: il prezzo della VM comprende anche CPU e disco), cioè 770-1.240 €
l'anno per host a noi con una quota del 25%; per un provider con 1.000 host circa 1 M€ l'anno a noi. Non verificato:
che la CPU dell'host regga le VM in più. Riferimento di prezzo: MEXT costa circa il 18% della DRAM
evitata nel caso AMD IT (dato AMD) [K2028, calcolo K2]; con il listino pre-AMD per 3 anni sarebbe circa il 22%
(ipotesi del calcolo K2).

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Debole sul meccanismo base (memtierd lo fa già).
Il valore deve stare nella parte difficile: riportare in RAM le pagine prima che servano (prefetch), che il kernel non
ha e che Samsung chiama il buco [K2047, K2067]. Attenzione: il prefetch è proprio il cuore di MEXT (un modello che
prevede le pagine circa 150 microsecondi prima [K2030]), quindi ci distingue dal kernel e da memtierd, non da MEXT;
contro MEXT restano solo forma e canale (qualsiasi CPU, nessun core per VM, venduto direttamente al provider); la garanzia per VM che permette di vendere ancora "RAM garantita"; la
migrazione live.

**Domande da investitore.** *Perché noi e non VMware?* Chi è su KVM non può usarlo senza tornare a VCF. *Perché noi e
non MEXT?* Qualsiasi CPU (anche Intel e ARM), nessun core per ogni VM su host con molte VPS piccole. *Perché noi e non il kernel gratis?*
Solo se la prova 1 lo dimostra (sezione 6). *Il metodo diverso:* non "meno RAM nel preventivo" (risparmio che
arriva una volta l'anno, quando si compra), ma "più VM vendibili sulla RAM che il provider ha già", in un mercato dove i
server nuovi non arrivano.

**Verdetto: regge con condizioni.** Condizioni: battere nettamente memtierd e il kernel tarato senza peggiorare la
latenza p99; leggere Sangfor appena si apre; un provider che vende "RAM garantita" deve accettare un livello NVMe
sotto (si sa solo parlandoci).

## 3. Candidato 2: backport del kernel per il Cyber Resilience Act

**Cosa vendiamo e a chi:** ai produttori europei di dispositivi con Linux embedded, le correzioni di sicurezza del loro
kernel (backport e rebase delle patch del fornitore del chip) fatte da agenti, compilate e provate nella loro CI, con
la motivazione per il fascicolo CRA, firmate dal loro ingegnere; pilot fisso, poi una quota del risparmio rispetto al
preventivo che hanno già. Schede: `temi/F-oltre-infra.md` (F1), `temi/I5-cra-vex.md`, `temi/K5-cra-mercato.md`.

**(1) Chi lo vende già.** Il triage con VEX lo vendono già (Finite State chiude da sola le vulnerabilità non rilevanti
con un record VEX [K5030]; Exein filtra con LLM e vende l'Analyzer a 50.000 $/anno [K5002, I5068]): per questo il primo
candidato "solo triage" è debole. La correzione la vendono a mano: CIP (kernel mantenuto in comune, con quote di adesione da 100.000-220.000 $
l'anno per i membri Gold e Platinum (il prezzo più basso per chi è già socio della Linux Foundation) e 20.000 $ l'anno per
ogni scheda di riferimento accettata dei membri Silver, pagina del
2022 [K5058]), Lynx/Timesys
"meno di metà di un ingegnere junior" (numero del venditore) [K5051], Wind River e ICS con 1-4 aggiornamenti l'anno
[K5054, K5060]. Nelle loro pagine lette l'AI per il backport non compare [K5].

**Perché gli scanner non lo fanno (ancora):** vendono l'analisi senza sorgente ("No source code access" [I5068],
"the compiled firmware itself" [K5030]); il backport richiede sorgente, build e prova su hardware del cliente. Exein
però scrive "AI-driven remediation runs directly inside Yocto and CI/CD pipelines" [K5002 r.50]; le sue altre pagine
la descrivono come "automated remediation guidance" [K5001 r.60] e passi che "help developers ... implement fixes"
[I5069 r.66-70], e nessuna pagina letta dice che produca il backport nel kernel del fornitore del chip. Quindi oggi la
differenza è la patch del kernel BSP pronta e provata, non la "correzione" in generale; Exein è il primo concorrente
che potrebbe arrivarci (oltre 170 M€ raccolti nel 2025 [I5013 r.28]).

**(2) In casa?** I grandi sì: Microsoft usa agenti per il backport (dal 50% all'80% di successo con il ciclo compila e
prova) [I5007], Red Hat ne ha parlato a LPC 2026 [K5062]. Le PMI con 1-3 BSP no: serve un esperto dei driver ("highly
specialized skill-set" [K5047]) e il 61% delle imprese UE fatica ad assumere esperti cyber [K5014].

**(3) Chi paga e quanto.** Firma un responsabile tecnico di sicurezza; la dichiarazione CE la firma la qualità [K5019].
Stime K5 (ipotesi dichiarate, due modi): 18.000-40.000 € per BSP all'anno; 1.600-9.700 BSP nell'UE, 200-1.200 in
Italia; tetto 30-390 M€/anno nell'UE. Linux Foundation 2026: solo il 41% dei produttori pensa di essere conforme entro
dicembre 2027 e il 51% aspetta la correzione a monte [K5011].

**(4) Difendibile?** Debole-medio. Non si copia in fretta: la libreria condivisa dei conflitti risolti per ogni BSP di
fornitore (le circa 6.659 patch NXP del kernel 4.14.98 sono le stesse per tutti i clienti i.MX [K5047]) e i numeri di
qualità misurati in pubblico. Rischio principale: Lynx o Wind River adottano gli agenti.

**Il metodo diverso:** stessi soldi che oggi vanno ai servizi di manutenzione; agenti con ciclo compila-e-prova invece
di ingegneri a giornata; correzione a ogni CVE invece che 1-4 volte l'anno; niente board farm nostra (prova nella CI
del cliente).

**Verdetto: regge con condizioni** (il passaggio dal triage al backport è un cambio di direzione: decisione di Mirko).
Condizioni: circa 80% di backport corretti e zero patch sbagliate che passano come buone, misurati su casi pubblici;
clienti con CI e banco prova automatici (restringe il mercato iniziale); prezzo confrontato con il preventivo che
hanno già.

## 4. Fenvix contro ScaleOps (la domanda di Mirko delle 20:07)

**Cosa vendiamo e a chi:** `fenvixd`, che libera la RAM delle sandbox degli agenti mentre aspettano, guidato dai
segnali dell'agente, a chi fa girare o ospita quelle sandbox. Schede: `temi/G1`-`G4`, `I1`, `J5`, `K4`.

**Cosa fa ScaleOps e perché ha i suoi limiti.** Lo swap degli agenti parte solo su EKS con Karpenter, e il motivo
probabile (deduzione della scheda G1) è tecnico, dai limiti documentati qui sotto, e commerciale (i clienti
sono su AWS): nello swap di Kubernetes lo spazio di swap cresce con la richiesta di memoria, e un pod con swap non può
cambiare memoria senza riavvio; su GKE il ridimensionamento chiede il riavvio e su AKS i pod non possono usare swap (deduzione: il parametro di swap non c'è tra quelli di AKS)
[G1037, G1039, G1043, G1044]. Prezzo su AWS Marketplace: 4.167 $/mese per unità con contratto, più 9 $ per ogni unità oltre il contratto [G1023]. Nessun cliente
nominato per la funzione agenti [G1].

**Dove non arriva, e perché.** Le piattaforme fuori da Kubernetes (Modal, E2B, Daytona) hanno i soldi ma se lo fanno in
casa e comprano aziende intere, non componenti (Baseten ha comprato Blaxel) [J5]. Sulle Nitro Sandboxes di AWS la
memoria è fissata all'avvio: non la recupera nessuno, nemmeno noi [J5001, J5002]. GKE e AKS: limite temporaneo, che
vale anche per noi [J5]. Nei rollout RL dei laboratori la RAM delle sandbox vale il 3,3-3,7% del costo GPU (dati
Amazon) e i laboratori lo fanno in casa: **il segmento RL cade** come mercato principale [K4024, K4].

**Cosa abbiamo di diverso.** L'unico dato pubblico (Ambar): un recupero guidato dai segnali aggiunge poca densità
(+3/+14%) rispetto a uno "dal comportamento", ma rallenta molto meno (+5,5% invece di +16%) [G4001]. Togliere la
memoria uguale tra sandbox in parte è già gratis, e tra clienti diversi è vietato per sicurezza [I1].

**Verdetto: regge con condizioni (debole).** Lo spazio che resta sono le attese corte del modello dentro il turno
(15-26% del tempo acceso nelle nostre tracce, `lab/exp8-tracce/RISULTATI.md`), che le pause gratuite non coprono
(Substrate sospende a fine turno e riprende in circa 500 ms [J5021]). Va misurato contro una versione "tipo ScaleOps"
sullo stesso banco (sezione 6).

## 5. Gli altri candidati

| Candidato | Esito | Perché (scheda) |
|---|---|---|
| Provare le patch su copia del server con traffico vero, per banche | regge con condizioni | traffic replay esiste già (Speedscale, Keploy); il buco sono le patch di sistemi senza codice, su VM, con dati mascherati come chiede DORA; chi fa questa tecnica ha raccolto poco (1,3-9 M$) (K3, L1) |
| Modelli piccoli addestrati per il cliente | regge con condizioni, "perché noi" non trovato | mercato vero (Palo Alto compra Applied Compute per 4,5 mld $), ma i metodi diversi proposti sono già sulle pagine dei concorrenti (I2, K1) |
| Bolletta Datadog prima del rinnovo, a percentuale | debole | Datadog e Grafana regalano le leve; Tero, stessa idea, comprata da Cribl (I4) |
| Freddo industriale in Italia (prodotto completo) | debole | 30-95 mila €/sito ma mercato italiano piccolo; lo spostamento puro vale il 2% della bolletta (J2) |
| Aiuti energia per PMI 50-1.000 MWh | debole | la norma non è ancora legge e può diventare uno sconto automatico (J4) |
| **Cadute con prove** (decisione a Mirko) | | agenti vocali a percentuale: Vapi e Retell lo includono (I3); rimborsi dazi USA: riservato ai broker con licenza, 19 CFR 111.1 (J3); Fenvix nei rollout RL (K4); aiuti energia alle micro imprese: circa 327 €/anno (J4) |

## 6. Cosa va testato, in ordine (il prodotto non è finito con la ricerca)

| # | Prova | Per quale candidato | Costo | Serve il sì di Mirko? |
|---|---|---|---|---|
| 1 | Nostro controllo contro memtierd e kernel tarato (zswap, DAMON) su VM tipo hosting: VM in più a parità di p99 | 1 | serve una macchina con KVM (questa non ce l'ha) | Sì (spesa) |
| 2 | Backport fatti da agenti su casi pubblici già risolti a mano (CIP, rami NXP), confronto patch per patch | 2 | chiamate API | Sì (spesa) |
| 3 | Calcolo sulle tracce: quanta RAM-tempo sta nelle attese corte dentro il turno | 3 | gratis | No (calcolo su dati che abbiamo) |
| 4 | Versione "tipo ScaleOps" contro i segnali sullo stesso banco, p50/p99 | 3 | gratis, ma lavoro nuovo | Sì (lavoro nuovo) |
| 5 | Domande a 3-5 provider, produttori o piattaforme | tutti | gratis | Sì (scrivere a terzi) |

## 7. Pagine e revisione

- Pagine salvate intere: 1.604 file in `docs/ricerca-idee/fonti/` (297 con risposta diversa da HTTP 200, vuoti o bloccati, segnati nelle schede).
- Pagine lette per intero dichiarate dai ricercatori: circa 1.150.
- Revisione di questo memo: vedi la sezione "Revisione" in fondo (aggiunta dopo i giri).

## GSTACK REVIEW REPORT (plan-ceo-review, modalità HOLD SCOPE)

Skill: gstack `plan-ceo-review`, modalità HOLD SCOPE (deciso da Claude, da rivedere: il memo è un risultato di
ricerca, non va allargato ma reso solido). Revisore esterno: istanza nuova di Claude (Codex non installato), solo file e
domanda; esiti nella sezione "Revisione" qui sotto.

**Controllo del sistema.** Branch `claude/agenti`; nessun design doc gstack; nessuna decisione vincolante registrata.
Tutti gli ID di fonte citati nelle sezioni 2-4 esistono in `docs/ricerca-idee/fonti/` (controllato con un ciclo `ls`).

**0A Premessa.** Domanda di Mirco: un prodotto "stile OLX" (mercato provato, metodo diverso) con le 4 prove e le
domande da investitore. Il memo risponde con 3 candidati e nessuno "finito", coerente con la richiesta "dire cosa va
testato". Premessa tenuta.

**Tabella delle premesse (controllo a campione sulle fonti, riga per riga):**

| Affermazione del memo | Fonte, riga | Esito |
|---|---|---|
| MEXT 3,99 $/GB/anno prima di AMD | K2035 r.100 | confermata |
| MEXT solo EPYC, un core per VM ospite, venduto con HPE | K2030 r.199, 211, 255 | confermata |
| MEXT: NVMe dedicato, swap spento | K2031 r.397 | confermata |
| Hetzner limita i server nuovi dal 26/6/2026 | K2005 r.226 | confermata |
| Hostinger: 64 GB a oltre 3.000 € | K2062 | confermata |
| Agenti per il backport dal 50% all'80% (Azure Linux di Microsoft) | I5007 r.250-252 | confermata |
| CIP 20.000 $ l'anno per scheda | K5058 r.66 | corretta dal revisore: è la quota per scheda di riferimento dei membri Silver |
| ScaleOps 4.167 $/mese per unità, 9 $ per unità in eccedenza | G1023 r.125-140 | corretta al giro 3 |
| RL: memoria 3,3-3,7% del costo GPU | K4024, K4 r.120 | confermata |
| Ambar: P50 +5,5% contro +16% | G4001, G4 r.85 | confermata |
| Attese del modello 15-26% | `lab/exp8-tracce/RISULTATI.md` r.22 | confermata |
| J1: 15.702 $ per host, negativo nel caso peggiore | `calcoli/J1_valore_gb.out` | confermata |
| K5: 1.600-9.700 BSP, 30-390 M€ | K5 r.94, 130 | confermata |
| Quota fredda 32% (Google), 35% (Meta) | J1034 r.232, A029 r.69 | confermata |

unverified=0 nelle righe controllate.

**Rilievi della revisione CEO (corretti nel memo):**
1. ALTO: il calcolo dei soldi del candidato 1 contava la DRAM non comprata (preventivo), mentre il "metodo diverso"
   del memo è vendere VM in più sulla RAM già installata. Aggiunto il calcolo giusto in due modi
   (`calcoli/R1_vm_in_piu.py` e `.awk`, risultati in `.out`): 3.067-4.954 € l'anno per host (Python) e 3.019-4.888 €
   (awk, VM intere).
2. MEDIO: il memo indicava il prefetch come difesa, ma è proprio il metodo di MEXT [K2030 r.195-196]. Corretto: il
   prefetch ci distingue dal kernel, non da MEXT.

**Sezioni 1-10 (in breve, per un memo di strategia senza codice):** architettura e flussi: non si applicano (nessun
codice). Errori e casi limite: il memo dichiara i rischi principali (NVMe caro, risparmio negativo, CPU non
verificata, pagine Sangfor bloccate). Sicurezza: la condivisione di memoria tra clienti diversi è segnalata come
vietata (sezione 4). Test: la sezione 6 elenca le prove e chi deve dare il sì. Osservabilità e rilascio: non si
applicano. Futuro a 6 mesi: il rischio più grande è il prezzo della memoria che scende (domanda posta ad AMD [K2030]);
il candidato 1 vale finché dura la scarsità. Sezione 11 (interfaccia): saltata, nessuna interfaccia.

**0I Tempi.** Ora 1: prova 3 (gratis, calcolo sulle tracce). Ore 2-6: servono i sì di Mirco per le prove 1, 2, 4, 5.

## Revisione

- **Giro 1** (revisore esterno nuovo, 42 controlli, calcoli rilanciati): 0 critici, 1 alto, 1 medio, 2 bassi.
  - ALTO: "gli scanner non fanno la correzione" contraddetto da Exein ("AI-driven remediation" [K5002 r.50]).
    Corretto in sezioni 1 e 3: la differenza è la patch del kernel BSP provata, Exein è il rischio.
  - MEDIO: MEXT "solo server nuovi" non provato (si installa su infrastruttura esistente [K2031 r.365]). Corretto.
  - BASSO: 18-22% di MEXT: solo il 18% è il caso AMD IT. Corretto.
  - BASSO: CIP 20.000 $ è la quota per scheda di riferimento, non un servizio di correzione. Corretto.
- **Giro 2** (revisore esterno nuovo, 38 controlli): 0 critici, 0 alti, 1 medio, 5 bassi; verdetto PULITO.
  - MEDIO: citazione "automated remediation guidance" con ID sbagliato (era K5001, non I5068). Corretto.
  - BASSI: Exein ha raccolto oltre 170 M€, non 100; quote CIP 100.000-220.000 $; AKS è una deduzione; il ricavo R1 è
    un tetto; il conteggio degli ID citati era sbagliato (al giro 4 tolto il numero: conta che esistano tutti). Tutti corretti.
- **Giro 3** (revisore esterno nuovo, 36 controlli, rilettura delle correzioni del giro 2): 0 critici, 0 alti,
  0 medi, 6 bassi; verdetto PULITO. Bassi corretti: prezzo ScaleOps (4.167 $ per unità, 9 $ in eccedenza); file non
  validi 297 e non circa 250; "motivi tecnici" di ScaleOps segnati come deduzione; riga K4 r.120; CIP 20.000 $ per
  scheda accettata dei Silver (senza "in più"), 100.000 $ solo per i soci Linux Foundation; ID Sangfor esatti.
- **Giro 4** (revisore esterno nuovo, 27 controlli, rilettura delle correzioni del giro 3): 0 critici, 0 alti,
  0 medi, 3 bassi; verdetto PULITO. Bassi corretti: tolto il numero degli ID (conta che esistano tutti); aggiunto il
  motivo commerciale di ScaleOps (scheda G1); tolto K2060 (profilo LinkedIn, non Sangfor) dalle pagine Sangfor.
- **Giro 5** (revisore esterno nuovo, 38 controlli, rilettura delle correzioni del giro 4): 0 critici, 0 alti, 0 medi,
  0 bassi sul memo; verdetto PULITO. Un basso sulla scheda `temi/K2-memoria-livelli-mercato.md` r.188 (intervallo
  K2053-K2061 che comprende pagine Nutanix e LinkedIn): lasciato com'è, perché il memo cita gli ID esatti e la stessa
  scheda li elenca giusti alla r.46; si corregge al prossimo passaggio sulla scheda.

**Esito:** 5 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/1/1/2; 2) 0/0/1/5; 3) 0/0/0/6; 4) 0/0/0/3;
5) 0/0/0/0. Ultimo giro pulito.
