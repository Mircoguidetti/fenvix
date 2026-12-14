## Gruppo 22-altri-rami3

Ramo letto: `origin/claude/festive-planck-nqs3n9` (solo con `git show`, nessun checkout). Nessuno dei 193 percorsi esiste sul ramo `claude/agenti` (controllato con `git cat-file -e`): nessun diff da riportare. Tutti i file sono stati aggiunti il 2026-12-14 (primo commit di ognuno, `git log --diff-filter=A`).

Sintesi. Il gruppo è il "laboratorio dei conti" della notte del 14/12/2026 (lavoro autonomo autorizzato da Mirko, registro `notte-14-12.md`). Ogni idea dei giri T, U, V, W, X, Y ha un programma Python (metodo 1) e un programma awk (metodo 2, "indipendente" o, spesso, dichiarato solo controllo aritmetico), con le due uscite salvate. Le idee contate:
- T3 (giro OLIX "libera"): Snowflake→DuckDB per dashboard, uscita da Oracle Java, pentest continui. Esito: valori per cliente piccoli (Snowflake configurato: spesso 0-500 $/anno a noi per dashboard interne).
- U1 (scarsità): software di coordinamento per gruppi GTO olandesi (tetto di potenza di gruppo). Simulazione su dati veri KIT (50 aziende tedesche, 15 min). Fee scesa da 10,8-28 M€ (vecchia stima) a 0,3-1,3 M€/anno sulla sola tariffa: "debole con condizioni". Più PJM PLC e rapporto prezzo RAM/NVMe.
- U2 (architetture storiche): drawback dazi USA (la forma "prepariamo noi + firma il broker a percentuale" è vietata; restano varianti software V1a/V2), deduzioni retailer, EDI/VAN, audit trasporti.
- U3 (pedaggi): passkey al posto degli SMS OTP, App Store web, licenze per core SQL Server/VMware. Deboli.
- V1 (soglie che crollano): rimborso IVA estera UE per PMI; V2 (colli fisici): allacci di gruppo/energy hub NL e studi EHUB; V3 (obblighi UE): CONAI export, EUDR, trasparenza retributiva. Tutte deboli.
- W1 (shock della RAM): valore di 1 GB di RAM tolto netto NVMe, JVM a due heap (idea Java) "candidato forte da provare"; W2 (esperti scarsi): pratiche edilizie/RTI pre-rogito, MDR, farmacovigilanza, studi di rete.
- X2: chi paga per software che libera risorse fisiche (depositi camion, colocation, sale operatorie, frigo).
- Y1-Y3 + "modello unico" (pool/tiering della memoria per provider VPS, concorrente AMD MEXT 3,99 $/GB/anno): RAM allocata ma non usata MISURATA su tracce Google 2011 (49%) e Alibaba 2018 (23%); valore per 100 server 1.399-26.988 $/anno (tetto) con il modello di prezzo unico.
- Le tre revisioni esterne S (pool di memoria tra server) giro 1-3: sempre NON PULITO, nessun verdetto ribaltato; si arriva a "S3 dipende da tre misure (latenza di rete per pagina su KVM, RAM bloccata reale, latenza NVMe del provider)".
- Le istruzioni dei giri Q (prodotti da 5-6 mesi anche con Claude), OLIX e OLIX da zero.
Conclusione che attraversa il gruppo: nessun candidato forte nei giri T, U, V; W1 (JVM a due heap per Spark, 1,3-4,6x meno DRAM, numeri del paper) è l'unico "forte da provare", ed è l'idea Java che Mirko aveva detto di non seguire (poi diventata l'idea attiva nel CLAUDE.md). Mirko la mattina del 14/12 ha fermato tutto tranne il pool.

Nota sulle etichette: i file usano "venditore/dichiarato", "IPOTESI", "[deduzione]", "misurato". Le riporto come DICHIARATO / STIMATO / MISURATO / RIPORTATO; dove la scelta è mia scrivo "(etichetta mia)".

---

### `docs/ricerca-idee/calcoli/T3_oracle_java.awk` (20 righe), `T3_oracle_java.out` (6 righe), `T3_oracle_java.py` (18 righe), `T3_oracle_java_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: T3 idea 3 "uscire da Oracle Java". Canone annuo Oracle Java SE Universal Subscription (listino 1/3/2023, fonte T3015) = dipendenti x prezzo della fascia x 12, e il 25% del primo anno come nostro incasso. L'awk scorre le fasce dall'alto; è dichiarato "controllo dell'aritmetica, non metodo con ingresso diverso" (unico ingresso pubblico è il listino; listino PMI T3016 bloccato). Prima mancava lo script awk (rilievo M1), riscritto.
- Decisioni con data: 2026-12-14 (primo commit). Nessuna decisione; correzione al rilievo M1 della revisione T.
- Numeri: fasce 15,00 $ (<1.000) ... 5,25 $ (40-50k) per dipendente/mese (RIPORTATO, listino Oracle). 500 dip. 90.000 $/anno (25% = 22.500); 1.000: 144.000; 3.000: 378.000; 10.000: 990.000; 28.000: 2.268.000 (= esempio del listino, controllo); 45.000: 2.835.000 $/anno (STIMATO, etichetta mia). Sotto 3.000 dipendenti solo indicativo (listino PMI non letto).
- Domande aperte: listino PMI (<3.000) non letto; oltre 50.000 "prezzo su richiesta".
- Collegamenti: fonti T3015, T3016; scheda T3.

### `docs/ricerca-idee/calcoli/T3_pentest.awk` (9 righe), `T3_pentest.out` (12 righe), `T3_pentest.py` (33 righe), `T3_pentest_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: T3 idea 5, pentest continui con agenti per aziende medie europee (NIS2, DORA). Unico ingresso: Horizon3 (TechCrunch 3/8/2026, T3022). Due modi di farsi pagare: prezzo come il sostituto, o 25% della spesa evitata. L'awk è dichiarato "controllo aritmetico, NON indipendente".
- Decisioni con data: 2026-12-14. Giro 3 della revisione (rilievo M3): il modo 2 è "contraddetto dalla fonte" ("Most companies hire human security firms ... those won't disappear", T3022 r.89): il test automatico si aggiunge al pentest umano, spesa evitata forse vicino a zero (deciso dall'autore su rilievo del revisore).
- Numeri: ARR Horizon3 ~100 M$, +120% annuo, 7.200-7.300 clienti (DICHIARATO). ARR per cliente 13.699-13.889 $/anno, con crescita almeno 30.556 $ (STIMATO). Modo 1: 33-73 clienti per 1 M$/anno; modo 2: 131-292 clienti, a noi 3.425-7.639 $/cliente (STIMATO).
- Domande aperte: tariffe pentest umani in Europa (T3023 bloccata); mediana per cliente ignota.
- Collegamenti: T3022, T3023.

### `docs/ricerca-idee/calcoli/T3_snowflake_bi.awk` (20 righe), `T3_snowflake_bi.out` (59 righe), `T3_snowflake_bi.py` (81 righe), `T3_snowflake_bi_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: T3 idea 1, spostare le query di dashboard/BI da Snowflake a DuckDB. Metodo A dall'alto (spesa x quota BI x quota instradabile x risparmio per query x 25%), metodo B dal basso (ore warehouse X-Small x prezzo credito meno VM DuckDB), più tetto mondiale dai ricavi Snowflake.
- Decisioni con data: 2026-12-14; ricavi corretti al giro 2 (6,232 → 6,23 mld $).
- Numeri: spesa tipica 50-100 k$/anno, matura ~300 k$ (DICHIARATO, Greybeam T3012); 54% query instradabili (MISURATO da terzi su un account di prova, T3036) / 80-90% (DICHIARATO); risparmio per query 80-95% (DICHIARATO MotherDuck); VM DuckDB 0,75 $/h (ipotesi del blogger); 15.129 clienti Snowflake, ricavi FY2027 6,23 mld $ (RIPORTATO T3033). Quota BI 30-50%, 1-4 warehouse, 2-3 $/credito (STIMATO, ipotesi). A noi: spesa 100k 3.240-10.094 $/anno; metodo B 0-24.300; tetto mondiale al 25% 0,20-0,63 mld $; 99-309 clienti per 1 M$ (STIMATO).
- Domande aperte: prezzo credito 2 $ non letto su pagina; quota BI ipotetica.
- Collegamenti: T3012, T3025, T3027, T3033, T3036; superato da `T3_snowflake_configurato.*`.

### `docs/ricerca-idee/calcoli/T3_snowflake_configurato.awk` (60 righe), `T3_snowflake_configurato.out` (35 righe), `T3_snowflake_configurato.py` (117 righe), `T3_snowflake_configurato_awk.out` (20 righe) — LETTO TUTTO
- Cosa contiene: T3 idea 1 rifatta per un cliente GIÀ configurato (rilievo A3): conta solo il risparmio che resta dopo AUTO_SUSPEND 60 s, X-Small e result cache. Python = formule chiuse; awk = simulazione evento per evento (generatore Park-Miller). Giro 2 (M3): motore DuckDB al secondo (MotherDuck 0,25 $/CU-ora) e result cache non garantito (rho = 1/0,5/0). Correzione trovata confrontando con l'awk (caso dati 1 volta al giorno: 0,2 → 0,6 crediti).
- Decisioni con data: 2026-12-14. "Per la regola severa conta solo il risparmio che resta DOPO la configurazione" (autore, su rilievo A3).
- Numeri: minimo 60 s a ogni ripresa (RIPORTATO doc Snowflake T3027); esempio 10 query x 4 s, 12 refresh/ora (DICHIARATO MotherDuck T3025); configurazione toglie da sola 20-40% (DICHIARATO). Risultati (STIMATO): dashboard interna dati ogni 5 min 58,7 crediti/mese, a noi 0-132 $/anno con VM o 282-510 $/anno con motore al secondo; dati ogni ora o 1 volta al giorno con cache: 0; esterna 24/7 1-20 query/min a noi 1.213-7.920 $/anno; metodo A' spesa 100k a noi 1.944-8.075 $/anno (124-514 clienti per 1 M$; con VM sempre accesa 155-3.086); spesa 300k 5.832-24.225. Python e awk coincidono (scarti di pochi $).
- Domande aperte: costo della sincronizzazione verso DuckDB non contato (risparmio vero più basso); rho senza fonte; prezzo interactive warehouse non verificato (R2006 bloccata).
- Collegamenti: T3025, T3027, T3036, T4002, R2005, R2006.

### `docs/ricerca-idee/calcoli/U1_gto_fee_formula.out` (37 righe), `U1_gto_fee_formula.py` (71 righe) — LETTO TUTTO
- Cosa contiene: U1, metodo A (formula con numeri delle fonti) per la fee del software di coordinamento c-EMS per gruppi GTO olandesi (lo compra il groepsgemachtigde). Conta solo i kW tolti OLTRE la diversità naturale. Due usi alternativi: tariffa (70,32 €/kW/anno Liander MS 2026) o crescita (kW sotto il Groeps-GTV, valutati 60 €/kW/anno dai gestori o batteria evitata 312-500 €/kW/anno). Più costo stimato CE Delft.
- Decisioni con data: 2026-12-14. Revisione giro 2 (G2-1): A e B non sono indipendenti sul parametro che decide (delta = phi); i valori 5,2% e 7,1% (U5020) misurano altro: corretto.
- Numeri: kWcontract 2,29 + kWmax 3,57 €/kW/mese (RIPORTATO Liander U1022); r_nat 0,826 (gestori, dati giudicati non rappresentativi dall'ACM) e 0,95 (Bergeijk, parte interessata) (RIPORTATO); delta 5,2/7,1/15,3% (STIMATO, ipotesi); hub 7,9 aziende (3.800/480, RIPORTATO U1028), 200/400 kW (ipotesi); 500 hub obiettivo 2030. Fee tariffa x500 hub da 0,6 a 10,2 M€/anno; crescita fino a 72,7 M€ (STIMATO, tetti lordi). CE Delft hub+GTO 10-20 €/MWh, sturing 20-60 €/MWh (RIPORTATO, stima non listino).
- Domande aperte: delta non misurato su un gruppo reale; canone Liander FlexPlus non pubblico.
- Collegamenti: U1022, U1028, U1033, U5006, U5007, U5008, U5020, R5001, R5011; `U1_gto_fee_sim.py`, `U1_gto_fee_giro2.py`.

### `docs/ricerca-idee/calcoli/U1_gto_fee_giro2.awk` (28 righe), `U1_gto_fee_giro2.out` (24 righe), `U1_gto_fee_giro2.py` (77 righe), `U1_gto_fee_giro2_awk.out` (15 righe) — LETTO TUTTO
- Cosa contiene: U1, risposta alla revisione giro 2 (G2-1...G2-6, G2-14). Valore di 1 kW di crescita diviso bolletta per kW; batteria "equivalente" dai rapporti della simulazione; fee tariffaria in funzione di phi (A formula, B simulazione); EMS senza previsione = 62-67% del taglio di B; base 500 o 250 hub. L'awk legge il CSV della simulazione e fa i conti mese per mese.
- Decisioni con data: 2026-12-14. Il caso basso = B x 0,62; si usa anche la base 250 hub ("ruim de helft" punta al GTO).
- Numeri (STIMATO salvo dove detto): KV Flex 60/90/120 €/kW/anno = 0,85-1,71 x bolletta (RIPORTATO prezzi U5007); batteria equivalente 78-171 €/kW/anno; tariffa per hub 7,9x200 kW: phi 5% 4.702 €, 10% 8.485, 15% 10.536 €/hub (da simulazione su dati MISURATI KIT); fee x500 0,59-1,32 M€; x250 0,29-0,66 M€; EMS senza previsione x250 0,18-0,41 M€. Crescita: fee x500 0,66-3,17 M€. Vecchie stime 10,8-28 M€ erano 10-47 volte la base tariffaria.
- Domande aperte: phi resta un'ipotesi; prezzo 420 €/kWh (RVO/HaskoningDHV RI006).
- Collegamenti: `U1_gto_fee_sim.csv`, REV_U1_giro2_previsione.out, U1022, U5006-U5008, RI006, U1028.

### `docs/ricerca-idee/calcoli/U1_gto_fee_sim.csv` (13 righe), `U1_gto_fee_sim.out` (50 righe), `U1_gto_fee_sim.py` (178 righe) — LETTO TUTTO
- Cosa contiene: U1 metodo B, simulazione su profili veri (KIT Zenodo 3899018, 15 min, aziende industriali tedesche): gruppi casuali di N=8 o 20 aziende, picco naturale contro picco coordinato con una "batteria virtuale" phi x picco per 2 ore (bisezione della soglia mensile, conosce il mese intero = MASSIMO). Il CSV riassume le mediane per caso e phi.
- Decisioni con data: 2026-12-14. Colonna LG 28 del 2017 tolta perché identica a LG 27 (verificato). Seme 20261214.
- Numeri (MISURATO dalla simulazione su dati veri; tariffa RIPORTATA): sha256 dei due CSV registrati. Rapporto naturale annuo mediano 0,856 (2016 N=8), 0,798 (N=20), 0,764 (2017 N=8), 0,709 (2017 N=20). Risparmio naturale 8,15-15,70 €/kW/anno (12-24% della voce kW). Coordinamento phi 5/10/15%: 2,49-7,14 €/kW/anno; kW liberati 3,5-10,4% della somma dei picchi. Hub 7,9x200 kW: tariffa 4.702-10.536 €/anno, fee x500 0,59-1,32 M€; crescita (batteria 312-500 €/kW/anno) fee x500 2,6-9,2 M€ (poi rivista nel giro 2). Indizi su phi: Lage Weide "10-15% extra" (DICHIARATO dal coordinatore), Fluvius -26 kW su 828 (simulazione RIPORTATA).
- Domande aperte: phi non verificato; il metodo B è un massimo (conosce il futuro).
- Collegamenti: `dati_U1_kit/*`, RI001, RI005, R5007, U1022, R5001; lab/gto-picco.

### `docs/ricerca-idee/calcoli/U1_gto_risparmio.awk` (16 righe), `U1_gto_risparmio.out` (13 righe), `U1_gto_risparmio.py` (62 righe), `U1_gto_risparmio_awk.out` (11 righe) — LETTO TUTTO
- Cosa contiene: U1 calcolo 1 (prima versione): risparmio sulle voci di potenza di un hub GTO da 20 aziende x 400 kW, in funzione di f = picco di gruppo / somma picchi, con e senza fattore di correzione 1,21, e fee 25% x 500 hub. Awk = somma azienda per azienda e mese per mese.
- Decisioni con data: 2026-12-14. Nessuna; versione poi superata dai metodi A/B (che tolgono la diversità naturale dalla fee).
- Numeri: costo individuale 562.560 €/anno (STIMATO); risparmio da 0 (f 0,83 con 1,21) a 281.280 €/anno (f 0,50); fee x500 da 0 a 35,16 M€/anno (STIMATO). Pareggio con 1,21: f < 0,826. Fattore 1,21 proposto dai gestori 2024 (RIPORTATO U1033; "non verificato che sia nel codice finale"; nel registro notte: ACM non l'ha adottato).
- Domande aperte: 400 kW e f ipotetici.
- Collegamenti: U1016, U1022, U1028, U1033, U1034.

### `docs/ricerca-idee/calcoli/U1_pjm_plc.awk` (4 righe), `U1_pjm_plc.out` (3 righe), `U1_pjm_plc.py` (18 righe), `U1_pjm_plc_awk.out` (1 riga) — LETTO TUTTO
- Cosa contiene: U1 calcolo 2, valore del taglio della Peak Load Contribution (5 ore di picco estive) in PJM per uno stabilimento.
- Decisioni con data: 2026-12-14. Nessuna.
- Numeri: prezzo capacità 2028/29 325 $/MW-giorno (RIPORTATO U1014) = 118.625 $/MW-anno (uguale a Enel, U1013); dettaglio ~110.000 $/MW-anno (DICHIARATO Enel). PLC 3 MW, taglio 30%, fee 25% (ipotesi): risparmio 106.762 $/anno, fee 26.691 (awk con 110k: 99.000 e 24.750) (STIMATO).
- Domande aperte: taglio 30% ipotetico.
- Collegamenti: U1013, U1014.

### `docs/ricerca-idee/calcoli/U1_ram_nvme_rapporto.awk` (6 righe), `U1_ram_nvme_rapporto.out` (4 righe), `U1_ram_nvme_rapporto.py` (19 righe), `U1_ram_nvme_rapporto_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: U1 idea E, correzione NVMe (rilievo U1-9): di quanto la RAM è rincarata rispetto al disco negli acquisti OVHcloud. Se il rapporto sale, tenere in RAM solo i dati caldi vale di più.
- Decisioni con data: 2026-12-14. Revisione giro 2 (G2-15): i due modi del Python sono la stessa operazione; il secondo vero è l'awk. Caso 0,86x (RAM 6x / NVMe 7x) ESCLUSO: il 7x non è di giugno.
- Numeri: indici OVH giugno 2026 (base giugno 2025 = 100): memoria 604, SSD 323, dischi 148 (RIPORTATO U1023 r.211); RAM 6x giugno, 9x settembre, 12x previsione inizio 2027; NVMe 7x data ignota (DICHIARATO da Klaba). Rapporto RAM/disco 1,87x (giugno), 1,29x, 1,71x; 0,86x escluso (STIMATO).
- Domande aperte: data del 7x NVMe.
- Collegamenti: U1023; W1_rapporto_ram_nvme.*.

### `docs/ricerca-idee/calcoli/U2_deduzioni.awk` (13 righe), `U2_deduzioni.out` (8 righe), `U2_deduzioni.py` (37 righe), `U2_deduzioni_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: U2 idea B, recupero delle deduzioni ingiuste dei retailer per fornitori CPG (a percentuale), su un fornitore da 100 M$. Due insiemi di dati in conflitto (indagine CRF 2012 contro venditori). Aggiunto (rilievo R11) il tetto del "sotto soglia" cancellato in automatico.
- Decisioni con data: 2026-12-14.
- Numeri: CRF 2012 (493 aziende): deduzioni 2% delle vendite, 3-5% ingiuste, 70% recuperate (RIPORTATO U2011); 8VC ~10% ingiuste, SPS 20-30% contestate e 40% vinte (DICHIARATO). Fee 25% (ipotesi). Fee a noi: 0 - 45 k$/anno per cliente (CRF mediana 6 k$); sotto soglia 5-15 k$ (tetto) (STIMATO). Il 71% dei rispondenti cancella "meno dell'1%" (letto da grafico: "probabile, non certo").
- Domande aperte: abbinamento etichetta-valore del grafico CRF incerto.
- Collegamenti: U2011, U2013, U2014.

### `docs/ricerca-idee/calcoli/U2_drawback.awk` (17 righe), `U2_drawback.out` (26 righe), `U2_drawback.py` (91 righe), `U2_drawback_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: U2 idea A, versione 2 dopo revisione giro 1 (R6, R7, R8, R12): drawback dazi USA non chiesto ogni anno. Metodo 1 stima specialisti scalata; metodo 2 (altra base dati) riesportazioni Census x aliquota media meno chiesto ufficiale OIG/CBP. Commissioni di mercato e cliente singolo.
- Decisioni con data: 2026-12-14. Per noi la percentuale nella forma "prepariamo noi + broker firma" è vietata (19 CFR 111.36(b), HQ 113715 in H097816). Mostrati sempre due casi con e senza Section 232 (drawback quasi chiuso dal 6/4/2026).
- Numeri: dazi FY2025 195 mld$, IEEPA ~90, 232 almeno 29,5 (RIPORTATO U2032); dazi FY2018 41,3 mld$; drawback chiesto 2018 1.250.507.327 $, media 2011-18 896 M$ (RIPORTATO OIG/CBP); specialisti 3-4 mld$/anno non chiesti (RIPORTATO, stima); riesportazioni 2025 420.840 M$, importazioni 3.414.511 M$ (RIPORTATO Census); tutti i rimborsi doganali FY2025 7,49 mld$ (RIPORTATO Tesoro). Non chiesto (STIMATO): metodo 1 5,5-10,2 mld$/anno; metodo 2 2,3-9,6 mld$; commissioni 10-30% 0,23-3,05 mld$/anno.
- Domande aperte: k (quota riesportazioni con dazi) 0,5-1 non verificato; numero di clienti 50-500 k$ ignoto.
- Collegamenti: U2024, U2032, U2033, U2034, U4022, U4023, J3044; `U2_mercato_software.*`.

### `docs/ricerca-idee/calcoli/U2_edi_freight.awk` (20 righe), `U2_edi_freight.out` (8 righe), `U2_edi_freight.py` (30 righe), `U2_edi_freight_awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: U2 idee C (EDI/VAN a kilo-caratteri contro connessione diretta) e D (audit fatture trasporto, spesa 5 M$), valore per UN cliente. Versione 3 (giro 2, M3/R15): due letture del caso U2017:82 (47.000 $ su 340 spedizioni).
- Decisioni con data: 2026-12-14.
- Numeri: bolletta VAN piccola 120-140 $/mese (RIPORTATO U2007); 0,05-0,50 $/KC (RIPORTATO U2002); caso Orderful 317.150 $/anno → 24-60 k$ (DICHIARATO). Fee a noi: C 390 $ - 73.288 $/anno; D sovrafatturazione 3-10%: 37.500-125.000 $; lettura 1 del caso 13.824-46.078 $, lettura 2 460.784 $ (9,2% della spesa), fee 115.196 $ (STIMATO). Auditor storici 40-50% (DICHIARATO). 1.500 $ medi per fattura (ipotesi).
- Domande aperte: la fonte non dice se le 340 spedizioni sono tutte o solo quelle sbagliate; 3-10% ambiguo (fatture o spesa).
- Collegamenti: U2002, U2007, U2017.

### `docs/ricerca-idee/calcoli/U2_mercato_software.awk` (33 righe), `U2_mercato_software.out` (40 righe), `U2_mercato_software.py` (159 righe), `U2_mercato_software_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: U2 varianti software del drawback, versione 4 (revisione giro 3, M2/M3). V1a = licenza a importatori-esportatori che presentano da sé; V2 = software ai broker a prezzo per pratica. Pratiche/anno in due modi (GAO conteggio, CBP stima), clienti V1a da regola finale CBP 2018 (RM003), controllo dall'alto dai soldi, drawback non chiesto come limite basso (FTZ e oro tolti).
- Decisioni con data: 2026-12-14. Riga V1a: contati solo i ~290 richiedenti con un sistema ACE proprio; buttati i 2.516 dichiaranti PRA e i 9.919 richiedenti.
- Numeri: GAO 35.000 pratiche in 545 giorni = 23.440/anno (RIPORTATO, conteggio); CBP 50.836/anno (RIPORTATO, stima carico di lavoro; 2,17 volte, differenza non spiegata); CargoWise 9,95 $/pratica (DICHIARATO listino); licenze 25-150 k$/anno (DICHIARATO venditore); costo CBP per adeguare un sistema 90.000 $ una volta (RIPORTATO). V2: 0,23-0,51 M$/anno al prezzo verificato; ipotesi 100 $ 2,3-5,1; 1.000 $ 23-51 M$ (STIMATO). V1a: 290 clienti, 2,61 M$ (prezzo CBP) - 7,25-43,5 M$/anno (prezzo venditore) se TUTTI comprassero; esempio 10 clienti 0,25-1,5 M$. Non chiesto: limite basso con soli dati ufficiali 0; parte comune M1/M2 5,5-9,6 mld$ (minimo solo da stima specialisti).
- Domande aperte: quota che comprerebbe da noi non nota; 290 è un'ipotesi CBP; differenza GAO/CBP non spiegata.
- Collegamenti: U2024, U4016, U4022, U4023, U4026, U6008, U6015, U6016, RM003, J3044.

### `docs/ricerca-idee/calcoli/U3_appstore_web.awk` (10 righe), `U3_appstore_web.out` (14 righe), `U3_appstore_web.py` (23 righe), `U3_appstore_web_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: U3 idea B, togliere la commissione App Store con pagamento sul web: ricalcolo dell'esperimento RevenueCat su Dipsea (U3009), soglia di pareggio del web.
- Decisioni con data: 2026-12-14.
- Numeri: utenti 3.127/3.191/3.113, ricavi 9.324/7.865/6.508 $ (RIPORTATO U3009, esperimento del venditore RevenueCat); commissione web 6% (DICHIARATO). Pareggio: il web deve fare almeno 74,5% (Apple 30%) o 90,4% (Apple 15%) del ricavo IAP per utente; osservato 70,1% → il web perde (STIMATO).
- Domande aperte: nessuna scritta.
- Collegamenti: U3009.

### `docs/ricerca-idee/calcoli/U3_corbado_giro2.awk` (13 righe), `U3_corbado_giro2.out` (12 righe), `U3_corbado_giro2.py` (33 righe), `U3_corbado_giro2_awk.out` (11 righe) — LETTO TUTTO
- Cosa contiene: U3 idea C, risposta alla revisione giro 2 (G2-U3-1, -2): livello "passkey-first" per aziende B2C con almeno 1 M OTP SMS/mese; conta solo i login spostati oltre il fai-da-te, al costo B (SMS + sovrapprezzo operatore), quota 20%.
- Decisioni con data: 2026-12-14. Base di costo B (non A, che include la tariffa Verify).
- Numeri: Corbado adozione 50-80%, login passkey 60-90%, fai-da-te 5-10%, "risparmio SMS" 60-90% (DICHIARATO venditore U3018); VicRoads 30% a 7 settimane (DICHIARATO con il venditore U3019); costo B 0,0127 $, A con sovrapprezzi 0,0627 $ (RIPORTATO prezzi U5023, U3015). Punti in più 29-85. A noi: 1 M OTP/mese 8.867-25.990 $/anno; 10 M 88.670-259.896 $/anno (STIMATO).
- Domande aperte: se chi ha la passkey fa login più spesso (non verificato); fai-da-te a 7 settimane non noto.
- Collegamenti: U3015, U3018, U3019, U5023.

### `docs/ricerca-idee/calcoli/U3_licenze_core.awk` (7 righe), `U3_licenze_core.out` (10 righe), `U3_licenze_core.py` (19 righe), `U3_licenze_core_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: U3 idee D/E, pedaggi legati ai core: SQL Server Enterprise contro Standard contro PostgreSQL; VMware con minimo 72 core.
- Decisioni con data: 2026-12-14.
- Numeri: listino 2 core Enterprise 15.123 $, Standard 3.945 $; abbonamento 5.434 / 1.418 $/anno (RIPORTATO via Airbyte, U3030, fonte secondaria). 16 core: differenza Ent→Std 89.424 $; 32 core: 178.848 $ (verifica del "circa 175.000" di U3030); abbonamento 32 core Ent 86.944 $/anno. VMware minimo 72 core (RIPORTATO U3023): server da 8 core paga 9x (STIMATO).
- Domande aperte: hardware, migrazione, supporto PostgreSQL non contati.
- Collegamenti: U3023, U3030.

### `docs/ricerca-idee/calcoli/U3_sms_passkey.awk` (12 righe), `U3_sms_passkey.out` (28 righe), `U3_sms_passkey.py` (30 righe), `U3_sms_passkey_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: U3 idea C, prima versione: spesa annua OTP SMS con Twilio Verify (0,05 $ + 0,0083 $), risparmio per quote di sostituzione, controllo con il caso NHS.
- Decisioni con data: 2026-12-14. Superata da v2 e giro 2.
- Numeri: costo 0,0583 $/OTP (RIPORTATO listino U3015). 100k/1M/10M OTP/mese: spesa 69.960 / 699.600 / 6.996.000 $/anno; incrementale 30%-10% a noi 2.798 / 27.984 / 279.840 $/anno (STIMATO). NHS 1,2 M£ in ~2 anni, 6 M login/mese (RIPORTATO U3016): 0,0167 £/login (rampa lineare, ipotesi); awk con somma mensile 75 M login, 0,0160 £.
- Domande aperte: rampa NHS ipotetica.
- Collegamenti: U3015, U3016, U3018, U3019.

### `docs/ricerca-idee/calcoli/U3_sms_passkey_v2.awk` (15 righe), `U3_sms_passkey_v2.out` (17 righe), `U3_sms_passkey_v2.py` (44 righe), `U3_sms_passkey_v2_awk.out` (12 righe) — LETTO TUTTO
- Cosa contiene: U3 idea C ricalcolata dopo la revisione (U3-1, U3-3, U3-7): tre basi di costo per OTP (A Verify, B SMS+operatore, C solo SMS) e punti di sostituzione 20 (finestre diverse), 50, 85.
- Decisioni con data: 2026-12-14. Il risparmio che dipende da noi è B (o C), perché il cliente può lasciare Verify senza passkey (es. Plivo "$0 Verification fee").
- Numeri: A 0,0583, B 0,0127 (sovrapprezzo medio 0,0044), C 0,0083 $/OTP (RIPORTATO U3015, U5023, U5021); tariffa Verify = 85,8% del costo A. A noi base B: 1 M OTP/mese 6.115-25.990 $/anno; 10 M 61.152-259.896 (STIMATO).
- Domande aperte: se il canone 0,0083 includa già i sovrapprezzi (NON verificato); prezzo passkey dentro Twilio Verify non pubblico.
- Collegamenti: U3015, U3018, U3019, U5021, U5023, REV_U3_sms_verifica.

### `docs/ricerca-idee/calcoli/V1_correzioni.awk` (28 righe), `V1_correzioni.out` (30 righe), `V1_correzioni.py` (65 righe), `V1_correzioni_awk.out` (13 righe) — LETTO TUTTO
- Cosa contiene: V1 correzioni dopo la revisione giro 1 (14/12/2026): agente che prepara le domande di rimborso IVA estera UE (dir. 2008/9/CE) per PMI italiane, a percentuale. Valore delle domande in 3 strade (studio UE V1006, 2016, EU-26), coda sotto 1.000 €, pareggio con richieste di informazioni, confronto con agenzie.
- Decisioni con data: data nel testo 14/12/2026. La sintesi della fonte (109,4 M€) giudicata incoerente col rapporto (31 volte meno della media).
- Numeri (RIPORTATO V1006): 670.157 domande, media 4.900 € (20 amministrazioni), 5.900 (EU-24), approvato >4,2 mld€ = 93,6% del valore, 629.000 approvate su 669.000. Valore (STIMATO): 3,28 / 3,95 / 4,40 / 4,49 / 4,71 mld€. Coda <1.000 €: 87-225 M€ (2-6,8%); commissioni 20% sulla coda 20-45 M€/anno in tutta l'EU-26. Pareggio agente 55-190 € di IVA. Agenzie al 5-10% senza minimo: noi mai meglio; VAT IT 35-50% + minimo 200 £ (DICHIARATO venditore): noi meglio.
- Domande aperte: cambio GBP/EUR 1,15 ipotesi; costo agente 10 € ipotesi.
- Collegamenti: V1006, V1014, V1022, V4001.

### `docs/ricerca-idee/calcoli/V1_giro2.awk` (12 righe), `V1_giro2.out` (9 righe), `V1_giro2.py` (31 righe), `V1_giro2_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: V1 idea 1, correzioni dopo revisione giro 2 (14/12/2026): i livelli di valore che V1006 permette (G2-V1-3) e da quale importo il minimo VAT IT pesa più della percentuale (G2-V1-1), con le tre percentuali VAT IT 30/35/50%.
- Decisioni con data: 14/12/2026. F è una definizione: un solo metodo, nessun secondo modo (dichiarato).
- Numeri: livelli 0,11 / 3,12 / 3,28 / 4,49 / 4,71 mld€ (STIMATO da RIPORTATO V1006); 681.818 domande EU-28; media delle agenzie 2.390 € (fonte ~2.400); awk: 4,02-4,77 mld€. Il minimo 230 € pesa sotto 767 / 657 / 460 € di IVA (STIMATO).
- Domande aperte: fonte incoerente con se stessa (tre livelli molto diversi).
- Collegamenti: V1006, V1014, V1022, V4001, RK004.

### `docs/ricerca-idee/calcoli/V1_soglie.awk` (15 righe), `V1_soglie.out` (16 righe), `V1_soglie.py` (56 righe), `V1_soglie_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: V1 "soglie che crollano", prima versione: IVA estera (valore, soglia agenzia 50% + minimo), EU261 compensazioni non pagate, conciliazioni utenze Italia (ARERA, AGCOM/Co.re.com).
- Decisioni con data: 2026-12-14.
- Numeri: valore domande IVA 3,28 mld€/anno (STIMATO); agente 20% con costo 10 € in pareggio da 50 € (minimo di legge 50 € annuale, 400 trimestrale, RIPORTATO V1002); fatto in casa 80-200 € per domanda (ipotesi 40 €/h). EU261 dovuto 4.362 M€, pagato 2.410 M€ → non pagato 1,95 mld€/anno, pagato 55% (RIPORTATO stima Commissione V1005); awk 1,96. ARERA 25,4 M€ (1.639 € per procedura positiva, 23.748 procedure); telefonia 5,21 M€ 2025; pool commissioni al 20% 6,1 M€/anno (STIMATO).
- Domande aperte: cambio e costo orario ipotetici.
- Collegamenti: V1002, V1005, V1006, V1014, V1016, V1017, V1022.

### `docs/ricerca-idee/calcoli/V2_capacita_evitata.awk` (27 righe), `V2_capacita_evitata.out` (12 righe), `V2_capacita_evitata.py` (50 righe), `V2_capacita_evitata_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: V2 colli fisici (allaccio alla rete): software che dimensiona e documenta allacci flessibili/di gruppo (GTO, energy hub) prima in Olanda. Valore di 1 kW non contrattato, diritto "volledig variabel", kW liberati da limite collettivo 60-80%, BKZ tedesco, mercato studi hub NL, coda USA per controller depositi.
- Decisioni con data: 2026-12-14.
- Numeri: Liander 2026 87,72 / 70,32 / 122,76 €/kW/anno per fascia (RIPORTATO V2028); sito 1.000 kW -50% = 35.160 €/anno (STIMATO, deduzione); hub ipotetico 5.000 kW: 70.320-140.640 €/anno; BKZ 108-154 €/kW, -70% flessibile → 75.600-107.800 € una tantum (RIPORTATO/STIMATO); studi 480 iniziative 19,5-32,9 M€ una tantum; budget 9,6 M€ → 190-320 hub (RIPORTATO V2040); PG&E 100 MW / 3,6 MW = 28 depositi, ComEd 67.
- Domande aperte: hub ipotetico; poi corretto dalla revisione (critico su V2).
- Collegamenti: V2002, V2010, V2013, V2016, V2028, V2029, V2039, V2040, V2042.

### `docs/ricerca-idee/calcoli/V2_correzioni.awk` (32 righe), `V2_correzioni.out` (14 righe), `V2_correzioni.py` (55 righe), `V2_correzioni_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: V2 idea 1, correzioni dopo revisione giro 1 (14/12/2026): separa il valore che arriva FIRMANDO il GTO (non nostro) dal valore che dipende dal software (parte tecnica degli studi, una tantum), mercato degli studi dal fondo EHUB 9,6 M€. L'awk simula domanda per domanda l'esaurimento del fondo.
- Decisioni con data: 14/12/2026. Il valore del GTO "NON è valore del nostro software" (autore). Nota giro 2 (G2-V2-4, accettato): il caso Bergeijk dell'awk non è indipendente. Corretto giro 2: massimo scan+studio 50.500 €/hub → 190-384 hub nuovi, non 229-384.
- Numeri: 1 kW ceduto 27,48 (solo kWcontract) o 70,32 €/anno (RIPORTATO tariffa); hub medio 1.583 kW: GTO 4.351-44.536 €/anno, per azienda 550-5.626 € (STIMATO); costo studio nuovo hub 35.714-60.000 €, ampliamento 62.500-80.000 € (dedotto dai limiti del sussidio); quota tecnica Brabant 16,7% (RIPORTATO V4004, 10.000 su 60.000); parte tecnica per giro 1,4-7,2 M€; simulazione awk ~185 studi nuovi + 71 ampliamenti, parte tecnica 2,6 M€ (STIMATO; mix IPOTESI).
- Domande aperte: Bergeijk 2,8 MW è un esempio ("Stel dat").
- Collegamenti: V2010, V2028, V2039, V2040, V2042, V4004, R5001, R5011, RE001; `V2_giro2.*`.

### `docs/ricerca-idee/calcoli/V2_giro2.awk` (26 righe), `V2_giro2.out` (16 righe), `V2_giro2.py` (54 righe), `V2_giro2_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: V2 idea 1 dopo revisione giro 2 (14/12/2026): software per scan e parte tecnica degli studi energy hub/GTO. Metodo 1 dal fondo EHUB (9,6 M€); metodo 2 (awk) dal numero di hub che devono nascere (500 nel 2030, 8 GTO firmati) e kW per azienda da un'altra fonte (coda nazionale V2008).
- Decisioni con data: 14/12/2026. Quota Brabant 16,7% presa come MINIMO; scenario 25% = 1 aspetto su 4 (ipotesi).
- Numeri: domande finanziabili 190-384; scan 113-288 per giro; software per giro 3,0-4,8 M€ (minimo) o 4,0-6,5 M€ (scenario 25%) (STIMATO, tetti per giro: RE001 dice che il fondo "niet volledig zal worden benut"); coordinamento sul kWmax 42,84 €/kW/anno; hub medio -5/-10%: 3.392-6.783 €/anno. Awk: 62-123 studi per giro, parte tecnica 0,62-1,23 M€; coda 650 kW per richiesta (9.131 MW / 14.044, RIPORTATO V2008) → 1.787-7.147 € per azienda.
- Domande aperte: quota del fondo in scan e mix ipotetici; tariffa Enexis non verificata.
- Collegamenti: RE001, V2008, V2028, V2042, V4004, R5001, R5011.

### `docs/ricerca-idee/calcoli/V3_correzioni.awk` (21 righe), `V3_correzioni.out` (19 righe), `V3_correzioni.py` (39 righe), `V3_correzioni_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: V3 idea D (CONAI export: esenzione/rimborso del contributo ambientale sugli imballaggi esportati, PMI italiane, fee 30% sul recupero in più) e idea A (EUDR), dopo revisione giro 1. Contributi PER MATERIALE 2026 invece del forfait 110 €/t (che vale solo per chi importa imballaggi pieni).
- Decisioni con data: 2026-12-14. Corretto giro 2 (G2-V3-1): plastica B1.2 304 €/t e B2.2 856 €/t dal 1/10/2026 (prima 228 e 724).
- Numeri: contributi vetro 40, legno 9, acciaio 5, alluminio 12, carta 45 €/t (RIPORTATO BDO V4005, consulente; conai.org 403). CAC medio 57 / 288 / 280 €/t per vino / alimentare secco / PET (STIMATO, mix ipotetico). Fee a noi 256-25.947 €/anno per cliente (200-500 t, export 30-60%) (STIMATO). EUDR: prezzo di mercato 79,8 €/DDS (DICHIARATO TradeAware 3.990 €/50 DDS); manuale 1-3 h x 35 €: fee 525-1.575 €/anno.
- Domande aperte: quota oggi non chiesta (25% o 100%) ipotesi; tonnellate e mix ipotetici.
- Collegamenti: V3012, V3035, V4005.

### `docs/ricerca-idee/calcoli/V3_valore_per_cliente.awk` (7 righe), `V3_valore_per_cliente.out` (11 righe), `V3_valore_per_cliente.py` (45 righe), `V3_valore_per_cliente_awk.out` (10 righe), `V3_valore_per_cliente_casi.txt` (10 righe) — LETTO TUTTO
- Cosa contiene: V3 prima versione, valore per cliente di tre obblighi UE/Italia 2026-2028: trasparenza retributiva (Italia, ≥150 dipendenti, primo report 7/6/2027), EUDR, CONAI. Il file casi.txt è l'input dell'awk (righe PAY/PAYMIN/EUDR/CONAI).
- Decisioni con data: 2026-12-14. Fee 30% (ipotesi).
- Numeri: report divario retributivo 379-890 €, valutazione congiunta 1.180-2.266 € (RIPORTATO stima Commissione V3023); fee 114-947 €/anno; EUDR fee 525-1.575; CONAI (forfait 110 €/t o 228 €/t) fee 1.980-20.520 €/anno (STIMATO; poi corretto in V3_correzioni).
- Domande aperte: numero di clienti non verificato.
- Collegamenti: V3012, V3023, V3035.

### `docs/ricerca-idee/calcoli/W1_rapporto_ram_nvme.awk` (17 righe), `W1_rapporto_ram_nvme.out` (27 righe), `W1_rapporto_ram_nvme.py` (43 righe), `W1_rapporto_ram_nvme_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: W1 giro 2: il GB di RAM è rincarato più dell'SSD/NVMe da metà 2025? Fonte per fonte, senza mescolare: OVH, VDURA Flash Volatility Index, TrendForce (catena trimestrale), controllo della catena contro Klaba (rilievo C7), rapporti assoluti. Awk con somme di logaritmi.
- Decisioni con data: 2026-12-14.
- Numeri: OVH RAM/SSD 1,87, RAM/HDD 4,08 (RIPORTATO indici); RAM x6,04 / NVMe x7 = 0,86 (data del 7x ignota). VDURA SSD 30 TB: 3.460 $ (3Q25) → 22.600 $ (3Q26) = x6,53, 0,753 $/GB (DICHIARATO indice di un venditore). TrendForce DRAM 2Q-4Q26 x1,96-2,21, NAND x2,02-2,27 → DRAM/NAND 0,86-1,10 (RIPORTATO). Klaba x9 a settembre e x12 inizio 2027 sono 26-55% sopra la catena TrendForce. Rapporti assoluti RAM:NVMe: Amazon 79:1, contratto/VDURA 28-35:1, Hetzner 30-91:1, AWS 18-25:1, WWT 40:1.
- Domande aperte: basi diverse tra fonti ("indicativo").
- Collegamenti: U1023, W4008, W4010, W4011, W4020, W4021, U1001, U1002, W1001, W1043; `W1_valore_gb_v2.out`.

### `docs/ricerca-idee/calcoli/W1_risparmio_A_v2.awk` (23 righe), `W1_risparmio_A_v2.out` (18 righe), `W1_risparmio_A_v2.py` (34 righe), `W1_risparmio_A_v2_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: W1 giro 2, idea A (JVM a due heap, executor Spark): valore della DRAM tolta, netto NVMe, per 1 TB di RAM degli executor e per due clienti esempio (20x512 GB; esempio AWS EMR su EKS 100 x r5.2xlarge). Awk: conta gli oggetti comprati (istanze, moduli, dischi).
- Decisioni con data: 2026-12-14. Sostituisce la parte A di `W1_risparmio_idee.py`.
- Numeri: riduzione DRAM 17-50% (STIMATO, ipotesi); pubblicato 1,3x-4,6x per Spark ML/grafi con RDD in cache, Parallel GC (RIPORTATO paper W4002; per Spark SQL/ETL e G1 nessuna misura). Cliente (a) 10.240 GB: on-prem 33.809-221.440 $ una tantum; hosting 41.813-185.856 $/anno; cloud NVMe presente 25.259-176.640; da aggiungere 10.278-41.207; EMR Serverless 86.391-259.173 $/anno; quota 30% (STIMATO). Awk cloud -50% 182.488 $/anno on-demand, 78.490 (3 anni).
- Domande aperte: nessuna misura per Spark SQL/ETL e G1; cliente esempio, non vero.
- Collegamenti: W4002, W4012-W4016, W4023; `W1_valore_gb_v2.out`.

### `docs/ricerca-idee/calcoli/W1_risparmio_idee.awk` (13 righe), `W1_risparmio_idee.out` (16 righe), `W1_risparmio_idee.py` (42 righe), `W1_risparmio_idee_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: W1 prima versione: risparmio per cliente tipo di A (JVM a due heap, 20x512 GB), B (tiering KVM/Proxmox tipo VMware VCF 9, 10 host x 1 TB), C (cache Redis su SSD, caso Meesho), D (licenza SAP HANA per GB), NameNode HDFS. Awk dal costo per nodo.
- Decisioni con data: 2026-12-14.
- Numeri: capex 21,31-43,75 $/GB, affitto 15,88-34,49 $/GiB-anno (STIMATO da `W1_valore_gb_ram`). A: on-prem 34.662-207.616 $ (quota 30% 10.399-62.285); cloud 27.102-176.589 $/anno. B: 51.994-207.616 $. C: 255 GB, 5.134-10.196 $. HANA EE ~938-1.000 $/GB + 22% supporto = 206-220 $/GB-anno (RIPORTATO T1006/T1008). NameNode 12-36 GB x2: RAM 511-3.150 $ una tantum (piccolo). WWT 39.000 $/host per 1 TB tolto (RIPORTATO W1043).
- Domande aperte: riduzione Spark "il paper arriva a 8x" (W1030), poi corretto in v2.
- Collegamenti: W1030, W1036, W1039, W1042, W1043, W1044, W1045, T1006, T1008.

### `docs/ricerca-idee/calcoli/W1_valore_gb_ram.awk` (22 righe), `W1_valore_gb_ram.out` (19 righe), `W1_valore_gb_ram.py` (49 righe), `W1_valore_gb_ram_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: W1, valore di 1 GB di RAM server DDR5 non comprato o non affittato nel 2026: metodo 1 acquisto (moduli 64 GB ammortizzati 3-5 anni), metodo 2 affitto AWS (r7i - m7i), controllo con indice OVH. Awk: server intero e regressione su 3 istanze.
- Decisioni con data: 2026-12-14.
- Numeri: Samsung 64 GB 1.240 $ metà 2026 (RIPORTATO W1010), +10-15% 4Q26 (RIPORTATO W1001) → 21,31-22,28 $/GB (STIMATO); WWT 40 $/GB (RIPORTATO); Amazon NEMIX 38,88-43,75 $/GB (MISURATO-letto su listino dettaglio, etichetta mia RIPORTATO). Annuo 4,26-14,58 $/GB-anno. AWS on-demand 34,49 $/GiB-anno, riservata 3 anni 15,88 (STIMATO da listino); regressione awk 31,86 e 15,10. Counterpoint fine 2025 12 $/GB; prezzo implicito giugno 2025 3,53-7,24 $/GB.
- Domande aperte: elettricità, slot, licenze non contati (valore prudente).
- Collegamenti: W1001, W1009, W1010, W1012, W1022-W1025, W1043, U1023.

### `docs/ricerca-idee/calcoli/W1_valore_gb_v2.awk` (45 righe), `W1_valore_gb_v2.out` (50 righe), `W1_valore_gb_v2.py` (106 righe), `W1_valore_gb_v2_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: W1 giro 2 (risposta alla revisione): valore di 1 GB di DRAM tolto NETTO dell'NVMe che lo sostituisce (k = 1-2 GB di NVMe), tre metodi con dati diversi: A prezzo moduli (contratto e dettaglio), B listino Hetzner per componente, C listino AWS (r/m, varianti "d" con NVMe), EMR Serverless; Hetzner AX102 con attivazione (rilievo C9). Awk: catena Counterpoint, pacchetti Hetzner, minimi quadrati su 4 istanze.
- Decisioni con data: 2026-12-14.
- Numeri (STIMATO da listini RIPORTATI): netto on-prem 19,8-43,2 $/GB una tantum; hosting 24,5-36,3 $/GB-anno; cloud NVMe presente 14,8-34,5 $/GiB-anno; EMR Serverless 50,6 $/GB-anno, memoria 45% del costo worker. Da r6id a m6id risparmio 21,4-21,5% dell'istanza; da r6i a m6id 5,8-9,6%. Noleggio Hetzner = 1,8-5,2 volte l'ammortamento; 7-20 mesi pagano il modulo. AX102: +113% (12 mesi), +136% (36 mesi). Awk: Counterpoint catena 23,57-26,54 $/GB (limite basso, manca 1Q26).
- Domande aperte: +10-15% 4Q26 della DRAM convenzionale applicato al server (IPOTESI); variazione 1Q26 senza fonte.
- Collegamenti: W1009, W1010, W1012, W1023, W1024, W1027, W1029, U1001, W1001, W4012-W4017, W4020, W4021, W4023.

### `docs/ricerca-idee/calcoli/W2_edilizia.awk` (9 righe), `W2_edilizia.out` (9 righe), `W2_edilizia.py` (33 righe), `W2_edilizia_awk.out` (8 righe) — LETTO TUTTO
- Cosa contiene: W2 idea B prima versione: pre-istruttoria agentica delle pratiche edilizie (firmano progettista e dirigente comunale). Effetto misurato del pre-controllo AI a Honolulu (CivCheck) e mole dei condoni pendenti contro le scadenze.
- Decisioni con data: 2026-12-14.
- Numeri: Honolulu cicli 3,4→1,4 (-59%), giorni 73→32,5 (-55%), correzioni -67% (RIPORTATO W2006); Denver 4,6 M$ su 5 anni = 920 k$/anno; GreenLite -50% giorni (DICHIARATO). Condoni 4,2 M (Sogeea 2019) o 3,0 M (stima recente) (RIPORTATO W2021); ore 2-8 per pratica (ipotesi) → 7.500-42.000 persone per chiudere in 6 mesi; Torre del Greco 10.000 pratiche → 25-100 persone (STIMATO).
- Domande aperte: ore per pratica senza fonte.
- Collegamenti: W2006, W2021, W2028.

### `docs/ricerca-idee/calcoli/W2_edilizia_v2.awk` (29 righe), `W2_edilizia_v2.out` (11 righe), `W2_edilizia_v2.py` (43 righe), `W2_edilizia_v2_awk.out` (14 righe) — LETTO TUTTO
- Cosa contiene: W2 idea B versione 2 dopo revisione giro 1: B divisa in B-progettisti (pre-controllo e ricostruzione dello stato legittimo prima del rogito) e B-comuni (triage condoni, solo se la legge passa). Peso dei PdC a Bologna, persone per bozza di condono, verifiche pre-rogito OMI x prezzi pubblici. Awk: velocità storica dei condoni a Bologna, accessi agli atti.
- Decisioni con data: 2026-12-14 (B divisa: commit "16 accettati, 1 in parte").
- Numeri: Bologna 2017-2025 PdC 0,93% dei titoli, CILA 65,7%, SCIA 33,4% (RIPORTATO W3013); condoni 1.719-37.284 persone secondo bozza (STIMATO); compravendite 766.757 (RIPORTATO OMI 2025) x 450-900 € = 345-690 M€/anno tetto; ER+Toscana 119.914 x 450-650 = 54-78 M€ "già spesi se la frase del venditore è vera" (CRIF RES, DICHIARATO). Awk: Bologna condono 1985 3.877 pratiche/anno; servirebbero 258-2.198 volte quella velocità; accessi agli atti 2,61 per compravendita.
- Domande aperte: quota di compravendite che fa la verifica NON verificata; quota vincolata 25% da giornale.
- Collegamenti: W2021, W3001, W3003, W3010, W3011, W3013, W3015, W3022, W3023, W3026.

### `docs/ricerca-idee/calcoli/W2_fv.awk` (2 righe), `W2_fv.out` (4 righe), `W2_fv.py` (8 righe), `W2_fv_awk.out` (4 righe), `W2_fv_v2.awk` (5 righe), `W2_fv_v2.out` (2 righe), `W2_fv_v2.py` (9 righe), `W2_fv_v2_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: W2 idea D, farmacovigilanza (lavorazione agentica dei casi ICSR per aziende farmaceutiche medie, firma il QPPV). v1: ore sui casi FAERS; v2 (rilievo D2): solo valore PER CASO, perché il totale FAERS conteneva anche le grandi aziende (fuori dalla riga "a chi"); awk v2 con un secondo venditore (Graph AI).
- Decisioni con data: 2026-12-14. Mercato delle aziende medie "non calcolato" (casi non trovati).
- Numeri: 2,5 M casi FAERS (RIPORTATO via Capgemini); 4-8 h → 0,5 h (DICHIARATO Capgemini, "fino a"); v1 300-1.200 M€ → 38-75 M€ (STIMATO). v2: fino a 7,5 h/caso = fino a 225-450 €/caso; Graph AI "da oltre 3 h a meno di 10 min" = oltre 85-170 €/caso (DICHIARATO). Costo orario 30-60 € (ipotesi).
- Domande aperte: quanti casi fanno le aziende medie (NON TROVATO).
- Collegamenti: W2011, W2029.

### `docs/ricerca-idee/calcoli/W2_giro2.awk` (61 righe), `W2_giro2.out` (18 righe), `W2_giro2.py` (76 righe), `W2_giro2_awk.out` (21 righe) — LETTO TUTTO
- Cosa contiene: W2 risposta alla revisione giro 2. B-progettisti: agente che ricostruisce lo stato legittimo e prepara la RTI (si conta la SPESA PER IL SERVIZIO RTI, tetto del lavoro, non la spesa software). A (MDR): valutazioni NB nuove in 12 mesi dopo le scadenze del Reg. 2023/607. Condono 1985 Bologna, condoni 2027 per bozza. L'awk legge i numeri MDR direttamente dal file fonte W2005 e usa prezzi di studi singoli.
- Decisioni con data: 2026-12-14. Revisione giro 2: RTI non obbligatoria per legge ma prassi notarile (Bologna dal 1/9/2017).
- Numeri: Bologna 2018 titoli 7.159, accessi/titolo 2,22 (RIPORTATO W3015); RTI ER+Toscana 48,2-77,9 M€/anno (tetto), provincia di Bologna 6,4-10,3 M€ (pavimento) (STIMATO); geometri 1,29 M pratiche, 53% con difficoltà, 132.000 bloccate (DICHIARATO Cassa geometri RP001). MDR 12 mesi: 3.351 domande, 3.697 accordi, 4.230 certificati → 23,9-192,9 M€/anno di spesa NB; TEF 2.300 € 7,7-9,7 M€; Johner 4.900 € 16,4-20,7 M€ (STIMATO da RIPORTATO W2005). Condono 1985: 3.877-4.383 domande/anno; 2027 = 228-366 volte. Persone: 1.719-23.169 (STIMATO). Awk: prezzi studi singoli 718-2.000 € → 86-240 M€ (ER+Toscana).
- Domande aperte: quota reale di RTI fuori da Bologna non verificata; inizio 1/1/2027 ipotesi.
- Collegamenti: W2005, W2016, W2031, W2032, W3013, W3015, W3022, W3023, W3026, W3032, RJ003, RJ012, RP001, RP019, RP024.

### `docs/ricerca-idee/calcoli/W2_mdr.awk` (10 righe), `W2_mdr.out` (11 righe), `W2_mdr.py` (37 righe), `W2_mdr_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: W2 idea A prima versione (MDR/IVDR): pre-verifica agentica del fascicolo tecnico per PMI di dispositivi medici. Domande nuove all'anno (GOG/Commissione), spesa NB, valore di un giro di domande evitato; metodo 2 dall'alto (FTE NB x ore x tariffa).
- Decisioni con data: 2026-12-14.
- Numeri: domande cumulative 19.368 / 27.830 / 31.101 (RIPORTATO W2005); nuove 8.462 (2024), 3.271 (2025); listini NB 7.140-45.600 €, tariffe 255-406,25 €/h (RIPORTATO W2031, W2032); spesa 23-386 M€/anno; Johner 16-41,5 M€ (STIMATO); giro evitato 2.550-16.250 € (ore ipotesi); tetto NB 799-1.273 M€ (ipotesi 40%); 4.897 FTE, 13.619 clienti (RIPORTATO).
- Domande aperte: ore per giro e quota 40% ipotetiche; S#19 abbassato da cambio di conteggio (corretto in v2).
- Collegamenti: W2005, W2016, W2031, W2032.

### `docs/ricerca-idee/calcoli/W2_mdr_v2.awk` (21 righe), `W2_mdr_v2.out` (13 righe), `W2_mdr_v2.py` (30 righe), `W2_mdr_v2_awk.out` (8 righe) — LETTO TUTTO
- Cosa contiene: W2 idea A versione 2 dopo revisione giro 1: metodo 1 = domande presentate (includono le modifiche), 2025 da S#18 annualizzato; metodo 2 (awk) = certificati rilasciati per la prima volta (QMS + prodotto), fonte diversa nello stesso documento.
- Decisioni con data: 2026-12-14. S#19 non usato per cambio di conteggio (W2005 r.432).
- Numeri: metodo 1 2024 8.462, 2025 4.840; spesa 34,6-385,9 M€/anno; pre-verifica 4.900 € = 23,7-41,5 M€; 23.000 € (TEF/Karolinska, indicativo) = 111-195 M€ (STIMATO). Metodo 2: 2.618 (2024), 4.520 (2025); spesa 18,7-206,1 M€; rapporto metodo1/metodo2 3,23 (2024) e 1,07 (2025). Tetto NB 799-1.273 M€ = 648 h per domanda contro listino 18-179 h (il tetto non regge).
- Domande aperte: differenza 2024 tra i due metodi (domande con modifiche e pratiche aperte).
- Collegamenti: W2005, W2016, W2031, W2032, W3032.

### `docs/ricerca-idee/calcoli/W2_rete.awk` (2 righe), `W2_rete.out` (8 righe), `W2_rete.py` (18 righe), `W2_rete_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: W2 idea C, studi di connessione alla rete (agente che prepara dati e rilancia load flow/contingenze con il software del gestore). Dimensione delle code, penali FERC per studi in ritardo, risparmi già ottenuti dai gestori.
- Decisioni con data: 2026-12-14.
- Numeri: Terna 341 GW su 6.097 pratiche = 56 MW medi (RIPORTATO W2014); BFF 830 GW, 100 mld€ → 120 k€ per MW (RIPORTATO W2019); penali FERC 1.000-2.500 $/giorno → 60.000-150.000 $ su 60 giorni (RIPORTATO W2008); E.ON tempi -94% MT, -92% BT; e-distribuzione 65% preventivi piccoli senza tecnico (RIPORTATO W2018).
- Domande aperte: nessun calcolo di ricavo per noi.
- Collegamenti: W2008, W2014, W2018, W2019.

### `docs/ricerca-idee/calcoli/X2_valore.awk` (13 righe), `X2_valore.out` (5 righe), `X2_valore.py` (43 righe), `X2_valore_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: X2, chi paga e quanto per 4 idee di software che libera risorse fisiche: A connessione flessibile per depositi di camion/bus elettrici in California; B sovra-allocazione sicura della potenza in colocation; C allocazione delle sale operatorie; D celle frigo come batteria termica.
- Decisioni con data: 2026-12-14 (lavoro poi fermato da Mirko la mattina del 14/12, come X1/X2 nel registro).
- Numeri: PepsiCo 1 M$ / 18 mesi / 20 camion = 2.778 $/camion/mese (RIPORTATO X2011/X2012); valore sito 1,11 M$, ricavo sito 136.111 $, 9 siti/anno in CA → 1,225 M$/anno (STIMATO; pilot 25 k$ e quota 10% ipotesi). B: <60% della potenza usata (RIPORTATO X2035), 150-210 $/kW/mese (RIPORTATO X2041) → 180-252 k$/anno per MW; NoVA teorico 1,44 mld$/anno. C: 36,5 $/min (RIPORTATO X2024) → 4,38 M$/anno per ospedale da 20 sale (+5% ipotesi). D: bolletta >1 M$ (DICHIARATO), -10% → 25 k$/anno a noi.
- Domande aperte: tutte le quote sono ipotesi.
- Collegamenti: X2005, X2006, X2008, X2011, X2012, X2024, X2033, X2034, X2035, X2041.

### `docs/ricerca-idee/calcoli/Y1_prezzi_mext.awk` (16 righe), `Y1_prezzi_mext.out` (7 righe), `Y1_prezzi_mext.py` (19 righe), `Y1_prezzi_mext_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: Y1, conti sui numeri pubblici di AMD MEXT (tiering DRAM+flash software, concorrente diretto del pool). Awk con ricerche a passi (somme cumulative).
- Decisioni con data: 2026-12-14.
- Numeri (tutti DICHIARATO dal venditore): 3,99 $/GB/anno = 0,3325 $/GB-mese; slide SDC25: 0,625-0,635 $/GB-mese = 7,50-7,62 $/GB-anno sulla memoria totale; deployment interno AMD 601 k$ contro 3,3 M$ per 58 TB → risparmio 81,8%, 10,36 $/GB contro 56,90 $/GB; white paper Azure +39,75% di throughput.
- Domande aperte: base del prezzo MEXT (per GB di DRAM o per GB spostato) non scritta (vedi Y3).
- Collegamenti: RV002, Y1003, Y1014, Y1016, Y1018.

### `docs/ricerca-idee/calcoli/Y2_ram_ferma.awk` (68 righe), `Y2_ram_ferma.out` (11 righe), `Y2_ram_ferma.py` (164 righe), `Y2_ram_ferma_awk.out` (11 righe) — LETTO TUTTO
- Cosa contiene: Y2, RAM ASSEGNATA ma NON usata da tracce pubbliche (limite alto di quanto si può spostare; "non usata" non è "fredda": niente accessi per pagina). Google 2011 (Borg, 2,83 ore, part 0-1 di 500) e Alibaba 2018 (file troncati a 500 MB e 300 MB). I dati scaricati sono fuori dal repo; i comandi di download sono scritti. Awk con percentili per rango, prima request valida e prima mem_size (il Python usa l'ultima).
- Decisioni con data: 2026-12-14 (commit "Y2: RAM non usata 23-49% (Alibaba, Google)").
- Numeri (MISURATO da noi su dati pubblici): Google per task non usata media 64,0%, mediana 71,3%; parco pesato 49,3% (55,0% senza cache non mappata); server memoria libera mediana 51,3%, parco 53,8%. Alibaba contenitori media 19,7%, mediana 8,1%, parco 22,9%; server 11,9% (con batch). Awk: Google parco 44,0% (media per task -0,7%: valori anomali con la prima request), Alibaba identico.
- Domande aperte: mem_util di Alibaba "percentuale di mem_size" è un'ipotesi (documentazione non lo scrive); contenitori, non VM.
- Collegamenti: Y2006, Y2003, Y2004; Y2-ram-ferma-dati-pubblici.md; `Y2_valore_c1.*`.

### `docs/ricerca-idee/calcoli/Y2_valore_c1.awk` (17 righe), `Y2_valore_c1.out` (14 righe), `Y2_valore_c1.py` (52 righe), `Y2_valore_c1_awk.out` (8 righe) — LETTO TUTTO
- Cosa contiene: Y2, valore del candidato 1 (livelli DRAM+NVMe) per un provider VM KVM medio con la quota misurata come LIMITE: GB vendibili in più = p x 51.200 x K/(1-K), K tagliato al limite L (quota di parco non usata più bassa). Legge le quote dalle due uscite di Y2_ram_ferma. Awk: simula server per server a passi di VM da 4 GB.
- Decisioni con data: 2026-12-14. Scelta prudente: L = valore più basso tra parchi e metodi (22,9%).
- Numeri: K da 4,8% (Google) a 32% (Meta) (RIPORTATO RL001/RL002 via RG_quote_misurate), tagliato a 22,9% (MISURATO). 100 server x 512 GB, p = 0,90 (ipotesi), prezzo tetto Hetzner CX23 5,99 €/mese per 4 GB = 17,97 €/GB/anno, a noi 25%. Risultato: 2.323-13.687 GB in più, a noi 10.438-61.487 €/anno per 100 server (tetto di listino) (STIMATO); awk 9.704-61.457.
- Domande aperte: p ipotetico; listino come tetto, non prezzo reale.
- Collegamenti: `Y2_ram_ferma.out`, `Y2_ram_ferma_awk.out`, RG_quote_misurate.py, S3 sez. 6.1, RL001, RL002.

### `docs/ricerca-idee/calcoli/Y3_ram_vps_prezzo.awk` (40 righe), `Y3_ram_vps_prezzo.out` (48 righe), `Y3_ram_vps_prezzo.py` (61 righe), `Y3_ram_vps_prezzo_awk.out` (38 righe) — LETTO TUTTO
- Cosa contiene: Y3, spesa RAM di un provider VPS con N server e confronto di prezzo noi (25% una tantum) contro MEXT 3,99 $/GB/anno, con due basi MEXT (A per GB di DRAM del server, B per GB spostato). Awk in moduli da 64 GB e anno per anno.
- Decisioni con data: 2026-12-14. Revisione Y giro 1 dirà poi "1 critico: due modelli di prezzo diversi in Y2 e Y3" (corretto da `Y_modello_unico`).
- Numeri: prezzi 19,38-43,75 $/GB (RIPORTATO W1010, Y3016, Y3017; +10-15% stima); 512 GB/server (deduzione da HorizonIQ Y3047); vita 5 anni (ipotesi). Spesa RAM 100 server 198-448 k$/anno, 1.000 server 1,98-4,48 M$/anno (STIMATO). Un server, risparmio 10-30%: noi 248-1.680 $ una tantum; MEXT B costa 1,82-4,12 volte noi in 5 anni; pareggio MEXT B 1,21-2,74 anni.
- Domande aperte: base del prezzo MEXT non scritta nelle fonti.
- Collegamenti: W1010, Y3001, Y3016, Y3017, Y3019, Y3047, RV002.

### `docs/ricerca-idee/calcoli/Y_modello_unico.awk` (39 righe), `Y_modello_unico.out` (59 righe), `Y_modello_unico.py` (84 righe), `Y_modello_unico_awk.out` (33 righe) — LETTO TUTTO
- Cosa contiene: risposta alla revisione Y giro 1: UN solo modello di prezzo per Y1, Y2, Y3. Risparmio verificato all'anno = GB liberati IN PIÙ rispetto alla configurazione gratuita (zswap/DAMON/Senpai, misurata nel pilot) x prezzo d'acquisto contrattuale / 5 anni; nostro prezzo 25% di quello. Confronto con MEXT A/B, tetto per 100 server, spesa RAM del provider, aumenti di prezzo 2026 dei provider. Awk: somme mese per mese, bisezione per server, mediana per inserzione.
- Decisioni con data: 2026-12-14 (commit "modello di prezzo unico; tetto 1.400-27.000 dollari/anno per 100 server; manca il guadagno sulla configurazione gratuita").
- Numeri (STIMATO salvo dove detto): prezzo dicembre 24,08-26,29 $/GB (da RIPORTATO W1010, Y3023, Y3019); noi 1,204-1,315 $/GB liberato/anno; MEXT B/noi 3,04-3,31; MEXT A/noi 6,1-33,1. Tetto 100 server (tiering intero, NON ancora il nostro delta) 1.399-26.988 $/anno; solo R=512: 2.798-17.992. Spesa RAM: 100 server 123-404 k$/anno. Aumenti 2026 dei provider (RIPORTATO: Hetzner 30-204%, OVH 40-87%, Leaseweb 7-41%, Scaleway ~2%): mediana 37,5%, quartili 16-87%. Al cliente resta 75% con noi, 17-24% con MEXT B.
- Domande aperte: R (RAM per server) 256-768 GB senza fonte del valore tipico; manca il guadagno sopra la configurazione gratuita (va misurato nel pilot).
- Collegamenti: W1010, Y3001, Y3005, Y3006, Y3008, Y3019, Y3023, Y3045, Y3047, Y2020, W4011, RV002; `Y2_valore_c1`, `Y3_ram_vps_prezzo`.

### `docs/ricerca-idee/calcoli/__pycache__/T1_ritenzione_sens.cpython-313.pyc` (9.452 byte, binario) — CATALOGATO (letto con programma)
- Cosa contiene: bytecode Python 3.13 compilato di `T1_ritenzione_sens.py` (che esiste sul ramo, non nel mio elenco). Con `strings`: docstring "T1-A - SENSIBILITA' del secondo modo (T1_ritenzione.awk) - giro 3 della revisione, rilievo M1": quota del tempo-GPU tolta tenendo la KV in HBM durante le pause degli agenti, al variare di phi (0,25/0,5/1/1,7), HBM (H100 60 GB, B200 160 GB) e banda di ricarica (4 / 35 / 57,5 GB/s); pause 1,1-2,03 s (tracce MORI) e 2-30 s. Percorso compilato `/home/user/fenvix/...`. File generato per errore (cache), non serve a nessun calcolo.
- Decisioni con data: 2026-12-14 (aggiunto per errore insieme ai calcoli).
- Numeri: phi 1,7 = 0,030/0,0176 (RIPORTATO RD002 via RG003). 
- Domande aperte: va tolto dal repository (è cache) [mia osservazione].
- Collegamenti: T1_ritenzione_sens.py, T1_ritenzione.awk, RG003, RD002, T1001, T1003, T2030, R7001.

### `docs/ricerca-idee/calcoli/dati_U1_kit/LoadProfile_20IPs_2016.csv` (35.142 righe, 4.391.689 byte) e `dati_U1_kit/LoadProfile_30IPs_2017.csv` (35.046 righe, 6.320.943 byte) — CATALOGATO (letto con programma)
- Cosa contiene: profili di carico elettrico di aziende industriali tedesche (KIT, Zenodo 3899018, CC-BY 4.0), media in kW ogni 15 minuti per un anno. Separatore ";", prima riga di titolo, poi "Time stamp;LG 1...LG 20" (2016, 21 colonne) e "LG 01...LG 30" (2017, 31 colonne). Nel 2017 le ultime righe sono vuote (scartate dal programma) e LG 28 è identica a LG 27 (tolta). sha256 2016 = 48814e75...6235, 2017 = 6308c16a...c49a: coincidono con quelli stampati in `U1_gto_fee_sim.out`.
- Decisioni con data: 2026-12-14 (scaricati per U1, metodo B).
- Numeri: i risultati derivati (MISURATO da noi) sono nella voce `U1_gto_fee_sim.*`: rapporto naturale 0,709-0,856; picco mediano 457 kW (2016) e 28 kW (2017) dichiarato nel docstring.
- Servono a: simulazione GTO di U1 (`U1_gto_fee_sim.py`) e prova `lab/gto-picco`.
- Collegamenti: `rec.json`, `U1_gto_fee_sim.py`.

### `docs/ricerca-idee/calcoli/dati_U1_kit/rec.json` (0 righe a capo, 5.492 byte, una riga JSON) — LETTO TUTTO
- Cosa contiene: metadati Zenodo del record 3899018 "Load profile data of 50 industrial plants in Germany for one year" (Braeuer, KIT, pubblicato 17/6/2020, licenza CC-BY 4.0): 20 impianti 2016 e 30 impianti 2017 (diversi tra loro), 15 minuti, kW medi; pubblicazioni che li usano (Covic et al. 2020; Braeuer et al. 2019, 2020); file con dimensione e md5 (2017: 6.320.943 byte, md5 a79655...; 2016: 4.391.689 byte, md5 9552cb...); statistiche di download (10.820).
- Decisioni con data: 2026-12-14 (salvato con i dati).
- Numeri: dimensioni coincidono con i CSV del repo (RIPORTATO).
- Domande aperte: nessuna.
- Collegamenti: i due CSV; `U1_gto_fee_sim.py`.

### `docs/ricerca-idee/istruzioni-giro-Q.md` (39 righe) — LETTO TUTTO
- Cosa contiene: istruzioni del giro Q (14-12-2026): "trova qualcosa che con Claude ci vuole 5/6 mesi", in qualsiasi campo, perché il pool/swap delle VM si costruisce in 2-3 giorni con Claude Code e chiunque lo copia. Criteri obbligatori per "candidato forte": solo software; 5-6 mesi anche con Claude con motivo concreto (correttezza difficile, coda lunga di casi, modelli da calibrare, certificazione/integrazione); soldi già spesi; prova gratis; non già nei file (già coperti: idea Java, pool/swap VM, MEXT, temi S-Y). Consegna `temi/Q1|Q2|Q3-...md` con sezioni (5) perché 5-6 mesi e (6) prima prova gratis, classifica, 15-25 pagine lette.
- Decisioni con data: 14/12/2026, richiesta di Mirko (citata). Vietati: idee legate a una legge di un solo paese salvo mercato grande; esito "dipende da misure non fatte"; contatti, registrazioni, spese, commit.
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `istruzioni-ricercatori.md`, `docs/memos/`, `docs/ricerca-idee/temi/`.

### `docs/ricerca-idee/istruzioni-giro-olix-da-zero.md` (50 righe) — LETTO TUTTO
- Cosa contiene: istruzioni del giro "OLIX da zero" (14/12/2026, senza memo): prodotto software stile OLIX (chip che evitano HBM e packaging avanzato) con 5 caratteristiche (grande collo di bottiglia, architettura alternativa, vantaggio strutturale, mercato grande, nuova economia) e "regola severa": se basta una configurazione di Linux/Kubernetes/Proxmox non è OLIX. Vietato leggere memo, registro e altre schede. Consegna con le 5 caratteristiche, chi lo vende, chi paga (Python + secondo modo), difendibilità, prova che decide su macchina Linux 4 CPU/16 GB senza KVM, esito.
- Decisioni con data: 14/12/2026. Rete aperta; niente commit, contatti, spese; non mettere "Fenvix" nelle ricerche.
- Numeri: almeno 20 pagine lette.
- Domande aperte: nessuna.
- Collegamenti: `istruzioni-ricercatori.md`, `prendi.py`; produce i temi U1-U3.

### `docs/ricerca-idee/istruzioni-giro-olix.md` (55 righe) — LETTO TUTTO
- Cosa contiene: istruzioni del giro "architetture alternative stile OLIX" (14/12/2026): stesse 5 caratteristiche e regola severa, ma con l'obbligo di leggere prima il registro delle idee e i titoli dei memo. Elenco del già studiato: memoria a livelli DRAM+NVMe per KVM, pool tra server (S1-S3), JVM caldi/freddi, RAM delle sandbox degli agenti (Fenvix), backport kernel per il CRA, GPU negli stessi kW, bolletta Datadog, CBAM, F-gas, recupero fatture.
- Decisioni con data: 14/12/2026.
- Numeri: almeno 20 pagine.
- Domande aperte: nessuna.
- Collegamenti: `origin/claude/agenti:docs/ricerca-idee/registro.md`, `docs/memos/`, temi S1-S3; produce i temi T1-T3.

### `docs/ricerca-idee/notte-14-12.md` (106 righe) — LETTO TUTTO
- Cosa contiene: registro della notte del 14/12/2026, lavoro autonomo autorizzato da Mirko ("rimani tutta la notte a cercare e testare [...] fino a quando non hai trovato qualcosa"). gstack non installato: al suo posto revisori esterni a giri fino a PULITO. Stato iniziale, decisioni, avanzamento, stato alle ~02:30 UTC, aggiornamento dopo i giri S4/T4/U2-3/U1U3-2/V2/W1-1/W2-2/test GTO 2, interruzione per limite di spesa, decisione di Mirko, MEXT e nuovi lavori Y.
- Decisioni con data (tutte 14/12/2026; "[deciso da Claude, da rivedere]" salvo dove indicato):
  - Rete dell'ambiente aperta a tutti i siti (approvata da Mirko nel prompt); prova ridotta su GitHub Actions non parte (Mirko: "non serve, aspettiamo la ricerca").
  - Pista GPU deframmentazione chiusa da Mirko (non verificata).
  - U2: revisore deve confrontare con J3; la forma scritta del drawback cade per tre regole (19 CFR 111.1, 111.36, 111.3); restano 4 varianti; ruling a CBP = scrivere a terzi → serve il sì di Mirko; bozza di ruling NON inviata.
  - Correzione da fare al registro su `claude/agenti` (riga J3): H350722 non riguarda il drawback; aggiungere HQ 114199 (1998) e H097816 (2010).
  - U1 GTO da "forte" a "debole con condizioni"; prova gratuita lab/gto-picco avviata.
  - Avviati V1-V3, W1, W2, poi X1, X2, Y1, Y2, Y3, misura Z (lab/pool-misura su GitHub Actions).
  - W1 arriva da solo all'idea Java (TeraHeap); Mirko aveva detto "Java non serve": prova TeraHeap NON avviata, decide Mirko.
  - Fattore 1,21: verificato su R5001 r.588-593, l'ACM non l'ha adottato.
  - Interruzione per limite di spesa ~05:00-07:10 UTC; ripresa a gruppi (5 agenti).
  - **Decisione di Mirko (mattina 14/12): "Blocca tutto a parte pool"**: fermati W1 giro 2, X1, X2, W2 giro 2; resta solo la revisione S giro 5. Non riprendere T, U, V, W, X senza un sì di Mirko.
  - Trovato concorrente diretto AMD MEXT; niente misure sul Mac senza Mirko.
- Numeri: KVM su GitHub Actions: runner privato 2 CPU/8 GB, disco ~5.600 IOPS e ~170 µs per lettura 4k (MISURATO). lab/gto-picco: 20 aziende KIT picco di gruppo 0,708 della somma, in bolletta 0,755 (MISURATO); coordinatore realistico 0,65-0,68 (20 aziende), 0,68-0,71 (8), con futuro noto 0,57-0,64; migliore realistico 0,646, 4,6 punti sopra la soglia del 60% ("buon risultato"; previsione del giorno dopo potrebbe portarlo a ~0,61, non simulato); valore a noi 1.100-8.400 €/anno per hub (STIMATO). U1 fee 0,29-0,66 M€/anno su 250 hub; batteria equivalente 0,33-1,58 M€. S giro 4: candidato 1 a noi su 100 server 24-35 k€/anno (NVMe a 25 µs) o 60-89 k€/anno (a 80 µs) (STIMATO). V2-1: 0,9-4,8 M€ per giro di sussidio. W1: 1,3-4,6x meno DRAM (RIPORTATO paper). OVH RAM x6, SSD x3,2 (RIPORTATO). MEXT 3,99 $/GB/anno (DICHIARATO).
- Domande aperte: S3 dipende da tre misure (latenza per pagina su KVM, RAM bloccata, latenza NVMe del provider) e dal rallentamento accettato dal provider; ruling CBP (serve il sì di Mirko); test TeraHeap (serve il sì di Mirko); CRISP/inferenza da DRAM non verificata.
- Collegamenti: lab/gha-kvm/RISULTATO.txt, lab/gto-picco/README-coordinamento.md, lab/pool-misura/, calcoli/R8_budget_fisso.*, risposta-revisione-U2-giro3.md, idee-stile-olix.md r.325, registro.md, commit 78abc7a, RV001, RV002, T1032, T1034, T1019, R5001.

### `docs/ricerca-idee/revisione-S-giro1.md` (307 righe) — LETTO TUTTO
- Cosa contiene: revisione esterna (14/12/2026) delle schede S1 (chi lo fa), S2 (fattibilità), S3 (valore) sul pool di memoria tra server. 74 controlli sulle fonti (58 ok, 16 con problemi), 4 programmi rilanciati (coincidono), 7 pagine nuove (R1001-R1007, 4 bloccate). Rilievi per scheda, cose mancanti (Swap Tiers nel kernel, swap_ops, REMON, TidalScale-HPE), tabella delle contraddizioni tra schede, verdetti.
- Decisioni con data (revisore, 14/12/2026): S1 "debole ma vivo" REGGE CON CORREZIONI; S2 "fattibile con condizioni" REGGE CON CORREZIONI; S3 "il pool aggiunge poco" NON REGGE nella forma attuale (va riscritto "non dimostrato; dipende da due misure"); verdetto finale NON PULITO: 0 critici, 5 alti (S3-1 Pond citato al contrario, S3-2 "+0 GB su TCP" scritto a mano, S2-1, S2-2, S2-3), 13 medi, 3 gruppi bassi. "Non è un motivo per chiudere l'idea".
- Numeri: latenza TCP per pagina nelle fonti da +10 a +500 µs (RIPORTATO, in contraddizione); default OpenStack dal 2023.1 RAM 1:1, CPU 4:1 (RIPORTATO); Pond v4 stranding 3-27% al p95, picchi 36%, 7% DRAM = 3,5% costo server (RIPORTATO); Coach 18%→8% (simulazione); conto del revisore: 2 MiB sul filo 1,678 ms (10 GbE), 0,671 (25 GbE), 0,168 (100 GbE) contro NVMe 0,35-0,39 ms → la rete vince solo da ~50 GbE (STIMATO, due modi); Hydra RDMA 970 $ per macchina; fault da 2 MB = 11x uno da 4 KB (RIPORTATO).
- Domande aperte: TidalScale-HPE (non verificato qui, poi verificato al giro 2); brevetti Kove e siti kove/memverge bloccati; nessun prodotto TCP per KVM trovato ("non trovato non è non esiste").
- Collegamenti: schede S1, S2, S3; calcoli S2_costo_gb_mese, S3_pool_vs_tiering; fonti S1003-S1026, S2001-S2019, S3001-S3018, M2040 e A012 (ramo agenti), R1001-R1007.

### `docs/ricerca-idee/revisione-S-giro2.md` (251 righe) — LETTO TUTTO
- Cosa contiene: revisione giro 2 (14/12/2026, revisore nuovo). Tabella delle correzioni del giro 1 (quasi tutte fatte; tre rifiuti dell'autore con prova che reggono: TidalScale comprata da HPE dic. 2022, Kove XPD, Infiniswap 0,94x era di nbdX). Rilievi nuovi, verdetti, 56 controlli (50 ok). Calcolo nuovo del revisore `R3_sensibilita_D.*`; brevetto Kove US 10,372,335 letto su immagine USPTO: trascrizione corretta.
- Decisioni con data (revisore, 14/12/2026): NON PULITO, 0 critici, 1 alto (R-A1: la soglia NVMe 20-25 µs non è rappresentativa, va da ~6 a ~80 µs), 2 medi (R-M1 TCP user space + swap del kernel non esiste, FluidMem; R-M2 pareggio per costruzione), 6 bassi. S1 SOSTENUTO, S2 SOSTENUTO, S3 SOSTENUTO "ma le misure sono tre" (aggiunta la latenza NVMe del provider). Nessun verdetto ribaltato; R-A1 rende S3/S1 un po' più favorevoli per provider con NVMe comuni.
- Numeri: Micron 7450 lettura 4 KB QD1 80 µs mediana (RIPORTATO R3007); AIFM SSD ~6 µs, TCP DPDK 10,9 µs (RIPORTATO); FluidMem su KVM 34,9-86 µs; swap Linux 43,2-63,2 µs; userfaultfd 6 µs (1 thread) - 607 µs (128). Calcolo del revisore (STIMATO, due modi, scarto 3 GB): con D = 80 µs e TCP del kernel (51 µs) il pool aggiunge +240 / +1.116 / +1.443 GB (VPS / Azure CPU condivisa / core dedicati), non 0; con X = 10,9 µs +574...+5.426 GB; con D = 6 µs solo RDMA aggiunge (57-276 GB). Tetto RDMA 13.060 €/anno (non 11.271).
- Domande aperte: misura M1 (rete per pagina), M2 (RAM bloccata), M3 (D del provider); valore Solidigm 75 µs non salvato (non verificato).
- Collegamenti: schede S1-S3, risposta-revisione-S-giro1.md, calcoli S1_blocchi_rete_vs_nvme, S2_costo_gb_mese(_hetzner), S3_latenza_tcp, S3_pool_vs_tiering, R3_sensibilita_D; fonti S1*-S4*, R1*, R3001-R3007, A012.

### `docs/ricerca-idee/revisione-S-giro3.md` (261 righe) — LETTO TUTTO
- Cosa contiene: revisione giro 3 (14/12/2026, revisore nuovo). Correzioni del giro 2 controllate (fatte); 45 controlli (40 ok); tutti i calcoli rilanciati con uscita identica (`cmp`); 70 celle delle tabelle confrontate. Fonte nuova R8001 (FluidMem ICDCS 2020) e calcolo nuovo `R8_budget_fisso.*`.
- Decisioni con data (revisore, 14/12/2026): NON PULITO, 0 critici, 1 alto (G3-A1: FluidMem 35-86 µs è su InfiniBand nativo, non "senza RDMA"; esiste invece una misura in VM KVM con TCP del kernel su IP-su-InfiniBand, 65,79 µs medi, meglio dello swap su SSD in Graph500), 2 medi (G3-M1 "5-30 µs solo RDMA" contraddetto dalle tabelle; G3-M2 con K = 30% fisso il rallentamento ammesso cresce con D), 7 bassi. S1, S2, S3 SOSTENUTI; nessun verdetto ribaltato; G3-M2 rende il pool più importante rispetto al candidato 1 con NVMe comuni e core dedicati, e M3 decide anche quanto vale il candidato 1.
- Numeri: TCP del kernel 12,9 µs medio (p99,9 19 µs) senza contesa, 1.139 µs con 48 thread (RIPORTATO S5002, 64 B, 400 Gbit/s); Kioxia CM6/CD6 90 µs (blocco non indicato), CD9P-R ~30 µs, Optane P5810X 5 µs (DICHIARATO); FluidMem in VM: RAMCloud 24,87 µs, Memcached 65,79 µs, swap NVMeoF 41,73 µs (RIPORTATO R8001). Calcolo del revisore (STIMATO, due modi, scarto ≤ 13 GB) con rallentamento fisso: K' = 47% (D 6), 30% (D 25), 14,5% (D 80), 10,6% (D 120); con D = 80 e X = 10,9: VPS (A) 7.828 GB contro pool +575 (7,3%); Azure CPU condivisa 4.262 / +2.796 (66%); core dedicati 2.522 / +3.948 (157%); con D = 80 il candidato 1 può scendere di circa il 60%. Tetto in euro da alzare a ~30.600 €/anno (RDMA, D = 120).
- Domande aperte: trasporto della tabella S3015 non verificato; motore FIO non verificato (possibile doppio conto del software di I/O, pochi µs a favore del pool).
- Collegamenti: schede S1-S3, revisioni giro 1-2 e risposte, calcoli S3_pareggio_D(_confronto), S3_latenza_tcp (commit 8d0448b), R3_sensibilita_D, R8_budget_fisso; fonti S5002-S5007, S4017, S3015, S3016, S2015, R3007, R8001, S4012, S4018.

---

Conteggio: 190 file LEGGI letti per intero su 190; 3 file DATI catalogati su 3; non letti: nessuno.
