# Registro delle idee (ricerca dal 13/12/2026 sera al 14/12/2026 12:00)

Ogni idea guardata, con l'esito e il perché. Le fonti sono in `fonti/` (testo intero della pagina, con URL e data in testa).
I quattro controlli per ogni idea: (1) chi la vende già e quanto bene; (2) se i clienti se la fanno in casa;
(3) chi paga e quanto; (4) se regge contro "lo rifaccio con Claude e open source".

Vincoli fissi (CLAUDE.md): solo software costruito da Claude; niente licenze, pilot a prezzo fisso poi percentuale del
risparmio verificato; niente esperti pagati.

"Stile Olix" (glossario di `docs/handoff.md`): un mercato già validato (si spende già), attaccato in un modo diverso e
più furbo di quello dei grandi. Un concorrente che esiste non è motivo di scarto: prova la domanda (Mirko, 13/12 sera).
Si scarta solo se non c'è un vantaggio chiaro o un segmento diverso con soldi veri.

| # | Idea | Esito | Perché (fonti) |
|---|---|---|---|
| 0 | Fenvix: liberare la RAM delle sandbox degli agenti fermi | candidato, da valutare con lo stesso metro degli altri | Un concorrente (ScaleOps, dal 26/11/2026) prova che c'è domanda: non è motivo di scarto. Si scarta solo se non c'è un vantaggio chiaro o un segmento diverso con soldi veri (Mirko, 13/12 sera) |

## Primo giro largo (13/12, 20:05-20:15 ora italiana): 6 temi, messo da parte, non scartato

Alle 20:07 Mirco ha cambiato obiettivo: continuare con Fenvix e trovare cosa facciamo di diverso da ScaleOps nello
stesso mercato. Il primo giro resta qui come materiale: nessuna di queste idee è stata "uccisa"; è solo ferma.
Le schede intere sono in `temi/`. Nessuno dei sei file è passato da gstack né dal revisore esterno: non valgono come
risultato finché non ci passano.

| Tema | Pagine lette intere | Bloccate | Candidati più forti (secondo il ricercatore, da rivedere) |
|---|---|---|---|
| A memoria (DRAM scarsa) | 38 | 13 | memoria a livelli DRAM+NVMe per KVM/Proxmox (hosting, MSP); stile MEXT su qualsiasi CPU |
| B GPU e inferenza | 30 | 10 | ridurre la bolletta a token, pagati a percentuale |
| C energia | 44 (+4 in parte) | 13 | magazzini frigoriferi industriali in Italia (spostare il freddo sulle ore a basso prezzo) |
| D risparmio a percentuale | 34 | 9 | tagliare la bolletta Datadog alle aziende medie, a percentuale |
| E spesa token LLM | 38 | 9 | pilota automatico degli impegni di capacità AI (Bedrock/Azure) |
| F oltre l'infrastruttura | 29 (+2 quasi intere) | 10 | valutazione delle CVE del kernel e VEX per il Cyber Resilience Act |

## Giro 2 (13/12, 20:20-20:35 ora italiana): Fenvix contro ScaleOps

Schede in `temi/G1-*.md` ... `temi/G4-*.md`. Non ancora passate da gstack né dal revisore esterno.
Pagine lette intere (dichiarate dai ricercatori): G1 48, G2 41, G3 49, G4 27. Prima sintesi, da rivedere:
- ScaleOps: swap degli agenti solo su EKS con Karpenter per motivi tecnici documentati (swap di Kubernetes legato alla
  richiesta di memoria; resize vietato con swap; GKE e AKS senza la leva giusta). Prezzo AWS Marketplace 4.167 $/mese
  fissi più 9 $ per unità. Nessun cliente nominato per la funzione agenti.
- Ricerca Ambar: un recupero "stile ScaleOps" porta già 5,2 volte più agenti per server; i segnali del modello
  aggiungono solo +3/+14% di densità (ma molto meno rallentamento). Quindi "segnali invece di comportamento" da solo
  non batte ScaleOps sulla densità.
- Metodo più forte trovato: togliere la memoria uguale tra sandbox (AgentZip -88,55% contro -51,24% di KSM+zswap),
  che un operatore per pod come ScaleOps non fa. Da verificare.

## Giro 3 (dalle 20:40): mappa dei mercati emergenti (richiesta di Mirco delle 20:16-20:18)

Schede in `temi/H1-*.md` ... `temi/H4-*.md`. Non ancora passate da gstack né dal revisore esterno.
Pagine lette intere (dichiarate dai ricercatori): H1 37, H2 34, H3 43, H4 28.
**Limite:** il tetto di ricerche web del turno era finito: H1-H4 hanno lavorato solo con indirizzi noti e link dentro
le pagine lette. Uno strumento di ricerca di riserva (`cerca.py`, su Bing) era stato scritto e poi tolto senza usarlo
nei risultati, perché aggirare il tetto è vietato. I buchi di H1-H4 si chiudono nel turno successivo, con ricerche nuove.

Prima sintesi (da rivedere, nessuna idea uccisa):
| Mercato emergente | Idea | Forza (secondo il ricercatore) |
|---|---|---|
| Spesa delle aziende per l'AI (33 → 177 mld $, Menlo 2026) | addestrare per il cliente un modello aperto piccolo al posto del modello di punta, pagati sul risparmio | forte (H1-A) |
| Agenti vocali (Retell 100 M$ di ricavi dichiarati) | migliorare ogni giorno gli agenti vocali già in uso, pagati sui minuti tolti agli operatori | forte, da testare (H3-A) |
| Rimborsi dei dazi USA (166 mld $ da rimborsare) | controllo neutrale dei rimborsi per gli importatori | forte ma serve un broker con licenza (H2) |
| Crisi dell'energia in Italia 2026 (+117,5%) | Energy Release per PMI: domanda al GSE e piano di reinvestimento, a percentuale | forte ma il decreto manca (H4) |
| CI e test per il codice scritto dagli agenti | test senza macchine nostre | medio-debole (H1-B) |
| Ricavi delle assicurazioni sanitarie USA | ribaltare rifiuti e sottopagamenti | forte ma HIPAA, fuori portata (H2) |

## Giro 4 (13/12, 20:36-21:00 ora italiana): approfondimenti da avvocato del diavolo

Schede in `temi/I1-*.md` ... `temi/I5-*.md`. Non ancora passate da gstack né dal revisore esterno.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| I1 | Fenvix + togliere la memoria uguale tra sandbox | regge con condizioni (debole) | AgentZip è un preprint su 1 server; molto è già gratis (DeepSeek -40% con configurazione, Kata, forkd); tra clienti diversi vietato per sicurezza; valore per cliente medio 3-57 mila $/anno (ipotesi) |
| I2 | modelli piccoli addestrati per il cliente | regge con condizioni | soldi veri e i laboratori lasciano il campo (OpenAI chiude il fine-tuning self-serve il 15/12/2026); contro: prezzi dei modelli piccoli crollati (Haiku 5.5), 13 concorrenti, molti lo fanno in casa |
| I3 | migliorare gli agenti vocali a percentuale | **cade** (decisione a Mirko) | Vapi Agent Loop, Retell Conductor e altri fanno lo stesso ciclo come funzione inclusa; costa quasi zero; i clienti rifiutano il pagamento a risultato (Decagon) |
| I4 | bolletta Datadog a percentuale | regge con condizioni (debole) | Datadog e Grafana regalano le leve; Tero (stessa idea) comprata da Cribl; resta il taglio d'uso prima del rinnovo, che Redress (25% a successo) lascia fuori |
| I5 | VEX/CVE del kernel per il CRA | regge con condizioni | Exein, ONEKEY, Cybellum hanno soldi veri; il VEX non è obbligatorio; un ingegnere ha fatto 481 CVE con Claude per 192 $ (si rifà in casa) |

## Giro 5 (13/12, 20:50-21:05 ora italiana)

Schede in `temi/J1-*.md` ... `temi/J5-*.md`. Non ancora passate da gstack né dal revisore esterno.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| J1 | memoria a livelli DRAM+NVMe per KVM/Proxmox | regge con condizioni | VMware lo vende, AMD ha comprato MEXT; su Proxmox/KVM manca per un motivo tecnico (migrazione live); contro: kernel gratis (zswap, DAMON), OpenShift wasp-agent, NVMe rincarato 6,5x; risparmio ~15.700 $ per host da 1 TB |
| J2 | magazzini frigoriferi in Italia | solo spostamento: **cade**; prodotto completo: regge con condizioni | spostamento puro vale ~2% della bolletta (8 mila €/anno); efficienza+picchi+flessibilità 30-95 mila €/sito; mercato italiano piccolo (2-13 M€/anno di nostra quota) |
| J3 | rimborsi dazi USA | **cade** (decisione a Mirko) | CAPE è un CSV che l'importatore carica da solo; preparare drawback/rimborsi è riservato ai broker con licenza (19 CFR 111.1, CBP HQ H350722 del 2026 su uno strumento AI); Caspian, Flexport, Trava, Pax già lo fanno |
| J4 | aiuti energia PMI italiane | micro imprese: **cade** sui numeri; PMI 50-1.000 MWh: regge con condizioni | art. 83 non ancora legge; micro da 10 MWh riceve ~327 €/anno; rischio sconto automatico in bolletta |
| J5 | Fenvix contro ScaleOps | regge con condizioni (debole) | i clienti che ScaleOps non serve (piattaforme fuori da Kubernetes) se lo fanno in casa; Nitro non recuperabile da nessuno; spazio: attese corte del modello dentro il turno (15-26% del tempo acceso) |

## Giro 6 (13/12, 21:06-21:20 ora italiana)

Schede in `temi/K1-*.md` ... `temi/K5-*.md`. Non ancora passate da gstack né dal revisore esterno.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| K1 | modelli piccoli: addestrare sugli esiti in un verticale | il "metodo diverso" **cade** (decisione a Mirko); il mercato I2 resta | Intercom, Decagon, Rossum, Shift, Musubi già addestrano sugli esiti; Palo Alto compra Applied Compute (4,5 mld $); "perché noi" non trovato |
| K2 | memoria a livelli per hosting/KVM | regge con condizioni più strette | Google E2 e AWS T fanno overcommit con software loro (domanda provata); MEXT solo su AMD e via OEM; modo diverso: "più VM sulla RAM che hai" a provider che non trovano server (Hostinger ~30 settimane); da battere: memtierd di Intel e il kernel |
| K3 | mercati mancanti (Atomico, PitchBook, CB Insights, Sequoia) | nuovo candidato forte da testare: provare le patch su copia del server con traffico vero, per banche | >100.000 CVE nel 2026 contro 48.000 nel 2025; nessuno prova la patch sul vero (Reclaim, Cogent, CyDeploy) |
| K4 | Fenvix nei rollout RL dei laboratori | il segmento **cade** come mercato principale (decisione a Mirko) | RAM delle sandbox = 3,3-3,7% del costo GPU (dati Amazon Sandman); DeepSeek e Moonshot lo fanno in casa e in open source |
| K5 | CRA: dal triage al backport delle correzioni del kernel | triage debole; backport regge con condizioni | Finite State già fa triage+VEX con agenti; il lavoro caro è il backport sui kernel dei BSP, venduto a mano (CIP 20.000 $/scheda/anno, Lynx, Wind River) |

## Giro 8 (13-14/12 notte, dopo il memo)

Schede in `temi/M1-*.md` ... `temi/M5-*.md`. Revisione: nel giro del memo aggiornato.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| M1 | memoria a livelli KVM: chi compra | regge con condizioni | Azure Coach fino a circa +26% VM in simulazione, proposto come opzione scontata; netcup e ZAP vendono già RAM non garantita; CPU limite vero; a noi 172-3.773 €/anno per host secondo il provider |
| M2 | memoria a livelli KVM: concorrenti | regge con condizioni | MEXT si installa dentro la VM e chiede VM da 64 GB in su (esclude le VPS); Red Hat RFE-8136 in corso è il rischio più grande; memtierd senza versioni nuove dal 3/2024 (ultima con tag); nessuna startup nuova |
| M3 | memoria a livelli KVM: perché non in casa | regge con condizioni | regola "mai overcommit"; Red Hat risolve la migrazione live (non è più un nostro vantaggio); manca la promozione dal disco nel kernel; usura NVMe; nessuna misura pubblica gratuito contro commerciale |
| M4 | CRA: correzioni del kernel | regge con condizioni | nessuno scrive patch del kernel BSP con l'AI (Exein dà indicazioni); Root/Aikido lo fa sui container; NXP/Timesys 25.000 $ a scheda; studi LLM 62-80% |
| M5 | candidati sfuggiti | CBAM acciaio Italia: regge con condizioni (nuovo); congestione rete NL: debole; EAA, EUDR, code USA: deboli o fuori vincoli; batterie in Italia (MACSE): non approfondito, il "cade" della scheda non era provato | vedi scheda |

## Giro 9 (14/12 notte)

Schede in `temi/N1-*.md` ... `temi/N3-*.md`. Revisione: nel giro del memo aggiornato.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| N1 | CBAM acciaio per importatori italiani | debole, regge con condizioni strette | numeri confermati sul testo legale; scelta dei fornitori per costo CBAM già venduta (CarbonChain, kolum, Greenly, Deloitte); gran parte del risparmio arriva senza di noi; resta il lavoro sui fornitori piccoli |
| N2 | batterie di accumulo in Italia | debole, regge con condizioni | MACSE la muove Terna; Enel oltre l'85% delle grandi; batterie aziendali piccole quasi assenti; 11 ottimizzatori al 3-10%; idea: misurare il ricavo perso dalle offerte pubbliche del GME |
| N3 | scadenze 2027 | perdite F-gas: regge con condizioni; rimborso CONAI export: regge con condizioni (piccolo); ETS2, passaporto batterie, NIS2: deboli; iperammortamento: fuori vincoli (perizia di un ingegnere) | vedi scheda |

## Giro 10 (14/12 notte)

Schede in `temi/O1-*.md` ... `temi/O3-*.md`. Revisione: nel giro del memo aggiornato.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| O1 | memoria a livelli KVM: rischio Red Hat | regge con condizioni | concorrente gratuito di oggi = kernel tarato (Red Hat, 27/2/2026); patch QEMU non pubblicate; Proxmox e OpenStack senza piani; "accendi e funziona" solo in OpenShift; partire entro circa un anno |
| O2 | memoria a livelli KVM: dolore dei provider | regge con condizioni | OVH, netcup, Hetzner dichiarano il dolore con cifre; contrari: Hetzner -15% a Helsinki, Contabo -5-11%; netcup rifiuta l'overbooking nascosto; 250-380 provider medi UE; Sangfor letto da terzi |
| O3 | CRA: primi clienti e forma del prodotto | regge con condizioni | rami BSP fermi dopo un anno (72-139 stable di arretrato); prima il merge delle stable, poi backport; 6.1 e 6.6 finiscono a dicembre 2027; DAVE e PHYTEC concorrenti o canali |

## Giro 11 (14/12 notte)

Schede in `temi/P1-*.md` ... `temi/P3-*.md`. Revisione: nel giro del memo aggiornato.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| P1 | memoria a livelli KVM: misure del kernel tarato | regge con condizioni | nessuna misura pubblica di KVM con swap NVMe sugli stessi benchmark di VMware (lo scrive Red Hat); il gratuito misurato fa 1,25-1,59x, VMware dichiara 2x; prova 1 a circa 40-185 $ a settimana di noleggio (serve il sì) |
| P2 | candidati sfuggiti, terza passata | recupero somme pagate in più dalle fatture SdI: regge con condizioni; dazi UE e preferenze: debole, regge con condizioni (piccolo per cliente); corrieri, telecomunicazioni, turni infermieri, assicurazioni: deboli | vedi scheda |
| P3 | Fenvix: novità | regge con condizioni, più debole | Google Agent Compute Engine fa la stessa nicchia dentro Google (anteprima annunciata nei prossimi mesi); Blaxel pausa dopo circa 5 s e riprende in 25 ms; AWS AgentCore; kubelet 1.37 riscrive memory.high; ScaleOps senza novità |

## Giro 12 (14/12 notte)

Schede in `temi/Q1-*.md` ... `temi/Q3-*.md`. Revisione: nel giro del memo aggiornato.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| Q1 | recupero somme pagate in più ai fornitori dalle fatture SdI | regge con condizioni, debole come servizio a percentuale | corregge P2: lo 0,05% del Texas è il tasso di errore, il recuperato è lo 0,00038%; fatture nell'area AdE solo fino al 31/12 del secondo anno; delega solo a commercialisti e CAF; a noi 0,005-6 k€ per cliente mediano in 2 anni |
| Q2 | perdite F-gas nei supermercati italiani | regge con condizioni | taglio quote 2027 verificato sul testo; Matelex già in Italia con Climalife; software "indiretto" accettato negli USA, in Italia non confermato; a noi 52-737 € a negozio dal basso, 589-2.227 € dall'alto (non coincidono) |
| Q3 | memoria a livelli KVM: cosa vendere e a che prezzo | regge con condizioni | strumento "cosa succede se" per KVM non esiste (pilot naturale); nessun software per hosting a percentuale, precedente SPLA; proposta: pilot 10 host × 3 mesi a 431-5.825 €, poi 25% del valore verificato (GB liberati × listino pubblico − dischi), 172-2.330 € per host l'anno |

## Giro 13 (14/12 notte)

Schede in `temi/R1-*.md` ... `temi/R3-*.md`. Revisione: nel giro del memo aggiornato.
| # | Candidato | Verdetto del ricercatore | Perché (in breve; prove nella scheda) |
|---|---|---|---|
| R1 | CRA kernel: cosa vendere e a che prezzo | regge con condizioni | date e obblighi verificati sul testo del Reg. 2024/2847; alternative: Timesys 23 k€ per scheda l'anno (2020), CIP 9,2 k€ senza patch NXP, freelance 90 €/h; PHYTEC, embeddedTS e Toradex uniscono già le stable; pilot 3,6-10,8 k€, poi 30% del valore con tetto: 3,6-13,5 k€ per ramo l'anno, interessante solo con più clienti sullo stesso ramo |
| R2 | memoria a livelli KVM: primi clienti | regge con condizioni | 16 provider con segnali pubblici; più probabili netcup, ZAP-Hosting, HostSlim, First2Host, Prepaid-Host (RAM già non garantita); contrari Seeweb, Aruba, Servereasy, Space-Node; canale: elenco NOC Virtualizor (87 provider UE27), WHMCS Marketplace, vetrina Proxmox; 35.700-134.000 host KVM nei provider medi UE27 |
| R3 | candidati sfuggiti, quarta passata | più GPU negli stessi kW (Hopper, A100, AMD): regge con condizioni; kW interrompibili dei colocation: regge con condizioni, più incerto; CPU, SSD/NAND, dischi, acqua, tecnici, IPv4: deboli | Nvidia DPS solo Blackwell e in anteprima; Hammerhead stesso modello di prezzo; a noi 26-306 k$ per MW l'anno (ipotesi) |

## Giri 15-16 (14/12 pomeriggio): prodotti americani da milioni con un angolo italiano

Istruzioni: `istruzioni-giro15.md`, `istruzioni-giro16.md`. Schede `temi/UE1-*`, `UE2-*`, `UE3-*` (38 coppie, filtro vecchio)
e `temi/UE4-*` ... `UE7-*` (filtro nuovo di Mirco, 14:16). Memo con verdetto e rivalutazione di tutte le coppie:
`docs/memos/prodotti-usa-angolo-italia-14-12.md` (plan-ceo-review + 6 giri di revisore esterno, ultimo pulito).
| # | Candidato | Verdetto | Perché (in breve) |
|---|---|---|---|
| UE4 | Vanta → NIS2 italiano con prove automatiche sulle misure ACN | passa debole (1° in classifica) | mercato e manutenzione forti (5-6 cambi ACN in 18 mesi); rischio Formalize |
| UE7 | MainStreet/Gusto → esoneri INPS non usati, per consulenti del lavoro | passa debole (2°) | 19 atti in 30 mesi; "frazione limitata" degli aventi diritto; TeamSystem solo per i suoi; prezzo a % naturale |
| UE6 | Abridge/Redox → referti delle strutture private nel FSE 2.0 | passa debole (3°) | 33 versioni del Gateway; 43 connettori di 38 fornitori già dentro; in gran parte una tantum |
| UE5 | EvenUp → danni alla persona | passa debole (4°) | 7,0 mld €/anno pagati; angolo probabile non provato; manutenzione debole |


## Giro Z (14/12/2026): prodotti da copiare negli strumenti per agenti AI

- Primo passaggio (vecchio filtro "si copia in settimane → scarta"): schede `temi/Z1-*` ... `Z4-*`, memo
  `docs/memos/strumenti-agenti-copia-14-12.md` (superato).
- Secondo passaggio (nuovo filtro di Mirko: ricavi, anni per il prodotto vero, manutenzione come difesa, angolo con chi
  c'è dentro): schede `temi/Z6-*` ... `Z9-*`, memo `docs/memos/strumenti-agenti-nuovo-filtro-14-12.md`. Coppie: (1)
  osservabilità degli agenti (Arize, Langfuse) gestita nei server propri di clienti regolati europei; (2) review del
  codice con AI in reti chiuse con Azure DevOps Server sotto i 500 sviluppatori; (3) gateway dei modelli con la prova
  di uscita DORA. Revisore esterno: 5 giri, l'ultimo non pulito (Elestio gestisce già Langfuse anche on-premise).
