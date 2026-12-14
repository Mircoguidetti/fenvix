## Gruppo 17-calc1

Sintesi. Il gruppo è una parte della cartella `docs/ricerca-idee/calcoli/`: i programmi di calcolo della ricerca idee, quasi tutti aggiunti il 13/12/2026 (giri da C a O3) e alcuni il 14/12/2026 (AN, BU, CL sui runner CI e J_namenode/J_spark sull'idea Java). Ogni calcolo segue la regola di CLAUDE.md: un programma Python salvato con i dati, rifatto in un secondo modo indipendente (quasi sempre awk), con l'uscita salvata (.out e _awk.out). Molti programmi iniziano con la riga "Cosa vendiamo e a chi".
Temi coperti: energia GPU (C); RAM delle sandbox di agenti e del RL agentico (G2, I1, J5, K4); lotti Y Combinator 2025-2026 (H1); agenti vocali (H3, I3); modello piccolo addestrato al posto di un modello di punta (I2, K1); bolletta Datadog (I4); CVE del kernel e backport per il CRA (I5, K5, M4, O3); memoria a livelli DRAM+NVMe per provider KVM (J1, K2, M1, M2, M3, O1, O2); freddo industriale (J2); rimborsi dazi USA (J3); Energy Release PMI (J4); CBAM (M5, N1); batterie (N2); CONAI e F-gas (N3); ore di patch (L1); runner CI su GPU/Hetzner (AN, BU, CL); idea Java (J_namenode_valore, J_spark_gestito).
Fatti principali:
- Idea Java (attiva): sul cluster Hadoop più grande pubblicato (LinkedIn) la RAM liberabile delle NameNode vale per noi (quota 30%) 4.381-6.491 $/anno nel modo 1 e 1.865-4.352 $/anno nel modo 2; massimo 12.981 $/anno con quota fredda raddoppiata. La quota fredda 21,3% è MISURATA in laboratorio (lab/exp2b, caso Yahoo). Databricks ha il 49-77% delle organizzazioni Spark (dove cambiare la JVM è più difficile). Correzioni del 14/12 dopo i giri 1 e 4 del revisore esterno (dai commit).
- RAM nel RL agentico: la RAM delle sandbox è circa 2-4% del costo GPU (Sandman 3,3-3,7%); il recupero conviene solo se rallenta la corsa meno di circa 2,4-3,4%; un semplice ridimensionamento gratis cattura quasi tutto.
- Memoria a livelli per hosting: 0,2-3,8 k€/anno di quota per host; MEXT (AMD) non accetta ospiti sotto 64 GB, quindi non serve alle VPS piccole; provider medi UE27 stimati 241-722 (modo A) e 250-379 (modo B); finestra prima che sia gratis su Proxmox 5-21 mesi (scenari).
- CVE kernel: misurate 11.097 CVE in 12 mesi (dic 2025-nov 2026), quasi il doppio dei 4.600-5.840/anno usati nelle stime I5 e K5 (non aggiornate in questo gruppo).
- Controlli incrociati: py e awk coincidono quasi ovunque. Eccezioni: I1 per i clienti piccoli (arrotondamento dei nodi), J_namenode (596 GB contro 421 GiB, modi diversi), K1 (manca il programma awk, c'è solo la sua uscita), O3 (differenza 1% spiegata nel .meta).
- Nessuna decisione "chiudi/tieni" scritta in questi file: sono calcoli; le decisioni stanno nei memo collegati.

### `docs/ricerca-idee/calcoli/AN_calcoli.awk` (20 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (awk) dei calcoli del memo "angolo servito male" (GPU per CI): conti all'ora e per GB di memoria GPU invece che al minuto per fetta. Rifà §1-§7 di AN_calcoli.py.
- Decisioni con data: nessuna decisione; primo commit 2026-12-14.
- Numeri: cambio 1,0754 $/€ (RIPORTATO, BCE); GEX63 999 €/mese + 999 € attivazione (DICHIARATO, Hetzner); GPU intera 1,5330 $/ora al 100% (STIMATO, etichetta mia); GEX45 214 €/mese + 209 €, 24 GB, 770 TOPS (DICHIARATO); $/ora per GB GEX45 0,01367 contro fetta GEX63 0,01597, rapporto 1,17 (STIMATO, etichetta mia).
- Domande aperte: nessuna scritta.
- Collegamenti: AN_calcoli.py, AN_calcoli_awk.out.

### `docs/ricerca-idee/calcoli/AN_calcoli.out` (17 righe) — LETTO TUTTO
- Cosa contiene: uscita di AN_calcoli.py. Costo di una GPU Hetzner GEX63 (RTX PRO 6000 96 GB) tagliata in 4 fette MIG da 24 GB, e uso minimo per andare in pari vendendo minuti di GPU per CI ai prezzi dei concorrenti.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO, etichetta mia, su prezzi DICHIARATI): GEX63 1119,09 $/mese; fetta 24 GB 0,00639 $/min al 100%; pareggio contro GitHub T4 (0,052 $/min) 12,3%; StarSling RTX 5090 21,1%; StarSling PRO 6000 9,9%; machine.dev A10G 48,2%; machine.dev L4 80,3%; RunsOn T4 spot 172,6% (impossibile); vLLM 13 M min/mese = 676.000 $/mese a prezzo GitHub, 46.800 a prezzo machine.dev; Pydantic costo CI x4,56, minuti x1,31; Blacksmith 5.000 $/anno per azienda (stima, date diverse); fetta GEX63 costa 17% più di GEX45 intera; GEX63 intera a prezzo machine.dev RTX 6000: pareggio 158,3% (impossibile); GEX45 a prezzo A10G 41,3%, L4 68,8%.
- Domande aperte: contro i prezzi spot (machine.dev, RunsOn) il pareggio è alto o impossibile.
- Collegamenti: fonti AN001, AN002, AN004, AN015, AN017, AN018, AN021, AN028, AN029, AN067, AN069.

### `docs/ricerca-idee/calcoli/AN_calcoli.py` (45 righe) — LETTO TUTTO
- Cosa contiene: programma dei calcoli del memo angolo-servito-male-14-12. "Cosa si conta: costi e prezzi per minuto di GPU per CI; niente stime di mercato". §6 aggiunto dopo il "giro 3 del revisore" (GEX45 contro fetta GEX63).
- Decisioni con data: 14/12/2026 il revisore chiede il confronto GEX45 (giro 3), aggiunto §6-§7.
- Numeri: prezzi concorrenti GitHub T4 0,052 $/min, StarSling 0,03022 e 0,06422, machine.dev 0,01324/0,00795/0,01614, RunsOn 0,0037 (DICHIARATO); vLLM 13 M minuti giugno 2026 (RIPORTATO); Pydantic 18.200/3.990 $ e 1.617.654/1.230.264 minuti (RIPORTATO); Blacksmith 50 M$ ARR (stima Sacra luglio 2026, RIPORTATO) e 10.000 aziende (DICHIARATO); GEX63 3511 TOPS (DICHIARATO).
- Domande aperte: §3 "non tutti i minuti sono GPU".
- Collegamenti: AN_calcoli.awk; memo angolo-servito-male-14-12.

### `docs/ricerca-idee/calcoli/AN_calcoli_awk.out` (14 righe) — LETTO TUTTO
- Cosa contiene: uscita di AN_calcoli.awk; coincide con AN_calcoli.out su tutti i pareggi (12,3/21,1/9,9/48,2/80,3/172,6/39,8%, 158,3%, 41,3%, 68,8%).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: come sopra (STIMATO, etichetta mia); $/ora per TOPS GEX45 0,0004261 contro GEX63 0,0004366.
- Domande aperte: nessuna.
- Collegamenti: AN_calcoli.awk.

### `docs/ricerca-idee/calcoli/BU_calcoli.awk` (15 righe) — LETTO TUTTO
- Cosa contiene: secondo modo dei calcoli "angolo Blacksmith/Ubicloud": quote per punto di adozione, costo per core-minuto, pareggio in minuti-vCPU.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: come BU_calcoli.out (STIMATO, etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: BU_calcoli.py.

### `docs/ricerca-idee/calcoli/BU_calcoli.out` (15 righe) — LETTO TUTTO
- Cosa contiene: uscita di BU_calcoli.py: quanto varrebbe un "Blacksmith" per Azure DevOps, Bitbucket, Jenkins per proporzione; prezzo per minuto dei parallel job Microsoft; pareggio di una Hetzner AX102.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: valore per proporzione [stima, il file dice "NON verificata"] Azure DevOps 16,0/15,4 M$, Bitbucket 6,4/5,5 M$, Jenkins 29,8/48,6 M$ (STIMATO); Microsoft parallel job 40 $/mese (DICHIARATO) = 0,00379 $/min (8h x 22 gg) o 0,00093 $/min (24h x 30 gg); Blacksmith 0,004 $/min 2 vCPU (DICHIARATO); soglia 6.250 min/mese per slot; caso BU006 760 $/mese = 9.120 $/anno; AX102 286,1 $/mese, ricavo pieno 2.765 $/mese, pareggio 10,3% (STIMATO). "Non contati: cache, banda, persone, macchine di riserva, licenze Windows".
- Domande aperte: Microsoft a minuti illimitati costa meno di Blacksmith se lo slot è pieno.
- Collegamenti: BU003, BU004, BU005, BU006, W4001, W4003, W4012, W4042, W4053; W4_calcoli.

### `docs/ricerca-idee/calcoli/BU_calcoli.py` (33 righe) — LETTO TUTTO
- Cosa contiene: programma del memo "angolo Blacksmith/Ubicloud" (14/12/2026). Quote di adozione CI: organizzazioni (CI/CD Tools Adoption Survey 2026, n=827) GitHub Actions 47%, Azure DevOps 15%, Bitbucket 6%, Jenkins 28%; sviluppatori (DevEco 2026) 38,1/11,7/4,2/37,0%.
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: quote adozione (RIPORTATO); ARR Blacksmith 50 M$ (RIPORTATO, stima Sacra); "more than 10,000 companies" (DICHIARATO); AX102 259 €/mese + 129 € (DICHIARATO); cambio 1,0820 (RIPORTATO); self-hosted parallel job 15 $/mese, primo gratis (DICHIARATO).
- Domande aperte: stima per proporzione dichiarata "NON verificata".
- Collegamenti: BU_calcoli.awk, W4_calcoli.

### `docs/ricerca-idee/calcoli/BU_calcoli_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, coincide con BU_calcoli.out (16,0/15,4; 6,4/5,5; 29,8/48,6 M$; 6.250 min; 9.120 $/anno; 286,1 $; 10,3%). Aggiunge 0,00189 e 0,00046 $/core-min Microsoft contro 0,002 $/vCPU-min Blacksmith.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: come sopra (STIMATO, etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: BU_calcoli.awk.

### `docs/ricerca-idee/calcoli/C-calcoli.py` (37 righe) — LETTO TUTTO
- Cosa contiene: calcoli del tema C (energia): bolletta annua di una GPU H100 in Italia e risparmio con power capping; controllo da Spheron; ricavo UVAM di 4energia; risparmio per kWh di Lineage. Non c'è file .out salvato.
- Decisioni con data: nessuna; primo commit 2026-12-13.
- Numeri: H100 700 W, overhead 1,8, PUE 1,4 (RIPORTATO, C035); prezzo imprese IT 0,2625 €/kWh 2025 (RIPORTATO, C025); risparmio 10-15% con cap a 200 W (RIPORTATO, C010/C045); Spheron 152 $/mese a 0,12 $/kWh (RIPORTATO); UVAM 28.000 €/MW/anno, esempio 3 MW = 84.000 € lordi, "dato 2019-2020, non aggiornato" (RIPORTATO); Lineage 4 M$ su 33 M kWh = 0,121 $/kWh "dato del venditore" (DICHIARATO). Risultato calcolato (non salvato): kWh/anno ≈ 15.452, bolletta ≈ 4.056 €/GPU/anno, risparmio ≈ 406-608 €/GPU/anno (STIMATO, calcolo mio a mano dalle formule).
- Domande aperte: dato UVAM vecchio.
- Collegamenti: fonti C010, C014, C025, C035, C040, C045.

### `docs/ricerca-idee/calcoli/CL_calcoli.awk` (13 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (per vCPU-ora) del margine di un runner CI su Hetzner AX102.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: costo 0,012163 $/vCPU-ora; pareggi 6,8/10,1/20,3% e a ore 7,8/11,7/23,4%; 78 macchine = 21.859 $/mese (STIMATO, etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: CL_calcoli.py.

### `docs/ricerca-idee/calcoli/CL_calcoli.out` (26 righe) — LETTO TUTTO
- Cosa contiene: uscita di CL_calcoli.py (memo copia-blacksmith-distribuzione-14-12): margine lordo solo-macchina di un runner CI su AX102 ai prezzi di GitHub, Blacksmith, Ubicloud.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO, etichetta mia): AX102 280,2 $/mese; a prezzo GitHub 0,006 $/min pareggio 6,8% d'uso; Blacksmith 0,004 pareggio 10,1% (margine -1,4% a uso 10%, 71% a 35%); Ubicloud 0,002 pareggio 20,3% (margine -102,7% a 10%); a ore 7,8/11,7/23,4%; ricavo per cliente Blacksmith 10.000 o 5.000 $/anno; Blacksmith = 2x Ubicloud, GitHub = 3x; cliente 2.500 vCPU = 78 macchine, 21.859 $/mese.
- Domande aperte: nessuna scritta.
- Collegamenti: CL003, CL014, W4017, W4022, W4053, AN025.

### `docs/ricerca-idee/calcoli/CL_calcoli.py` (34 righe) — LETTO TUTTO
- Cosa contiene: programma del memo copia-blacksmith-distribuzione-14-12.md. 16 slot da 2 vCPU/8 GB per AX102.
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: AX102 259 €/mese, 0,415 €/ora, 129 € setup (DICHIARATO, CL014 "letta oggi"); GitHub 0,006, Blacksmith 0,004, Ubicloud premium 0,002 $/min (DICHIARATO); Blacksmith 50 M$ ARR ago-26, clienti 700/5000/10000 (RIPORTATO/DICHIARATO).
- Domande aperte: nessuna.
- Collegamenti: CL_calcoli.awk.

### `docs/ricerca-idee/calcoli/CL_calcoli_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide con CL_calcoli.out (6,8/10,1/20,3%; 7,8/11,7/23,4%; 10.000/5.000 $; 78 macchine 21.859 $).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: come sopra (STIMATO, etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: CL_calcoli.awk.

### `docs/ricerca-idee/calcoli/G2_quota_ram.awk` (19 righe) — LETTO TUTTO
- Cosa contiene: secondo modo di G2_quota_ram.py: quota RAM nel costo di una sandbox, nodo 8 vCPU/32 GiB, forchetta RAM ferma.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: forchetta RAM ferma 500*0,40*0,25*0,60 = 30 M$ a 520*0,70*0,60*0,90 ≈ 197 M$/anno (STIMATO). Nessun .out salvato per G2.
- Domande aperte: nessuna.
- Collegamenti: G2_quota_ram.py.

### `docs/ricerca-idee/calcoli/G2_quota_ram.py` (54 righe) — LETTO TUTTO
- Cosa contiene: quanta parte del costo di una sandbox di agente è RAM, con prezzi di listino (Fargate, Daytona, GitHub sandbox, AgentCore), con CPU sempre pagata o pagata a uso (u=100/10/2%); quante sandbox 2 vCPU/4 GiB in un nodo 8/32 con CPU sovrascritta 1x/2x/5x ("memory is never overcommitted", Nitro); forchetta della RAM ferma pagata da Modal/E2B/Daytona.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: Fargate 0,000011244 $/vCPU-s e 0,000001235 $/GB-s; Daytona 0,0504/0,0162 $/h; GitHub 0,000024/0,000003 $/s; AgentCore 0,1276/0,0169 $/h (DICHIARATO); ricavi Modal sandbox 300 + E2B 100-120 + Daytona 100 M$ (RIPORTATO); margine 30-60% (RIPORTATO, stima di terzi); quota RAM ferma 60-90% (Ambar, CPU <5%, RIPORTATO); idle 0,9-4,6% (RIPORTATO); forchetta 30-197 M$/anno "deduzione" (STIMATO). Con CPU 5x il limite diventa la RAM (8 sandbox).
- Domande aperte: la forchetta è una deduzione con ipotesi dichiarate.
- Collegamenti: G2005, G2022, G2030, G2033, G2042, G2054, G2055.

### `docs/ricerca-idee/calcoli/H1_calcoli.out` (11 righe) — LETTO TUTTO
- Cosa contiene: 10 piccoli rapporti calcolati in due modi, tutti "OK".
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO su dati RIPORTATI/DICHIARATI): spesa AI reale/piano 2,474; quota codice sulle app AI 44%; codice+chatbot 76%; prezzo chiuso/aperto 5,385x; prezzo per token aperto 0,18 del resto; Graphide risparmio CI 85% (DICHIARATO dal venditore); Blacksmith 66,5% (DICHIARATO); Graphide/GitHub per vCPU-min 1/6; top1%/mediana spesa AI per dipendente 600x; E2B/Agent37 25,5x; Quotient netto per il cliente 42,3%.
- Domande aperte: nessuna.
- Collegamenti: H1_calcoli.py.

### `docs/ricerca-idee/calcoli/H1_calcoli.py` (29 righe) — LETTO TUTTO
- Cosa contiene: programma dei 10 rapporti, ognuno in due modi (Fraction o formula diversa).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: H011 spesa 4,7x contro piano 1,9x; 34,0 e 25,0 su 77,3 mld (app AI); 0,70 e 0,13 $/M token; open source 19% token e 4% spesa (RIPORTATO); Graphide 10.000 -> 1.500 $ (DICHIARATO); Blacksmith 2x e -33% (DICHIARATO); GitHub 0,0030 e Graphide 0,0005 $/vCPU-min; Ramp top1% 9.656,30 $ contro mediana 16,10 $ per dipendente/mese (RIPORTATO); Agent37 0,37 contro E2B 9,44 $/mese (DICHIARATO); Quotient -47% e prezzo 10% del risparmio (DICHIARATO).
- Domande aperte: nessuna.
- Collegamenti: fonti H003, H011, H041, H046, H048, H049, H056.

### `docs/ricerca-idee/calcoli/H1_yc_elenco.py` (11 righe) — LETTO TUTTO
- Cosa contiene: script che elenca le aziende YC 2026 (fonti H038-H041) il cui testo corrisponde a una regex passata come argomento. Ha prodotto H1_yc_energia.out e H1_yc_infra_costi.out (la regex usata non è salvata).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: nessuno.
- Domande aperte: regex usate non registrate.
- Collegamenti: fonti/H038-H041.

### `docs/ricerca-idee/calcoli/H1_yc_energia.out` (55 righe) — LETTO TUTTO
- Cosa contiene: elenco di 55 aziende YC 2026 (lotti W26, X26, S26, F26) legate a energia/data center/industria (es. Voxel Energy, Condor Energy, Madrone, Atomarine, Liquid Energy, Viraj Aero, Ryhla, Aikido Technologies, Nines, Proprio Robotics, Pacific, Marengo).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: dimensione team 0-15 persone (RIPORTATO, directory YC).
- Domande aperte: nessuna.
- Collegamenti: H1_yc_elenco.py, H038-H041.

### `docs/ricerca-idee/calcoli/H1_yc_infra_costi.out` (46 righe) — LETTO TUTTO
- Cosa contiene: 46 aziende YC 2026 su costi AI/infra/agenti: Quotient Labs ("Claude Code al 47% in meno"), Carrot Labs (ottimizzazione costi AI), Cumulus Labs, Replicas, Limrun, Ardent, Orchestra ("taglia i costi LLM 100x"), Codag, Agent 37 ("cloud computer più economici per agenti"), Graphide ("runner di test 10x più veloci di GitHub"), Superserve, Tilion, herdr, FlashDrive, ecc.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 47% (DICHIARATO, Quotient); team 0-20 (RIPORTATO).
- Domande aperte: nessuna.
- Collegamenti: H1_yc_elenco.py.

### `docs/ricerca-idee/calcoli/H1_yc_lotti.out` (91 righe) — LETTO TUTTO
- Cosa contiene: composizione dei lotti YC 2025 e 2026: aziende per lotto, temi per parole chiave (metodo 2), etichette YC (metodo 1).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (MISURATO, etichetta mia: conteggio nostro su dati RIPORTATI yc-oss): aziende per lotto W25 165, X25 143, S25 168, F25 146, W26 197, X26 192, S26 226, F26 239; 2025=622, 2026=854. Agenti AI 35-49% dei lotti; infra per agenti 1-4%; costo AI/token 0-2%; FinOps cloud 0 in tutti i lotti; data center/energia sale a 9% in S26/F26; robotica 10-13% nel 2026. Etichette: AI 45,9% (2026) contro 55,6% (2025); Robotics 8,0% contro 4,3%; Energy 2,8% contro 0,6%; Defense 2,8% contro 1,0%; Developer Tools 8,4% contro 12,4%.
- Domande aperte: nessuna.
- Collegamenti: H1_yc_lotti.py, H038-H045.

### `docs/ricerca-idee/calcoli/H1_yc_lotti.py` (86 righe) — LETTO TUTTO
- Cosa contiene: programma che conta le aziende per lotto e per tema con due metodi indipendenti (etichette YC; regex su one_liner + long_description). Elenca le regex dei 16 temi.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: nessuno in ingresso.
- Domande aperte: nessuna.
- Collegamenti: fonti H038-H045 (dati yc-oss).

### `docs/ricerca-idee/calcoli/H3_valore_contenimento.awk` (1 righe) — LETTO TUTTO
- Cosa contiene: secondo modo, in una riga, del risparmio per minuto spostato da operatore umano ad agente vocale.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: umano 0,3588 $/min, netto 0,2538 $/min, risparmio 25.383 $/mese, quota 20% 5.077 $/mese (STIMATO, calcolo mio dalle formule: nessun .out salvato).
- Domande aperte: nessuna.
- Collegamenti: H3_valore_contenimento.py.

### `docs/ricerca-idee/calcoli/H3_valore_contenimento.py` (12 righe) — LETTO TUTTO
- Cosa contiene: risparmio lordo per minuto di chiamata spostato da operatore a agente vocale AI; esempio "illustrativo (NON un cliente reale)" di 100.000 minuti/mese, quota 20%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: salario mediano operatore USA 21,53 $/ora "solo salario, senza benefit" (RIPORTATO, BLS via H3037); Retell 0,105 $/min (DICHIARATO, H3006).
- Domande aperte: costo reale umano più alto (benefit, supervisione, tempi morti) non contato.
- Collegamenti: H3006, H3037.

### `docs/ricerca-idee/calcoli/I1_valore_dedup.awk` (31 righe) — LETTO TUTTO
- Cosa contiene: secondo modo per I1: conta i nodi da 32 GiB (90% usabile) ora per ora, arrotondati in su, prima e dopo la dedup.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come I1_valore_dedup_awk.out.
- Domande aperte: nessuna.
- Collegamenti: I1_valore_dedup.py.

### `docs/ricerca-idee/calcoli/I1_valore_dedup.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita di I1_valore_dedup.py: risparmio annuo dalla dedup di RAM tra sandbox di agenti, per 4 clienti tipo, 2 prezzi, f=10/25/40%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): prezzo Fargate RAM 0,004446 $/GiB-h; piattaforma media 2.000 x 0,5 GiB: spesa RAM 38.947 $/anno, nostra quota 779-3.116 $/anno; Sandman 0,15 GiB usati: 584-2.337 $; Sandman 8 GiB richiesti: 31.158-124.630 $; scala DSec 380.000 x 0,66 GB: 195.358-781.432 $. A prezzo Daytona (0,0162): piattaforma media 2.838-11.353 $; DSec 711.831-2.847.322 $.
- Domande aperte: f sono scenari, non misure.
- Collegamenti: G2055, G2022.

### `docs/ricerca-idee/calcoli/I1_valore_dedup.py` (51 righe) — LETTO TUTTO
- Cosa contiene: "Cosa vendiamo e a chi": programma sul nodo che fa condividere le pagine di memoria identiche tra sandbox dello stesso cliente, a piattaforme di sandbox / app builder / laboratori RL. Formula N x m x f x p x 8760, nostra parte 20%.
- Decisioni con data: nessuna; 2026-12-13. Prezzo: 20% del risparmio (ipotesi).
- Numeri: DSec 250 TB DRAM, 380K sandbox (RIPORTATO, G4012); Sandman picco 11.858, richiesta 8 GiB, uso medio 1,9% su 198 pod (RIPORTATO, I1032); Ambar container mediano 396-635 MB (RIPORTATO); DSec -40,2% di picco solo con configurazione gratis (RIPORTATO); f 10/25/40% "SCENARI [deduzione]" (STIMATO).
- Domande aperte: AgentZip misura di più ma su 16 fratelli e senza densità; quanto resta per un prodotto pagato dopo i rimedi gratis.
- Collegamenti: G4001, G4003, G4012, I1032, G2022, G2055.

### `docs/ricerca-idee/calcoli/I1_valore_dedup_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk (nodi interi). Per i clienti grandi coincide con il .py entro lo 0,1%; per i clienti piccoli è diversa per l'arrotondamento dei nodi (piattaforma media f=10%: 3.365 contro 3.895 $; Sandman usati f=25%: 7.852 contro 7.303 $).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (STIMATO).
- Domande aperte: differenza fra i due modi per i clienti piccoli non commentata nel file.
- Collegamenti: I1_valore_dedup.awk.

### `docs/ricerca-idee/calcoli/I2_risparmio.out` (33 righe) — LETTO TUTTO
- Cosa contiene: uscita di I2_risparmio.py: costo mensile di un compito ripetitivo su Opus 5.5, Haiku 5.5 o modello piccolo addestrato su 2 H100, in due metodi; risparmio e quota 20%; pareggio.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): a 1 M richieste/giorno Opus 5.5 120.000 $/mese, Haiku 3.150, modello fine-tuned 6.570 (2 GPU); metodo 2 Opus 149.784 (rapporto 1,25); risparmio contro Opus a 10.000 rich/giorno -5.370 (in perdita), a 1 M 113.430 (nostra quota 22.686 $/mese); contro Haiku negativo fino a 10 M rich/giorno (24.930, quota 4.986). Pareggio contro Opus 54.750 rich/giorno; contro Haiku 2.085.714 rich/giorno. Addestramento 81 M token = 28 $.
- Domande aperte: la base giusta è Haiku se Haiku passa la soglia di qualità.
- Collegamenti: I2_risparmio.py.

### `docs/ricerca-idee/calcoli/I2_risparmio.py` (127 righe) — LETTO TUTTO
- Cosa contiene: "Cosa vendiamo": modello aperto piccolo addestrato sul compito del cliente, servito su GPU del cliente, pagato a percentuale del risparmio. Conta solo la bolletta del modello. Metodo 1 token+GPU, metodo 2 costi Distil riscalati. Ipotesi: almeno 2 GPU, usate al 50% della capacità.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: Opus 5.5 4/20 $/M, cache 0,20; Haiku 5.5 0,10/0,50, cache 0,01 (DICHIARATO, E047/I2018); H100 4,50 $/h Distil, 3,45 Together riservata, 5,49 on-demand; L40S 2,76; LoRA 0,34 $/M (DICHIARATO); 222 richieste/s Qwen3-4B su H100 (DICHIARATO, misura del venditore); Distil $/1M richieste Opus 4.6 6.241, Haiku 4.5 1.331, fine-tuned 3 (DICHIARATO); carico LeanLM 1.200 token in, 150 out (RIPORTATO, E018).
- Domande aperte: qualità, latenza, lavoro ingegneri non contati.
- Collegamenti: E018, E047, I2004, I2018, I2023, I2027.

### `docs/ricerca-idee/calcoli/I3_valore_trasferimento.awk` (19 righe) — LETTO TUTTO
- Cosa contiene: secondo metodo per I3: ricostruisce i totali per 1.000 chiamate pubblicati da Retell (40% e 20% trasferiti) e ricava il valore di un trasferimento evitato.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 2.476 $ contro 2.478 di Retell, 1.433 contro 1.434 (STIMATO vs DICHIARATO); 5,22 $ per trasferimento, 4,83 con 3 min AI in più.
- Domande aperte: nessuna.
- Collegamenti: I3025.

### `docs/ricerca-idee/calcoli/I3_valore_trasferimento.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita di I3_valore_trasferimento.py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): costo per minuto pagato USA 0,5126 $; lavoro per chiamata 5,13 $; risparmio netto per trasferimento evitato 4,83 $ (USA), 2,58 € (Italia); cliente medio Retell 25.000 chiamate/mese: -5 punti = 1.250 evitati, 6.033 $/mese, quota 20% 1.207 $/mese; cliente grande tipo Asbury 86.111 chiamate/mese: quota 1.662-8.312 $/mese; servono 518 trasferimenti evitati/mese perché il 20% valga un abbonamento da 500 $.
- Domande aperte: nessuna.
- Collegamenti: I3_valore_trasferimento.py.

### `docs/ricerca-idee/calcoli/I3_valore_trasferimento.py` (40 righe) — LETTO TUTTO
- Cosa contiene: "Cosa vendiamo": a chi ha già un agente vocale, una quota del risparmio sulle chiamate che non passano più all'operatore. Metodo dal basso.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: salario 21,53 $/h, salario 70% del costo, occupazione 60% (ipotesi di Retell), 6 min di gestione, 0,13 $/min AI, 0,015 telefonia (DICHIARATO, I3025); Italia 0,4908 €/min livello 3 dic. 2026 (RIPORTATO, I3045); Retell 4.000+ clienti, 100M+ chiamate/mese (DICHIARATO); Asbury 3,1 M min/anno (RIPORTATO); Cekura e Coval 500 $/mese (DICHIARATO). Ipotesi: 3 minuti AI in più, -5 punti, quota 20%.
- Domande aperte: media Retell, non mediana.
- Collegamenti: H3033, H3037, I3025, I3033, I3034, I3045.

### `docs/ricerca-idee/calcoli/I3_valore_trasferimento_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; conferma 4,83 $ e 6.033 $/mese (quota 1.207) del .py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: I3_valore_trasferimento.awk.

### `docs/ricerca-idee/calcoli/I4_bolletta.awk` (13 righe) — LETTO TUTTO
- Cosa contiene: secondo modo per I4 (taglio bolletta Datadog), formule riscritte a mano.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: taglio per voce 0,2839; mediana quota 25% 10.936 $; tetto 53,15 M$; Hashnode 0,6053.
- Domande aperte: nessuna.
- Collegamenti: I4_bolletta.py.

### `docs/ricerca-idee/calcoli/I4_bolletta.out` (24 righe) — LETTO TUTTO
- Cosa contiene: uscita di I4_bolletta.py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): taglio dai casi min 10%, mediana 40%, max 61%; per voce 28,4%; bolletta mediana Vendr 154.090 $/anno -> risparmio 43.744 $, nostro 25% 10.936 $/anno (fra 3.852 e 15.409 a seconda del taglio); 500k: nostro 12.500-50.000; primo anno sotto impegno nostro 5.468 $; tetto teorico 53,1 M$/anno (tutti i 4.860 clienti >=100k); circa 4.257 clienti fra 100k e 1M.
- Domande aperte: effetto dell'impegno minimo (la bolletta non scende fino al rinnovo).
- Collegamenti: I4_bolletta.py.

### `docs/ricerca-idee/calcoli/I4_bolletta.py` (76 righe) — LETTO TUTTO
- Cosa contiene: I4 (13/12/2026) "Cosa vendiamo": taglio della bolletta Datadog con sole leve via API, ad aziende che spendono >=100.000 $/anno, pagato con quota del calo. Metodo 1 su 5 casi reali, metodo 2 per voce di bolletta.
- Decisioni con data: 13/12/2026; quota 25% presa da Redress (chi negozia contratti Datadog).
- Numeri: Vendr mediana 154.090 $ su 1.156 acquisti, 21.775-722.517 $ (RIPORTATO, I4009); 4.860 clienti >=100k al 30/09/2026 (DICHIARATO, I4010); 603 >=1M al 31/12/2025 (RIPORTATO); premio on-demand +50% (DICHIARATO); casi Ksolves 45%, Appunite 40%, Hashnode 38k->15k, CBTW 10% o 40% (DICHIARATO dai venditori); composizione bolletta log 35-40% (RIPORTATO) e resto IPOTESI.
- Domande aperte: CBTW 360k trimestrale o annuale non chiarito; Hashnode letto solo in anteprima.
- Collegamenti: D026, I4005, I4006, I4009, I4010, I4022, I4029, I4031, I4037, I4038, I4039, I4042, I4046.

### `docs/ricerca-idee/calcoli/I4_bolletta_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide con il .py (28,39%, 10.936 $, 35.486 $, 53,15 M$, mediana casi 40%).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: I4_bolletta.awk.

### `docs/ricerca-idee/calcoli/I5_valore_triage.out` (40 righe) — LETTO TUTTO
- Cosa contiene: uscita di I5_valore_triage.py: valore del triage CVE del kernel per una linea di prodotto Linux embedded (modo 1 dal basso, modo 2 dall'alto).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): 13.834-525.600 €/anno per linea, mediana dei casi 87.600 €/anno; costo LLM 184-699 $/anno per linea; modo 2: 13.500-46.000 € di spesa dichiarata; "stesso ordine di grandezza"; aziende: 13.208 (stretta) o 144.718 (larga) "tetto grezzo".
- Domande aperte: ore per CVE non misurate sul kernel embedded.
- Collegamenti: I5_valore_triage.py.

### `docs/ricerca-idee/calcoli/I5_valore_triage.py` (75 righe) — LETTO TUTTO
- Cosa contiene: I5 (giro 4) "Cosa vendiamo": valutazione scritta (VEX + motivazione) delle CVE del kernel che restano dopo i filtri, per produttori europei di dispositivi Linux embedded soggetti al CRA.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 2.308 CVE kernel nel 1° semestre 2026 (RIPORTATO, F032); 16/giorno (RIPORTATO, AWS LPC 2026); residuo CIP 295/2.953 = 9,99% (RIPORTATO); filtro semplice ~30% (RIPORTATO); 0,5 h e 3 h per CVE (ipotesi da AWS e Chainguard, "NON misurate"); 60-100 €/h IPOTESI (Eurostat 34,9 €/h media UE 2025, RIPORTATO); Canonical 2.400 $/giorno (DICHIARATO); 192 $ per 481 CVE con pipeline Claude (RIPORTATO, I5008); ByteSnap GBP 25.000+, i46 13.500/37.000 €, Exein 50.000 $ (DICHIARATO); 22.773 e 249.513 imprese ICT UE 2019 (RIPORTATO); 58% sviluppatori embedded usano Linux (RIPORTATO, persone non aziende).
- Domande aperte: costo per CVE con configurazione e sorgente del cliente non misurato.
- Collegamenti: F010, F032, F040, I5007, I5008, I5037, I5041, I5042, I5045, I5048, I5051, I5068, I5072.

### `docs/ricerca-idee/calcoli/J1_valore_gb.awk` (21 righe) — LETTO TUTTO
- Cosa contiene: secondo metodo J1: risparmio per GB di DRAM spostato su NVMe, per host da 1 TB e 2 TB logici. Nessun ".out" con nome diverso: l'uscita è J1_valore_gb_awk.out.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi J1_valore_gb_awk.out.
- Domande aperte: nessuna.
- Collegamenti: J1008.

### `docs/ricerca-idee/calcoli/J1_valore_gb.out` (29 righe) — LETTO TUTTO
- Cosa contiene: uscita di J1_valore_gb.py: memoria a livelli DRAM+NVMe su host KVM, host da 1.024 GB logici 1:1.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): DRAM al dettaglio 40,89 $/GB: tutto-DRAM 41.871 $, risparmio netto/host 15.702 $ (37,5%) nello scenario centrale; con NVMe 4x meno caro e mirror -11.776 $ (perdita); prezzi OEM 68-78 $/GB: risparmio fino a 29.952 $/host. Cliente 10 host/anno: risparmio 157.018 $, nostra quota 25% 39.254 $; 50 host: 196.272 $; scenario peggiore -29.441/-147.204 $. MEXT pre-AMD 2.043 $/anno per host (6.129 in 3 anni). Controllo VMware: 22.086 $/host.
- Domande aperte: risultato dipende molto dal prezzo NVMe e dal mirror.
- Collegamenti: J1_valore_gb.py.

### `docs/ricerca-idee/calcoli/J1_valore_gb.py` (69 righe) — LETTO TUTTO
- Cosa contiene: "Cosa vendiamo": software di memoria a livelli per host KVM (Proxmox/OpenStack) a hosting provider e MSP che comprano host nuovi; valore = DRAM non comprata. Conta solo l'acquisto di host nuovi.
- Decisioni con data: nessuna; 2026-12-13. Quota 25% "ipotesi di prezzo"; 10 e 50 host/anno "ipotesi, non verificato".
- Numeri: RDIMM DDR5 40,89 $/GB mediana 12/2026, 64 GB 39,64 $/GB (RIPORTATO, J1016); OEM VMware 68-78 $/GB (RIPORTATO, A017); 256 GB DRAM ≈ due Micron 7600 MAX 1,6 TB (DICHIARATO, Lenovo J1008); NVMe 4-6x meno per GB (DICHIARATO, J1028); MEXT 3,99 $/GB/anno (DICHIARATO, J1024); VMware 55.878 contro 33.792 $ (DICHIARATO, A018).
- Domande aperte: nessuna scritta.
- Collegamenti: memo temi/J1-memoria-livelli-kvm.md; A017, A018, J1008, J1016, J1024, J1028.
### `docs/ricerca-idee/calcoli/J1_valore_gb_awk.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita di J1_valore_gb.awk: risparmio per GB spostato e per host, host da 1 TB e 2 TB logici, 1 o 2 dischi.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO, etichetta mia): a 40,89 $/GB: 30,67 $/GB spostato, 15.702 $/host (1 TB, 1 disco, uguale al .py); host 2 TB 36.637 $; a 78 $/GB host 2 TB fino a 69.888 $/host.
- Domande aperte: il secondo modo usa solo lo scenario "256 GB = 2 dischi", non i casi 4x/6x.
- Collegamenti: J1_valore_gb.py.

### `docs/ricerca-idee/calcoli/J2_dati/itn2025.json` (0 righe per wc: un solo blocco senza a capo, 268.506 byte) — CATALOGATO (letto con programma)
- Cosa contiene: prezzi day-ahead zona Nord Italia 2025 da api.energy-charts.info (licenza CC BY 4.0, Bundesnetzagentur/SMARD): campi license_info, unix_seconds, price, unit "EUR / MWh". 15.387 valori (orari, poi quartorari da ottobre 2025), dal 2024-12-31 23:00 UTC al 2025-12-31 22:45 UTC.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (RIPORTATO; media calcolata da me): media semplice dei valori 115,6 €/MWh, minimo 0, massimo 289 €/MWh. Serve a J2_valore_freddo.py (anno 2025).
- Domande aperte: nessuna.
- Collegamenti: J2_valore_freddo.py.

### `docs/ricerca-idee/calcoli/J2_dati/itn2026.json` (0 righe per wc: un solo blocco senza a capo, 585.604 byte) — CATALOGATO (letto con programma)
- Cosa contiene: stesso formato, anno 2026: 33.216 valori quartorari dal 2025-12-31 23:00 UTC al 2026-12-12 22:45 UTC.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (RIPORTATO; media calcolata da me): media 167,2 €/MWh, minimo 0, massimo 450 €/MWh. Serve a J2_valore_freddo.py (anno 2026, 346 giorni).
- Domande aperte: nessuna.
- Collegamenti: J2_valore_freddo.py.

### `docs/ricerca-idee/calcoli/J2_valore_freddo.out` (57 righe) — LETTO TUTTO
- Cosa contiene: uscita di J2_valore_freddo.py: valore dello spostamento del freddo di un magazzino surgelati italiano da 50.000 m3 sulle ore a prezzo basso, 2025 e 2026, due metodi (A abbinamento ore, B programmazione dinamica), contratto orario o a fasce; mercato Italia; servizi di flessibilità; pila del valore.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (MISURATO su prezzi reali RIPORTATI + ipotesi, quindi STIMATO, etichetta mia): sito 2,60 GWh/anno, compressori 193 kW medi, spostabile 58 kW; prezzo medio Nord 115,9 €/MWh (2025) e 167,2 (2026); spesa materia energia 300.869 € (2025) e 411.513 € (2026, 346 giorni); risparmio con contratto orario (B, 5 h, perdita 5%) 5.928 € (2025) e 7.794 € (2026) = 1,9-2,0% della materia energia; con contratto a fasce solo 1.355-1.701 €; caso spinto 100% compressori 19.759-25.981 €; rischio potenza +1.639 €/anno. Mercato Italia: 0,43 TWh (GCCA 2020), risparmio da spostamento 1,4 M€/anno, nostra quota 30% 0,4 M€; con x3: 1,2 M€; con efficienza 20% (dichiarata dai venditori) fino a 12,8 M€ di quota. Secondo modo: 123 siti x 8.222 € = 1,0 M€. Flessibilità: Terna 2.659-8.863 €/anno, UVAM 1.734-5.780 €/anno per sito. Pila 2026: materia energia 434.110 €/anno; spostamento 8.222 € + efficienza 5-20% -> nostra quota 8.978-28.513 €/anno.
- Domande aperte: con contratto a fasce o a prezzo fisso il valore quasi sparisce; l'efficienza 10-20% è DICHIARATA dai venditori, non verificata.
- Collegamenti: J2_valore_freddo.py, J2_dati/.

### `docs/ricerca-idee/calcoli/J2_valore_freddo.py` (227 righe) — LETTO TUTTO
- Cosa contiene: "Cosa vendiamo": software che sposta il consumo dei compressori di magazzini surgelati sulle ore a prezzo basso, per operatori italiani del freddo. Legge i prezzi orari zona Nord da J2_dati/itn2025.json e itn2026.json (api.energy-charts.info, CC BY 4.0), calcola fasce F1/F2/F3 con festività, metodo A (abbinamento ore) e B (programmazione dinamica con serbatoio di freddo che parte e finisce vuoto ogni giorno). Scrive da sé il file .out.
- Decisioni con data: nessuna; 2026-12-13. Quota nostra 30% (ipotesi).
- Numeri: consumo ICE-E kWh = 374,93 x V^0,8173 (RIPORTATO, J2018); compressori 60-70% (RIPORTATO); spostabile 30% (RIPORTATO, C013 EPRI +26%/-30%); accumulo 5 h, sensibilità 3 e 10 h (RIPORTATO, C031, C014); perdita 5% (STIMATO da ICE-E 2-3% per grado); tariffa MTA3 28,3493 €/kW/anno (RIPORTATO, J2020); SEC medio surgelati 69,4 kWh/m3 (RIPORTATO, J2019); volume GCCA 2020 6,15 Mm3 (RIPORTATO); Terna 46.000 €/MW/anno (RIPORTATO, J2049); UVAM 30.000 €/MW/anno 2019-20 (RIPORTATO, J2050); Flexality -20%, CrossnoKaye -21% (DICHIARATO). Media Nord 2025 115,6 contro PUN 115,9.
- Domande aperte: il metodo A ha limiti dichiarati (sovra/sottostima); volume italiano forse sottostimato (ipotesi x3).
- Collegamenti: C013, C014, C031, J2003, J2008, J2018, J2019, J2020, J2043, J2049, J2050; tema C.

### `docs/ricerca-idee/calcoli/J3-dati/fy.csv` (14 righe) — LETTO TUTTO
- Cosa contiene: dazi doganali USA per anno fiscale 2014-2026: lordi, rimborsi, netti (Treasury MTS Tabella 4).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (RIPORTATO): lordi FY2024 83,8 mld$; FY2025 202,4 mld$; FY2026 317,8 mld$; rimborsi FY2026 144,6 mld$ (contro 1,4-7,5 mld$ negli anni 2014-2025).
- Domande aperte: nessuna.
- Collegamenti: J3_rimborsi.py, fonte J3044.

### `docs/ricerca-idee/calcoli/J3-dati/m.csv` (141 righe, 15.709 byte) — CATALOGATO (letto con programma)
- Cosa contiene: dazi doganali USA mese per mese da marzo 2015 a ottobre 2026 (140 mesi): lordi, rimborsi, netti, e cumulati dell'anno fiscale (Treasury MTS Tabella 4, fonte J3044).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (RIPORTATO; somme mie con awk): dazi lordi 2026 circa 22-26 mld$/mese; rimborsi enormi da maggio a settembre 2026 (21,97 / 49,18 / 33,38 / 10,54 / 19,36 mld$, somma 134,4 mld$, coerente con i 134,7 mld$ IEEPA accettati in CAPE di J3001); netti negativi in maggio-luglio 2026. Serve a J3_rimborsi.py/.awk (ritmo apr-ott 2026).
- Domande aperte: nessuna.
- Collegamenti: J3_rimborsi.py, J3_rimborsi.awk.

### `docs/ricerca-idee/calcoli/J3_rimborsi.awk` (11 righe) — LETTO TUTTO
- Cosa contiene: secondo modo per J3: ritmo dei dazi apr-ott 2026, rimborsi medi 2014-24, drawback, cliente tipo; legge fy.csv e m.csv.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come J3_rimborsi_awk.out.
- Domande aperte: nessuna.
- Collegamenti: J3-dati/fy.csv, J3-dati/m.csv.

### `docs/ricerca-idee/calcoli/J3_rimborsi.out` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita di J3_rimborsi.py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: dazi lordi FY2024 83,8 mld$ (RIPORTATO); ritmo apr-ott 2026 289,5 mld$/anno, fattore 3,46x (STIMATO); rimborsi medi 2014-2024 4,10 mld$/anno (STIMATO su RIPORTATO); drawback ~8,6-8,7 mld$/anno, commissioni 0,86-2,61 mld$ (STIMATO); cliente tipo rimborso 396 k$/anno, commissione 20% 79 k$ (STIMATO); controllo Pax 120-200 k$; IEEPA non ancora in CAPE ~31,3 mld$, liquidati in via definitiva ~11,6 mld$.
- Domande aperte: nessuna scritta.
- Collegamenti: J3_rimborsi.py.

### `docs/ricerca-idee/calcoli/J3_rimborsi.py` (46 righe) — LETTO TUTTO
- Cosa contiene: "Cosa vendiamo": programma che trova i dazi rimborsabili (drawback, correzioni, residui IEEPA) per importatori USA medi, pagato a percentuale del rimborso. Metodo A quota 4% drawback sui dazi; metodo B Charter = 30% del mercato.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: Pax "~4 mld$ su ~100 mld$" e "Charter ~1 mld$/anno = 30%" e "3-5% delle vendite" (DICHIARATO, VENDITORE); tolto 25% per Section 232 (IPOTESI); cliente 2 M$ dazi, 20% esportato (IPOTESI); IEEPA 166 mld$, 134,7 accettati in CAPE a set 2026 (RIPORTATO, J3001), ~7% liquidati (RIPORTATO, J3006).
- Domande aperte: nessuna scritta.
- Collegamenti: J3001, J3006, J3044.

### `docs/ricerca-idee/calcoli/J3_rimborsi_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: coincide con il .py (289,5 mld$, fattore 3,46, 4,10 mld$; drawback 8,7/8,6; cliente 396 k$, 79 k$).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: J3_rimborsi.awk.

### `docs/ricerca-idee/calcoli/J4_energy_release.awk` (32 righe) — LETTO TUTTO
- Cosa contiene: secondo modo J4: usa le classi di consumo delle piccole imprese (ARERA AR 2026 tab. 3.19) per dividere il budget 2028 classe per classe e ricavare aiuto e fee per punto di prelievo.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: classi 0-5 ... 500-2000 MWh con GWh e punti (RIPORTATO, J4025); vedi _awk.out.
- Domande aperte: nessuna.
- Collegamenti: J4007, J4025.

### `docs/ricerca-idee/calcoli/J4_energy_release.out` (32 righe) — LETTO TUTTO
- Cosa contiene: uscita di J4_energy_release.py: aiuto Energy Release PMI 2028 per MWh e per cliente tipo; monte fee 2027-2030.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): budget 2028 1.430 M€ copre 20-40% del massimo teorico (3,55-7,07 mld€); aiuto effettivo 11,43-57,70 €/MWh secondo quota PMI e adesione; scenario centrale 32,67 €/MWh: micro 10 MWh 327 €/anno (fee 10% 33 €), piccola 50 MWh 1.633 €, 200 MWh 6.534 €, media 1.000 MWh 32.670 € (fee 10% 3.267 €); monte aiuti 2027-2030 3,46 mld€; monte fee 208-346 M€ in 4 anni se tutto passasse da intermediari.
- Domande aperte: prezzo 2028 è uno scenario; quota PMI e adesione sono scenari.
- Collegamenti: J4_energy_release.py.

### `docs/ricerca-idee/calcoli/J4_energy_release.py` (62 righe) — LETTO TUTTO
- Cosa contiene: J4: "Cosa vendiamo": software che calcola e prepara la domanda Energy Release (art. 83 ddl bilancio 2027) e il piano di reinvestimento per micro e PMI non energivore, pagato a percentuale dell'aiuto.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: tetti 1.000/1.430/600/500 M€ per 2027-2030, gestione 2% (RIPORTATO, J4007/J4009); aiuto <= 50% prezzo x 50% consumo (RIPORTATO); consumi BT 64,54 TWh e MT 58,02 TWh non energivori 2025 (RIPORTATO, ARERA, "TETTO"); PUN 2025 115,9, ottobre 2026 230,82 €/MWh (RIPORTATO); fee 6% (RIPORTATO, J4004), 10% (deduzione).
- Domande aperte: i consumi contengono anche grandi imprese e PA.
- Collegamenti: J4004, J4005, J4007, J4009, J4025, J4052.

### `docs/ricerca-idee/calcoli/J4_energy_release_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: aiuto 32,67 €/MWh (uguale al .py); per classe di consumo, aiuto per punto di prelievo.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): il 50,8% dei punti (classe 0-5 MWh, media 1.791 kWh) avrebbe 59 €/anno di aiuto e 6 € di fee; classe 20-50 MWh 1.031 € (fee 103 €); classe 100-500 MWh 5.308 € (fee 531 €).
- Domande aperte: fee per cliente molto piccole per la maggior parte dei punti.
- Collegamenti: J4_energy_release.awk.

### `docs/ricerca-idee/calcoli/J5_latenza_rl.awk` (16 righe) — LETTO TUTTO
- Cosa contiene: secondo modo J5 (scritto da capo): costo con e senza recupero di RAM per una corsa RL, differenza all'ora.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come J5_latenza_rl_awk.out.
- Domande aperte: nessuna.
- Collegamenti: J5_latenza_rl.py.

### `docs/ricerca-idee/calcoli/J5_latenza_rl.out` (216 righe) — LETTO TUTTO
- Cosa contiene: uscita di J5_latenza_rl.py: per corse RL agentiche (72 GPU, 256 o 360 sandbox), netto all'ora tra GPU perse per il rallentamento e RAM risparmiata dal recupero di memoria; pareggio in sandbox per GPU; controllo ProRL.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): GPU 287-781 $/h contro RAM sandbox 2,3-34,6 $/h (RAM = 0,3-10,7% del costo); con rallentamento tipo ScaleOps (+13-16%) il recupero costa sempre di più (+20 a +124 $/h); con segnali Ambar (+3,3-5,5%) quasi sempre in perdita, in guadagno solo con RAM a prezzo Modal, 4 GiB, GPU economica (fino a -15,7 $/h); "ideale" (x=0) risparmio 1-25 $/h. Pareggio: 1,9-226 sandbox per GPU. ProRL: tempo azione +85,7%, throughput -21,6%.
- Domande aperte: conclusione implicita: nel RL agentico il tempo GPU domina, il recupero di RAM conviene solo se quasi non rallenta.
- Collegamenti: J5006, J5007, J5011, G2033, G2055, G3046, G4001.

### `docs/ricerca-idee/calcoli/J5_latenza_rl.py` (59 righe) — LETTO TUTTO
- Cosa contiene: J5: in una corsa di RL agentico vale di più la RAM risparmiata o il tempo GPU perso se il recupero rallenta i compiti? Modello: produzione = rollout/latenza, corsa limitata dalla generazione.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 72 GPU (48 trainer + 24 generator), 256-360 rollout (RIPORTATO, SemiAnalysis J5006); trainer in attesa 30-74% (RIPORTATO); GPU 3,99/4,99/7,91/10,85 $/h (DICHIARATO, J5011); RAM Modal 0,00000667 $/GiB-s, Fargate 0,000001235 (DICHIARATO); attesa 72%/81% e rallentamenti 16%/13%/5,5%/3,3% (RIPORTATO, Ambar G4001); recupero 60-90% (ipotesi); 2-4 GiB per sandbox (ipotesi).
- Domande aperte: nessuna scritta.
- Collegamenti: G2033, G2055, G3046, G4001, J5006, J5007, J5011.

### `docs/ricerca-idee/calcoli/J5_latenza_rl_awk.out` (24 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, solo 4 GiB e GPU 3,99/10,85: coincide con la colonna B del .py (es. r=256, 3,99, Modal, ScaleOps +29,1..+37,6 $/h).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: J5_latenza_rl.awk.

### `docs/ricerca-idee/calcoli/J_namenode_valore.awk` (21 righe) — LETTO TUTTO
- Cosa contiene: secondo modo per il valore della RAM liberata dalla JVM modificata sulle NameNode Hadoop (idea Java attiva). Indipendente nei prezzi e nel peso per oggetto, NON nella misura dei byte freddi. Usa la nostra misura di laboratorio (lab/exp2b-namenode-20, ramo memo-e-laboratorio, caso Yahoo 8M file): 1.121.310.856 byte freddi su 8 M file + 12 M blocchi + ~84.000 cartelle (IPOTESI).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: 1.121.310.856 byte freddi (MISURATO, lab); 55,8 byte liberabili per oggetto (MISURATO/STIMATO); oggetti contati 8,1e9 (STIMATO: 1,6e9 x 3 + 1,1e9 x 3, observer IPOTESI); 421 GiB liberabili; prezzi AWS on-demand 2,74-2,87 e riservata 1,23-1,32 $/GiB-mese (DICHIARATO, da W1_valore_gb_v2.out).
- Domande aperte: numero di observer non noto.
- Collegamenti: J15 (LinkedIn), W1_valore_gb_v2.out (altro ramo), lab/exp2b-namenode-20 README.

### `docs/ricerca-idee/calcoli/J_namenode_valore.out` (4 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 1: valore massimo ("caso generoso") della RAM liberabile su tutte le NameNode del cluster Hadoop più grande pubblicato (LinkedIn fine 2020).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): heap totale 2.798 GB, liberabili 596 GB; acquisto una tantum 11.801-25.748 $; noleggio 14.602-21.635 $/anno; nostra quota 30% 4.381-6.491 $/anno; con quota fredda raddoppiata max 12.981 $/anno.
- Domande aperte: valore molto piccolo anche sul cluster più grande del mondo pubblicato.
- Collegamenti: J_namenode_valore.py.

### `docs/ricerca-idee/calcoli/J_namenode_valore.py` (16 righe) — LETTO TUTTO
- Cosa contiene: "Cosa si conta": valore in $ della RAM che la JVM modificata libererebbe su TUTTE le NameNode di LinkedIn; "caso generoso, per vedere il massimo".
- Decisioni con data: nel file nessuna; dai messaggi di commit del 2026-12-14: dopo il giro 1 del revisore esterno il calcolo passa a "NameNode su tutto il cluster" e viene aggiunto il secondo modo "con prezzi indipendenti" (il .awk); dopo il giro 4 "raddoppio della quota nei programmi" (riga "quota fredda raddoppiata"). Chi ha deciso: revisore esterno chiede, Claude corregge.
- Numeri: heap 380 GB per 1,1e9 oggetti, cluster 1,6e9 oggetti in 3 volumi, satellite della stessa dimensione (RIPORTATO, J15 r.28/42/66); 3 nodi per volume (IPOTESI); quota liberabile 21,3% (MISURATO, lab/exp2b caso Yahoo, applicata all'heap come approssimazione); noleggio Hetzner 24,5-36,3 $/GB-anno, acquisto 19,8-43,2 $/GB (STIMATO, W1_valore_gb_v2.out ramo festive).
- Domande aperte: observer per volume non dichiarati da LinkedIn.
- Collegamenti: J15, lab/exp2b, W1_valore_gb_v2.out.

### `docs/ricerca-idee/calcoli/J_namenode_valore_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 2.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): 55,8 byte per oggetto; 8,10e9 oggetti; 421 GiB liberabili (contro 596 GB del modo 1); AWS on-demand 13.848-14.505 $/anno; riservata 6.217-6.671 $/anno; nostra quota 30% 1.865-4.352 $/anno; raddoppiata max 8.703 $/anno.
- Domande aperte: i due modi danno lo stesso ordine di grandezza (migliaia di $/anno), non lo stesso numero.
- Collegamenti: J_namenode_valore.awk.

### `docs/ricerca-idee/calcoli/J_spark_gestito.awk` (9 righe) — LETTO TUTTO
- Cosa contiene: secondo modo, nessun ingresso in comune: classifica "Big Data Analytics" di 6sense (K13): Databricks 30.374 domini, Azure Databricks 29.711, Hadoop 12.174, Spark SQL 6.155.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: domini (RIPORTATO, 6sense); limiti: domini non RAM, sovrapposti.
- Domande aperte: nessuna.
- Collegamenti: K13.

### `docs/ricerca-idee/calcoli/J_spark_gestito.out` (2 righe) — LETTO TUTTO
- Cosa contiene: uscita modo 1: quota Databricks fra le organizzazioni Spark.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): Databricks 49-62% del totale contato; fuori da Databricks 12.392-21.138 organizzazioni (con doppioni).
- Domande aperte: unità diverse e sovrapposte, "solo un ordine di grandezza".
- Collegamenti: J_spark_gestito.py.

### `docs/ricerca-idee/calcoli/J_spark_gestito.py` (11 righe) — LETTO TUTTO
- Cosa contiene: quale parte di chi usa Spark sta su Databricks (dove cambiare la JVM è più difficile: solo con container personalizzati, non su serverless/ML/Graviton) e quale su piattaforme dove la JVM si cambia (EMR via JAVA_HOME, Dataproc, Cloudera/Kubernetes).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Databricks >20.000 organizzazioni (DICHIARATO, Q5024); EMR 3.525-9.813, Dataproc 190-2.648, Cloudera 8.677 domini (RIPORTATO, Enlyft/Sumble/6sense).
- Domande aperte: sovrapposizioni.
- Collegamenti: Q5-spark-spesa.md (ramo festive-planck-nqs3n9, r.101-108), Q5024.

### `docs/ricerca-idee/calcoli/J_spark_gestito_awk.out` (2 righe) — LETTO TUTTO
- Cosa contiene: uscita modo 2.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): quota Databricks 62-77%; 18.329 domini Hadoop + Spark SQL fuori da Databricks.
- Domande aperte: nessuna.
- Collegamenti: J_spark_gestito.awk.

### `docs/ricerca-idee/calcoli/K1_soglie.out` (25 righe) — LETTO TUTTO
- Cosa contiene: uscita di K1_soglie.py: quante decisioni al giorno servono perché un compito costi 10.000 $/mese e pareggio con 1 H100.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): $/decisione Opus 5.5 listino 0,003056 (109.075 dec/giorno per 10k$/mese; pareggio 34.533 dec/giorno); Haiku/Luna 0,0000764 (4,36 M dec/giorno; pareggio 1,38 M); Opus effettivo Ramp 0,000232 (1,43 M dec/giorno); Jev 0,000044 (7,58 M); capacità 1 H100 39,8 M decisioni/giorno; bolletta 10.000 $/mese -> nostra quota 1.358 $/mese; 30.000 -> 5.358; 100.000 -> 19.358. Controlli: pareggio Sol 48/min (= pubblicato), Luna 964/min (pubblicato 970).
- Domande aperte: con prezzi effettivi (Ramp) servono volumi enormi.
- Collegamenti: K1_soglie.py.

### `docs/ricerca-idee/calcoli/K1_soglie.py` (89 righe) — LETTO TUTTO
- Cosa contiene: K1, seconda passata su I2 ai prezzi reali di dicembre 2026: modello piccolo addestrato sugli esiti del sistema del cliente, pagato a percentuale del risparmio.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: decisione 689 token in / 15 out (RIPORTATO, Alhena I2029); Sol 2/10 $/M, Luna 0,10/0,50 (DICHIARATO); Ramp prezzo effettivo Opus 0,33, Sonnet 0,20 $/M token ottobre 2026 (RIPORTATO, K1022); Jev 0,44 $ per 10.000 controlli (DICHIARATO, K1042); H100 3.210 $/mese, 461 decisioni/s Qwen3.5-2B (RIPORTATO, misura Alhena).
- Domande aperte: nessuna scritta.
- Collegamenti: E047, I2029, K1022, K1042; I2_risparmio.py.

### `docs/ricerca-idee/calcoli/K1_soglie_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (awk) per Opus listino, Opus Ramp, Jev: coincide (109.075; 1.434.802; 7.575.757). Nota: nella lista non c'è un file K1_soglie.awk (solo la sua uscita).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: il programma awk che ha prodotto questa uscita non esiste nella cartella (controllato con ls): il secondo modo non è rifacibile.
- Collegamenti: K1_soglie.py.
### `docs/ricerca-idee/calcoli/K2_mercato.awk` (23 righe) — LETTO TUTTO
- Cosa contiene: secondo metodo K2 "dal basso": A per host (58 TB su 86 host AMD IT), B per server (quanti server compra OVH con il capex di crescita, a costo stimato dalla DRAM).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: DRAM 47 €/GB (Hostinger, RIPORTATO via K2062); vedi _awk.out.
- Domande aperte: nessuna.
- Collegamenti: K2_mercato.py.

### `docs/ricerca-idee/calcoli/K2_mercato.out` (21 righe) — LETTO TUTTO
- Cosa contiene: uscita di K2_mercato.py: numeri di mercato per la memoria a livelli su host KVM (seconda passata su J1).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: AMD IT (86 host, "dati AMD non verificati"): DRAM equivalente 55,56 $/GB, costo MEXT 10,12 $/GB = 18,2% della DRAM (STIMATO su DICHIARATO); listino MEXT pre-AMD 3 anni 11,97 $/GB = 21,5%; OVHcloud capex di crescita stimato 342 M€; risparmio 20,5-67,4 M€/anno = 2,2-7,2x l'utile netto (STIMATO, "ipotesi NON verificate"); Hostinger >46,9 €/GB (prima 4,7-6,2) (DICHIARATO); Proxmox 1,5 M host (2025) -> 2,3 M server attivi (9/2026) +53% (DICHIARATO, definizioni forse diverse).
- Domande aperte: quote server/DRAM nel capex non verificate; definizioni Proxmox.
- Collegamenti: K2_mercato.py.

### `docs/ricerca-idee/calcoli/K2_mercato.py` (55 righe) — LETTO TUTTO
- Cosa contiene: K2 seconda passata su J1. "Cosa vendiamo": software di memoria a livelli per host KVM a hosting provider e MSP; valore = DRAM non comprata o VM in più vendute.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: AMD IT "approximately 58TB", "$3.3 million", "$601,000" (DICHIARATO, K2028); MEXT 3,99 $/GB/anno (DICHIARATO, K2035); OVH ricavi FY2026 1.145,1 M€, utile netto 9,4 M€, capex crescita 29,9% ricavi H1 (RIPORTATO, K2039/K2043); DRAM 60-90% del costo server (RIPORTATO, Next Platform J1024); Hostinger 64 GB > 3.000 € (DICHIARATO, K2062); Proxmox (DICHIARATO, K2024/K2025).
- Domande aperte: ipotesi B non verificate.
- Collegamenti: J1, J1024, K2024, K2025, K2028, K2035, K2039, K2043, K2062.

### `docs/ricerca-idee/calcoli/K2_mercato_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: coincide con il .py (55,56 e 10,12 $/GB; 20,5-67,4 M€; 2,2-7,2x). Aggiunge: 691 GB aggiunti per host, 2.140-3.745 server/anno OVH.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (STIMATO).
- Domande aperte: nessuna.
- Collegamenti: K2_mercato.awk.

### `docs/ricerca-idee/calcoli/K3_calcoli.out` (18 righe) — LETTO TUTTO
- Cosa contiene: rapporti di crescita "N volte" citati dalle fonti K3, ricalcolati in due modi per controllare la coerenza.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (RIPORTATO, rapporti calcolati): Palo Alto vulnerabilità 15x; Mozilla bug aprile 2026 19,67x la media 2025; CVE 2026 2,08x il 2025; MotherDuck query agenti 29x gli umani; Revefi 20x; BCG migrazione crittografica affrettata 2,08x (13 mld$ evitabili); B200 1,84x in un anno; Atomico 1,62x; BofA contractor 25%; NVD ottobre 2025 implicito 4.375; Microsoft nov 2025 implicito 60.
- Domande aperte: nessuna.
- Collegamenti: K3002, K3016, K3021, K3023, K3024, K3030, K3035, K3038, K3054, K3055, K3060.

### `docs/ricerca-idee/calcoli/K3_calcoli.py` (40 righe) — LETTO TUTTO
- Cosa contiene: programma dei rapporti K3 (divisione e Fraction), con assert di uguaglianza.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri in ingresso (RIPORTATO): Palo Alto 75 contro 5; Mozilla 423, 21,5, 76; BofA 3.000 + 1.000; CVE 100.000 contro 48.000; MotherDuck 200.000 contro 7.000 righe, 60 contro 4 s; Revefi 4.000 contro 200 $/settimana; BCG 25 contro 12 mld$; B200 8,08 contro 4,40 $/ora; Atomico 81 contro 50 mld$; NVD ottobre 2026 ~17.500.
- Domande aperte: nessuna.
- Collegamenti: come sopra.

### `docs/ricerca-idee/calcoli/K4_rl_ram.awk` (11 righe) — LETTO TUTTO
- Cosa contiene: secondo modo K4, rifà la quota memoria di Sandman dai dati grezzi (K4024 App. B).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 3,30-3,75 sandbox-ore per GPU-ora, 8 GiB, c5d.24xlarge 4,752 $/h per 192 GiB, B200 160,645/8 $/h (RIPORTATO); vedi _awk.out.
- Domande aperte: nessuna.
- Collegamenti: K4024.

### `docs/ricerca-idee/calcoli/K4_rl_ram.out` (53 righe) — LETTO TUTTO
- Cosa contiene: uscita K4_rl_ram.py: quanto vale per un laboratorio di RL agentico liberare la RAM delle sandbox in attesa (quota del costo GPU).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): metodo A (Sandman, B200 20,08 $/GPU-ora): RAM = 3,3-3,7% del costo GPU; recupero ideale 2,44-3,37%; ridimensionare gratis la richiesta a 4x l'uso dà già 3,05-3,42%; metodo B: quota RAM/GPU 0,18-38,52%, caso centrale B200 1,99% (H200 10,03%); incasso al 20-30% per 10 M$ di GPU RL/anno: 48.840-101.010 $/anno; pareggio: un rallentamento di +2,44-3,37% della corsa annulla il risparmio.
- Domande aperte: il semplice ridimensionamento gratis cattura quasi tutto il valore (implicito nei numeri).
- Collegamenti: K4_rl_ram.py.

### `docs/ricerca-idee/calcoli/K4_rl_ram.py` (72 righe) — LETTO TUTTO
- Cosa contiene: K4: conta solo la RAM delle sandbox di rollout come quota del costo GPU; metodo A da dati di produzione Amazon Sandman (K4024), metodo B dall'alto per GPU-ora; incasso a 20-30%; pareggio contro il rallentamento (ProRL J5007).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: quota memoria 3,3-3,7% (RIPORTATO, calcolata dagli autori Sandman); memoria usata 1,9% della richiesta su 198 pod; attesa 74-91% (RIPORTATO); sandbox per GPU: SemiAnalysis 256-360/72, PrimeRL 2, NeMo 4, DeepSWE 8, Sandman 3,30-3,75 (RIPORTATO); RAM Prime 0,0125, Fargate 0,00445, Modal 0,024 $/GiB-h (DICHIARATO); H200 3,99, B200 20,08 $/h (DICHIARATO).
- Domande aperte: nessuna scritta.
- Collegamenti: G2055, G3046, I1033, J5006, J5007, J5011, K4009, K4016, K4024.

### `docs/ricerca-idee/calcoli/K4_rl_ram_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: memoria 3,25-3,70% del costo GPU, recupero 2,41-3,36%; centrale B200 1,99%, H200 10,03%. Coincide col .py (piccola differenza: 3,25% ricalcolato contro 3,3% dichiarato dagli autori).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (STIMATO).
- Domande aperte: nessuna.
- Collegamenti: K4_rl_ram.awk.

### `docs/ricerca-idee/calcoli/K5_mercato_backport.awk` (10 righe) — LETTO TUTTO
- Cosa contiene: ricontrollo indipendente (awk) dei numeri chiave di K5.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi _awk.out.
- Domande aperte: nessuna.
- Collegamenti: K5_mercato_backport.py.

### `docs/ricerca-idee/calcoli/K5_mercato_backport.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita K5: mercato e valore del backport del kernel dei BSP per il CRA.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): aziende base UE 5.385, Italia 672; BSP da mantenere UE 1.616-9.693, Italia 202-1.210; modo A 46-701 backport/anno, 212-6.206 ore, 12.720-620.640 €/BSP/anno; modo B 18.400-40.000 €/BSP/anno; tetto mercato UE 29,7-387,7 M€/anno, Italia 3,7-48,4 M€/anno; con agenti risparmio 38% (4.815 €) - 66% (412.448 €) per BSP/anno.
- Domande aperte: ore per backport senza misura pubblica.
- Collegamenti: K5_mercato_backport.py.

### `docs/ricerca-idee/calcoli/K5_mercato_backport.py` (85 righe) — LETTO TUTTO
- Cosa contiene: K5 (13/12/2026). "Cosa vendiamo": ai produttori UE di dispositivi Linux embedded su kernel del fornitore del chip (BSP), le correzioni CVE portate nel loro albero, compilate e provate nella loro CI, con record VEX; l'ingegnere del cliente rivede e firma. Etichette proprie: F = fatto, V = venditore, H = ipotesi.
- Decisioni con data: 13/12/2026 (data nel testo); nessuna decisione esplicita.
- Numeri: 22.773 imprese ICT UE 2019, 97,13% PMI di cui 82% micro, Italia 3.303 (RIPORTATO, I5037); CECIMO 1.500 (RIPORTATO, K5020); quota con Linux 30-60% e 1-3 BSP per azienda (H, STIMATO); CVE 4.600-5.840/anno (RIPORTATO); applicabili 10-30% (RIPORTATO); a mano 10-40%, 2-8 ore per backport, rebase 80-400 h, test 40-200 h, 60-100 €/h (H); NXP 4.14 ~6.659 patch (RIPORTATO, K5047); kernel 5.10 1.709 CVE non corrette al 16/9/2026 (RIPORTATO); CIP 20.000 $, Exein 50.000 $, Canonical 25.000 $ (DICHIARATO); Lynx "meno di metà di un junior" (V); agenti 50% -> 80% (RIPORTATO Microsoft, I5007); PortGPT 9/18 (RIPORTATO, K5037); revisione 0,25-1 h (H, "da misurare nella prova").
- Domande aperte: ore per backport (nessuna misura pubblica, cercato AWS, Timesys, PortGPT); fonte salari bloccata (K5073).
- Collegamenti: F032, I5007, I5037, I5042, I5045, I5051, I5068, I5072, K5020, K5037, K5041, K5047, K5051, K5058, K5073.

### `docs/ricerca-idee/calcoli/K5_mercato_backport_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: coincide (5.385/672; BSP 1.615-9.693 UE, 201-1.210 IT; 29,7-387,7 e 3,7-48,4 M€; 46-700 backport, 12.720-620.640 €).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: K5_mercato_backport.awk.

### `docs/ricerca-idee/calcoli/L1_ore_patch.py` (16 righe) — LETTO TUTTO
- Cosa contiene: L1: ore di patch della banca del caso Harness (L1038): 1.000 microservizi, 5 giorni di lavoro per servizio ogni 2 settimane; valore del risparmio dichiarato. Due modi con assert. Nessun .out salvato.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 5 giorni, 1.000 servizi, risparmio 500.000 ore (DICHIARATO, venditore); 8 h/giorno, 26 cicli, 60-100 €/h (ipotesi). Risultato (calcolo mio dalle formule, STIMATO): 1.040.000 ore/anno; 500.000 ore = 48%; valore 30-50 M€, quota 20% 6-10 M€.
- Domande aperte: numero del venditore non verificato.
- Collegamenti: L1038.

### `docs/ricerca-idee/calcoli/M1_ricavo_host.awk` (31 righe) — LETTO TUTTO
- Cosa contiene: M1 metodo B (indipendente): ricavo in più di un host VPS da 512 GB se una quota di RAM fredda (25-35%) viene spostata, a GB continui, con prezzi di 11 piani VPS (Hetzner, netcup, IONOS, Contabo, Aruba, OVH, Hostinger, DigitalOcean, Vultr, Linode), più un prezzo "solo RAM" DigitalOcean v5 e Aruba VPC; costo NVMe; scenario Coach +26% VM; mesi per ripagare 1 GB di DRAM a 46,9 €/GB.
- Decisioni con data: nessuna; 2026-12-13. Quota nostra 25%.
- Numeri: prezzi piani VPS (DICHIARATO); cambio 1 € = 1,1836 $; DO v5 0,0162 $/ora per 4 GB (DICHIARATO, M1007); Aruba +1 GB 2,40 € (DICHIARATO, M1056); NVMe 22.600 $ per 30 TB (DICHIARATO/RIPORTATO); vedi M1_ricavo_host_awk.out.
- Domande aperte: nessuna.
- Collegamenti: M1007, M1056.
### `docs/ricerca-idee/calcoli/M1_ricavo_host.out` (66 righe) — LETTO TUTTO
- Cosa contiene: uscita di M1_ricavo_host.py (metodo A): ricavo in più di un host KVM da 512 GB DRAM se la memoria fredda va su NVMe e si vendono VM intere in più, per 11 piani VPS e quota fredda 25/30/35%; scenario Coach; mesi per ripagare 1 GB di DRAM.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO, "è un TETTO"): fredda 25%: +171 GB, +42 VM da 4 GB; nostra quota 25% fra 172 €/anno (Contabo) e 2.330 €/anno (DigitalOcean, Linode) per host; fredda 35%: fra 279 e 3.773 €/anno per host; scenario Coach +26% VM: ricavo lordo 864-8.029 €/anno; vCPU per thread sale da 1,33 a 1,77-2,04; 1 GB di DRAM a 46,9 € si ripaga in 9,2 mesi (DO/Vultr/Linode) fino a 83,3 mesi (Contabo).
- Domande aperte: ipotesi "tutte le VM in più vendute"; la CPU sovrascritta sale.
- Collegamenti: M1_ricavo_host.py.

### `docs/ricerca-idee/calcoli/M1_ricavo_host.py` (57 righe) — LETTO TUTTO
- Cosa contiene: M1 metodo A: VM intere del piano più piccolo a prezzo di listino 2026; ricavo annuo lordo meno NVMe in più (RAID x2, ammortamento 5 anni), quota nostra 25%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: host 512 GB, quota fredda 25-35% (RIPORTATO, J1034/A029); cambio 7,09/5,99 (RIPORTATO, Better Stack K2005); NVMe 22.600 $ per 30 TB (RIPORTATO, J1035); prezzi 11 piani: Hetzner CX23 5,99 €, CPX22 19,99 €, netcup 8,26 €, IONOS 12 €, Contabo 4,50 € (8 GB), Aruba 6,29 €, OVH 4,54 $, Hostinger 11,99 $, DO 24 $, Vultr 24 $, Linode 48 $ (8 GB) (DICHIARATO); Coach di Azure +26% VM (RIPORTATO, M1042); DRAM 3.000 € per 64 GB (DICHIARATO, K2062). "Ipotesi dichiarate, non verificate".
- Domande aperte: tetto, non stima di vendita reale.
- Collegamenti: A029, J1034, J1035, K2005, K2062, M1002-M1055.

### `docs/ricerca-idee/calcoli/M1_ricavo_host_awk.out` (74 righe) — LETTO TUTTO
- Cosa contiene: uscita del metodo B (GB continui): coincide con il metodo A entro ~2% (es. DO fredda 25% quota 2.367 contro 2.330 €). Aggiunge prezzi "solo RAM": DO v5 2,498 €/GB-mese e Aruba VPC 2,40 €/GB-mese -> quota 1.218-2.048 €/anno per host; mesi per ripagare 1 GB: 18,8-19,5 a prezzo solo RAM.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (STIMATO).
- Domande aperte: nessuna.
- Collegamenti: M1_ricavo_host.awk.

### `docs/ricerca-idee/calcoli/M2_concorrenti.awk` (19 righe) — LETTO TUTTO
- Cosa contiene: secondo modo per M2 (formule a rapporto).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi M2_concorrenti_awk.out.
- Domande aperte: nessuna.
- Collegamenti: M2_concorrenti.py.

### `docs/ricerca-idee/calcoli/M2_concorrenti.out` (32 righe) — LETTO TUTTO
- Cosa contiene: uscita M2: controlli aritmetici sui numeri dei concorrenti della memoria a livelli (VMware, Lenovo/Intel, AMD MEXT, WWT, Enfabrica, XCENA, Majestic Labs, Red Hat, Return Infinity).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: VMware ModeB perdita 3,5% (2 TB -> 1+1 TB) e 8,0% (vSAN) (DICHIARATO); Lenovo VDI perdita 2,2% (8 GB) e 10,2% (6 GB) (DICHIARATO); AMD MEXT 2,01x/3,41x/1,79x/3,54x, EDA 1,74x (DICHIARATO, ricalcolato uguale); errore trovato: AMD scrive "99,7%" ma 3,921/3,910 = 100,28%; MEXT su host 512 GB: 102,4 GB, NVMe 179-205 GB; MEXT richiede ospite >= 8 vCPU e >= 64 GB: le VPS da 4-32 GB NON ammesse; 8 core al motore AI = 6,2% di 128 core; WWT 2 TB: risparmio 39.936 $; Enfabrica 290 M$ raccolti, XCENA 50 M$ prima della B, Majestic ordini 6x i fondi (RIPORTATO); Red Hat freddo 80%; Return Infinity RAM 50% del server.
- Domande aperte: MEXT non adatto alle VPS piccole (fatto dai requisiti).
- Collegamenti: J1008, K2030, M2006, M2007, M2011, M2031, M2032, M2038, M2052, M2054, M2072, M2097, M2098; scheda temi/M2-concorrenti-memoria.md.

### `docs/ricerca-idee/calcoli/M2_concorrenti.py` (65 righe) — LETTO TUTTO
- Cosa contiene: M2, numeri nuovi della scheda temi/M2-concorrenti-memoria.md (13/12/2026); solo controlli aritmetici, "tutti i dati in ingresso sono dei venditori o dei giornali citati".
- Decisioni con data: nessuna; 13/12/2026.
- Numeri: come M2_concorrenti.out (DICHIARATO/RIPORTATO in ingresso).
- Domande aperte: nessuna.
- Collegamenti: come sopra.

### `docs/ricerca-idee/calcoli/M2_concorrenti_awk.out` (14 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide con M2_concorrenti.out in ogni riga.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: M2_concorrenti.awk.

### `docs/ricerca-idee/calcoli/M3_in_casa.awk` (15 righe) — LETTO TUTTO
- Cosa contiene: secondo metodo per M3 (formule in altro ordine).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi M3_in_casa_awk.out.
- Domande aperte: nessuna.
- Collegamenti: M3_in_casa.py.

### `docs/ricerca-idee/calcoli/M3_in_casa.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita M3 per la scheda temi/M3-perche-non-in-casa.md: costo host, budget di scrittura NVMe, miglioramenti migrazione Red Hat, metadati pghot, memoria recuperabile con/senza THP.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO su RIPORTATO/DICHIARATO): host 2 TB DRAM 81.920 $ contro 1+1 TB 41.984 $, risparmio 48,8%; disco 1 TB a 1 DWPD = 11,6 MB/s medi; memtierd 50 MB/s continui = 4,32 DWPD su 1 TB, 1,125 su 3,84 TB; migrazione shmem x2,46, p99 x3.333; anon x2,08, p99 x100; swap x6,7; 1 TiB = 268.435.456 pagine, 256 MiB di metadati; recuperabile senza THP 33-49%, con THP 16-25% (circa la metà).
- Domande aperte: usura NVMe se si scrive a 50 MB/s continui su dischi piccoli.
- Collegamenti: M3_in_casa.py.

### `docs/ricerca-idee/calcoli/M3_in_casa.py` (24 righe) — LETTO TUTTO
- Cosa contiene: conti per la scheda temi/M3-perche-non-in-casa.md (A-E).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: DRAM 40 $/GB, NVMe 1 $/GB (RIPORTATO, M3050); memtierd 50 MB/s (RIPORTATO, K2044); slide Red Hat 32->13 s, 100 ms->30 us, 25->12 s, 40 ms->400 us, ~40 contro ~6 s (DICHIARATO, M3043); pghot 1 byte per pagina (RIPORTATO, M3010); THP 33-49% e 16-25% (RIPORTATO, M3034).
- Domande aperte: nessuna.
- Collegamenti: K2044, M3010, M3034, M3043, M3047, M3050.

### `docs/ricerca-idee/calcoli/M3_in_casa_awk.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; identica riga per riga a M3_in_casa.out.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: M3_in_casa.awk.

### `docs/ricerca-idee/calcoli/M4_backport_numeri.awk` (19 righe) — LETTO TUTTO
- Cosa contiene: M4 (giro 8), secondo modo indipendente.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi M4_backport_numeri_awk.out.
- Domande aperte: nessuna.
- Collegamenti: M4_backport_numeri.py.

### `docs/ricerca-idee/calcoli/M4_backport_numeri.out` (31 righe) — LETTO TUTTO
- Cosa contiene: uscita M4: prezzi della manutenzione BSP, tariffe orarie, studi sui backport fatti da LLM, costo API di un anno di backport.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: NXP/Timesys fai-da-te 90.000 $ (1 scheda), 150.000 $ (3), 215.000 $ (5); servizio 75.000 $ per 3 schede = 25.000 $/scheda, 50% del fai-da-te (DICHIARATO, webinar 2020); SIGMA Chemnitz 112,5-395 €/ora (DICHIARATO); Canonical 300 $/ora (DICHIARATO, giornata 8 h ipotesi); PortGPT 62,3-63,0% su 146 casi, 50% su 18 casi difficili 6.1, regressioni 11,1%, Ubuntu 62,5%, 0,19 $/patch, 166,58 s/patch (RIPORTATO); MigGPT 2,00-2,16% del tempo degli esperti, human match 74,07% (RIPORTATO); Kroah-Hartman 40 giuste su 60 (RIPORTATO); Snyk 307 compiti: agente dedicato 90,2%, Claude Code + dati Snyk 77,5%, Claude Code da solo 59,6% (DICHIARATO); costo modello 9-1.662 $/anno per configurazione = 0,03-6,7% del servizio Timesys (STIMATO).
- Domande aperte: nessuna.
- Collegamenti: M4_backport_numeri.py.

### `docs/ricerca-idee/calcoli/M4_backport_numeri.py` (49 righe) — LETTO TUTTO
- Cosa contiene: M4 (giro 8), numeri nuovi del tema "correzioni del kernel per il CRA", modo 1.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come .out; ipotesi: CVE 460-1.750 per configurazione (dal calcolo I5), quota che chiede patch 10-50%, costo patch 0,19-1,90 $ (x10 ipotesi).
- Domande aperte: nessuna.
- Collegamenti: I5, M4005, M4006, M4037, M4044, M4047, M4055, M4069.

### `docs/ricerca-idee/calcoli/M4_backport_numeri_awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide con il .py (stessi valori in forma decimale).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: M4_backport_numeri.awk.
### `docs/ricerca-idee/calcoli/M5_cbam_risparmio.awk` (21 righe) — LETTO TUTTO
- Cosa contiene: secondo modo M5 (CBAM): certificati netti = emissioni lorde - quota gratuita (benchmark x fattore); acciaio, clinker, cliente 2027, pool.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi M5_cbam_risparmio.awk.out.
- Domande aperte: commento: i due benchmark (1,364 e 0,103) sono diversi e non si annullano.
- Collegamenti: M5_cbam_risparmio.py.

### `docs/ricerca-idee/calcoli/M5_cbam_risparmio.awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide con il .py (acciaio 2027 predefinito 121,52 €/t, risparmio 88,42-104,88 €/t; clinker 55,24-78,45 €/t; cliente 2027 5.000 t 442.079 €; pool 92,1-621,5 M€).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sotto (STIMATO).
- Domande aperte: nessuna.
- Collegamenti: M5_cbam_risparmio.awk.

### `docs/ricerca-idee/calcoli/M5_cbam_risparmio.py` (43 righe) — LETTO TUTTO
- Cosa contiene: M5 CBAM: risparmio passando dai valori predefiniti ai dati effettivi verificati, per importatore italiano di barre/vergella turche (CN 7213/7214) e di clinker turco.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: predefinito acciaio 2,310, benchmark 1,364 (RIPORTATO, M5061/M5078); maggiorazione 10/20/30%, fattore 0,975/0,95/0,515 (RIPORTATO); prezzo Q3 2026 82,32 € (RIPORTATO, M5082); clinker 1,410, benchmark 0,666, dato associazione 0,88; EAF benchmark 0,038 + 0,065 "(da ricontrollare sul testo legale)"; 23,02 Mt importate (RIPORTATO, M5046); IPOTESI: emissioni EAF 0,3-0,5 t/t, prezzo costante, f 10-30%, nostra quota 15-20%.
- Domande aperte: benchmark EAF da ricontrollare (fatto poi in N1).
- Collegamenti: M5046, M5061, M5078, M5082; N1_cbam_verifica.py.

### `docs/ricerca-idee/calcoli/M5_cbam_risparmio.py.out` (19 righe) — LETTO TUTTO
- Cosa contiene: uscita M5.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): acciaio predefinito 99,70 (2026), 121,52 (2027), 189,38 €/t (2030); risparmio 66,80-169,05 €/t; clinker risparmio 55,24-78,45 €/t; cliente 5.000 t (2027, e=0,5): risparmio 442.079 €, quota 15-20% 66.312-88.416 €; 15.000 t: 1.326.237 €, quota 198.936-265.247 €; pool Italia 92,1-621,5 M€, quota 15% 13,8-93,2 M€ (IPOTESI).
- Domande aperte: nessuna.
- Collegamenti: M5_cbam_risparmio.py.

### `docs/ricerca-idee/calcoli/M5_nl_tariffa.awk` (1 righe) — LETTO TUTTO
- Cosa contiene: secondo modo in una riga per M5 NL (oneri di potenza Liander).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 70.320 / 35.160 / 7.032 € (STIMATO). Nota: la variabile si chiama "quota20" ma è a/10 = 20% del 50%.
- Domande aperte: nessuna.
- Collegamenti: M5_nl_tariffa.py.

### `docs/ricerca-idee/calcoli/M5_nl_tariffa.awk.out` (1 righe) — LETTO TUTTO
- Cosa contiene: "oneri=70320 risparmio=35160 quota20=7032"; coincide col .py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: M5_nl_tariffa.awk.

### `docs/ricerca-idee/calcoli/M5_nl_tariffa.py` (7 righe) — LETTO TUTTO
- Cosa contiene: M5 congestione rete in Olanda: oneri di potenza per un cliente media tensione da 1 MW con tariffe Liander 2026; sconto ATR non-firm ~50%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: kW contratto 2,29 e kW max 3,57 €/kW/mese (DICHIARATO, Liander M5031); sconto ~50% (RIPORTATO, M5006, approssimazione: ACM parla della tariffa di trasporto); 1.000 kW (IPOTESI).
- Domande aperte: lo sconto vale davvero su queste voci? (approssimazione dichiarata).
- Collegamenti: M5006, M5031.

### `docs/ricerca-idee/calcoli/M5_nl_tariffa.py.out` (1 righe) — LETTO TUTTO
- Cosa contiene: oneri potenza/anno 70.320 €; risparmio ATR 50% 35.160 €; nostra quota 20% 7.032 € (STIMATO).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: M5_nl_tariffa.py.

### `docs/ricerca-idee/calcoli/N1_cbam_verifica.awk` (28 righe) — LETTO TUTTO
- Cosa contiene: N1 secondo modo: prende il predefinito con maggiorazione direttamente dalle colonne della tabella del Reg. es. 2025/2621 (Turchia 7214 20 00: 2,541/2,772/3,003) invece di moltiplicare; clinker "altri paesi" 1,551/1,692; Ucraina 2,877, Cina 3,803, India 5,124 (colonna 2027).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: valori della tabella legale (RIPORTATO); vedi .awk.out.
- Domande aperte: nessuna.
- Collegamenti: N1_cbam_verifica.py.

### `docs/ricerca-idee/calcoli/N1_cbam_verifica.awk.out` (25 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (99,70/121,52/189,38 €/t; risparmi; clinker; Ucraina 130,16 contro 130,11 del .py per arrotondamento della tabella; Cina 206,39; India 315,14; cliente 5.000 t: 104.880-524.399 €).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sotto.
- Domande aperte: nessuna.
- Collegamenti: N1_cbam_verifica.awk.

### `docs/ricerca-idee/calcoli/N1_cbam_verifica.py` (69 righe) — LETTO TUTTO
- Cosa contiene: N1 (giro 9): verifica sul testo legale (Reg. es. UE 2025/2620 e 2025/2621) e ricalcolo del calcolo CBAM di M5. Formula certificati/t = max(0, SEE - fattore x CSCF x BM).
- Decisioni con data: nessuna esplicita; 2026-12-13. Conferma i numeri di M5 sul testo legale.
- Numeri: tabella Turchia 2,541/2,772/3,003; India 4,270, Cina 3,169, Ucraina 2,397; benchmark colonna A 0,038, B 1,364, (E) 0,066; billetta 0,065; clinker 1,410 (tabella 1,551/1,692/1,833), BM 0,666 (RIPORTATO, N1001/N1002 con righe); fattore 0,975/0,95/0,515, proposta 0,59 per il 2030 (RIPORTATO, N1009/N1015); CSCF 1 (RIPORTATO); prezzo Q3 2026 82,32 €, Q4 in corso 86,37 € (RIPORTATO); IPOTESI: e = 0,10-0,50 t/t ("non trovato un dato verificato per impianto"), m = 1,00-1,05; clinker 0,88 dato dell'associazione (DICHIARATO).
- Domande aperte: emissioni effettive delle acciaierie turche non trovate; dec. es. 2026/1862 non letta.
- Collegamenti: M5046, N1001, N1002, N1009, N1010, N1012, N1015, N1020, N1022.

### `docs/ricerca-idee/calcoli/N1_cbam_verifica.py.out` (43 righe) — LETTO TUTTO
- Cosa contiene: uscita N1.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO su RIPORTATO): numeri di M5 confermati (99,70/121,52/189,38 €/t); risparmio 66,80-185,65 €/t; con fattore proposto 0,59 nel 2030: 161,27 invece di 169,05; altri paesi 2027: Ucraina 130,11, Cina 206,38, India 315,14 €/t; sensibilità prezzo 70-100 €: 89,18-127,40 €/t; cliente 5.000 t/anno 2027 e=0,30: risparmio 524.399 € se nessun dato arriva comunque, 104.880 € se l'80% arriva comunque; quota 15-20%: 15.732-104.880 €/anno.
- Domande aperte: quota di dati verificati che arriva comunque dai fornitori.
- Collegamenti: N1_cbam_verifica.py.

### `docs/ricerca-idee/calcoli/N2_bess_valore.awk` (36 righe) — LETTO TUTTO
- Cosa contiene: secondo modo N2 (batterie): sottrazione invece di somma per le fasce, differenza ricavo, ciclo giornaliero, per MWh.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi .awk.out.
- Domande aperte: nessuna.
- Collegamenti: N2_bess_valore.py.

### `docs/ricerca-idee/calcoli/N2_bess_valore.awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (693 sistemi >=100 kWh, 7.113 MWh; 628 fra 100 kWh e 1 MWh, 102 MWh; media C&I 29,8 kWh; ricavi in più; monte commissioni; C&I tetto 1.040.400 €/anno, noi 31.212).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sotto.
- Domande aperte: nessuna.
- Collegamenti: N2_bess_valore.awk.

### `docs/ricerca-idee/calcoli/N2_bess_valore.py` (68 righe) — LETTO TUTTO
- Cosa contiene: N2 batterie in Italia: quante per taglia (ANIE/Terna fine 2025), ricavo in più per MW se un software migliora la gestione (A % del ricavo; B punti di capture sullo spread a 4 ore), nostra quota contro commissioni degli ottimizzatori, mercato.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: conteggi per fascia, totale 884.404 sistemi, 7.362 MW, 17.920 MWh (RIPORTATO, N2001); ricavi Modo 95.500-149.000 €/MW/anno, TB4 Nord 110.000, flotta reale 108.000, MB Sardegna 55.000, Nord 6.000 (RIPORTATO, N2019/N2028); 1,9 GW grandi, Enel oltre 85% (RIPORTATO, N2027); 27 GWh MACSE non assegnati (RIPORTATO); Entrix 3 GW al 2029 (DICHIARATO); enspired 90:10, Sympower 3-10% (DICHIARATO); spread 7h PUN 2025 ~48 €/MWh (RIPORTATO, Ember); IPOTESI u 2/5/10%, dc 2/5/10, quota 30%, 4 h, 250 cicli, 85%.
- Domande aperte: nessuna scritta.
- Collegamenti: N2001, N2004, N2005, N2006, N2019, N2027, N2028, N2030, N2038.

### `docs/ricerca-idee/calcoli/N2_bess_valore.py.out` (26 righe) — LETTO TUTTO
- Cosa contiene: uscita N2.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): totale verificato = ANIE; il 39,1% della capacità è nei sistemi >1 MWh (65 sistemi); solo 628 sistemi C&I fra 100 kWh e 1 MWh (102 MWh); ricavo in più 1.910-14.900 €/MW/anno; a noi 648-3.240 €/MW/anno (30%), contro commissioni ottimizzatori 3.240-10.800 €/MW/anno; mercato: non-Enel oggi 0,28 GW -> noi 0,5 M€/anno; Entrix 2029 3 GW -> 4,9 M€; MACSE 6,75 GW -> 10,9 M€; C&I tutta Italia tetto lordo 1.040.400 €/anno, noi 31.212 €/anno.
- Domande aperte: mercato C&I molto piccolo; Enel domina i grandi.
- Collegamenti: N2_bess_valore.py.

### `docs/ricerca-idee/calcoli/N3_conai_export.awk` (13 righe) — LETTO TUTTO
- Cosa contiene: secondo modo N3 CONAI (stessi dati, scritti a mano).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi .awk.out.
- Domande aperte: nessuna.
- Collegamenti: N3_conai_export.py.

### `docs/ricerca-idee/calcoli/N3_conai_export.awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica al .py.out.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sotto.
- Domande aperte: nessuna.
- Collegamenti: N3_conai_export.awk.

### `docs/ricerca-idee/calcoli/N3_conai_export.py` (22 righe) — LETTO TUTTO
- Cosa contiene: N3: rimborso/esenzione del contributo CONAI (CAC) sugli imballaggi poi esportati: esportatore tipo e pool.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: CAC dal 1/1/2026 carta 45 €/t, plastica B1.1 219, B2.1 611, A1.1 40, legno 10, acciaio 5, vetro 40 (RIPORTATO, N3061); plastica +2,3..+33,3% dal 1/10/2026 NON applicato (RIPORTATO, N3030); CAC incassato 2025 1,216 mld€ (RIPORTATO, N3078); tonnellate e quote export, s e u (IPOTESI, non verificate); quota 20% (ipotesi).
- Domande aperte: aumento plastica non applicato.
- Collegamenti: N3030, N3061, N3078.

### `docs/ricerca-idee/calcoli/N3_conai_export.py.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita N3 CONAI.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): piccolo esportatore CAC 10.310 €/anno, nostra quota 825-1.443 €; medio 58.680 €, quota 4.694-8.215 €; grande 293.400 €, quota 23.472-41.076 €; pool non recuperato 36,5-145,9 M€, quota 20% 7,3-29,2 M€ (solo ipotesi).
- Domande aperte: nessuna.
- Collegamenti: N3_conai_export.py.

### `docs/ricerca-idee/calcoli/N3_fgas_negozio.awk` (10 righe) — LETTO TUTTO
- Cosa contiene: secondo modo N3 F-gas (stessi scenari).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi .awk.out.
- Domande aperte: nessuna.
- Collegamenti: N3_fgas_negozio.py.

### `docs/ricerca-idee/calcoli/N3_fgas_negozio.awk.out` (26 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica al .py.out.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sotto.
- Domande aperte: nessuna.
- Collegamenti: N3_fgas_negozio.awk.

### `docs/ricerca-idee/calcoli/N3_fgas_negozio.py` (22 righe) — LETTO TUTTO
- Cosa contiene: N3: valore di un rilevamento precoce delle perdite di refrigerante per supermercato (scenari).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: quota 16,15 €/tCO2e (RIPORTATO, N3034); tassa 3 €/tCO2e (RIPORTATO, N3015); GWP R448A 1.387; perdita 10-15%/anno (RIPORTATO: UK 12-14%, DE 5-10%, 11-30%); riduzione ricariche 28% Auchan/Matelex e 40% Sprouts/Axiom (DICHIARATO); carica 907 kg USA (RIPORTATO), 300 e 600 kg Europa (IPOTESI); prezzo 50 €/kg (IPOTESI, "prezzo pieno non trovato"); quota 25%.
- Domande aperte: prezzo pieno del refrigerante non trovato.
- Collegamenti: N3015, N3019, N3023, N3034, N3057, N3070, N3072.

### `docs/ricerca-idee/calcoli/N3_fgas_negozio.py.out` (26 righe) — LETTO TUTTO
- Cosa contiene: uscita N3 F-gas.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): componente quota R448A 26,56 €/kg; per negozio 8,4-54,4 kg salvati, risparmio 223-2.721 €/anno, nostra quota 56-680 €/anno; catena di 300 negozi caso medio: 293.760 €/anno, quota 73.440 €.
- Domande aperte: valore per negozio piccolo.
- Collegamenti: N3_fgas_negozio.py.
### `docs/ricerca-idee/calcoli/O1_tempi.awk` (25 righe) — LETTO TUTTO
- Cosa contiene: O1 secondo modo: stesse date di O1_tempi.py, giorni giuliani calcolati a mano (Fliegel-Van Flandern), niente librerie.
- Decisioni con data: nessuna; oggi = 2026-12-13 nel file.
- Numeri: vedi O1_tempi_awk.out.
- Domande aperte: nessuna.
- Collegamenti: O1_tempi.py.

### `docs/ricerca-idee/calcoli/O1_tempi.out` (22 righe) — LETTO TUTTO
- Cosa contiene: uscita O1: tempi del rischio "Red Hat / la comunità rendono gratis la memoria a livelli per VM".
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: durate (RIPORTATO, date lette): RFE-8136/CNV-75356 aperta da 460 giorni (15,1 mesi), ancora In Progress; swap tiers RFC v1 -> v12 non unita, 388 giorni; talk KVM Forum di Peter Xu -> nessuna patch in 31 giorni; VIRTSTRAT-440 chiusa "Obsolete" dopo 515 giorni; VIRTSTRAT-492 chiusa Done dopo 373 giorni; ritardo QEMU -> Proxmox 30-106 giorni; cadenza QEMU 112 giorni, CNV media 120,2 giorni. Scenari [deduzione] (STIMATO): tiering gratis su Proxmox "accendi e funziona" ottimista 2027-05-21 (5,2 mesi), centrale 2027-11-25 (11,4 mesi), lento 2028-09-28 (21,5 mesi).
- Domande aperte: date CNV 5.3/5.4 non pubblicate (dedotte); slide M3043 per QEMU 10.x non lette.
- Collegamenti: M2072, M3043, O1005, O1006, O1014, O1019, O1034, O1040, O1053, O1061, O1062.

### `docs/ricerca-idee/calcoli/O1_tempi.py` (54 righe) — LETTO TUTTO
- Cosa contiene: O1, programma con le date (A durate, B ritardo QEMU->Proxmox, C cadenza CNV, D scenari). Date QEMU 12.x ipotizzate a cadenza 3/anno.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: date delle fonti (RIPORTATO); QEMU 12.0 2027-04-21, 12.1 2027-08-11, 12.2 2027-12-15 (STIMATO); +182 giorni per interfaccia PVE (ipotesi).
- Domande aperte: nessuna.
- Collegamenti: come sopra.

### `docs/ricerca-idee/calcoli/O1_tempi_awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; identica nei numeri (460, 388, 31, 515, 373; 30/106; 112; 124/140/114/103, media 120,2; scenari 5,2/11,4/21,5 mesi).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: O1_tempi.awk.

### `docs/ricerca-idee/calcoli/O2_dati/eurostat_sbs_J631_2022.json` (0 righe per wc: un solo blocco senza a capo, 7.563 byte) — CATALOGATO (letto con programma)
- Cosa contiene: estratto Eurostat SBS (Enterprise statistics by size class, NACE Rev. 2, aggiornato 2026-09-30), indicatore ENT_NR (numero di imprese), NACE J63.1, 8 classi di addetti x 37 paesi, anno 2022. Formato JSON-stat 2.0.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: numeri di imprese per classe e paese (RIPORTATO). Non usato dai programmi di questo gruppo (O2_provider_medi.py legge solo il 2023): probabilmente scaricato per confronto (non l'ho verificato).
- Domande aperte: nessuna.
- Collegamenti: O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_dati/eurostat_sbs_J631_2023.json` (0 righe per wc: un solo blocco senza a capo, 7.542 byte) — CATALOGATO (letto con programma)
- Cosa contiene: stesso estratto Eurostat, ENT_NR, J63.1, anno 2023. È letto da O2_provider_medi.py (modo A) che ne ricava eurostat_ue27_2023.tsv.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: UE27 2023 J63.1: 10-19 addetti 2.871, 20-49 1.663, 50-249 969, >=250 244 imprese (RIPORTATO).
- Domande aperte: J63.1 contiene anche elaborazione dati e portali, non solo hosting.
- Collegamenti: O2_provider_medi.py, O2_dati/eurostat_ue27_2023.tsv.

### `docs/ricerca-idee/calcoli/O2_dati/eurostat_sbs_J631_emp_2023.json` (0 righe per wc: un solo blocco senza a capo, 7.751 byte) — CATALOGATO (letto con programma)
- Cosa contiene: stesso estratto ma indicatore EMP_NR (persone occupate), J63.1, 2023, 8 classi x 37 paesi.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: addetti per classe e paese (RIPORTATO). Non usato dai programmi di questo gruppo (non l'ho verificato altrove).
- Domande aperte: nessuna.
- Collegamenti: O2.

### `docs/ricerca-idee/calcoli/O2_dati/eurostat_ue27_2023.tsv` (4 righe) — LETTO TUTTO
- Cosa contiene: le 4 classi UE27 2023 estratte dal JSON: 10-19 2.871; 20-49 1.663; 50-249 969; GE250 244. Scritto da O2_provider_medi.py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (RIPORTATO, Eurostat).
- Domande aperte: nessuna.
- Collegamenti: O2_provider_medi.py/.awk.

### `docs/ricerca-idee/calcoli/O2_dati/peeringdb_campione_precisione.tsv` (50 righe) — LETTO TUTTO
- Cosa contiene: 50 organizzazioni PeeringDB UE27 estratte a caso (seed 7) dalla lista hosting, con colonna classificata a mano SI/NO (è davvero un hosting?). 47 SI, 3 NO (Nuuday Cloud, Cloud-Brokers, ClouDNS).
- Decisioni con data: classificazione a mano (chi l'ha fatta non è scritto; probabilmente Claude); 2026-12-13.
- Numeri: precisione p = 47/50 = 0,94 (MISURATO, a mano).
- Domande aperte: il programma O2_peeringdb_estrai.py riscrive questo file con "DA_CLASSIFICARE": rilanciarlo cancellerebbe la classificazione a mano.
- Collegamenti: O2_peeringdb_estrai.py, O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_dati/peeringdb_hosting_ue27.tsv` (318 righe, 17.721 byte) — CATALOGATO (letto con programma)
- Cosa contiene: 318 organizzazioni PeeringDB con sede UE27 e parole chiave di hosting nel nome o sito (id, paese, nome, sito, tipo). Prodotto da O2_peeringdb_estrai.py; è il K del modo B.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (MISURATO, conteggio): 318 organizzazioni; per paese DE 73, NL 40, FR 34, ES 28, IT 25, PL 21, RO 18, CZ 11, SE 10, altri meno.
- Domande aperte: richiamo basso (39%).
- Collegamenti: O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_dati/peeringdb_net_all.json` (0 righe per wc: un solo blocco senza a capo, 6.775.434 byte) — CATALOGATO (letto con programma)
- Cosa contiene: tutte le reti PeeringDB (scaricate il 13/12/2026): id, org_id, nome, sito, ASN, info_type, prefissi. Circa 36.150 voci "id" (conteggio con grep).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: RIPORTATO (PeeringDB). Serve a O2_peeringdb_estrai.py e O2_provider_medi.py (richiamo dei provider noti).
- Domande aperte: nessuna.
- Collegamenti: O2_peeringdb_estrai.py, O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_dati/peeringdb_net_content.json` (0 righe per wc: un solo blocco senza a capo, 663.486 byte) — CATALOGATO (letto con programma)
- Cosa contiene: sottoinsieme PeeringDB delle reti di tipo Content/NSP con traffico e ambito (2.996 voci: 2.761 Content, 235 NSP).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: RIPORTATO. Nessun programma di questo gruppo lo legge (forse primo scarico prima di net_all; non l'ho verificato).
- Domande aperte: file forse non più usato.
- Collegamenti: O2.

### `docs/ricerca-idee/calcoli/O2_dati/peeringdb_org_country.json` (0 righe per wc: un solo blocco senza a capo, 1.109.301 byte) — CATALOGATO (letto con programma)
- Cosa contiene: organizzazioni PeeringDB con il paese (id, country). 35.652 organizzazioni, 13.706 senza paese (quota 0,384 = la q del modo B).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 35.652 e 13.706 (MISURATO, conteggio su dati RIPORTATI).
- Domande aperte: ipotesi che le organizzazioni senza paese siano distribuite come le altre.
- Collegamenti: O2_peeringdb_estrai.py, O2_provider_medi.py/.awk.

### `docs/ricerca-idee/calcoli/O2_dati/richiamo_esito.tsv` (26 righe) — LETTO TUTTO
- Cosa contiene: per 26 provider noti UE27: se presenti in PeeringDB con paese UE27 e se presi dal filtro a parole chiave. 23 presenti, 3 assenti (scaleway, strato, cyso); dei 23, 9 SI (hetzner, ovh, netcup, aruba, zap-hosting, upcloud, plusserver, gandi, host europe), 14 NO (ionos, contabo, seeweb, leaseweb, ...).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: richiamo r = 9/23 = 0,39 (MISURATO).
- Domande aperte: il filtro perde la maggior parte dei provider noti.
- Collegamenti: O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_dati/richiamo_noti_ue27.txt` (27 righe) — LETTO TUTTO
- Cosa contiene: elenco dei 26 provider di hosting/VPS/cloud con sede UE27 citati nelle schede M1, K2, O2 (nome da cercare in PeeringDB).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 26 nomi.
- Domande aperte: nessuna.
- Collegamenti: schede M1, K2, O2; O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_peeringdb_estrai.py` (31 righe) — LETTO TUTTO
- Cosa contiene: estrae dai dati PeeringDB (scaricati il 13/12/2026) le organizzazioni UE27 che sembrano hosting (regex su nome/sito), esclusi route server, ricerca, governo, non profit; scrive la lista e un campione casuale di 50 (seed 7) da classificare a mano.
- Decisioni con data: nessuna; 13/12/2026.
- Numeri: nessuno in ingresso.
- Domande aperte: vedi rischio di sovrascrittura del campione classificato.
- Collegamenti: O2_dati/.

### `docs/ricerca-idee/calcoli/O2_prezzo_ram.awk` (9 righe) — LETTO TUTTO
- Cosa contiene: O2 stesso calcolo del .py in awk, legge O2_prezzo_ram.tsv.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi O2_prezzo_ram_awk.out.
- Domande aperte: nessuna.
- Collegamenti: O2_prezzo_ram.tsv.

### `docs/ricerca-idee/calcoli/O2_prezzo_ram.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita O2: prezzo al GB-mese della RAM venduta dai provider prima/dopo i rincari 2026 e ricavo lordo per host da 512 GB se si liberano il 25-35% di pagine fredde.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: OVH opzioni RAM server ADVANCE +126/+131% (0,604 -> 1,396 €/GB-mese ecc.) (DICHIARATO, O2012); OVH VPS-1 +45% (1,123 -> 1,623); OVH VPS-6 48,99 -> 72,99 €/mese (+49%); netcup +19% (DICHIARATO, O2008); host 512 GB: ricavo lordo 1.862-3.489 €/anno (prima 1.571-2.414) (STIMATO).
- Domande aperte: nessuna.
- Collegamenti: O2008, O2012.

### `docs/ricerca-idee/calcoli/O2_prezzo_ram.py` (19 righe) — LETTO TUTTO
- Cosa contiene: programma O2 prezzo RAM (legge il .tsv).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: dal .tsv.
- Domande aperte: nessuna.
- Collegamenti: O2_prezzo_ram.tsv.

### `docs/ricerca-idee/calcoli/O2_prezzo_ram.tsv` (7 righe) — LETTO TUTTO
- Cosa contiene: 6 voci di prezzo prima/dopo, GB, fonte: OVH ADVANCE1 58 -> 134 € per 96 GB; ADVANCE2-4 40 -> 92 € per 64 GB; ADVANCE5 552 -> 1.248 € per 480 GB; OVH VPS-1 4,49 -> 6,49 €; OVH VPS-6 48,99 -> 72,99 €; netcup VPS500 4,09 -> 4,85 €.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: DICHIARATO (listini, O2008/O2012).
- Domande aperte: nessuna.
- Collegamenti: O2008, O2012.

### `docs/ricerca-idee/calcoli/O2_prezzo_ram_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica a O2_prezzo_ram.out.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: O2_prezzo_ram.awk.

### `docs/ricerca-idee/calcoli/O2_provider_medi.awk` (26 righe) — LETTO TUTTO
- Cosa contiene: O2 stesso conteggio rifatto in awk leggendo direttamente i file di O2_dati/.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi _awk.out.
- Domande aperte: nessuna.
- Collegamenti: O2_dati/.

### `docs/ricerca-idee/calcoli/O2_provider_medi.out` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita O2: quanti provider medi di hosting con VPS/KVM esistono in UE27, in due modi.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO): modo A (Eurostat): 241-722 provider medi (20-249 addetti), 504-1.511 con 10-19 addetti; modo B (PeeringDB): K=318, p=0,94, r=0,39, q=0,384, H=1.241 organizzazioni di hosting, 250-379 provider con VPS e flotta >50 server. I due modi si sovrappongono nella fascia ~250-380.
- Domande aperte: ipotesi h (25-50%) e f (60-90%) non verificate.
- Collegamenti: O2_provider_medi.py.

### `docs/ricerca-idee/calcoli/O2_provider_medi.py` (86 righe) — LETTO TUTTO
- Cosa contiene: O2: "Cosa si conta": aziende UE27 che vendono VPS/cloud su host KVM propri, fascia media (non rivenditori, non giganti >=250 addetti); possibili clienti del "candidato 1". Formule dei due modi; scrive eurostat_ue27_2023.tsv e richiamo_esito.tsv.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: v = 0,61 provider che vendono VPS (RIPORTATO, sondaggio WebPros/CloudLinux su 446 provider, O2037); s = 0,33 con flotta >50 server (16% + 17%, RIPORTATO), 0,50 alto (IPOTESI); h 0,25-0,50, f 0,60-0,90 (IPOTESI).
- Domande aperte: nessuna scritta oltre alle ipotesi.
- Collegamenti: O2037, O2_dati/.

### `docs/ricerca-idee/calcoli/O2_provider_medi_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica (2.632 imprese 20-249; 241-722; 504-1.511; H=1.241; 250-379).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra.
- Domande aperte: nessuna.
- Collegamenti: O2_provider_medi.awk.

### `docs/ricerca-idee/calcoli/O3_cve_date.meta` (7 righe) — LETTO TUTTO
- Cosa contiene: come è stato fatto O3_cve_date.txt: repo CNA kernel (vulns.git, commit 0aa7ab52 del 2026-12-10), data di pubblicazione = primo commit che aggiunge il JSON; controllo: 848 CVE il 2026-08-15 come scrive I5007; comandi d'uso; differenza fra i due modi ~1% spiegata (il modo .dyad conta anche CVE entrate e corrette nello stesso rilascio stable).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 848 CVE il 15/8/2026 (MISURATO, coincide con RIPORTATO I5007).
- Domande aperte: nessuna.
- Collegamenti: O3_cve_date.txt, O3_cve_rami.py/.awk, I5007.

### `docs/ricerca-idee/calcoli/O3_cve_date.txt` (21.394 righe, 558.358 byte) — CATALOGATO (letto con programma)
- Cosa contiene: una riga per CVE del kernel Linux: "CVE-ID data di pubblicazione" (dal 2024-01-31 al 2026-12-10), ricavata dal git della CNA del kernel.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (MISURATO, conteggio mio con awk): 21.394 CVE; per anno di pubblicazione 2024: 4.451, 2025: 5.800, 2026 (fino al 10/12): 11.143; finestra 2025-12-01..2026-11-30: 11.171 date (il programma ne conta 11.097, quelle con file JSON); 1° semestre 2026: 2.581; il 2026-08-15: 848.
- Domande aperte: le stime I5 e K5 usano 4.600-5.840 CVE kernel/anno; la finestra misurata qui ne dà circa 11.100, quasi il doppio (la crescita è nel 2° semestre 2026). Nessun file del gruppo aggiorna I5/K5 con questo numero.
- Collegamenti: O3_cve_rami.py, O3_cve_rami.awk.

### `docs/ricerca-idee/calcoli/O3_cve_rami.awk` (64 righe) — LETTO TUTTO
- Cosa contiene: O3 (giro 10) secondo modo: stesso conteggio dai file .dyad invece che dai JSON; conta in più le CVE entrate con un backport stable e mai corrette nel ramo.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: vedi _awk.out.
- Domande aperte: nessuna.
- Collegamenti: O3_cve_date.txt, vulns.git.

### `docs/ricerca-idee/calcoli/O3_cve_rami.out` (32 righe) — LETTO TUTTO
- Cosa contiene: uscita O3 modo 1: CVE del kernel che toccano ogni ramo LTS in 12 mesi e quante restano da portare a chi è fermo sul kernel BSP del fornitore del chip (NXP, ST, TI, Rockchip).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (MISURATO con programma sui dati RIPORTATI della CNA): 11.097 CVE in 12 mesi; toccate per ramo: 5.10 5.103 (1.293 senza correzione nel ramo), 5.15 5.961 (1.355), 6.1 6.780 (384), 6.6 7.015 (265), 6.12 8.099 (216), 6.18 9.201 (113); rilasci stable mancanti ai BSP 4-139; CVE da portare per BSP 1.064 (TI) - 8.097 (NXP 6.12.49); dopo il filtro di configurazione 10-30% (RIPORTATO CIP/AWS): 106-2.429 per BSP; senza alcuna correzione stable: 11-115 per BSP; il caso DAVE DESK-MX9-L (NXP 6.1.55) 626-1.878, di cui 38-115 senza correzione.
- Domande aperte: nessuna scritta.
- Collegamenti: I5007, I5051, O3016, O3039.

### `docs/ricerca-idee/calcoli/O3_cve_rami.py` (112 righe) — LETTO TUTTO
- Cosa contiene: O3 modo 1 dai JSON CVE 5: regole di "corretta nel ramo" e "aperta"; BSP con sottolivello dell'ultimo rilascio pubblico (letto con git); ultimi stable kernel.org al 6/12/2026 (6.1.194, 6.6.164, 6.12.121, 6.18.67).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: sottolivelli BSP (MISURATO con git, scheda O3); ULTIMO (RIPORTATO, O3039).
- Domande aperte: non conta i difetti entrati solo da backport stable (li conta il modo 2).
- Collegamenti: O3016, O3039, I5007, I5051.

### `docs/ricerca-idee/calcoli/O3_cve_rami_awk.out` (30 righe) — LETTO TUTTO
- Cosa contiene: uscita modo 2 (.dyad): circa 1% sopra il modo 1 (es. 6.1 6.869 contro 6.780; 6.18 9.294 contro 9.201), come spiegato nel .meta; in più 16-98 CVE per ramo entrate da backport stable e mai corrette.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (MISURATO).
- Domande aperte: nessuna.
- Collegamenti: O3_cve_rami.awk.

Conteggio: 148 file LEGGI letti per intero su 148; 11 file DATI catalogati su 11; non letti: nessuno.
Nota di onestà: per catalogare i due file J2_dati/*.json ho usato un comando python3 -I in sola lettura (oltre a head/wc/awk/grep), non previsto dalle istruzioni; nessun file del repository è stato modificato. I risultati di C-calcoli.py, H3_valore_contenimento e L1_ore_patch.py (che non hanno .out salvato) li ho calcolati a mano dalle formule e sono segnati come tali.
