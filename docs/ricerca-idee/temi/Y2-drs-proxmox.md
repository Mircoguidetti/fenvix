# Y2 — "ScaleOps/DRS per Proxmox" per le aziende medio-grandi che lasciano VMware (giro Y, 14/12/2026)

**ID nuovi letti per intero (38):** Y2001, Y2003, Y2004, Y2005, Y2006, Y2007, Y2009, Y2010, Y2011, Y2012, Y2013,
Y2014, Y2015, Y2016, Y2017, Y2018, Y2019, Y2020, Y2021, Y2023, Y2027, Y2028, Y2030, Y2031, Y2032, Y2033, Y2034,
Y2035, Y2038, Y2042, Y2043, Y2044, Y2045, Y2047, Y2048, Y2049, Y2051, Y2053.
**Letti in parte (3, detto chiaramente):** Y2037 (roadmap intera; note di rilascio 1.0-1.2 scorse con ricerca di
parole: capacity, balance, overcommit, KSM), Y2046 (studio Forrester: sommario, benefici on-premises, licenze; non
letta la parte su produttività e appendici), Y2052 (definizione DRS fino a r.124).
**Fonti già salvate riusate (rilette):** W1025, W1027, O2072, O2073, Q3001, W2009, W2017 (= W3001, stesso testo),
W2018, W1018, W1023 (= W3041), W2027, W2046, W2051, W2053, Q3071, Q3072, B011, V3008, G4017, O1005.
**Bloccate o vuote (11):** Y2002 e Y2008 (heise, 403), Y2022 (ProxCenter prezzi, 404), Y2024 e Y2025 (Broadcom
newsroom, pagina vuota), Y2026 (VMware core, nessuna risposta), Y2036 (Gartner, 403), Y2039 (BusinessWire, 403),
Y2040 (IBM newsroom, 404), Y2041 (NetApp, solo titolo), Y2050 (Reddit, 502). Già bloccate da prima: W1026 (GitHub
ProxLB, 403), W2001 (Broadcom, solo titolo), W3027 (Redress, 404). Y2029 = copia di Y2028 (non contata).
**Ricerche usate:** 21 su 35.

Calcoli: `calcoli/Y2_valore_mercato.py` → `.out`, rifatto in modo indipendente in `calcoli/Y2_valore_mercato.awk`
→ `Y2_valore_mercato_awk.out` (stessi risultati: 150/300/495 $ per host, 6.667/3.333/2.020 host per 1 M$).

---

## 1. Cosa vendiamo e a chi (una riga)

Software che bilancia il carico **e** gestisce la memoria (overcommit sicuro, rightsizing, "cosa succede se") nei
cluster Proxmox VE di aziende con decine-centinaia di host appena uscite da vSphere con DRS acceso; pilot a prezzo
fisso, poi percentuale degli host (e della RAM) non comprati. Ogni numero fuori da questa riga non conta.

## 2. Punto 1 — il mercato paga? **Sì, per il prodotto originale. No (ancora) su Proxmox.**

Ricavi dimostrati del prodotto che fa *proprio* questo lavoro:
- **Turbonomic** (bilanciamento e dimensionamento di VM, nato su vCenter): IBM l'ha comprata per 1,5-2 mld $
  [W1018 r.306; Y2044 r.85-87]; ricavi +41% nell'anno fiscale 2021 [W1018 r.313]. Prezzo vero: **135 $ per VM
  l'anno** nel modello Forrester fornito da IBM [Y2046 r.1051, r.1077]; i clienti intervistati (banca, assicurazioni,
  trasporti) pagavano **da qualche centinaio di migliaia a oltre 1 milione $ l'anno** [Y2046 r.157-161, r.1030-1036].
  Terzi: 50-190 $ per workload, ingresso circa 40.000 $/anno [Q3072 r.52, r.72] (numero di terzi).
- **VMware DRS**: nel 2006 si vendeva anche a parte, **2.000 $ per server** di listino [Y2051 r.137]. Oggi non si
  compra da solo: è dentro VVF e VCF [W2027 r.200] (VCF 350 $/core di listino, contratti chiusi a 185-275 $
  [W2046 r.33, r.125]) ed è **escluso** da vSphere Express [W2053 r.130; W2051 r.98]. I ricavi di VMware intera non
  valgono come prova per DRS (premessa 2).
- **ScaleOps**: "da pochi milioni a decine di milioni di vendite" in un anno [V3008 r.80], ma su Kubernetes, non su
  VM: vale come prova che l'automazione delle risorse si vende, non per questo angolo.
- **Nutanix ADS**: bilanciamento + gestione della memoria in overcommit, **incluso** in AHV e acceso di default
  [Y2035 r.38-45, r.76, r.85]. Non ha un ricavo separato: è la prova che il leader dei "dopo VMware" lo regala.
- **Su Proxmox nessuno ha ricavi dimostrati:** ProxLB "non ha mai generato alcun reddito" [Y2004 r.60-63];
  PegaProx ha raccolto **19.732 $ in tutto** di donazioni, budget stimato 35.951 $/anno [Y2019 r.352-359];
  ProxCenter vende un'edizione Enterprise con DRS a prezzo "Custom", senza clienti paganti dichiarati
  [Y2028 r.186-191] (pagina prezzi 404, Y2022); credativ vende supporto e ProxLB lo dà gratis [Y2005 r.218].

## 3. Punto 2 — il prodotto vero richiede mesi o anni? **Sì.**

- DRS: "circa tre anni" di prove, beta con **6.000 clienti** prima della produzione [Y2051 r.127, r.133].
- Turbonomic: fondata 2008-2009, prodotto lanciato 2010, venduta 2021 [Y2023 r.142, r.164, r.178; Y2044 r.141,
  r.149]; oltre 250 M$ raccolti [Y2023 r.150].
- Proxmox stesso: rebalance all'avvio dal 7.4, il bilanciatore dinamico solo nel 9.2 (21/5/2026) [Y2015 r.96-104;
  Y2001 r.185]. È ancora limitato (vedi sotto) e alcune parti sono "technology preview" [Y2021 r.1490-1493].
- ProxLB: due anni di lavoro di una persona, pagata dal datore di lavoro [Y2004 r.21-47].
- Casi limite che i clienti chiedono (prove): pesare CPU più della RAM non si può [Y2012 r.79]; cosa succede se un
  nodo cade con un cluster pieno ("failover a catena") [Y2013 r.143, r.173, r.207]; calcolo della memoria
  "promessa" in overcommit [Y2032 r.97-100]; OOM dopo la migrazione da VMware [Y2034 r.46-55]; regole di affinità
  e conflitti [Y2021 r.700-1000 circa]; migrazioni sequenziali [Y2021 r.1502]; costo della migrazione e vGPU [Y2035
  r.51, r.55-58].
- La versione base da pochi giorni esiste già ed è gratis (ProxLB, PegaProx, Proxmox 9.2): **non va proposta**.

## 4. Punto 3 — il cliente non se lo fa in casa? **Sì per VMware; non provato per Proxmox.**

- Su VMware i clienti pagano Turbonomic **pur avendo DRS incluso**: 5 intervistati, aziende da 1,5 a 15 mld $
  [Y2046 r.308-316]; Denver (40 host, 1.500 VM) ha comprato Turbonomic e ridotto del 33% CPU e RAM usate [Y2045
  r.13, r.33]; Turbonomic si vende per vCenter, Nutanix, Hyper-V, OpenShift Virtualization [Y2047 r.49].
- In Proxmox 60.000 aziende pagano il supporto per un software gratis [O2072 r.219]; Proxmox ha utile 24,9 M€ nel
  2025 [W2017 r.67, r.89] (non è un ricavo).
- Contro: nel mondo Proxmox chi vuole DRS oggi usa il gratuito (ProxLB, PegaProx, nativo 9.2) [Y2015 r.310-338;
  Y2048 r.112-114, r.246; Y2017 r.132-134]; le donazioni sono minime [Y2019]. Nessuna prova di aziende che pagano
  per bilanciamento su Proxmox.

## 5. Punto 4 — l'angolo

**Chi:** aziende con cluster Proxmox di decine di host appena migrate: un Fortune 500 con 10.000+ VM spostate da
ESXi a Proxmox [Y2043 r.135]; HorizonIQ, 19 nodi, 300 VM, 9,7 TB di RAM [Y2042 r.301-308]. Chi esce da VMware lo fa
"pezzo per pezzo": 86% riduce VMware, solo 4% è uscito del tutto [Y2009 r.134; Y2011 r.64, r.84]; la quota VMware
potrebbe scendere dal 70% al 40% entro il 2029 (Gartner citato) [Y2011 r.95]; il 60% valuta più hypervisor [Y2007
r.120]. Attenzione: nel sondaggio CloudBolt la destinazione principale è il cloud (72%), poi Hyper-V (43%); Proxmox
non è citato [Y2009 r.148]. Host Proxmox dichiarati: 1,5 M (4/2025) → 2,6 M (11/2026) [Y2031 r.182; O2072 r.217]
(calcolo E). Quante sono medio-grandi: **non trovato**.

**Prova che il leader serve male:**
- Turbonomic **non supporta KVM né Proxmox** ("not being considered") [W1023 r.67-84; Y2047 r.49].
- Proxmox 9.2-9.3: il bilanciatore sposta **solo le VM in HA**, una alla volta, misura il carico come media di
  CPU e RAM [Y2021 r.1500-1503, r.1580]; non bilancia le VM non-HA ("pianificato") [Y2021 r.1576; O1005 r.744];
  nessuna gestione dell'overcommit di memoria, nessun rightsizing né "cosa succede se" (letto doc HA e roadmap)
  [Y2021; O1005 r.742-749]. Datacenter Manager 1.2 non ha bilanciamento né capacità nella roadmap [Y2037 r.189-
  230; Y2038]. Gli utenti: "ancora piuttosto carente" [Y2048 r.112], "non ancora un DRS completo" [Y2049 r.69,
  r.119-123].
- Nutanix fa insieme bilanciamento e memoria in overcommit [Y2035 r.44-51, r.76]: è il modello del prodotto vero.

**Quanto spendono oggi:** VCF minimo 32 core per host = 5.920-11.200 $/host l'anno; Proxmox Standard 1.100 €/host;
budget liberato 4.820-10.100 per host (calcolo D). HorizonIQ: da oltre 500.000 $ a circa 15.000 $ l'anno [Y2042
r.296]. Il valore che vendiamo però non è la licenza: è il ferro. Host da 30.000 $ [Y2045 r.33] in 5 anni [Y2046
r.520] = 6.000 $/host l'anno; con 10-33% di host in meno, a noi (25%, come Redress [W2046 r.14, r.48]) **150-495 $
per host l'anno** (calcoli B, F). Turbonomic incassa 2.132-5.062 $ per host (calcolo C): il nostro modello prende
meno del prodotto originale.

**Il modo diverso (non il prezzo):** partire in sola lettura (come ScaleOps, "read-only first" [G4017 r.38]) con
un rapporto "quanti host e quanta RAM puoi liberare" calcolato sui dati del cluster, poi automazione su tutte le VM
(non solo HA), con overcommit di memoria coordinato con il bilanciamento (balloon e KSM oggi lenti a intervenire,
OOM [Y2032 r.125]). Paga solo se gli host non comprati sono verificati. Chi c'è già: ProxLB (credativ, gratis, solo
bilanciamento CPU/RAM/disco [Y2006 r.148-152]), PegaProx (gratis, include ProxLB [Y2016 r.122; Y2017 r.132-134]),
ProxCenter (DRS a pagamento, prezzo non pubblico [Y2027 r.326-332]), Proxmox stesso (gratis, in crescita). Nessuno
vende "host risparmiati" con misura.

## 6. Prima versione vendibile [stima]

- **Mesi:** 6-9 per una versione vendibile in sola lettura + automazione su un cluster pilota; 12-18 per affidabilità
  su cluster di centinaia di host (DRS ne ha avuti circa 36 [Y2051 r.127]). Persone: il fondatore + Claude; serve
  un operatore Proxmox esperto per i test (non pagato: vincolo) [stima].
- **Server di prova:** cluster annidato su bare metal a noleggio: 40-185 $ a settimana (phoenixNAP 128-512 GB,
  tabella P1 §6); 3-6 mesi a tratti ≈ 1-3 k$ [stima].
- **Rischi:** Proxmox chiude il buco gratis (non-HA già in roadmap [O1005 r.744]); accesso alla produzione e fiducia
  (migrazioni live sbagliate = fermo); open source gratuito "abbastanza buono"; misura del risparmio contestabile
  (host non comprati sono un controfattuale).
- **Modello:** pilot a prezzo fisso (es. 3 mesi, rapporto in sola lettura + prova su un cluster) poi 25% degli host
  e della RAM non comprati. Per 1 M$/anno servono 2.020-6.667 host gestiti, cioè 40-133 clienti da 50 host (calcolo
  F) [ipotesi sui 10-33%].

## 7. La prova più piccola che dà un numero vero (senza clienti)

1. **Costo 0:** il simulatore HA di Proxmox (`pve-ha-simulator`, gira senza cluster [Y2021, sezione "HA Simulator"])
   più tracce di carico pubbliche: misurare quanti host servono con il bilanciatore 9.3 contro un bilanciatore che
   usa la RAM vera e l'overcommit. Tracce pubbliche adatte: non cercate in questo giro (prossimo passo).
2. **40-185 $ (una settimana):** cluster di 3-5 nodi annidati su un bare metal da 128-512 GB; stesse VM e stesso
   carico; misurare host necessari a p99 costante con Proxmox 9.3 (dinamico) contro prototipo. Serve il sì di Mirko.

## 8. Cosa lo chiude / cosa non ho potuto verificare

**Cosa lo chiude (con prova da trovare):** (a) la prova 7 mostra meno di circa 10% di host liberabili rispetto al
bilanciatore 9.3 (a noi < 150 $/host: troppo poco); (b) Proxmox rilascia bilanciamento non-HA + overcommit gestito
prima di noi (oggi solo il primo è in roadmap); (c) nessuna azienda medio-grande Proxmox accetta software di terzi
che fa migrazioni live in produzione. Un concorrente gratis da solo non chiude: su VMware i clienti pagano
Turbonomic pur avendo DRS.

**Non verificato:** quante aziende Proxmox hanno cluster da 20+ host; se ProxCenter ha clienti paganti e a che
prezzo; i ricavi di Turbonomic (solo crescita +41% e prezzo d'acquisto); quanto vale l'overcommit di memoria su
Proxmox rispetto al bilanciatore (manca una misura pubblica: è la prova 7); il cambio $/€ nei calcoli; i dati dei
sondaggi (Rimini Street, CloudBolt, Virtified) sono di parte; Gartner "First Takes" bloccato.
