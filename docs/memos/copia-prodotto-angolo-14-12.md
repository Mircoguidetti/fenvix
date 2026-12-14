# Copiare un prodotto che fa milioni, in un angolo che serve male (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 4 ricercatori (istanze di Claude) con le regole di `docs/ricerca-idee/istruzioni-giroW.md` e
  `istruzioni-ricercatori.md`. Schede: `docs/ricerca-idee/temi/W1-costi-cloud.md`, `W2-memoria-server.md`,
  `W3-chi-paga-gia.md`, `W4-blacksmith.md`. Pagine nuove lette per intero: 25 + 31 + 31 + 51 (più riletture), tutte
  salvate in `docs/ricerca-idee/fonti/` (ID `W1xxx`-`W4xxx`). Dopo le schede ho scaricato e letto io 4 pagine in più
  (`W5001`, `W5002`, `W5004`, `W5005`: Namespace e RocketRunner su GitLab).
- Le frasi su cui poggia il verdetto le ho rilette nelle fonti, con le righe citate sotto.
- Calcoli: `docs/ricerca-idee/calcoli/W1_calcoli.*`, `W2_angoli.*`, `W3_spesa_host.*`, `W4_calcoli.*`, ognuno in
  Python e rifatto in awk. I file `.out` dei due modi hanno forma diversa (per esempio l'awk di W4 conta per vCPU), ma i
  numeri chiave coincidono; il revisore esterno ha rieseguito W4 e ha avuto gli stessi numeri.
- Metodo scelto con gstack `office-hours` (registro in `istruzioni-giroW.md`).

**NON verificato:**
- Quanti soldi spendono davvero i clienti GitLab sui runner ospitati da GitLab: è il rischio principale della coppia
  scelta (sezione 2). Il documento SEC di GitLab era bloccato [W4054].
- L'ARR esatto di Blacksmith: 50 M$ a luglio 2026 è una stima di Sacra [W4001 r.80]; l'azienda dice "tens of
  millions" e 17 volte da gennaio [W4012 r.54, W4020 r.48].
- Se il supporto GitLab di Namespace (anteprima da dicembre 2025) è ancora venduto (sezione 2).
- Nessun cliente contattato (escluso da Mirko). Nessuna prova pratica fatta.

**Esito con il primo filtro di Mirco (sezione 0): nessuna coppia passa.** Tutte si copiano con codice (e, per i runner, server
noleggiati).

**Cosa vendiamo e a chi (una riga):** runner CI più veloci (macchine con CPU veloce e cache accanto), su server
noleggiati, a team software che usano GitLab e oggi pagano i minuti dei runner ospitati da GitLab o mantengono runner
propri. Ogni numero fuori da questa riga non conta.

## 0. Il primo filtro di Mirco (aggiunto il 14/12 alle 13:47): in quanto tempo un'altra azienda lo copia?

Regola (approvata da Mirco): per ogni candidato la prima domanda è "cosa servirebbe a un'altra azienda per copiarlo, e
in quanto tempo?". Se la risposta è "codice e qualche settimana", anche con Claude, si scarta subito. La difesa deve
venire da qualcosa che non è solo codice (dati, hardware, rete di clienti, contratti), provata con fonti. Le sezioni
1-4 sotto sono state scritte **prima** di questo filtro e restano come registro.

**Esito: nessuna delle 7 coppie passa il filtro.** I tempi sono stime mie [stima], non misure; il resto ha fonte.

| # | Coppia | Cosa serve per copiarla | Difesa che non è codice | Esito |
|---|---|---|---|---|
| 1 | Blacksmith + GitLab | codice in gran parte già open source (Ubicloud, AGPL, fa runner con cambio di una riga su server Hetzner [W4058 r.156-157, W4028 r.119]) e server noleggiati a ore [W4042]; versioni più piccole esistono già (RocketRunner, Stackhero, Namespace in anteprima [W5002, W4046, W5005 r.735]); settimane [stima] | quella vera di Blacksmith è la scala: "more customers = more noise = smoother utilization = lower costs" [W4017 r.39, r.64-69] e l'hardware: "just under 10 MW of compute" [W4020 r.49], macchine comprate, "tens of thousands" secondo il CEO [W4012 r.56; nel 2025 il blog parlava di "tens of thousands of vCPUs", W4017 r.61: Fortune potrebbe confondere macchine e vCPU] (all'inizio erano noleggiate [W4017 r.62]). Un nuovo arrivato non l'ha; Blacksmith sì, e potrebbe portarla su GitLab | **non passa** |
| 2 | ScaleOps/Granulate + JVM fuori da Kubernetes | codice (agente che regola la JVM), settimane o pochi mesi [stima] | nessuna trovata; la fiducia per toccare la produzione è ciò che decide [piattaforma-costi-alla-bumble.md], e un nuovo arrivato non l'ha | **non passa** |
| 3 | VMware Memory Tiering + vSphere 8 | codice dentro la VM, su meccanismi già gratis in Linux (zswap, DAMON [J1]); settimane o pochi mesi [stima] | nessuna | **non passa** |
| 4 | Turbonomic + Proxmox/KVM | codice; Proxmox 9.2 dà già gratis il bilanciamento [W1025]; settimane [stima] | nessuna | **non passa** |
| 5 | Nutanix + produzione con HA | codice dentro le VM; settimane o pochi mesi [stima] | nessuna | **non passa** |
| 6 | Spot Eco/Zesty + impegni OVH | codice che gestisce i Savings Plan OVH (la pagina letta li descrive solo dal pannello di controllo [D038]: se c'è un'API non l'ho verificato); settimane [stima] | nessuna | **non passa** |
| 7 | Blacksmith + tutto UE / GPU | codice e server noleggiati, come la 1; settimane [stima] | per l'UE: essere un'azienda europea con fornitori solo UE [W4] non è codice, ma ce l'ha qualsiasi altra azienda europea, e Stackhero è già europea [W4046]; per le GPU: server GPU a noleggio [W4052], nessuna difesa | **non passa** |

**Cosa insegna il caso Blacksmith:** la sua difesa non è il codice ma la scala (più clienti rendono le macchine più
piene e il costo più basso) e l'hardware comprato [W4012 r.56]. È una difesa che arriva **dopo** aver vinto un mercato, non prima.
Quindi "copiare un prodotto da milioni" passa il filtro solo dove l'angolo dà fin dall'inizio qualcosa che non è
codice: dati che solo noi raccogliamo, un accesso o un contratto che altri non hanno. Nessuna delle coppie trovate oggi
ce l'ha, con le prove lette.

## 1. Risposta breve (scritta prima del primo filtro)

**La coppia scelta: Blacksmith + team su GitLab.** Deciso da Claude, da rivedere.

- **Il prodotto fa milioni, e lo dice l'azienda:** ARR "in the tens of millions", cresciuto 17 volte da gennaio
  2026; clienti che spendono più di 1 M$ l'anno; oltre 10.000 aziende [W4012 r.54, W4020 r.48-50].
- **Blacksmith non serve GitLab:** la guida dice "Blacksmith is limited to GitHub organizations" [W4004 r.104] e
  nessuna delle pagine di Blacksmith lette (W4001-W4022) nomina GitLab.
- **C'è chi vende già a questi clienti, con prezzi pubblici:** GitLab vende i minuti dei suoi runner a 10 $ ogni 1.000
  minuti per la macchina piccola, cioè 0,010 $/min per 2 vCPU: 2,5 volte il prezzo di Blacksmith (0,004 $/min)
  [W4033 r.426-428, W4034, W4003; calcolo `W4_calcoli.out` §2]. RocketRunner e Stackhero vendono runner GitLab
  dedicati con la cache [W5002, W4046]. **Quanto spendono in totale i clienti GitLab non è provato**: i piani GitLab
  includono 400-50.000 minuti al mese e i runner propri non consumano minuti [W4033 r.126-169, r.626]. Quindi la
  premessa 3 (soldi già spesi) per questa coppia è soddisfatta solo a metà: ci sono listini e venditori, non la spesa.
- **Il motivo per essere scelti non è il prezzo, ma è più stretto di quanto sembra:** i runner ospitati da GitLab
  buttano via la cache dopo ogni job (macchina nuova ogni volta) [W4038; W5002]. La cache calda però su GitLab si compra
  già: RocketRunner e Stackhero danno una macchina dedicata per cliente con la cache sul disco, Stackhero in Europa e fino
  a 32 vCPU [W5002 r.22, W4046 r.187-194]. Quello che resta di diverso è il modo di Blacksmith intero: macchine
  condivise che reggono i picchi (decine di migliaia di CPU in pochi minuti) **con** la cache calda e CPU con un core
  veloce, cambiando una riga nel file della pipeline. Che questa differenza conti per i clienti GitLab **non è provato**
  da nessuna fonte: è la prima cosa che la prova B deve misurare (sezione 4).
- **Si può costruire con server noleggiati:** Blacksmith è partita così ("we lease these machines") [W4017 r.62].
  Con un Hetzner AX102 a 259 €/mese più 129 € di attivazione (286,1 $ al mese con l'attivazione divisa su 24 mesi), al listino GitLab si va in pari al 4,1% di uso se si vende la macchina
  in 16 pezzi small, al 5,5% se la si confronta con la taglia GitLab da 32 vCPU (0,12 $/min); al prezzo di Blacksmith
  al 10,3% [W4042, `W4_calcoli.out` §3; il 5,5% è 286,1 / (0,12 × 43.200 minuti); mancano cache, banda e persone,
  quindi il margine vero è più basso].

**Perché questa e non un'altra (scelta di misura, non netta):**
- Due coppie hanno soldi dimostrati della stessa forza: Blacksmith ("tens of millions" dal CEO [W4012 r.54]) e
  ScaleOps ("tens of millions" dal CEO [V3008 r.80]); per Turbonomic IBM ha pagato 1,5-2 G$ proprio per quel prodotto
  (fonti anonime di Reuters [W1018 r.306]). Per VMware e Nutanix i soldi sono dell'azienda intera, non del memory
  tiering o dell'overcommit [W2009 r.101, W2013 r.65].
- A pari soldi, decide l'angolo. Per Blacksmith + GitLab ci sono tre venditori con prezzi pubblici che vendono già a
  quei clienti (GitLab, RocketRunner, Stackhero) e la domanda di CI cresce con gli agenti di coding [W4020 r.48]. Per
  ScaleOps + JVM fuori da Kubernetes, l'unico che faceva proprio quell'angolo (Granulate) è stato chiuso da Intel dopo
  aver cercato un compratore senza trovarlo [W1012 r.71-75]: è il segnale contrario più forte che abbiamo, e non dice
  perché. Per Turbonomic su Proxmox, Proxmox 9.2 dà gratis il bilanciamento [W1025] e nessuno paga oggi.
- Il punto debole di Blacksmith + GitLab (spesa totale non provata, motivo più stretto) è scritto sopra. Se la prova A
  dice che i team GitLab non pagano minuti, la seconda coppia è ScaleOps + JVM fuori da Kubernetes.

**Attenzione:** questa coppia è fuori dall'idea attiva (agenti, `fenvixd`) e fuori dall'area RAM. Cambiare idea è
una decisione di Mirko, non mia (CLAUDE.md, "Autorizzazione" punto 3). Anche il modo di farsi pagare va deciso:
Blacksmith fa pagare al minuto, la regola del progetto è "pilot a prezzo fisso, poi percentuale del risparmio".

## 2. La coppia scelta, a fondo

**Il prodotto da copiare.** Blacksmith: runner per GitHub Actions su macchine bare metal con CPU da gaming, job in
microVM, cache nello stesso data center; il cliente cambia `runs-on` e paga al minuto [W4003, W4006, W4009]. Regioni
anche in UE (Amsterdam, Francoforte) [W4006 r.32]. 125 M$ raccolti, valutazione 1 G$ con Sequoia [W4020, W4012].
Crescita legata agli agenti di coding secondo l'azienda [W4020 r.46].

**L'angolo.** Team su GitLab (GitLab.com o GitLab installato in casa), meglio se in Europa.
- Blacksmith: solo GitHub [W4004 r.104].
- GitLab.com: runner ospitati a 0,010-0,120 $/min secondo la taglia, solo USA [W4033, W4034, W4038]. GitLab
  Dedicated ha runner gestiti per regione, solo per i clienti Dedicated, prezzo non pubblico [W4049].
- Chi c'è già:
  - **Namespace** (42 M$ di Series B; ricavi non pubblici) ha annunciato il supporto GitLab "in Early Access" il
    1/12/2025 [W5005 r.735-736]. Oggi la pagina GitLab rimanda alla home [W5001] e l'indice dei prodotti nomina
    solo GitHub Actions [W5004]. Quindi: ha provato, e oggi non lo mette in vetrina. Non sappiamo se lo vende ancora.
  - **RocketRunner**: un runner dedicato per cliente (non condiviso), con cache che resta tra un job e l'altro, da
    0,020 $/ora con un tetto di 14,58 $/mese; dichiara un job da 1 min 54 s a 47 s [W5002] (numero del venditore).
  - **Stackhero**: runner GitLab gestiti, azienda europea, una macchina dedicata per cliente con cache persistente su
    disco NVMe/SSD, fino a 32 vCPU e decine di job insieme, pagati a ore a tariffa fissa [W4046 r.177-194].
  - **CircleCI**: supporta GitLab, ma bisogna cambiare tutto il sistema di CI [W4036 r.26, r.132]. (Buildkite: la
    pagina letta nomina solo GitHub [W4037], quindi non la contiamo.)
  - Un concorrente è un buon segno (regola di Mirko): dice che c'è domanda. Il segnale da pesare è Namespace che
    l'ha messo in anteprima e poi l'ha tolto dalla vetrina: può voler dire poca domanda, o solo priorità diverse.
    Non lo sappiamo.
- **Il modo diverso:** runner condivisi da tanti clienti ma con la cache accanto e calda, come Blacksmith, dentro
  GitLab cambiando una riga (`tags:`). RocketRunner e Stackhero tengono la cache ma danno macchine dedicate per cliente
  (i picchi li regge solo la taglia comprata); GitLab regge i picchi ma senza cache. Che i clienti GitLab vogliano
  proprio l'unione delle due cose non è provato.

**La disponibilità a pagare, con prove.**
- Prezzo pubblico pagato oggi: listino GitLab dei minuti [W4033, W4034].
- Spesa massima per cliente dimostrata nel prodotto copiato: oltre 1 M$ l'anno [W4012 r.54].
- **Il buco:** GitLab non fa pagare i minuti sui runner propri ("Execution on your own runners will not use your
  compute minutes and is unlimited") [W4033 r.626]. Se quasi tutti i team GitLab che spendono usano runner propri,
  il listino non prova una spesa grande. Allora il cliente vero è chi mantiene runner propri e paga in ore di
  persone e server: una spesa che nessuna pagina letta misura.

**Cosa lo chiude:** (a) i team GitLab pagano poco o niente di minuti ospitati e i runner propri bastano loro;
(b) Blacksmith o Namespace aprono a GitLab in pieno e fanno già quello che faremmo noi; (c) GitLab porta la cache
calda nei suoi runner.

**Due debolezze da dire chiaramente (trovate nella revisione gstack):**
- **Il "modo diverso" oggi è quello di Blacksmith, solo portato su GitLab.** Contro GitLab è un modo diverso; contro
  Blacksmith no. Blacksmith ha 125 M$ e può aprire a GitLab; Namespace ci ha già provato. Perché non l'abbiano fatto
  in pieno non lo dice nessuna pagina letta. Un motivo nostro in più, che Blacksmith non può copiare, oggi non c'è:
  va cercato (per esempio nel modo in cui GitLab instrada i job verso runner esterni [W4047]).
- **È un servizio acceso 24 ore su 24 che esegue codice di altri.** Serve isolamento serio (Blacksmith usa microVM
  Firecracker [W4009]) e reperibilità. Con un fondatore solo, Claude che scrive il software e niente esperti pagati,
  questo è il rischio pratico più grande. Il software di base esiste open source (Ubicloud, AGPL [W4058]; GitLab
  Runner stesso), ma gestirlo bene è lavoro continuo.

## 3. Le altre coppie, in ordine

| # | Prodotto da copiare (soldi provati) | Angolo servito male (prova) | Disponibilità a pagare | Debolezza |
|---|---|---|---|---|
| 2 | ScaleOps (decine di M$ [V3008 r.80]) e Granulate (650 M$ da Intel, poi chiusa [W1012]) | JVM fuori da Kubernetes (Hadoop, Kafka, Spark su VM) [D042 r.37, D043] | listini 8,6-27 $/vCPU al mese [W1016, W1036, W1032] | Intel ha chiuso Granulate dopo non aver trovato un compratore [W1012 r.71]; il perché non è scritto; quanti cluster così esistono non lo sappiamo |
| 3 | VMware Memory Tiering (software Broadcom 32 G$ [W2009]) | clienti vSphere Standard ed Enterprise Plus 8 e paesi EMEA senza VVF: il tiering c'è solo in VVF/VCF [W2028, W2029, W2045]; versione 8 venduta in UE fino a ottobre 2027 [W2053] | pagano già VMware; nel caso tipo la via VCF costa 87.702 $ contro 31.404 $ di DRAM [`W2_angoli.out`, taglie ipotizzate] | i soldi sono di Broadcom intera, non del tiering; lavorare dentro la VM è difficile; Broadcom può cambiare le edizioni |
| 4 | IBM Turbonomic (comprata a 1,5-2 G$, fonti anonime di Reuters [W1018, W3015]) | VM su KVM e Proxmox: "RHV and KVM are not being considered" [W1023 r.84, W3041] | 60.000 aziende pagano Proxmox, 120-1.100 € per socket l'anno [O2073, Q3001] | Proxmox 9.2 dà gratis il bilanciamento [W1025]; nessuno paga oggi per Turbonomic su Proxmox |
| 5 | Nutanix (ARR 2,63 G$ [W2013]) | produzione con HA: overcommit fino a 1,33x e sconsigliato [J1009]; niente software sull'host [W2047] | 80.256 $ di ARR medio per cliente [calcolo W2] | piattaforma chiusa: si entra solo dentro le VM |
| 6 | Spot Eco, Zesty (Spot venduta per 70 M$ subito più fino a 49 M$ a condizioni, di cui 20 M$ iscritti [W1008 r.3430-3433]) | impegni di sconto su OVHcloud, non coperti [W1020] | OVH Public Cloud 255 M€ [W1034] | tetto piccolo (1,5-12,9 M€ per tutti) e nessuno paga oggi |
| 7 | Blacksmith | tutto in UE, Mac compresi [W4008, W4050]; CI su GPU [W4006, W4022] | WarpBuild +250 $/mese per la residenza [W4030]; GitHub GPU 0,052 $/min | Blacksmith è già in UE a metà; spesa per CI su GPU non trovata |

**Le tre idee dell'altro thread**, viste con questo metodo:
- **Più VM per hosting su Proxmox/Virtualizor contro MEXT:** MEXT non passa la premessa 1 (prezzo di acquisto e
  ricavi non pubblici [W2, W3]). Con un prodotto da milioni come modello diventa la coppia 3 o 4 (VMware Memory
  Tiering o Turbonomic portati su Proxmox).
- **DDR4 con CXL:** il modello con soldi provati è Penguin, ma sono ricavi di hardware [W2006].
- **Chip difettosi:** non l'abbiamo guardata in questo giro.

## 4. La prova più piccola che dà un numero vero

**Prova A (gratis, serve il sì perché è lavoro nuovo).** Con l'API pubblica di GitLab.com, su alcune centinaia di
progetti pubblici attivi, contare quanti job girano sui runner di GitLab e quanti su runner propri, e quanti minuti.
Risponde al rischio principale: i team GitLab usano i minuti a pagamento o no? Limite: i progetti open source hanno
minuti gratis da GitLab, quindi il numero va letto con questa correzione.

**Prova B (spesa, serve il sì).** Rifare le pipeline di 3-5 progetti open source su GitLab due volte:
sui runner di GitLab e su un Hetzner AX102 noleggiato a ore (0,415 €/ora più 129 € di attivazione per macchina,
IVA esclusa [W4042 r.204-210]) con la cache accanto. Con 2-3 macchine il costo minimo è 258-387 € più IVA, più le ore. Misurare
minuti e costo per pipeline. Dà il numero del "modo diverso": quanto più veloce, a che costo. Per sapere se conta la
parte che RocketRunner e Stackhero non hanno (i picchi), la stessa prova lancia anche molti job insieme e misura
l'attesa in coda su una macchina dedicata sola contro più macchine condivise.

**KILL/CONTINUE (proposta):** si continua se la prova A mostra che una parte non piccola dei minuti dei progetti
attivi gira sui runner di GitLab, e la prova B mostra pipeline almeno 2 volte più veloci con un costo per minuto
sotto il listino GitLab. Le soglie esatte le decide Mirko.

## Revisione

- Metodo: gstack `office-hours` (registro in `docs/ricerca-idee/istruzioni-giroW.md`).
- Memo: gstack `plan-ceo-review`, modo HOLD SCOPE, profondità solo strategia (registro in
  `docs/ricerca-idee/temi/W-revisione-ceo.md`). Rilievi propri: 2 medi (il modo diverso è quello di Blacksmith;
  servizio 24 ore su 24 con un fondatore solo), corretti nella sezione 2.
- Revisore esterno (istanza nuova di Claude, solo file e domanda; Codex non è installato):
  - giro 1: 0 critici, 2 alti, 1 medio, 3 bassi; non pulito. Alti: (1) il motivo per scartare le coppie sulla RAM era
    sbagliato, perché ScaleOps ha la stessa prova di ricavi di Blacksmith e Turbonomic è stata pagata proprio per quel
    prodotto; (2) il memo non diceva che RocketRunner e Stackhero vendono già la cache calda su GitLab. Corretti:
    sezione 1 riscritta, ScaleOps + JVM salita al posto 2, motivo per essere scelti ristretto, prova B allargata.
    Medio (premessa 3 soddisfatta a metà) e bassi (5,5% contro la taglia 32 vCPU, file `.out` di forma diversa,
    citazione W4004) corretti.
  - giro 2: 0 critici, 0 alti, 1 medio, 2 bassi; **pulito**. Medio: la prova B non costava "pochi euro" (129 € di
    attivazione per macchina); bassi: Buildkite non nomina GitLab nella pagina letta, Spot "70+49 M$" invece di 70 M$
    più fino a 49 a condizioni. Tutti corretti.
  - Dopo il giro 2 Mirco ha aggiunto il primo filtro (sezione 0). Sezione 0 e correzioni del giro 2: giro 3.
  - giro 3: 0 critici, 0 alti, 1 medio, 4 bassi; **pulito**. Medio: la coppia 7 non valutava "azienda europea" come
    difesa non-codice (aggiunto: la ha qualsiasi azienda europea). Bassi: "macchine sue" senza fonte (difeso con la
    fonte W4012 r.56, "buys its own machines"), tempi mancanti per le coppie 3-7 (aggiunti, come stime), API di OVH
    non verificata (scritto), citazione W4058 spostata di una riga (corretta). Le correzioni del giro 3: giro 4.
  - giro 4: 0 critici, 0 alti, 0 medi, 2 bassi; **pulito**. Bassi (riassunto "server noleggiati" per tutte le coppie;
    "tens of thousands" di macchine o di vCPU tra due fonti) corretti dopo l'ultimo giro e non riletti da un revisore.
- **Esito dell'ultimo giro: pulito.** Giri: 4 (rilievi: giro 1 0/2/1/3, giro 2 0/0/1/2, giro 3 0/0/1/4, giro 4
  0/0/0/2, nell'ordine critici/alti/medi/bassi).
