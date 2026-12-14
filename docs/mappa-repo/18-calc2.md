## Gruppo 18-calc2

Sintesi. Il gruppo è la cartella `docs/ricerca-idee/calcoli/`, seconda parte (lettere P-Z e UE): 191 file, quasi tutti piccoli programmi Python con il loro "secondo modo" in awk e le due uscite (.out). Rispettano la regola del CLAUDE.md "ogni calcolo fatto da un programma e rifatto in un secondo modo": in quasi tutti i casi i due modi danno gli stessi numeri (differenze solo di arrotondamento). Le eccezioni sono segnate nelle voci: R1_vm_in_piu conta VM intere, V3 usa due metodi diversi (dal basso e dall'alto) che danno forbici diverse, e l'awk di Z9 usa un'altra crescita. Molti .py hanno la riga "cosa vendiamo e a chi" prima dei numeri di mercato.
Date: P/Q/R (giri 12-13) aggiunti il 2026-12-13; T, UE (giri 15-16), V, W, X, Y, Z aggiunti il 2026-12-14. Nessun file contiene decisioni di Mirko. Le uniche "decisioni" sono scelte di metodo di Claude (ipotesi, esclusioni) e le correzioni chieste dal revisore in Y_confronto.py (giri 1, 2 e 4). Due note: "il prezzo lo decide Mirko" (R1_cra_prezzi).
Temi in ordine:
- P1-P3, Q3, R1_vm_in_piu, R2, T1, W2, W3 e Y2 girano intorno alla memoria a livelli (RAM fredda su NVMe), cioè all'idea della memoria e dell'host KVM. Numeri chiave: VMware dichiara densità 2x, contro 1,33-1,59x delle misure pubbliche gratuite (DAOS); il rapporto di prezzo DRAM/NVMe è 25-49x; il valore per host va da 172 a 2.330 EUR/anno con quota 25%; nell'UE27 ci sono 35.697-134.036 host KVM nei provider medi.
- P2/Q1 (recupero fatture): il valore per cliente è molto basso, 0,14-16,6 k EUR in 2 anni, e servono 60-168 clienti per arrivare a 1 M EUR. Q2 (perdite di refrigerante): 270 EUR/negozio a noi. R1 (CRA/stable kernel su BSP NXP): ritmo MISURATO di 46-61 release l'anno, con l'1,3-1,5% dei commit in area NXP. R3: kW/GPU.
- UE1-UE7 (giri 15-16, Italia/UE): fatture PA in ritardo (38,3 mld EUR), NIS2 per la PA (catalogo ACN MISURATO: 1.968 schede, 859 fornitori), FSE 2.0 per le strutture private (580 righe di accreditati MISURATE, 33 versioni delle specifiche), danno alla persona (EvenUp), esoneri contributivi (998 M EUR/anno non usati, come tetto).
- V/W/X/Y/Z (giro W-Z, 14/12): mercato dell'ottimizzazione Kubernetes (fondo commissioni teorico 0,76-29 G$/anno), JVM/runtime (Granulate, Azul, Pepperdata), runner CI (Blacksmith, GitLab, GitHub, RunsOn), DRS per Proxmox, codifica SDO, energia per data center, GPU, connettori, dati per agenti, sicurezza AI, sandbox, gateway dei modelli, code review e osservabilità.
Conclusione che si legge nei file: i numeri per cliente sono quasi tutti STIMATI, con ipotesi dichiarate ("non verificato"). Le uniche misure fatte da noi sono i conteggi sui dati pubblici: release del kernel, catalogo ACN, accreditati FSE, versioni di LiteLLM, clienti Knox. I numeri dei venditori sono marcati come tali.

### `docs/ricerca-idee/calcoli/P1_prova1.awk` (21 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (awk, riscritto da capo) degli stessi conti di P1_prova1.py: costo noleggio server per la prova 1, densità da memoria liberata, rapporti prezzo DRAM/NVMe, rapporti VMware, budget scritture.
- Decisioni con data: nessuna decisione; file aggiunto 2026-12-13 (primo commit).
- Numeri: stessi ingressi del .py (vedi sotto).
- Domande aperte: nessuna scritta.
- Collegamenti: P1_prova1.py.

### `docs/ricerca-idee/calcoli/P1_prova1.out` (43 righe) — LETTO TUTTO
- Cosa contiene: uscita di P1_prova1.py. (A) costo di listino di un server bare metal per 72/120/168 ore; (B) memoria liberata -> densità 1/(1-liberata); (C) rapporto prezzo DRAM/NVMe; (D) rapporti whitepaper VMware; (E) budget scritture NVMe.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: Hetzner AX41 6,80/11,34/15,88 EUR (72/120/168 h); Scaleway 5,54-12,94 EUR; phoenixNAP 128 GB 17,28-40,32 USD; pNAP 1 TB 161-376 USD; AWS i4i.metal on-demand 790,70-1.844,98 USD, spot 203,83-475,61 USD (STIMATO etichetta mia, da listini RIPORTATI). VMware VCF9 1:1 = 50% liberata = densità 2,00x (DICHIARATO, M2038, perdita <10%); DAOS auto 24,7-25,1% -> 1,33-1,34x, rallentamento 0,59-2,04% (RIPORTATO, P1014); DAOS prcl 37,1% -> 1,59x, rallentamento 13,66% (RIPORTATO); TMO Meta 20-32% -> 1,25-1,47x (RIPORTATO, P1005). Distanza VMware - DAOS prcl 0,41x; - DAOS auto 0,66x (STIMATO). DRAM/NVMe: ScaleSwap 26,4x (RIPORTATO P1012); Hetzner DDR5 1,859 EUR/GB/mese, rapporto 48,9x (NVMe consumer) e 46,7x (NVMe DC); DDR4 1,000 EUR/GB/mese, 25,1x (STIMATO da listino P1021). VMware CPU VDI 63,5%->74% (+16,5% relativo), vMotion 23,5->82 s = 3,49x (DICHIARATO M2038). Budget scritture 3 DWPD: 0,96 TB = 33 MB/s, 1,92 TB = 67 MB/s, 3,84 TB = 133 MB/s; TMO 1 MB/s = 86,4 GB/giorno.
- Domande aperte: RAM/NVMe esatti Hetzner AX41 "non verificati"; Cherry 32 GB "troppo poca RAM".
- Collegamenti: fonti P1018-P1027, P1005, P1012, P1014, M2038; scheda temi/P1-misure-kernel-tarato.md.

### `docs/ricerca-idee/calcoli/P1_prova1.py` (80 righe) — LETTO TUTTO
- Cosa contiene: programma per la scheda temi/P1-misure-kernel-tarato.md. Conta (A) costo listino noleggio bare metal per la prova 1 (3/5/7 giorni), (B) densità VMware contro misure gratuite pubblicate, (C) DRAM/NVMe, (D) rapporti VMware, (E) budget scritture. Prezzi senza IVA.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: tariffe orarie (RIPORTATO dai listini): Hetzner AX41 0,0945 EUR/h tetto 59 EUR/mese; Auction 86,70 EUR/mese; Scaleway 0,077 EUR/h; Vultr 0,275 USD/h tetto 185; pNAP 0,24/0,57/1,10/2,24 USD/h; OVH 0,78/1,33/2,26 AUD/h; AWS i4i 10,982 USD/h (spot 2,831). Hetzner RAM DDR5 119 EUR/64 GB/mese, NVMe 38 EUR/1 TB, NVMe DC 153 EUR/3,84 TB. Risultati come nel .out.
- Domande aperte: nessuna oltre alle note.
- Collegamenti: P1_prova1.awk, P1_prova1.out.

### `docs/ricerca-idee/calcoli/P1_prova1_awk.out` (34 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo awk. Tutti i numeri coincidono con P1_prova1.out (costi, densità 2,00/1,33/1,34/1,59/1,25/1,47/1,23x, gap 0,41x e 0,66x, 26,4x/48,9x/46,7x/25,1x, +16,5%, 3,49x, 33/67/133 MB/s, 86,4 GB/g).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come sopra (STIMATO etichetta mia, controllo).
- Domande aperte: nessuna. Collegamenti: P1_prova1.awk.

### `docs/ricerca-idee/calcoli/P2_dazi_preferenze.awk` (11 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (migliaia di EUR e punti base) del calcolo dazi pagati in più per preferenze daziarie non usate.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: come nel .py. Domande aperte: nessuna. Collegamenti: P2_dazi_preferenze.py.

### `docs/ricerca-idee/calcoli/P2_dazi_preferenze.awk.out` (29 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: somma UK 581, dazio medio 1,055%, griglia 27 casi (import 2/10/30 M, MFN 2,5/3,5/12%, quota non usata 5/12/30%).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: coincidono con il .py (piccola differenza di arrotondamento: 10/3,5/30 noi1 = 26,2 in awk contro 26,3 in py).
- Domande aperte: nessuna. Collegamenti: P2_dazi_preferenze.py.out.

### `docs/ricerca-idee/calcoli/P2_dazi_preferenze.py` (25 righe) — LETTO TUTTO
- Cosa contiene: P2 - dazi pagati in più da un importatore italiano che non usa le preferenze daziarie; conta il recuperabile su 3 anni e la quota a noi (25%).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: risparmi daziari persi UE da Regno Unito 2024 per categoria, totale 581 M EUR (RIPORTATO P2003); UE 2025 30,7 mld EUR dazi su 2.910 mld import -> dazio medio 1,055% (RIPORTATO P2048 / STIMATO); utilizzo preferenze 90% (2018, P2001), da UK 83-88% (P2003) (RIPORTATO); MFN 2,5% frigoriferi, 2,7% mobili, 3,5% ricambi auto, 12% magliette (RIPORTATO P2017); rimborso entro 3 anni (CDC art. 236). Ipotesi non verificate: import 2/10/30 M EUR, quota non dichiarata 5/12/30%, commissione 25%.
- Domande aperte: "per il CDU non letto il testo" (codice doganale dell'Unione).
- Collegamenti: fonti P2001, P2003, P2017, P2048, P2057.

### `docs/ricerca-idee/calcoli/P2_dazi_preferenze.py.out` (30 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (STIMATO, etichetta mia): perso/anno da 2,5 k EUR (2 M, 2,5%, 5%) a 1.080 k EUR (30 M, 12%, 30%); recupero 3 anni da 7,5 k a 3.240 k; a noi 3 anni da 1,9 k a 810 k; a noi anno dopo 0,6-270 k. Caso centrale 10 M, 3,5%, 12%: perso 42 k/anno, a noi 31,5 k (3 anni) e 10,5 k/anno.
- Domande aperte: nessuna. Collegamenti: P2_dazi_preferenze.py.

### `docs/ricerca-idee/calcoli/P2_recupero_fatture.awk` (13 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (M EUR e punti base) del recupero somme pagate in più ai fornitori.
- Decisioni con data: nessuna; 2026-12-13. Numeri: vedi .py. Collegamenti: P2_recupero_fatture.py.

### `docs/ricerca-idee/calcoli/P2_recupero_fatture.awk.out` (17 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, coincide con il .py (15 righe spesa x tasso + controllo Tellius 225 k e 788 k).
- Decisioni con data: nessuna; 2026-12-13. Numeri: vedi .py.out.

### `docs/ricerca-idee/calcoli/P2_recupero_fatture.py` (20 righe) — LETTO TUTTO
- Cosa contiene: P2 - recovery audit (soldi pagati in più ai fornitori) per un'azienda media italiana: recuperato su 2 anni e quota a noi 20/22,5/30%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri (DICHIARATO dai venditori, P2008/P2007/P2005): PRGX 0,10% della spesa; apexanalytix 0,35%; Xelix 0,25-0,5% (audit storico); Texas con buoni controlli ~0,05%; commissione Texas 22,5%, apexanalytix 20-30%. Fatture XML SdI disponibili dal 2019 (RIPORTATO P2040). Ipotesi non verificate: spesa 20/50/200 M EUR, 2 anni.
- Domande aperte: nessuna scritta. Collegamenti: P2004-P2008, P2040.

### `docs/ricerca-idee/calcoli/P2_recupero_fatture.py.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py.
- Numeri (STIMATO, etichetta mia): spesa 20 M -> recuperato 20-200 k (2 anni), a noi 4-60 k; 50 M -> 50-500 k, a noi 10-150 k; 200 M -> 200-2.000 k, a noi 40-600 k. Controllo Tellius: 1 mld x 0,10-0,35% x 22,5% = 225-788 k.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/P3_ram_ferma.awk` (15 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk (tariffe scritte a mano) del costo della RAM ferma nelle sandbox.
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: P3_ram_ferma.py.

### `docs/ricerca-idee/calcoli/P3_ram_ferma.awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (Sprites 16.608 contro 16.607 per arrotondamento).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/P3_ram_ferma.py` (19 righe) — LETTO TUTTO
- Cosa contiene: P3 - costo della memoria ferma in sandbox da 4 GiB (agenti AI) ai listini pubblici e quanto vale liberarla durante le attese del modello (15-26% del tempo acceso, da lab/exp8-tracce/RISULTATI.md).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: tariffe $/GiB-ora (RIPORTATO dai listini): E2B 0,0162; Vercel 0,0212 (GB); Cloudflare 0,009; Modal 0,024; Fly Sprites 0,021875; Blaxel 0,0000115/s = 0,0414/h; GitHub 0,000003/s = 0,0108/h. Attese modello 15-26% (MISURATO in lab/exp8). E2B pausa ~4 s/GiB (P3017); Google 16 nodi contro 9 (P3003).
- Domande aperte: Vercel e Blaxel in GB trattati come GiB (differenza 7%, segnata nella scheda).
- Collegamenti: fonti P3003, P3007, P3008, P3017, P3022, P3031, G2042; lab/exp8-tracce/RISULTATI.md.

### `docs/ricerca-idee/calcoli/P3_ram_ferma.py.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py.
- Numeri (STIMATO, etichetta mia): memoria 4 GiB/ora 0,036 (Cloudflare) - 0,1656 $ (Blaxel); valore attese al 26% per 1000 sandbox accese 730 h/mese: 6.833 $ (Cloudflare) - 31.431 $ (Blaxel), E2B 12.299 $. Vercel: quota memoria nel costo 76,8%. E2B pausa+ripresa 4 GiB 17 s. Google risparmio nodi 43,8%.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/Q1_recupero_fatture.awk` (30 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di Q1 (prima il tasso netto per euro di spesa, poi per cliente); casi estremi modo A e 4 casi modo B; controllo Texas.
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: Q1_recupero_fatture.py.

### `docs/ricerca-idee/calcoli/Q1_recupero_fatture.awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py: costi/fatturato 0,802; mediana 10,4 M, media 29,1 M; modo A alto 5,95 k/16,64 k a noi, centrale 1,59/4,44 k, basso 0,14/0,38 k; modo B Missouri 3,028/8,470 k (x=1), Texas 0,018-0,247 k; 168/60 clienti per 1 M EUR; controllo Texas.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/Q1_recupero_fatture.py` (63 righe) — LETTO TUTTO
- Cosa contiene: Q1 - recupero somme pagate in più ai fornitori, partendo dalle fatture XML SdI, per un'azienda media italiana (50-249 addetti), pagato con quota 20-30% del restituito. Modo A (tassi "trovati" dei venditori x quota visibile nell'XML x incassato/trovato x commissione) e modo B (tassi incassati osservati da enti pubblici Texas/Missouri).
- Decisioni con data: nessuna decisione esplicita; 2026-12-13. Riga "cosa vendiamo e a chi" presente.
- Numeri: ISTAT 2022 classe 50-249: 24.796 imprese, fatturato 901.778 M EUR, VA 178.986 M EUR (RIPORTATO Q1037); fatturato mediano ~13 M EUR (RIPORTATO Cerved Q1035); LBB Texas 0,1% privato, 0,03-0,05% pubblico (RIPORTATO Q1010/Q1011); Xelix 0,10-0,15% e 0,25-0,5% (DICHIARATO P2007); incassato/trovato Texas 24%, Missouri 68% (RIPORTATO); Texas 2006-10 1,08 M$ su 57,6 mld$, 2012-14 121.784 $ su 14,25 mld$, 2016-19 205.475 $ su 54,1 mld$, Missouri 1,13 M$ su 1,75 mld$ (RIPORTATO); cause recuperi apexanalytix: doppi pagamenti 18%, contratti 14%, prezzi 13%, resi 13%, premi 10% (DICHIARATO P2004); quota XML x = 0,3-0,5 (STIMATO, ipotesi); commissione 22,5%; storico 2 anni (RIPORTATO Q1014).
- Domande aperte: la quota visibile dall'XML è un'ipotesi; la spesa esterna è un'approssimazione.
- Collegamenti: fonti Q1003, Q1004, Q1009, Q1010, Q1011, Q1014, Q1035, Q1037, Q1048, P2004, P2005, P2007.

### `docs/ricerca-idee/calcoli/Q1_recupero_fatture.py.out` (75 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py, 32 casi modo A, 24 casi modo B, clienti per 1 M EUR, controlli.
- Numeri (STIMATO, etichetta mia): modo A a noi (2 anni) da 0,14 k (mediana, caso basso) a 16,64 k EUR (media, caso alto). Modo B tasso incassato: Texas 0,00188%/0,00085%/0,00038%, Missouri 0,06457% della spesa; a noi da 0,005 k a 8,47 k. Clienti per 1 M EUR/anno nel caso migliore: 168 (mediana) o 60 (media). Controlli Texas 2016-19: richieste valide 0,00155% della spesa; trovati lordi 0,00757%, contestati 71,2%; Texas 2006-10 incassato = 4,7% della proiezione LBB.
- Decisioni con data: nessuna; 2026-12-13. Domande aperte: nessuna scritta; il risultato dice che il valore per cliente è molto basso.

### `docs/ricerca-idee/calcoli/Q2_valore_negozio.awk` (25 righe) — LETTO TUTTO
- Cosa contiene: secondo calcolo indipendente awk del valore per negozio (prima kg persi, poi frazione recuperata, poi euro).
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: Q2_valore_negozio.py.

### `docs/ricerca-idee/calcoli/Q2_valore_negozio.out` (58 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py: soglie kg, taglio quote HFC 2027, prezzi, metodo A dal basso (24 casi), metodo B dall'alto (8 casi), controlli risparmiati, caso medio.
- Numeri: soglie R404A 5/50/500 t = 1,3/12,7/127,5 kg; R449A 3,6/35,8/357,9 kg; quote HFC 2025-26 = 24,3% della base, 2027-29 = 12,3%, taglio 49,5% (STIMATO da RIPORTATO); R449A 61,9 EUR/kg, R404A rigenerato 81,9 EUR/kg (RIPORTATO); metodo A gas 208-2.948 EUR/negozio/anno, nostra quota 52-737; metodo B 2.357-8.909 EUR/negozio, quota 589-2.227; mercato gas ricaricato 155-205 M EUR/anno; caso medio gas 780 + visite 300 = 1.080 EUR/negozio, nostra quota 270; catena da 300 negozi quota 80.996 EUR/anno (STIMATO, etichetta mia).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/Q2_valore_negozio.py` (73 righe) — LETTO TUTTO
- Cosa contiene: Q2 - valore per supermercato italiano con centrale HFC di un software che trova prima le perdite di refrigerante leggendo i regolatori già installati: gas non ricaricato, controlli periodici risparmiati, energia (0); nostra quota 25%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: GWP R404A 3922, R449A 1397 (RIPORTATO Q2001); quote all. VII 42.874.410 -> 21.665.691 tCO2e, base 176.700.479 (RIPORTATO); prezzi dettaglio 13/12/2026 619 EUR/10 kg R449A, 819 EUR/10 kg R404A rigenerato (RIPORTATO Q2012/Q2013); perdite annue vecchi supermercati IT ">15%"/"12-15%" (DICHIARATO Epta), UK 12-14%, Matelex 8%; riduzione ricariche 28% Auchan/Matelex, 40% Sprouts/Axiom (DICHIARATO venditori); 2.500 t/anno perse (DICHIARATO Epta); 17.440 supermercati + 946 ipermercati al 31/12/2023 (RIPORTATO Q2008). Ipotesi non verificate: cariche 150/300/600 kg; controllo 150-400 EUR (nessuna fonte); energia 0.
- Domande aperte: costo di un controllo periodico senza fonte; energia senza numeri (N3070); se il software vale come "sistema di rilevamento".
- Collegamenti: Q2001, Q2008, Q2012, Q2013, Q2055, Q2056, N3019, N3034, N3070, N3072.

### `docs/ricerca-idee/calcoli/Q2_valore_negozio_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, coincide col .py (soglie, taglio 49,5%, A 208-2.948, B 2.357-8.909, caso medio 1.080/270/80.996).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/Q3_prezzi.awk` (24 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di Q3_prezzi.py (dati riscritti a mano, formule riordinate).
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: Q3_prezzi.py.

### `docs/ricerca-idee/calcoli/Q3_prezzi.out` (51 righe) — LETTO TUTTO
- Cosa contiene: uscita di Q3_prezzi.py: sconti dei piani elastici, budget scrittura NVMe, costo dei software per host, tre modelli di prezzo.
- Numeri: sconto elastico AWS 13,3%, Azure 13,3%, GCP 31,0%, netcup 36,1%; VirMach 0,542-0,708 $/GB-mese (50% RAM + 50% swap); Micron 7500 PRO 44,4 MB/s continui, MAX 111,1 MB/s; Solidigm P5520 0,375 GBP/TB scritto, P5620 0,125; sovrapprezzo MU per TB Solidigm 0,2%, Kioxia 14,3%; 1/10/50 MB/s = 2,3%/22,5%/112,5% del budget RI 3,84 TB; software per host: Proxmox 240-2.200 EUR, Datadog 180 $, Tuxis 540 EUR, Turbonomic 22.560 $, VCF 22.400 $, MEXT 682 $; modelli: M-A 360 EUR/anno, M-B 513, M-C 25% = 172 (Contabo) - 2.330 (DigitalOcean); pilot 10 host x 3 mesi 431-5.825 EUR; host per 1 M EUR/anno 429 (DO) - 5.797 (Contabo) (STIMATO, etichetta mia).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/Q3_prezzi.py` (99 righe) — LETTO TUTTO
- Cosa contiene: Q3 - cosa vendere e a che prezzo: software sull'host KVM che sposta su NVMe la RAM fredda delle VM, venduto a hosting provider (Proxmox/OpenStack/pannelli VPS). Parti A-D come sopra.
- Decisioni con data: nessuna decisione; 2026-12-13. M-A (30 EUR/host/mese) e M-B (0,25 EUR/GB/mese) sono "prezzi d'esempio".
- Numeri: listini orari AWS/Azure/GCP (RIPORTATO Q3020-Q3025); VirMach (Q3057); TBW Micron 7008/17520 (DICHIARATO Q3028); prezzi Solidigm 5.256,22 e 4.388 GBP, Kioxia 3.513,29 e 3.347,12 GBP (RIPORTATO Amazon UK 13/12/2026, IVA inclusa); host tipo 2 socket, 512 GB, 100 VPS, 64 core, 171 GB liberati (= quota fredda 25%, STIMATO da M1_ricavo_host.out); valori netti per host 690/1.462/2.548/3.435/9.320 EUR/anno (STIMATO, da M1_ricavo_host.out); TMO 1 MB/s (RIPORTATO P1005); 10 e 50 MB/s ipotesi.
- Domande aperte: TBW Solidigm dedotto (1/3 DWPD x 5 anni), non letto.
- Collegamenti: M1_ricavo_host.out, scheda M1, Q3001-Q3072, K2035, J1024, P1005.

### `docs/ricerca-idee/calcoli/Q3_prezzi_awk.out` (25 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (una piccola differenza: 1 MB/s = 2,2% del budget RI in awk contro 2,3% nel .py, per arrotondamento del MB/s).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R1_cra_prezzi.awk` (32 righe) — LETTO TUTTO
- Cosa contiene: R1 (giro 13), secondo modo awk: modo A sommato ora per ora, modo B in centesimi, M3 dal canone mensile.
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: R1_cra_prezzi.py.

### `docs/ricerca-idee/calcoli/R1_cra_prezzi.out` (37 righe) — LETTO TUTTO
- Cosa contiene: uscita di R1_cra_prezzi.py.
- Numeri (STIMATO, etichetta mia, ingressi RIPORTATO/DICHIARATO): modo B per ramo/anno: Timesys 23.105 EUR per scheda, fai-da-te 3 schede 46.211, 1 scheda 83.179, CIP+LF Silver 9.242; modo A: 136 ore = 12.240-37.708 EUR, 496 ore = 44.640-137.523, 2.816 ore = 253.440-780.776; M1 11.553 EUR/ramo/anno; M3 (30%) 3.638-13.539 EUR/ramo/anno; M2 pareggio 13,22/3,30/0,66 EUR/dispositivo con 500/2.000/10.000 dispositivi; Torizon 3,33 EUR/anno; pilot 3.600 o 10.800 EUR, un trimestre Timesys 5.776; N clienti 1/5/20 = 6.608/33.038/132.152 EUR/anno.
- Decisioni con data: "il prezzo lo decide Mirko"; 2026-12-13.

### `docs/ricerca-idee/calcoli/R1_cra_prezzi.py` (77 righe) — LETTO TUTTO
- Cosa contiene: R1 (giro 13, CRA): valore per un produttore europeo con Linux embedded (NXP i.MX, ST, TI, Rockchip) di tenere un ramo BSP del fornitore allineato alle stable e fare i backport; tre modelli di prezzo (M1 canone, M2 per dispositivo, M3 30% del valore verificato), pilot, N clienti sullo stesso ramo.
- Decisioni con data: nessuna; "il prezzo lo decide Mirko"; 2026-12-13.
- Numeri: cambio BCE 11/12/2026 1 EUR = 1,0820 USD (RIPORTATO R1064); NXP/Timesys 2020 fai-da-te 90 k$ (1 scheda), 150 k$ (3), 215 k$ (5)/anno; servizio 75 k$ per 3 schede (DICHIARATO M4044); CIP Silver 5.000 $, Gold 100.000 $, Platinum 200.000 $, LF Silver 5.000 $ (DICHIARATO R1065); freelance DACH mediana 90 EUR/h (RIPORTATO R1032); SIGMA 112,5-395 EUR/h (M4069); Canonical 2.400 $/giorno (DICHIARATO R1004); 46 (6.6) e 61 (6.12) release stable in 12 mesi (MISURATO, R1_cra_stable); 22-115 CVE/anno (STIMATO, O3); 6.6 finisce a 12/2027 (RIPORTATO O3005). Ore per merge/backport/revisione e quota 30% = ipotesi H.
- Domande aperte: le ore sono ipotesi.
- Collegamenti: R1_cra_stable.out, O3_cve_rami, fonti R1004, R1013, R1032, R1064, R1065, M4044, M4069, O3005.

### `docs/ricerca-idee/calcoli/R1_cra_prezzi_awk.out` (31 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; tutti i numeri coincidono con R1_cra_prezzi.out.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R1_cra_stable.awk` (25 righe) — LETTO TUTTO
- Cosa contiene: R1 (giro 13), secondo modo awk di R1_cra_stable.py: date release 6.6/6.12 dall'indice kernel.org (R1003) e conteggio commit con titolo in aree NXP i.MX nei ChangeLog (letti da /tmp/r1_data/cl).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: finestra 1/12/2025 - 30/11/2026; elenco prefissi area NXP identico al .py.
- Domande aperte: nessuna. Collegamenti: R1003-kernel-v6-index.txt, R1_cra_stable.py.

### `docs/ricerca-idee/calcoli/R1_cra_stable.out` (3 righe) — LETTO TUTTO
- Cosa contiene: risultato: release stable, intervallo medio, commit e quota in area NXP per i rami 6.6 e 6.12 in 12 mesi.
- Numeri (MISURATO da noi con programma su dati kernel.org): 6.6: 46 release (6.6.118..163), 7,9 giorni medi tra release, 15.285 commit, 221 in area NXP = 1,45%. 6.12: 61 release (6.12.60..120), 6,1 giorni, 19.805 commit, 253 NXP = 1,28%.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R1_cra_stable.py` (58 righe) — LETTO TUTTO
- Cosa contiene: R1 (giro 13): conta release stable e commit su 6.6 e 6.12 in un anno e quanti toccano aree con patch BSP NXP i.MX (stima del rischio di conflitto, non misura dei conflitti). ChangeLog scaricati il 13/12/2026 in /tmp/r1_data (53 MB, non salvati nel repo).
- Decisioni con data: elenco aree NXP "scelto da me [deduzione]" (Claude); 2026-12-13.
- Numeri: come nel .out. Nota: il percorso dell'indice è scritto come /home/user/fenvix/... (diverso dal percorso attuale del repo).
- Domande aperte: è una stima del rischio, non una misura dei conflitti reali.
- Collegamenti: fonte R1003; calcolo O3 (stessa finestra).

### `docs/ricerca-idee/calcoli/R1_cra_stable_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (6.12: 61, 6,1 g, 19.805, 253, 1,28%; 6.6: 46, 7,9 g, 15.285, 221, 1,45%). MISURATO.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R1_vm_in_piu.awk` (5 righe) — LETTO TUTTO
- Cosa contiene: secondo modo: conta le VM da 4 GB intere in più invece dei GB.
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: R1_vm_in_piu.py.

### `docs/ricerca-idee/calcoli/R1_vm_in_piu.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py.
- Numeri (STIMATO, etichetta mia): fredda 25%: +171 GB, +3.067 EUR/anno per host, a noi 767; 30%: +219 GB, 3.943, a noi 986; 35%: +276 GB, 4.954, a noi 1.239. 100 host al 30%: 394.313 EUR/anno, a noi 98.578; 1.000 host: 3.943.131, a noi 985.783.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R1_vm_in_piu.py` (20 righe) — LETTO TUTTO
- Cosa contiene: revisione CEO del memo ricerca-prodotto-14-12, candidato 1: ricavo in più per host KVM già installato se la memoria fredda va su NVMe e il provider vende più VM sulla stessa RAM, contro il risparmio una tantum di DRAM non comprata (J1).
- Decisioni con data: nessuna decisione; 2026-12-13 (il testo cita memo del 14-12).
- Numeri: host 512 GB DRAM (ipotesi come J1); quota fredda 25-35% (Google 32% a 2 min [J1034], Meta 35% a 5 min [A029], RIPORTATO); Hetzner CX23 4 GB 5,99 EUR/mese dal 15/6/2026 (RIPORTATO K2005); nostra quota 25%.
- Domande aperte: "la CPU dell'host non è il collo di bottiglia (NON verificato)"; il prezzo VM include vCPU e disco (tetto).
- Collegamenti: J1, J1034, A029, K2005, memo ricerca-prodotto-14-12.

### `docs/ricerca-idee/calcoli/R1_vm_in_piu_awk.out` (3 righe) — LETTO TUTTO
- Cosa contiene: uscita awk con VM intere: 128 -> 170/182/196 VM (+42/+54/+68), ricavo 3.019/3.882/4.888 EUR/anno per host (STIMATO). Vicino ma non identico al .py (3.067/3.943/4.954) perché conta VM intere.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R2_dati/eurostat_sbs_J631_turnover_2023.json` (1 riga, 7.386 byte) — CATALOGATO (letto con programma)
- Cosa contiene: estratto JSON-stat 2.0 di Eurostat "Enterprise statistics by size class and NACE Rev. 2 activity" (aggiornato 2026-09-30): indicatore NETTUR_MEUR (fatturato netto, M EUR), attività J631 (elaborazione dati, hosting e attività connesse), anno 2023, 8 classi di addetti x 37 paesi, 134 valori (molti con stato "C" = confidenziale).
- Valori chiave (RIPORTATO, Eurostat): UE27 0-9 addetti 18.216,32; 10-19 5.421,16; 20-49 10.500,00; 50-249 28.753,23; >=250 125.177,75 M EUR. Italia totale 13.721,48 M EUR (50-249 non disponibile); Germania totale 21.602,83; Francia 19.509,66.
- Serve a: R2_host_kvm.py (modo B, fatturato dei provider medi 20-249 addetti = 39.253,23 M EUR).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R2_host_kvm.awk` (26 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di R2: totali Eurostat scritti a mano; modo A sommato per fascia; modo B per classe di addetti separata (non con la media); sovrapposizione e valore a tappeto.
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: R2_host_kvm.py.

### `docs/ricerca-idee/calcoli/R2_host_kvm.out` (22 righe) — LETTO TUTTO
- Cosa contiene: uscita di R2_host_kvm.py.
- Numeri: Eurostat J63.1 UE27 2023, 20-249 addetti: fatturato 39.253,23 M EUR, 2.632 imprese, media 14,91 M EUR (RIPORTATO). Modo A: 190,9-587,9 server per provider, 14.318-134.036 host KVM; modo B: ricavo per host 7.834-15.667 EUR/anno, 143-666 host per provider, 35.697-253.209 host; sovrapposizione 35.697-134.036 host; valore a tappeto 22,7-256,1 M EUR/anno; primi 10-20 clienti 318-11.466 k EUR/anno (STIMATO). Prezzi per GB-mese (RIPORTATO R2006/R2007/R2015): Aruba 1,37; OVH 0,95; Servereasy 2,00; Keliweb 9,97; Seeweb shared 8,76; Seeweb high memory 2,48; Infomaniak 1,02 prima e 2,86 EUR/GB-mese dal 1/1/2027. Host Infomaniak tipo (2,3 TB RAM, 85%) 23.911 -> 67.140 EUR/anno.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R2_host_kvm.py` (82 righe) — LETTO TUTTO
- Cosa contiene: R2 - quanti host KVM hanno i provider VPS/cloud medi (20-249 addetti) UE27 e quanto valgono per noi; prezzi per GB letti al giro 13. Riga "cosa vendiamo e a chi" presente (software sull'host KVM che sposta su NVMe la RAM fredda delle VM).
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: 250-380 provider medi UE27 con VPS e flotta >50 server (STIMATO, calcolo O2_provider_medi); 16% con 51-200 server e 17% oltre 200 (RIPORTATO, sondaggio WebPros 446 provider, O2037); server per provider 75-150 / 300-1.000 (IPOTESI); Infomaniak 330 addetti ~6.000 server in D4 (RIPORTATO R2078); quota host KVM 0,30-0,60 (IPOTESI); quota fatturato VPS 0,15-0,35 (IPOTESI); prezzo 1,50-3,00 EUR/GB-mese (calcolo M1); valore per noi 637-1.911 EUR/host/anno (STIMATO da M1).
- Domande aperte: molte ipotesi dichiarate (server per provider, quote).
- Collegamenti: R2_dati/eurostat_sbs_J631_turnover_2023.json, O2_dati/eurostat_sbs_J631_2023.json, O2_provider_medi, M1, fonti O2037, R2006, R2007, R2015, R2075, R2078.

### `docs/ricerca-idee/calcoli/R2_host_kvm_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (A 14.318-134.036; B 35.696-253.209 (35.697 nel .py, arrotondamento); sovrapposizione 35.696-134.036; 22,7-256,1 M EUR/anno).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R3_kw_gpu.awk` (25 righe) — LETTO TUTTO
- Cosa contiene: R3 rifatto in awk (stesse fonti del .py).
- Decisioni con data: nessuna; 2026-12-13. Collegamenti: R3_kw_gpu.py.

### `docs/ricerca-idee/calcoli/R3_kw_gpu.awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (98 server/784 GPU; A 128.400-1.532.160 $ modo 1 e 227.059-2.026.153 $ modo 2; B 642.000-5.760.000 $ e 460.000-1.600.000 $; per GPU 164/570/1.954 $).
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/R3_kw_gpu.py` (52 righe) — LETTO TUTTO
- Cosa contiene: R3 (giro 13) - valore per cliente di due candidati "potenza": A) più server GPU negli stessi kW già contrattati in colocation (cliente con 1.000 kW, server HGX H100 10,2 kW); B) kW "interrompibili" rivenduti dal colocation sulla potenza affittata e non usata (10.000 kW affittati, usati 60%). Quota nostra 20%.
- Decisioni con data: nessuna; 2026-12-13.
- Numeri: guadagno capacità g 0,10 (Meta, RIPORTATO R3045), 0,19 (Lambda B200, DICHIARATO R3011), 0,266 (OCP, STIMATO da R3001); "Su Hopper il guadagno NON è misurato"; prezzo colocation 107-157 $/kW-mese Montreal, 335-480 Singapore, ~196 Nord America (RIPORTATO R3017/R3019); noleggio H100 2,35/3,00/3,29 $/h (RIPORTATO B032/R3025/R3021); costo GPU 1,69 ammortamento + 0,21 elettricità $/h (C035); utilizzo 0,8 (IPOTESI); usati 60% (RIPORTATO R3037); f e sconto 0,5 (IPOTESI, nessun prezzo pubblico); costruzione 11.500-12.000 $/kW (RIPORTATO R3017), vita 15-25 anni (R3025); quota 20% (IPOTESI; Hammerhead senza numero R3028).
- Domande aperte: guadagno su Hopper non misurato; nessun prezzo pubblico del kW interrompibile.
- Collegamenti: scheda C-2 (406-608 EUR/GPU/anno), fonti R3001-R3045, B032, C035.

### `docs/ricerca-idee/calcoli/R3_kw_gpu.py.out` (13 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py.
- Numeri (STIMATO): A: 98 server (784 GPU); basso 128.400 $/anno modo 1 (noi 25.680), 227.059 modo 2 (noi 45.412); medio 446.880 / 1.110.067 (noi 89.376 / 222.013); alto 1.532.160 / 2.026.153 (noi 306.432 / 405.231). B: basso 642.000 / 460.000 (noi 128.400 / 92.000); medio 1.764.000 / 881.250; alto 5.760.000 / 1.600.000 (noi 1.152.000 / 320.000). A per GPU: 164 / 570 / 1.954 $/GPU/anno.
- Decisioni con data: nessuna; 2026-12-13.

### `docs/ricerca-idee/calcoli/T1_ddr4_cxl.awk` (15 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (awk + sort) di T1_ddr4_cxl.py.
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: T1_ddr4_cxl.dati.

### `docs/ricerca-idee/calcoli/T1_ddr4_cxl.dati` (17 righe) — LETTO TUTTO
- Cosa contiene: 16 inserzioni eBay di DDR4 RDIMM "Used" >= 32 GB (capacità GB, prezzo USD, riga della fonte), generate da T1_estrai.py: 13 da 32 GB (122,90-375 $), 2 da 64 GB (439 e 499 $), 1 da 128 GB (748 $). RIPORTATO (eBay).
- Decisioni con data: nessuna; 2026-12-14.
- Collegamenti: fonti/cxl-ddr4-14-12/ebay_ddr4_rdimm.txt.

### `docs/ricerca-idee/calcoli/T1_ddr4_cxl.py` (19 righe) — LETTO TUTTO
- Cosa contiene: T1 - costo al GB della DDR4 server usata (eBay) contro la DDR5 nuova (Hostinger: 64 GB DDR5 "more than 3.000 EUR", K2062 r.102) e prezzo massimo di una scheda CXL da 8 RDIMM (512 GB) perché DDR4 usata + scheda costi come la DDR5.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: cambio 1 EUR = 1,0855 USD (BCE 10/12/2026, RIPORTATO); DDR5 3.000 EUR/64 GB (DICHIARATO Hostinger, limite basso).
- Collegamenti: fonti/tre-idee-14-12/C10-cambi-bdi-20261210.txt, K2062, T1_ddr4_cxl.dati.

### `docs/ricerca-idee/calcoli/T1_ddr4_cxl_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica al .py.
- Numeri (STIMATO da dati RIPORTATI): 16 inserzioni; DDR4 usata 3,84 / 5,22 (mediana) / 11,72 USD/GB; DDR5 46,88 EUR/GB = 50,88 USD/GB; rapporto 13,2x / 9,7x / 4,3x; scheda CXL di pareggio per 512 GB 24.086 / 23.380 / 20.052 USD.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/T1_ddr4_cxl_py.out` (6 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py, identica all'awk (vedi sopra).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/T1_estrai.py` (19 righe) — LETTO TUTTO
- Cosa contiene: estrae da fonti/cxl-ddr4-14-12/ebay_ddr4_rdimm.txt le inserzioni "Used" >= 32 GB; nome = riga dopo "NRank N". Esclusa la r.93 (Samsung M393A4K40CB2) perché il nome non scrive il taglio.
- Decisioni con data: esclusione r.93 (Claude, regola di estrazione); 2026-12-14.
- Collegamenti: T1_ddr4_cxl.dati.

### `docs/ricerca-idee/calcoli/T1_spesa_ram.awk` (15 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di T1_spesa_ram.py, caso per caso.
- Decisioni con data: nessuna; 2026-12-14.
- Nota: la riga Lovable usa "200000 * 365 * ore * GiB" (GiB-ora annue) invece di sandbox medie x 8760: dà lo stesso numero.

### `docs/ricerca-idee/calcoli/T1_spesa_ram.awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, coincide col .py (prezzi RAM 0,00375/0,00338/0,00492 $/GiB-ora; Mistral 0,18-5,17 M$, noi 13-647 k$; Lovable 0,12-1,44 M$, noi 9-180 k$).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/T1_spesa_ram.py` (39 righe) — LETTO TUTTO
- Cosa contiene: T1 - ordine di grandezza della spesa in RAM delle sandbox di agenti di due clienti GKE nominati (Mistral, Lovable). Riga "cosa vendiamo e a chi": componente che libera la RAM delle sandbox degli agenti mentre aspettano, per chi le fa girare sul proprio Kubernetes (GKE). Conta solo la RAM, a listino.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Azure D8s 0,384 / E8s 0,504 $/h (Intel), D8as 0,344 / E8as 0,452 (AMD) (RIPORTATO T1032) -> 0,00375 / 0,00338 $/GiB-ora; GKE Autopilot 0,0049225 $/GiB-ora (RIPORTATO T1030); 2 GiB per sandbox Kata su AKS (RIPORTATO T1019), 4 GiB ipotesi; Mistral picchi 30.000 sandbox (RIPORTATO J5004), media 10-100% (ipotesi); Lovable 200.000 progetti/giorno (DICHIARATO T1011), 0,25-1 ore per progetto (ipotesi); liberiamo 30-50%, quota 25% (ipotesi).
- Domande aperte: prezzo RAM su GKE Standard "non verificato" (T1029 senza prezzi nel testo).
- Collegamenti: T1011, T1019, T1029, T1030, T1032, J5004.

### `docs/ricerca-idee/calcoli/T1_spesa_ram.py.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py (vedi sopra). Numeri STIMATO: Mistral spesa RAM 0,18-5,17 M$/anno, a noi 13-647 k$/anno; Lovable 0,12-1,44 M$, a noi 9-180 k$.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE1_calcoli.awk` (15 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di UE1 (prima per giorno, poi moltiplicato).
- Decisioni con data: nessuna; 2026-12-14 (primo commit). Collegamenti: UE1_calcoli.py.

### `docs/ricerca-idee/calcoli/UE1_calcoli.awk.out` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica al .py.out (vedi sotto).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE1_calcoli.py` (32 righe) — LETTO TUTTO
- Cosa contiene: UE1 (giro 15) - tema fatture/pagamenti/tasse: (1) fatture PA pagate in ritardo e interessi di mora; (2) valore per un fornitore tipo e quota nostra 25%; (3) costi di accesso Peppol; (4) quota dei ricavi di BILL da commissioni.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: PA 2024 207,2 mld EUR di fatture, 81,5% dell'importo pagato nei termini, 30,4 M fatture (RIPORTATO UE1038/UE1017); saggio mora 2° semestre 2026 10,40% (RIPORTATO UE1010); Peppol AP 1-50 addetti: iscrizione 1.050, annuale 1.850, certificato 1.500 EUR (RIPORTATO UE1051); BILL FY25 commissioni 1.028,7 / ricavi 1.462,6 M$, float 161,8 (DICHIARATO UE1003). Ipotesi: ritardo medio 15/30/60 gg; quota in numero = quota in importo (non verificato); fornitore tipo 2 M EUR/anno, 45 gg, fattura media 10.000 EUR.
- Domande aperte: quota fatture in ritardo per numero non verificata.
- Collegamenti: UE1003, UE1010, UE1017, UE1038, UE1051.

### `docs/ricerca-idee/calcoli/UE1_calcoli.py.out` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita.
- Numeri (STIMATO): fatture PA 2024 pagate oltre il termine 38,33 mld EUR; mora 164/328/655 M EUR/anno (15/30/60 gg); forfait 40 EUR = 225 M EUR; fornitore tipo mora 4.744 + forfait 1.480 = 6.224 EUR/anno, a noi 1.556 EUR/anno; Peppol AP 4.400 EUR primo anno, 3.350 dopo; BILL commissioni 70,3% dei ricavi, float 11,1%.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE2_calcoli.awk` (29 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di UE2: ARR per cliente, segmento PA, multe, ACN, e conteggi sul catalogo TSV (schede, livelli, fornitori, anni, parole GRC).
- Decisioni con data: nessuna; 2026-12-14.
- Nota: la riga 3 dell'awk stampa solo la multa "importante"; l'awk non ricalcola il punto ISO 27001.

### `docs/ricerca-idee/calcoli/UE2_calcoli.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita di UE2_calcoli.py.
- Numeri: ARR per cliente Vanta 20.000 $ (dic 2026), 18.750 (apr 2026), Drata 14.286, OneTrust 35.714 (STIMATO da DICHIARATO); segmento >= 500 PA/allegato III+IV su 21.800 soggetti NIS = 2,3% (RIPORTATO UE2077); spesa teorica segmento 2,5-20 M EUR/anno; nostra quota 5% = 25 clienti = 125.000-1.000.000 EUR/anno; tutti i NIS 109-872 M EUR/anno (STIMATO); multe PA essenziale 25.000-125.000 EUR, importante 16.667-83.333; ISO 27001 1.500-3.000 EUR (DICHIARATO); istruttoria ACN 30-60 giorni. Catalogo: 1.968 schede SaaS CSP (1.647 livello 1, 321 livello 2), 859 fornitori, media 2,29; primi: Maggioli 51, Actainfo 22, Axios 21, Argo 20, PA33 19; inizio 2024/2025/2026 = 85/1.391/492; fine 2026-2029 = 3/85/1.391/489; 40 schede con parole GRC/NIS2/privacy (MISURATO sul catalogo).
- Decisioni con data: nessuna; 2026-12-14. Domande aperte: estensioni ISO 27017/27018 e polizza "NON VERIFICATO".

### `docs/ricerca-idee/calcoli/UE2_calcoli.py` (55 righe) — LETTO TUTTO
- Cosa contiene: UE2 (giro 15) - conformità e regole UE/Italia. Riga "cosa vendiamo e a chi": software di conformità NIS2 (misure di base ACN) venduto come SaaS qualificato ACN (QC1) alle PA italiane soggetti NIS.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Vanta ARR 400 M$ / >20.000 clienti (dic 2026, UE2013), 300 M$ / 16.000 (apr 2026, UE2012); Drata 100 M$ / >7.000 (UE2050); OneTrust 500 M$ / >14.000 (UE2068) (DICHIARATO); PA allegato III >300, allegato IV >200, NIS totali 21.800 (RIPORTATO UE2077, limiti inferiori); prezzo 5.000-40.000 EUR/anno fascia PMI (RIPORTATO, stima di terzi UE2070); quota 5% IPOTESI; multe art. 38 c.9 (UE2059); ISO 27001 Amtivo (UE2054, venditore); ACN 30/60 gg (UE2033, durata integrazioni non nota).
- Collegamenti: UE2_dati/catalogo_acn_saas_csp.tsv, UE2_estrai_catalogo.py.

### `docs/ricerca-idee/calcoli/UE2_calcoli_awk.out` (20 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py su tutti i numeri (anni in ordine diverso).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE2_dati/catalogo_acn_saas_csp.tsv` (1.969 righe) — CATALOGATO (letto con programma)
- Cosa contiene: tabella TSV con intestazione id, livello, fornitore, servizio, inizio, fine: 1.968 schede SaaS qualificate di fornitori privati (CSP) dal Catalogo cloud pubblico ACN, tutte con 6 colonne; es. "SA-1 1 BEELIVEIT s.r.l. GGAP 25/08/2025 25/08/2028". Validità di 3 anni.
- Numeri (MISURATO col programma UE2_calcoli): 1.647 livello 1, 321 livello 2; 859 fornitori distinti; 40 schede GRC/privacy.
- Serve a: UE2_calcoli.py/.awk punto 5 (quanti concorrenti SaaS qualificati, rinnovi).
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: UE2_estrai_catalogo.py.

### `docs/ricerca-idee/calcoli/UE2_estrai_catalogo.py` (23 righe) — LETTO TUTTO
- Cosa contiene: estrae dalle pagine HTML scaricate del Catalogo cloud ACN le schede SaaS CSP (livello, fornitore, servizio, date) con un'espressione regolare, e scrive il TSV. "Nessuna stima: solo ciò che c'è nel catalogo pubblico". Usa BeautifulSoup.
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: UE2_dati/catalogo_acn_saas_csp.tsv.

### `docs/ricerca-idee/calcoli/UE3_fse_mercato.awk` (20 righe) — LETTO TUTTO
- Cosa contiene: UE3, stessi conti del .py rifatti in awk dai dati grezzi (strutture private accreditate, contributi ATS Brescia netti, una tantum, fondi, canoni).
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: UE3_fse_mercato.py.

### `docs/ricerca-idee/calcoli/UE3_fse_mercato.out` (21 righe) — LETTO TUTTO
- Cosa contiene: uscita di UE3_fse_mercato.py.
- Numeri: ambulatori+laboratori privati accreditati 2022: Italia 5.360, Lazio 559, Campania 1.221, Puglia 427, tre regioni 2.207 (STIMATO da RIPORTATO OASI); contributo per struttura netto IVA 4.000-20.000 EUR, mediana 8.000, media 10.429; somma lorda 89.060 (= decreto); una tantum Italia 21,4-107,2 M EUR, tre regioni 8,8-44,1 M EUR (STIMATO, "DEDUZIONE"); fondi PNRR Lombardia 5.000.000 + Toscana 5.172.287 = 10.172.287 EUR (RIPORTATO); Lombardia impegnati 1.175.916 = 23,5%; BeebeeDoc 540 EUR/anno, ArzaMed 1.188 EUR/anno (DICHIARATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE3_fse_mercato.py` (43 righe) — LETTO TUTTO
- Cosa contiene: UE3 (giro 15) - candidato "FSE 2.0 per strutture private": quante strutture private accreditate (Italia e Lazio/Puglia/Campania dove il FSE pesa sull'accreditamento), quanto vale un adeguamento FSE per struttura (contributi PNRR ATS Brescia, DDG 211/2026), ordine di grandezza una tantum, fondi regionali, canoni dei gestionali.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: OASI 2024 tab. 4.7 (dati 2022): Italia 9.085 strutture, 59% private accreditate; Lazio 776/72%; Campania 1.471/83%; Puglia 776/55% (RIPORTATO); contributi lordi 18.300/24.400/12.200/4.880/9.760 x3 (RIPORTATO UE3071); Lombardia DGR XII/3731/2024 5 M; Toscana bando 2026 5.172.287,27; decreto 18931/2025 1.175.916,18 impegnati (RIPORTATO); BeebeeDoc 45 EUR/mese, ArzaMed 99 EUR/mese (UE3056).
- Domande aperte: strutture solo autorizzate "numero non trovato"; studi di liberi professionisti non obbligati (UE3061); ospedali esclusi.
- Collegamenti: UE3038, UE3045, UE3056, UE3061, UE3071.

### `docs/ricerca-idee/calcoli/UE3_fse_mercato_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (5.360/559/1.221/427/2.207; 4.000-20.000, media 10.429, 89.060; 21,4-107,2 e 8,8-44,1 M EUR; 10.172.287, 23,5%; 540, 1.188).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE4_calcoli.awk` (23 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di UE4 (legge UE4_dati.tsv; date con il giorno giuliano invece di datetime).
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: UE4_dati.tsv, UE4_calcoli.py.

### `docs/ricerca-idee/calcoli/UE4_calcoli.awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py. Punto 6 fa anche un controllo: 60.000 EUR (due servizi) x 12/57 = 12.631,58, uguale a quanto scrive la determina OGS.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE4_calcoli.py` (35 righe) — LETTO TUTTO
- Cosa contiene: UE4 - conti sul tema conformità NIS2 (senza intestazione descrittiva): ARR per cliente di Vanta/Drata/Sprinto, ingegneri Vanta, crescita integrazioni Vanta, spesa teorica dei soggetti NIS non PA, costo annuo NIS2 stimato dal governo tedesco, prezzo OGS, valore del -20% di carico, ritmo degli atti ACN 2025-2026, finestre del portale ACN.
- Decisioni con data: nessuna; 2026-12-14. Date degli atti ACN: 14/4/2025, 4/9/2025, 19/12/2025, 13/4/2026, 14/7/2026, 18/9/2026, 20/10/2026.
- Numeri: vedi UE4_dati.tsv e .out.
- Collegamenti: UE4_dati.tsv.

### `docs/ricerca-idee/calcoli/UE4_calcoli.py.out` (25 righe) — LETTO TUTTO
- Cosa contiene: uscita.
- Numeri (STIMATO da dati DICHIARATI/RIPORTATI): ARR/cliente Vanta 20.000 $, Drata 20.000 $, Sprinto 4.600 $; Vanta ingegneri stimati 744; integrazioni Vanta +23,75/mese (apr-dic 2023), x6,67 da fine 2022 al 2026; soggetti NIS non PA (massimo) 21.300; spesa se tutti pagano 5.000 EUR = 106,5 M EUR/anno, a 3.200 EUR = 68,16 M; 1% = 213 clienti -> 1,065-8,52 M EUR/anno; costo annuo NIS2 (Germania) soggetto importante 85.988 EUR, essenziale 215.032 EUR; OGS 9.631,58 EUR/anno; -20% carico = 12.337,6 EUR/anno (220 ore); 7 atti ACN, intervallo medio 92,3 giorni; regole del portale sostituite dopo 115 e 190 giorni; finestre portale ACN 59+47+61 = 167 giorni/anno.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE4_dati.tsv` (28 righe) — LETTO TUTTO
- Cosa contiene: tabella chiave-valore-fonte usata da UE4_calcoli.
- Numeri: NIS soggetti 21.800 ("oltre", Relazione ACN 2025, UE2077, RIPORTATO); PA min 500; Vanta ARR 400 M$ / 20.000 clienti (nov 2026, UE4037, DICHIARATO); Drata 160 M$ (gen 2026) / 8.000 (feb 2026) (UE4020, DICHIARATO); Sprinto 23 M$ (lug 2026) / 5.000 (dic 2026) (UE4015); Vanta 1.695 dipendenti, 43,9% ingegneria (UE4045, Revelio, stima terzi, RIPORTATO); integrazioni Vanta 60 (fine 2022), 110 (apr 2023), 300 (dic 2023), 400+ (2026) (DICHIARATO UE4005/UE4006/UE4044); ore NIS2 Germania importante 1.100, essenziale 2.752, materiali 24.300/60.700 EUR, tariffa 56,08 EUR/h (RIPORTATO UE4014, stima governo tedesco); OGS servizio NIS2 45.750 EUR per 57 mesi (apr 2026-dic 2030) (RIPORTATO UE4034); Formalize -20% carico (DICHIARATO UE4013); software PMI 5.000-40.000 EUR (DICHIARATO Legiscope UE4047/UE2070); Cyberday 3.200 EUR (<20 dip., UE4044); consulenza NIS2 PMI 25.000-120.000 EUR (RIPORTATO FBK UE4035).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE5-calcoli.awk` (10 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di UE5 (stessi conti A-G).
- Decisioni con data: nessuna; 2026-12-14. Nota: l'awk non stampa la riga malasanità.

### `docs/ricerca-idee/calcoli/UE5-calcoli.out` (11 righe) — LETTO TUTTO
- Cosa contiene: uscita di UE5-calcoli.py.
- Numeri: spesa RC auto danni alla persona 2025 7,0 mld EUR (RIPORTATO: feriti 4,5 + morti 2,5); compensi assistenza danneggiati 210-980 M EUR/anno con quota assistita 30-70% (STIMATO, ipotesi non verificata); EvenUp 75.000 $/anno per studio, 1.040.000 casi/anno, 144 $ per caso (STIMATO da DICHIARATO); Docsy minimo 864 EUR/anno, Lexroom 1.150 EUR/anno per cliente (DICHIARATO); tabelle micro +2,60%, TUN +1,70% (controllo: atteso 2,6 e 1,7); Taddia 300 pratiche/anno per sede (tetto); malasanità 16.094 sinistri 2023, liquidato medio Marsh 78.000 EUR (RIPORTATO); pilot sede 300 pratiche x 3-6 ore x 40 EUR/h = 36.000-72.000 EUR/anno (STIMATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE5-calcoli.py` (27 righe) — LETTO TUTTO
- Cosa contiene: UE5 - "EvenUp -> Italia" (danno alla persona): spesa RC auto per danni alla persona, compensi di chi assiste i danneggiati (10-20%), ricavi EvenUp, prezzi di Docsy/Lexroom, aggiornamenti tabellari, pratiche Taddia, malasanità, valore del pilot.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: fonti UE5018 (spesa), UE5011 (10-20%), EvenUp 150 M$ ARR / 2.000 studi / 20.000 casi a settimana (UE5049), Docsy 72 EUR/mese (UE5020), Lexroom 23 M EUR ARR / 20.000 studi (UE5033), tabelle micro 963,40 -> 988,45, TUN 2.612,40 -> 2.656,80 (UE5038/UE5006/UE5002), Taddia 30.000 pratiche / 100 sedi (UE5029), malasanità 16.094 (UE5055/UE5054); costo pubblico/privato 83.000/36.000 nel codice ma non stampati. Ipotesi: quote 30/50/70% "NON verificata", 3-6 ore e 40 EUR/h "NON verificata".
- Collegamenti: UE3049, UE5002-UE5055.

### `docs/ricerca-idee/calcoli/UE5-calcoli_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (manca solo la riga malasanità).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-accreditati.awk` (17 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk: stesse conte sulla lista dei software accreditati al Gateway FSE 2.0, ma senza unire i fornitori equivalenti.
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: fonti/UE6011-accreditati-results.txt.

### `docs/ricerca-idee/calcoli/UE6-accreditati.out` (76 righe) — LETTO TUTTO
- Cosa contiene: uscita di UE6-accreditati.py.
- Numeri (MISURATO col programma sulla lista ufficiale): 580 righe; 281 fornitori (normalizzati); 469 applicativi; per tipo: RSA 251 applicativi/202 fornitori, RAD 130/119, LDO 129/98, LAB 100/87, VPS 49/37, PSS 37/28, SING_VACC 22/15, CERT_VACC 19/14, RAP 18/15, LAB_TRASF 5/3; righe per anno 2023 245, 2024 137, 2025 141, 2026 57; ultima data 2026-05-07; tutte gateway versione 1.0; 149 fornitori con LAB o RAD; Dedalus 25 applicativi, GPI 25, Tesi 13, Affidea 4, Zucchetti 3; 43 applicativi con nome da "strato/connettore" (elenco completo: es. DEDALUS caleido_fse20_connector, GPI FSE_SENDER, LABICA fse2-connector, VARIAN Aria_FSE_Gateway, SPEIT FSE INI Adapter, DATASOFTWARE fseENABLER...).
- Decisioni con data: nessuna; 2026-12-14. Nota: IANIRIINFORMATICA risulta con 0 applicativi perché unito a DOCPLANNER.

### `docs/ricerca-idee/calcoli/UE6-accreditati.py` (52 righe) — LETTO TUTTO
- Cosa contiene: conta la lista ufficiale dei software convalidati al Gateway FSE 2.0 (fase 1), dal README del repo ministero-salute/it-fse-accreditati scaricato il 14/12/2026: righe, fornitori normalizzati (unendo gli equivalenti dichiarati), applicativi, copertura per tipo di documento, anni, fornitori nominati, applicativi "strato/connettore" (parole chiave "scelta mia").
- Decisioni con data: elenco parole chiave strato scelto da Claude; 2026-12-14.
- Collegamenti: fonti/UE6011-accreditati-results.txt.

### `docs/ricerca-idee/calcoli/UE6-accreditati_awk.out` (19 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py tranne i fornitori: 283 senza unire gli equivalenti (contro 281 uniti). Righe 580, applicativi 469, tipi identici, 43 strato, ultima data 2026-05-07 (MISURATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-mercato-riconvalide.awk` (10 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk per "applicativi con 2 o più righe (riconvalidati)" di UE6-mercato.py.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-mercato-riconvalide_awk.out` (1 riga) — LETTO TUTTO
- Cosa contiene: 94 applicativi riconvalidati su 476 (nome fornitore grezzo) (MISURATO); coincide col .py.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-mercato.awk` (8 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk dei numeri di mercato UE6 (strutture private accreditate 2023, Calabria, quota qualità Sicilia).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-mercato.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita di UE6-mercato.py.
- Numeri (STIMATO da RIPORTATO OASI 2025): ambulatori+lab privati accreditati 2023 Italia ~5.445; Lazio 556, Campania 1.230, Puglia 439, Sicilia 1.143, Calabria 255; quattro regioni ~3.368; Calabria integrati al FSE al 55% (aprile 2026) ~140, non integrati ~115; Sicilia quota annua assegnata col punteggio qualità ~157.653.300 EUR; 94 su 476 applicativi riconvalidati (MISURATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-mercato.py` (27 righe) — LETTO TUTTO
- Cosa contiene: riga "cosa vendiamo e a chi": strato software che porta al FSE 2.0 (CDA2 validato, firmato, pubblicato) i referti prodotti dal software già in uso in laboratori, centri di diagnostica e poliambulatori PRIVATI. Conta solo strutture private accreditate (OASI 2025, dati 2023) e soldi SSN legati al FSE (Sicilia). Fuori: ospedali pubblici, medici di famiglia, studi singoli.
- Decisioni con data: perimetro del mercato (cosa si esclude); 2026-12-14.
- Numeri: OASI tab. 4.6: Italia 9.121 / 59,7%; Lazio 783/71%; Campania 1.485/82,8%; Puglia 799/55%; Sicilia 1.483/77,1%; Calabria 440/58% (RIPORTATO UE6075); Calabria integrate 55% (aprile 2026); Sicilia budget ambulatori 323.906.600, PMA 6 M, garanzia 1,4 M, locali 1,2 M, metà col punteggio qualità (RIPORTATO UE6032/UE3072).
- Collegamenti: UE6011, UE6032, UE6075, UE3072.

### `docs/ricerca-idee/calcoli/UE6-mercato_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (manca la riga separata "Calabria 255" nell'elenco regioni, ma la riga Calabria finale c'è).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-spec-cambi.awk` (5 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk: conta le righe versione+data nel registro modifiche del Gateway e nella checklist di accreditamento.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-spec-cambi.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita di UE6-spec-cambi.py.
- Numeri (MISURATO col programma sui documenti ufficiali): 33 versioni delle specifiche Gateway (1.1 -> 2.27): 2022 10, 2023 2, 2024 6, 2025 5, 2026 10; 15 versioni nel 2025-2026; 10 versioni della checklist di accreditamento dal 2024-06-12 al 2026-03-19 (21,2 mesi, una ogni 2,4 mesi); 6 tipi di documento nuovi nel 2026 (TPI, LETT_SCREEN, LETT_VACC, CCE il 30/1/2026; TELEV, REL_CTC il 19/3/2026).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE6-spec-cambi.py` (30 righe) — LETTO TUTTO
- Cosa contiene: quante volte cambiano le regole tecniche del FSE 2.0 ("prova che la manutenzione pesa"), da fonti/UE6016 (registro specifiche REST Gateway) e fonti/UE6015 (changelog checklist).
- Decisioni con data: nessuna; 2026-12-14.
- Domande aperte: la riga 2.4 riporta 21/02/2022 ma sta tra 12/12/2022 e 03/03/2023 ("refuso probabile: 2023").
- Collegamenti: UE6015, UE6016.

### `docs/ricerca-idee/calcoli/UE6-spec-cambi_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (33 versioni, per anno 10/2/6/5/10; 10 checklist). MISURATO.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE7_calcoli.awk` (14 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di UE7 (somme a mano, rapporti invertiti): incentivi all'assunzione, non usati, recupero, consulenti del lavoro.
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: UE7_calcoli.py.

### `docs/ricerca-idee/calcoli/UE7_calcoli.awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: uscita awk.
- Numeri (STIMATO): incentivi 2024 6.059,6 M EUR (26,7% di 22.677,0), 2025 3.826,1 M EUR (18,3% di 20.881,3); giovani 4.337 EUR/beneficiario, Sud PMI 1.198 EUR/lavoratore; potenziale 2.697 - usato 1.699 = non usato 998 M EUR/anno (tetto alto); Donne 22,1%; recupero 5/10/25% = 50/100/249 M EUR, fee 10/20/49,9 M EUR, 379/759/1.897 EUR per iscritto CdL; volume CdL 3,25 mld EUR; 19 atti in 30 mesi = uno ogni 1,6 mesi.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/UE7_calcoli.py` (52 righe) — LETTO TUTTO
- Cosa contiene: UE7 (giro 16) - esoneri contributivi non usati. Riga "cosa vendiamo e a chi": software per consulenti del lavoro/uffici paghe che trova esoneri contributivi spettanti e non usati e prepara il recupero sui flussi UniEmens. Conta solo agevolazioni a favore del datore.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Rapporto INPS XXV 2026 tab. 1.16 (RIPORTATO UE7020): 2024 giovani 1.876,6, donne 102,4, decontribuzione Sud 3.748,1, over50 108,4, altri 223,7 M EUR, totale agevolazioni datori 22.677,0; 2025 giovani 1.699,2, donne 46,4, Sud 343,7, Sud PMI 1.377,8, over50 125,4, altri 233,2, totale 20.881,3; giovani 2025 1.700 M / 392 mila beneficiari; Sud PMI 1,15 mln lavoratori; tasso di utilizzo incentivi giovani 63% (RIPORTATO UE7046, platea sovrastimata); Bonus Donne 7.874 assunzioni contro 35.700 previste; fee 20% (MainStreet, DICHIARATO UE7006); CdL 26.308 iscritti x 123.621 EUR (RIPORTATO UE7026/UE7027; STP contate come iscritti, IPOTESI); massimi 2026 bonus giovani 500 EUR/mese, ZES 650, donne 650, ZES 800 (RIPORTATO UE7018/UE7035); 7 atti normativi + 12 INPS gen 2024-giu 2026.
- Domande aperte: quota recuperabile a posteriori 5/10/25% IPOTESI; L 95/2024 "data non letta"; elenco atti "non completo"; arretrati gen-giu 2026 recuperabili solo nei flussi lug-set 2026.
- Collegamenti: UE7006, UE7018, UE7020, UE7026, UE7027, UE7035, UE7046; file UE7 .md.

### `docs/ricerca-idee/calcoli/UE7_calcoli.py.out` (17 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py; coincide con l'awk.
- Numeri (STIMATO): esoneri "a requisiti" 6.059,6 M EUR nel 2024 (26,7%), 3.826,1 M EUR nel 2025 (18,3%); 4.337 EUR/beneficiario giovani; 1.198 EUR/lavoratore Sud PMI; non usati giovani 998 M EUR/anno (tetto alto); Donne 22,1%; recuperabile 50/100/249 M EUR/anno, fee 10/20/49,9 M EUR; volume CdL 3,25 mld EUR; fee per iscritto 379/759/1.897 EUR/anno; massimi 12.000/6.000/15.600/15.600/19.200 EUR; arretrati 3.000 EUR; 19 atti, uno ogni 1,6 mesi.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/V1_calcoli.py` (23 righe) — LETTO TUTTO
- Cosa contiene: calcoli del tema V1 (cosa è gratis nei cloud), ognuno in due modi: sovrapprezzo EKS Auto Mode sull'EC2, sconto Spot GKE Autopilot, prezzo Cast AI via Marketplace, esempio free tier GKE. Non c'è un file .out nell'elenco.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (RIPORTATO dai listini): EC2 0,306/0,612/0,344/0,172 $/h, fee Auto Mode 0,03672/0,07344/0,04128/0,02064 $/h (V1006) -> rapporto 12% (calcolo mio: 0,1726/1,434 = 0,12, non stampato in un .out); GKE Autopilot vCPU 0,0445 -> spot 0,0133, memoria 0,0049225 -> 0,0014767 $/h (V1002) -> sconto ~70%; Cast AI 0,00694 $/CPU/ora (V1009, citato da CloudBolt) = ~5,07 $/CPU/mese; free tier GKE 0,10 $/h x 744 h = 74,40 $.
- Domande aperte: nessuna scritta. Collegamenti: V1002, V1006, V1009.

### `docs/ricerca-idee/calcoli/V3_mercato.awk` (61 righe) — LETTO TUTTO
- Cosa contiene: V3 modo 2 (dall'alto), indipendente dal modo 1: fondo commissioni = spesa cloud totale x quota Kubernetes x quota spesa in aziende grandi x risparmiabile x quota al venditore; più controllo con i ricavi attuali dei venditori. Riga "cosa vendiamo e a chi": software che riduce la spesa di calcolo dei cluster Kubernetes in cloud, pagato con quota del risparmio verificato.
- Decisioni con data: nessuna; 2026-12-14. Molte "ipotesi Claude" dichiarate.
- Numeri: spesa cloud mondiale "600 G$+" 2024 (RIPORTATO Sacra V3015); Europa 61 G EUR = 70 G$ 2024, +24% 2025 (RIPORTATO Synergy V3033); quota K8s 17,5% (35% EC2 nei container, Datadog V3002, x 50% ipotesi) - 27,6% (CNCF V3038); spesa in aziende grandi 85-95% (ipotesi Claude); risparmiabile 20-50% (Flexera 29%, Datadog 83% idle, Cast AI ~50% DICHIARATO); quota venditore 15-30% (Cast AI 15-20%, Xosphere ~14%, nOps 25%, ProsperOps 30-35%); ricavi venditori oggi: ScaleOps 10-90, Cast AI 50-100 (valutazione ~1 G$ / 10-20x), Spot 20-50 (venduto ~100 M$), altri 20-80 M$/anno (ipotesi Claude).
- Collegamenti: V3_mercato.py, memo nicchia-gke-aks, V3002-V3038, G2022, G3028, G3031, G3055.

### `docs/ricerca-idee/calcoli/V3_mercato.out` (21 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 1 (dal basso).
- Numeri (STIMATO): quota media spesa cloud su K8s 0,276; basso: A 9.124 aziende x 2,78 M$ = 25,32 G$, fondo 759,6 M$/anno; B Europa 2.322 aziende, 63,8 M$; C agenti 10 aziende, 0,4 M$; alto: A 39.121 aziende x 4,92 M$ = 192,38 G$, fondo 28.856,6 M$/anno; B 7.354 aziende, 5.424,5 M$; C 782 aziende, 195,6 M$; quota aziende target 9,4%-20,6%. Controllo sondaggio alla lettera (d=1): 475 G$/anno "impossibile, escluso".
- Decisioni con data: esclusione del caso d=1 (Claude); 2026-12-14.

### `docs/ricerca-idee/calcoli/V3_mercato.py` (123 righe) — LETTO TUTTO
- Cosa contiene: V3 modo 1 (dal basso): numero di aziende con Kubernetes x spesa K8s per azienda x risparmiabile x quota venditore; varianti A tutte, B Europa, C agenti/sandbox su Kubernetes proprio. È un tetto teorico per TUTTI i venditori, non quanto incassiamo noi.
- Decisioni con data: solo clienti >= 50k $/mese di cloud (ipotesi Claude); caso d=1 escluso; 2026-12-14.
- Numeri: aziende con K8s 96.784 (6sense V3019) - 189.468 (TheirStack V3021) (DICHIARATO venditori di dati, "non verificabili"); distribuzione spesa CNCF 2023 (~100 risposte): <10k 21%, <50k 26%, <250k 17%, <1M 12%, >1M 22%, nessuna 2% (RIPORTATO V3038); quota K8s per fasce 50/28/10/5/7% -> 27,6%; punto medio >1M 1,5-3 M$ (ipotesi); distorsione d 0,10-0,25 (ipotesi Claude); ProsperOps minimo ~10k $/mese (D002); Espresso 40% (D009); Europa 24.629 (TheirStack V3020) - 35.600 aziende, k 0,33-1,0; Europa ~12% della spesa mondiale; C: 10 aziende nominate (Mistral, Lovable, LangChain, SeaVerse, Brex, Money Forward, Notion, Amazon Sandman, Together/DeepSWE, Kuaishou) - 2% di A; spesa sandbox 0,5-2 M$/anno (ipotesi da T1).
- Domande aperte: "nessuna fonte letta dà la vera distribuzione" della spesa.
- Collegamenti: T1, memo nicchia-gke-aks, fonti V3002-V3038, D002, D009, G2021, G2036, J5004, K4016, K4022, K4024, T1005, T1011.

### `docs/ricerca-idee/calcoli/V3_mercato_awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 2 (dall'alto). Non è lo stesso conto del modo 1: dà numeri diversi ma nello stesso ordine di grandezza.
- Numeri (STIMATO): A mondo 2.677,5 - 29.261,5 M$/anno; B Europa 387,3 - 3.413,8 M$/anno; C agenti 9,4 - 62,5 M$/anno; ricavi venditori oggi 100-320 M$/anno; quota del fondo A già incassata 0,3%-12,0%; B = 14,5% di A.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W1_calcoli.awk` (16 righe) — LETTO TUTTO
- Cosa contiene: W1 rifatto in awk partendo da ore e totali annui (8.760 h/anno invece di 730 h/mese).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W1_calcoli.out` (14 righe) — LETTO TUTTO
- Cosa contiene: uscita di W1_calcoli.py.
- Numeri: Granulate 8,64 $/vCPU/mese (tutte le taglie); Azul Prime 27,38; Pepperdata 14,60; Kubex 1,00 (RIPORTATO/STIMATO da listini); Spot (NetApp 10-K FY2025): minimo 70 M$, iscritto 90 M$, massimo 119 M$ (RIPORTATO); OVHcloud Public Cloud tetto commissioni: risparmio 7,7-42,9 M EUR/anno, commissioni 1,53-12,86 M EUR/anno (STIMATO); cluster Hadoop/Kafka 100 nodi x 32 vCPU: Granulate 332, Pepperdata 561, Azul 1.051 k$/anno (STIMATO, ipotesi Claude).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W1_calcoli.py` (31 righe) — LETTO TUTTO
- Cosa contiene: W1 (costi cloud): prezzi pubblici per vCPU/mese di chi vende ottimizzazione runtime/JVM, prezzo pagato per Spot, tetto commissioni sugli impegni (Savings Plan) di OVHcloud Public Cloud.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Granulate 8.640/129.600/432.000 $/mese per 1.000/15.000/50.000 vCPU (W1016); Azul 0,075 $/h su t2.medium (W1032); Pepperdata 0,02 $/vCPU/h (W1036); Kubex 1 $/vCPU/mese (V2016); NetApp anticipo 70 M$, eventuale fino a 49, iscritto 20 (W1008); OVH Public Cloud FY2026 255,1 M EUR (RIPORTATO W1034); quote calcolo 0,40-0,70, stabile 0,50-0,80 (ipotesi Claude), sconto 15-30% (D038), quota 20-30% (G3031/G3028/G3055).
- Collegamenti: W1008, W1016, W1032, W1034, W1036, V2016, D038.

### `docs/ricerca-idee/calcoli/W1_calcoli_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (8,64/27,38/14,60; 70-119 M$; quota 0,0060-0,0504 -> 1,53-12,86 M EUR; 561/1.051/332 k$).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W2_angoli.awk` (19 righe) — LETTO TUTTO
- Cosa contiene: W2 secondo modo: tutto per GB di memoria logica in più, poi moltiplicato.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W2_angoli.out` (14 righe) — LETTO TUTTO
- Cosa contiene: uscita di W2_angoli.py.
- Numeri (STIMATO): piccolo cliente VMware 96 core, +768 GB per 3 anni: comprare DRAM 31.404 $; passare a VVF 135 = 25.782 $, VVF 190 = 41.622 $, VCF 350 = 87.702 $ (licenza + NVMe 15.702 $); nostro modo: risparmio DRAM 15.702 $, a noi 3.925 $, al cliente 11.776 $; prezzo totale con noi 19.627 $. Nutanix ARR medio 80.256 $/cliente/anno. OVE 4.703 $/nodo/anno contro VVF 17.280-24.320 e VCF 44.800 (nodo 128 core); OVE = 115 GB di DRAM.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W2_angoli.py` (54 righe) — LETTO TUTTO
- Cosa contiene: W2 (giro W, 14/12/2026) - disponibilità a pagare degli "angoli": software che fa bastare la RAM a chi ha VM su hypervisor senza memoria a livelli (vSphere Standard/Enterprise Plus 8, Express, Nutanix AHV, OpenShift Virtualization). Conta licenze hypervisor, DRAM da comprare, costo del tiering dal venditore.
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: RAM 40,89 $/GB (mediana RDIMM DDR5 11/12/2026, RIPORTATO J1016); Express 9.600 $/anno (128 core, W2050/W2051/W2053); VVF 135-190 $/core (J1048, W2049); VCF 350 $/core; NVMe 1,6 TB = costo di 128 GB DRAM (IPOTESI, J1008 via J1); Nutanix ARR 2,63 mld $, 32.770 clienti (DICHIARATO W2013/W2014); OVE 4.702,99 $/nodo/anno (W2038). Ipotesi non verificate: cliente 3 host x 96 core, +256 GB/host, 3 anni, quota 25%.
- Collegamenti: J1, J1008, J1016, J1048, W2013, W2014, W2038, W2049-W2053.

### `docs/ricerca-idee/calcoli/W2_angoli_awk.out` (11 righe) — LETTO TUTTO
- Cosa contiene: uscita awk per GB: DRAM 40,89 $/GB; tiering 33,57/54,20/114,19 $/GB; noi 25,56 $/GB; totali identici al .py (31.404; 25.782; 41.622; 87.702; 19.627); Nutanix 80.256 $; OVE 36,74 $/core/anno; 115 GB.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W3_spesa_host.awk` (26 righe) — LETTO TUTTO
- Cosa contiene: W3 rifatto tutto al mese e per GB, conversione in euro alla fine.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W3_spesa_host.out` (17 righe) — LETTO TUTTO
- Cosa contiene: uscita di W3_spesa_host.py.
- Numeri (STIMATO): host VPS 512 GB: RAM 24.000 EUR = 4.800 EUR/anno in 5 anni, affitto OVH 8.576 EUR/anno; Proxmox Community 240 EUR/anno = 5,0% della RAM (2,8% affitto); Proxmox Premium 2.200 = 45,8% (25,7%); Virtualizor 80-165 EUR; SolusVM 112 EUR. Server condiviso 200 account 128 GB: cPanel 1.206 EUR/anno, CloudLinux 132-182, LiteSpeed 365-466, software totale 1.703-1.855 EUR/anno contro RAM 1.200 (acquisto) o 2.144 (affitto) = 142-155% / 79-87%. Per account: RAM 0,50-0,89 EUR/mese, software 0,71-0,77 EUR/mese. Ricavi impliciti CloudLinux 28,8-129,6 M$/anno; WebPros 84-685 M$/anno, prezzo 2019 1.500 M$ = 2,2-17,9 volte.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W3_spesa_host.py` (59 righe) — LETTO TUTTO
- Cosa contiene: W3 - quanto spende già un hosting per host in software e in RAM (VPS KVM e hosting condiviso), costo per account, ricavi impliciti di CloudLinux e WebPros ("NON un dato").
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Proxmox 120/370/550/1.100 EUR per socket/anno (Q3001); Virtualizor 95-195 $; SolusVM 132,50 $; cPanel Premier 69,99 $ + 0,49 $/account oltre 100 (W3012/W3013); CloudLinux 13-18 $/mese (Q3003); LiteSpeed 36-46 $ (W3031); RAM 64 GB DDR5 "more than 3.000 EUR" e OVH +96 GB 134 EUR/mese (O2012); CloudLinux 600.000+ server (DICHIARATO W3024); WebPros 815k licenze (W3006); Plesk 15,57 $/mese, sconti fino al 45% (W3032); cambio 1 EUR = 1,1836 $ (K2005); vita RAM 5 anni (ipotesi).
- Collegamenti: Q3001, Q3003-Q3005, O2012, K2005, W3006-W3032.

### `docs/ricerca-idee/calcoli/W3_spesa_host_awk.out` (16 righe) — LETTO TUTTO
- Cosa contiene: uscita awk al mese; coincide col .py (RAM 400,0/714,7 EUR/mese; percentuali identiche; software 1.703-1.855 EUR/anno; 142-155% e 79-87%; CloudLinux 28,8-129,6; WebPros 84-685 M$).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W4_calcoli.awk` (26 righe) — LETTO TUTTO
- Cosa contiene: W4 rifatto in awk per vCPU-minuto invece che per slot.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/W4_calcoli.out` (35 righe) — LETTO TUTTO
- Cosa contiene: uscita di W4_calcoli.py (Blacksmith, runner CI).
- Numeri: ARR Blacksmith ott 2026 implicito 59,5-119,0 M$ (STIMATO da DICHIARATO 3,5 M$ x17); Sacra 50 M$ (lug 2026, RIPORTATO); ricavo per job 1,07-2,54 centesimi; prezzi al minuto 2/8/32 vCPU: GitHub 0,006/0,022/0,082 $; Blacksmith 0,004/0,016/0,064; GitLab 0,010/0,030/0,120; Buildkite 0,008/0,032; Ubicloud 0,00125/0,005/0,01875; WarpBuild = Blacksmith; Namespace 0,006/0,024/0,096; Depot 0,006 (RIPORTATO listini); GitLab/GitHub 32 vCPU 1,46x, GitLab/Blacksmith 2 vCPU 2,50x; Hetzner AX102 286,1 $/mese, ricavo pieno 2.764,8 $, pareggio 10,3% d'uso, margine -3,5%/48,3%/70,4% a 10/20/35% (STIMATO) contro dichiarato Blacksmith ~35%/~70%/85%+ (DICHIARATO W4017); a listino GitLab pareggio 4,1%; GPU GEX45 241,0 $/mese, pareggio 10,7%; bolletta d'esempio 100k minuti 1.000/3.000/12.000 $/mese.
- Decisioni con data: nessuna; 2026-12-14.
- Domande aperte: i margini calcolati (-3,5% a 10%) sono più bassi dei margini dichiarati da Blacksmith (~35% a 10%).

### `docs/ricerca-idee/calcoli/W4_calcoli.py` (63 righe) — LETTO TUTTO
- Cosa contiene: W4 - Blacksmith (giro W, 14/12/2026). Riga "cosa vendiamo e a chi": minuti di runner CI gestiti (macchine noleggiate, es. Hetzner) a team software che pagano minuti CI a GitHub/GitLab/Bitbucket o Blacksmith.
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: cambio BCE 11/12/2026 1,0820 (W4053); ARR Blacksmith feb 2025 1,0 M$, set 2025 3,5 M$ (TechCrunch W4016; Sacra ~4 M$ W4001), "17x" da gennaio (W4020/W4012), 90 M job/settimana ott 2026 (W4020) (DICHIARATO); Hetzner AX102 259 EUR/mese + 129 setup (W4042); 16 slot (W4006); GEX45 214 EUR + 209 setup (W4052); GitHub GPU 0,052 $/min (W4022); 100.000 minuti = ipotesi d'esempio.
- Collegamenti: W4001-W4053.

### `docs/ricerca-idee/calcoli/W4_calcoli_awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (59,5/119,0 M$, 1,27/2,54/1,07 centesimi; per vCPU-minuto GitHub 0,00300/0,00256, Blacksmith 0,00200, GitLab 0,00500/0,00375; AX102 pareggio 10,3%, margini -3,5/48,3/70,4%; GitLab 4,1%; GPU 10,7%; bollette 1.000/3.000/12.000).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X0_sdo_perdita.awk` (8 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di X0_sdo_perdita.py (stessi conti scritti in sequenza).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X0_sdo_perdita.out` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py.
- Numeri (STIMATO): abbattimento esterno 4,75 EUR per dimesso; 3.973 dimissioni medie per casa di cura; abbattimento 18.885 EUR/anno per casa di cura; tutte le 567 = 10,71 M EUR/anno; spostato in tutto (interni+esterni) 59.431 EUR/anno per casa di cura; ore di codifica 331-2.980 h/anno (5-45 min/SDO); abbattimento legato alla codifica 5.250-6.931 EUR/anno per casa di cura (quota 27,8%-36,7%).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X0_sdo_perdita.py` (24 righe) — LETTO TUTTO
- Cosa contiene: giro X, sintesi: quanto PERDE davvero una casa di cura privata accreditata per la codifica SDO. Riga "cosa vendiamo e a chi": assistente di codifica SDO ICD-10-IM/CIPI a case di cura private accreditate. Conta solo l'abbattimento dei controlli ESTERNI (X4049), non le riqualificazioni interne.
- Decisioni con data: scelta di contare solo i controlli esterni; 2026-12-14.
- Numeri: ER 715.278 dimessi, 3,4 M EUR abbattuti esterni, 7,3 M interni (RIPORTATO X4049); Italia 8.045.050 dimissioni; quota ricoveri privati 28% (dato 2022 OASI X4048; quota letti 31,7%); 567 strutture; quote controlli legati alla codifica: congruenza SDO-cartella 20,7 + sepsi 3,1 + DRG maldefiniti 1,6 + COVID 2,4 = 27,8%; + "DRG con CC" 8,9 = 36,7% (RIPORTATO X4049, in numero di controlli).
- Domande aperte: "Ipotesi non verificata: gli euro si dividono come il numero dei controlli"; ER rappresentativa dell'Italia (ipotesi).
- Collegamenti: X4_codifica_sdo.py, X4048, X4049.

### `docs/ricerca-idee/calcoli/X0_sdo_perdita_awk.out` (8 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica al .py (4,75; 3.973; 18.885; 10,71; 59.431; 331-2.980; 5.250; 6.931).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X1_calcoli.awk` (9 righe) — LETTO TUTTO
- Cosa contiene: X1 rifatto: EBITDA per sottrazione ripetuta, quote con prodotto incrociato.
- Decisioni con data: nessuna; 2026-12-14. Nota: l'awk non rifà A2 né B5.

### `docs/ricerca-idee/calcoli/X1_calcoli.out` (7 righe) — LETTO TUTTO
- Cosa contiene: uscita di X1_calcoli.py.
- Numeri (STIMATO da RIPORTATO): EBITDA 2027 atteso UIG 111,5 M$; prezzo massimo con earnout 2.600 M$; richieste di connessione data center a Terna allo stadio avanzato 2,82% (numero) e 1,97% (GW); taglia media 180 MW; con contratto al 31/12/2024 2,0%; moltiplicatore 2021 -> ago 2026 95x.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X1_calcoli.py` (24 righe) — LETTO TUTTO
- Cosa contiene: X1 (14/12/2026) - energia e potenza per data center: (A) EBITDA 2027 di UIG implicito nel prezzo pagato da Vertiv; (B) quota delle richieste di connessione dei data center a Terna arrivate allo stadio avanzato.
- Decisioni con data: "non calcolo un multiplo sul prezzo massimo" perché l'earnout scatta solo se l'EBITDA sale (Claude); 14/12/2026.
- Numeri: Vertiv-UIG prezzo base 1,45 mld $, ~13x EBITDA 2027, earnout fino a 1,15 mld $ (RIPORTATO X1058, Dealroom); Terna 531 richieste per 95,38 GW, 15 per 1,88 GW allo stadio avanzato (RIPORTATO X1017, Il Sole 24 Ore 23/8/2026); Terna PdS 2025: ~30 GW richieste DC, 0,6 GW con contratto, 0,17 GW in esercizio al 31/12/2024 (RIPORTATO X1040); 1 GW nel 2021.
- Collegamenti: X1017, X1040, X1058.

### `docs/ricerca-idee/calcoli/X1_calcoli_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: 111 + 7/13 = 111,5; 2,82; 1,97; 180; 2,0. Coincide col .py.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X2_calcoli.awk` (14 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk di X2 (stessi 8 conti).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X2_calcoli.awk.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica a X2_calcoli.py.out (vedi sotto).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X2_calcoli.py` (40 righe) — LETTO TUTTO
- Cosa contiene: X2 (GPU e materiali): conti sui numeri letti nelle fonti: SF Compute contratti B300, rivendita di capacità GPU, Runpod ARR, Scimplify, prezzo H100 AWS Francoforte contro spot neocloud, USD.AI prestiti su GPU, broker di trasformatori, Epoka.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (RIPORTATO/DICHIARATO): SF Compute 2 contratti B300 da 122,5 M$, 36 mesi (X2001); cliente che compra 100.000 $ ne recupera 25.000 (X2001); commissione ~10% (B025); Runpod ARR 120 M$ (gen 2026, X2070) -> 325 M$ (ott 2026, X2069); Scimplify run rate 200 M$, USA 60 M$, valutazione 250 M$ (X2061/X2062); 1.000 ore H100 AWS eu-central-1 = 12.300 $, spot neocloud 1,30 $/h (X2072); USD.AI fino all'80% del costo, minimo ~5 M$ (X2031); broker trasformatori +12-15% (X2022); Epoka patrimonio 144.454 migliaia DKK a ~6,5 DKK/$ (X2012).
- Collegamenti: B025, X2001-X2072.

### `docs/ricerca-idee/calcoli/X2_calcoli.py.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita.
- Numeri (STIMATO): SFC contratti 245,0 M$ totali, 81,67 M$/anno; rivendita: recupero 25.000 $, piattaforma incassa 2.500 $ (2,5% della spesa); Runpod 2,71x in 9 mesi; Scimplify USA 30%, valutazione/run rate 1,25; H100 AWS Francoforte 12,30 $/h = 9,46x lo spot neocloud; USD.AI cluster minimo 6,25 M$, capitale proprio minimo 1,25 M$; broker 120.000-150.000 $ su 1 M$; Epoka 22,2 M$.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X3_calcoli.awk` (18 righe) — LETTO TUTTO
- Cosa contiene: secondo modo awk: conta i clienti Knox nominati nei titoli dei comunicati (fonti/X3006-knox-intro.txt) e rifà (b)-(d).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X3_calcoli.out` (44 righe) — LETTO TUTTO
- Cosa contiene: uscita di X3_calcoli.py con l'elenco dei 38 clienti Knox nominati (7AI, Acsense, AidFinder, Aikido Security, Arch Systems, BigID, Brightfin, C1.ai, Craft, Determinate Systems, Fieldguide, GovEagle, Harvey, Ironflow AI, Kovr.ai, LeapXpert, Nikeonis, OpenPolicy, OutSystems, Presage Technologies, Procurement Sciences, Reach Security, Resilinc, Sierra, Sift, SimpliGov, Sirion, Spacelift, Sweetspot, Swimlane, ThreatModeler, Tractian, Tranquility, Twenty Labs, Vannevar, Vectra AI, Wraithwatch, interos.ai).
- Numeri: 38 clienti nominati (MISURATO col programma sui comunicati); ricavo implicito 19 M$/anno (STIMATO, 38 x 500.000 $); >= 10 M$ con ">20" clienti (marzo 2026); risparmio per cliente 1,5-4,5 M$ il primo anno, 0,5 M$ dopo (STIMATO); certificati BSI ISO 42001 nel 2026 (fino al 21/10): 39 (STIMATO da RIPORTATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X3_calcoli.py` (36 righe) — LETTO TUTTO
- Cosa contiene: X3 (sicurezza/compliance AI): (a) clienti Knox Systems nominati nei titoli dei comunicati; (b) ricavo implicito = clienti x 500.000 $ (prezzo dichiarato dal CEO, X3005) [deduzione]; (c) risparmio FedRAMP in proprio (2-5 M$ il primo anno, >1 M$/anno dopo, X3023) contro 500 k$/anno; (d) certificati ISO 42001 di BSI nel 2026 (50 al 21/10/2026 meno 11 nel 2025, X3010).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: prezzo Knox 500.000 $/anno (DICHIARATO CEO); FedRAMP in proprio 2-5 M$ (RIPORTATO X3023); BSI 50 e 11 (RIPORTATO X3010).
- Domande aperte: (b) è un limite superiore se tutti pagano il listino, inferiore se ci sono clienti non annunciati.
- Collegamenti: X3005, X3006, X3010, X3023.

### `docs/ricerca-idee/calcoli/X3_calcoli_awk.out` (4 righe) — LETTO TUTTO
- Cosa contiene: uscita awk: 38 clienti; 19.000.000 / >= 10.000.000 $; risparmio 1,5-4,5 M$ e 0,5 M$; 39 certificati. Coincide (MISURATO/STIMATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X4_codifica_sdo.awk` (16 righe) — LETTO TUTTO
- Cosa contiene: stesso calcolo X4 scritto in modo indipendente (somme e divisioni a mano).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X4_codifica_sdo.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita di X4_codifica_sdo.py.
- Numeri (STIMATO): ER euro spostati dai controlli 14,96 EUR per dimesso; 161 EUR per esito interno; 716 EUR per esito esterno; abbattimenti esterni 4,75 EUR/dimesso; Italia (se ER rappresentativa) 120,3 M EUR/anno; remunerazione teorica 3.555 EUR per dimissione; privati 2.550.281 dimissioni/anno, 4.498 per ospedale, 67.284 EUR/ospedale spostati dai controlli; ore di codifica Italia 670.421 h (406 persone) a 5 min, 2.011.262 h (1.219) a 15 min, 6.033.788 h (3.657) a 45 min; per ospedale privato 375/1.124/3.373 h.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/X4_codifica_sdo.py` (41 righe) — LETTO TUTTO
- Cosa contiene: X4 - quanto vale la codifica SDO (ICD-10-IM/CIPI dal 1/1/2027) per gli ospedali italiani. Riga "cosa vendiamo e a chi": assistente che propone i codici ICD-10-IM/CIPI leggendo lettera di dimissione e cartella, a case di cura private accreditate (567 ospedali). Conta solo soldi spostati dai controlli e ore di codifica.
- Decisioni con data: nessuna; 2026-12-14. Data regola: nuova codifica dal 1/1/2027.
- Numeri: ER 2024 715.278 dimessi; controlli interni 45.251 esiti = 7,3 M EUR; esterni 4.749 esiti = 3,4 M EUR (RIPORTATO X4049); Italia 2024 8.045.050 dimissioni, remunerazione teorica 28,6 mld EUR (RIPORTATO X4047); tempo per SDO ~15 min (5-45) Sant'Orsola (X4044), 10-50 Piacenza (X4053), 15-60 IOR (X4052) (RIPORTATO); privati 31,7% dei posti letto, 567 ospedali (RIPORTATO X4048). Ipotesi non verificate: ER rappresentativa; quota ricoveri = quota letti; 1.650 ore/persona.
- Collegamenti: X4044-X4053.

### `docs/ricerca-idee/calcoli/X4_codifica_sdo_awk.out` (12 righe) — LETTO TUTTO
- Cosa contiene: uscita awk, identica a X4_codifica_sdo.out.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y1_calcoli.awk` (38 righe) — LETTO TUTTO
- Cosa contiene: Y1 rifatto in awk: tempi in giorni (poi /30,44), prezzi per vCPU-minuto, tetto come prodotto unico.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y1_calcoli.out` (39 righe) — LETTO TUTTO
- Cosa contiene: uscita di Y1_calcoli.py.
- Numeri: Blacksmith fondazione -> sticky disk 10 mesi, -> 1 M$ ARR (4 persone) 13 mesi, -> 3,5 M$ ARR (8 persone) 20 mesi, -> ~40 dipendenti 33 mesi; Depot -> runner GHA 25 mesi; Windows ~3 mesi, Mac <3 settimane (DICHIARATO Y1029); Booking.com 9.811.200 thread-ore/mese, 68.824 CPU-ore/mese prima, 3.333 job/mese per sviluppatore (STIMATO da RIPORTATO Y1010); prezzo per vCPU/mese: GitLab 216 $ (100%) / 21,6 $ (10%), RocketRunner 7,29 $, Stackhero 16,16 $ (2 vCPU 12,31), Hetzner AX102 8,94 $; ricavo per cliente Blacksmith 5.000-10.000 $/anno; tetto illustrativo su 10.682 clienti GitLab: 0,53-10,68 M$/anno; prima versione 4 AX102 1.036 EUR/mese + 516 attivazione, 96 vCPU, ricavo pieno 20.736 $/mese, pareggio 5,41% d'uso; prova più piccola: 1 AX102 per 168 h 198,72 EUR, AX42 75,64 EUR; runner GitLab per progetti pubblici 0 EUR (Y1049).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y1_calcoli.py` (93 righe) — LETTO TUTTO
- Cosa contiene: Y1 - "Blacksmith per GitLab" (giro Y, 14/12/2026). Riga "cosa vendiamo e a chi": runner CI veloci (microVM per job, cache accanto) su server noleggiati, a team che usano GitLab CI e pagano minuti GitLab o mantengono runner propri. Punti: tempi e squadre, controprova Booking.com, prezzi per vCPU, ricavo per cliente e tetto, costo server della prima versione, prova più piccola.
- Decisioni con data: prima versione = 3 AX102 per job + 1 per cache, 1 regione UE [ipotesi]; 14/12/2026.
- Numeri (con fonti e righe): Blacksmith fondata gen 2024 (W4016), 1 M$ ARR feb 2025 con 4 persone, 3,5 M$ e 8 persone set 2025, ~40 dipendenti ott 2026 (W4012), sticky disk nov 2024 (Y1026) (DICHIARATO/RIPORTATO); Depot lug 2022 -> ago 2024 (Y1008); Booking ~3.000 sviluppatori, 10M+ job/mese, 70 host, 13.440 thread, 71.400 CPU-ore/mese congelate, -17% = 11.700 CPU-ore (RIPORTATO Y1010); GitLab 10 $/1.000 min (W4033); RocketRunner <= 14,58 $/mese (Y1027); Stackhero 399 GBP/32 vCPU, 19 GBP/2 vCPU (Y1034); Hetzner AX102 259 EUR + 129, 0,415 EUR/h; AX42 0,1586 EUR/h + 49 (W4042); Sacra 50 M$ ARR lug 2026, ~5.000 clienti ago, >10.000 ott (W4001/W4012/W4020); GitLab 10.682 clienti con ARR >= 5.000 $ (DICHIARATO Y1033); cambi BCE 11/12/2026 (W4053). Ipotesi: quota clienti GitLab 1-10%, spesa 5.000-10.000 $.
- Collegamenti: W4_calcoli, W4001-W4053, Y1008-Y1049.

### `docs/ricerca-idee/calcoli/Y1_calcoli_awk.out` (33 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (10,0/13,0/20,0/33,0/25,0 mesi; 3.333; 68.824; per vCPU-minuto GitLab 0,005, RocketRunner 0,000169, Stackhero 0,000374, Hetzner 0,000207; GitLab/Hetzner 24,2 volte; tetti 0,53-10,68 M$; 1.036/516 EUR; pareggio 5,41%; 198,72 e 75,64 EUR).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y2_valore_mercato.awk` (23 righe) — LETTO TUTTO
- Cosa contiene: Y2 rifatto partendo dal risparmio dell'intero cluster (50 host) e dividendo per host.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y2_valore_mercato.out` (31 righe) — LETTO TUTTO
- Cosa contiene: uscita di Y2_valore_mercato.py.
- Numeri (STIMATO): host 30.000 $ / 5 anni = 6.000 $/host/anno; risparmio 10/20/33% = 600/1.200/1.980 $/host/anno, a noi 150/300/495 $/host/anno; Turbonomic 2.132 $/host/anno (HorizonIQ, 15,8 VM/host; terzi 789-3.000) e 5.062 $/host/anno (Denver, 37,5 VM/host; 1.875-7.125); DRS 2006 2.000 $/server; VCF 11.200 $/host/anno listino, 5.920-8.800 reale; Proxmox Basic 740, Standard 1.100, Premium 2.200 EUR/host/anno; budget liberato VCF -> Proxmox Standard 4.820-10.100 per host (misto $ e EUR); crescita host Proxmox +1,1 M in 19 mesi (DICHIARATO Proxmox: 1,5 -> 2,0 -> 2,3 -> 2,6 M); per 1 M$/anno a noi servono 6.667/3.333/2.020 host = 133/67/40 clienti da 50 host (333/167/101 da 20 host); 0,1282% degli host Proxmox (scenario medio).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y2_valore_mercato.py` (67 righe) — LETTO TUTTO
- Cosa contiene: Y2 - DRS/gestione memoria per Proxmox dopo VMware. Riga "cosa vendiamo e a chi": software che bilancia il carico e gestisce la memoria (overcommit, rightsizing, "cosa succede se") nei cluster Proxmox di aziende uscite da vSphere con DRS acceso; pilot a prezzo fisso, poi percentuale del risparmio verificato.
- Decisioni con data: nessuna; 2026-12-14. Quota 25% "modello Redress e Q3 (registro)".
- Numeri: host "upwards of USD 30,000" (RIPORTATO Y2045); rinnovo 5 anni (Y2046); Turbonomic 135 $/VM/anno (Y2046), 50-190 $ (Q3072, terzi); HorizonIQ 300 VM su 19 nodi (Y2042); Denver 1.500 VM su 40 host (Y2045); Proxmox 370/550/1.100 EUR/socket (Q3001); VCF 350 $/core listino, 185-275 reale, minimo 16 core/CPU (W2046); DRS 2006 2.000 $ (Y2051); host Proxmox 1,5 M (apr 2025, Y2031), 2,0 M (mag 2026, Y2001), 2,3 M (set 2026, O2073), 2,6 M (nov 2026, O2072) (DICHIARATO); 60.000 aziende con supporto (O2072).
- Domande aperte: host liberati 10/20/33% sono "ipotesi dichiarate (da verificare con la prova)"; 33% di Denver è CPU+RAM usate, non host.
- Collegamenti: Q3001, Q3072, W2046, Y2001-Y2051, O2072, O2073.

### `docs/ricerca-idee/calcoli/Y2_valore_mercato_awk.out` (13 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (cluster 50 host 300.000 $/anno; 150/300/495 $/host; Turbonomic 2.132 e 5.062; VCF 11.200, 5.920-8.800; 4.820-10.100; +1,1 M; 6.667/3.333/2.020 host; 0,1282%).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y3_calcoli.awk` (23 righe) — LETTO TUTTO
- Cosa contiene: Y3 secondo modo: aziende RunsOn per livello come interi, mesi, crescita composta.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y3_calcoli.out` (15 righe) — LETTO TUTTO
- Cosa contiene: uscita di Y3_calcoli.py.
- Numeri (STIMATO da DICHIARATO): RunsOn prezzo medio 507 EUR/anno, ricavo tetto 608.400 EUR/anno, limite basso 360.000; job per settimana USA 18,06 M (74%), Europa 5,37 M (22%), resto 0,98 M; crescita picco giornaliero gen->nov 2026 7,24x, settimanale anno su anno 6,49x; scikit-learn < 962 minuti GPU/mese (< 600 $/anno); Thoughtworks spesa prima ~11.818 $/anno, dopo ~4.018, nostra quota al 30% = 2.340 $/anno; RunsOn medio 549 $/anno contro Blacksmith 5.000-10.000 = 9,1-18,2 volte.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y3_calcoli.py` (44 righe) — LETTO TUTTO
- Cosa contiene: Y3 - angolo "Blacksmith dentro GitHub". Riga "cosa si conta": runner CI per team su GitHub (anche GHES/GHE.com) che non possono o non vogliono far girare i job sulle macchine del venditore.
- Decisioni con data: nessuna; 2026-12-14. Quota 30% del risparmio = "ipotesi nostra".
- Numeri: RunsOn quote per livello 79/14/6/1% a 300/900/1.800/3.600 EUR (Y3013), 1.200 aziende (Y3009) (DICHIARATO); 24,4 M job/settimana 15-21/10/2026, 74/22/4% (Y3011); picco 990k gen 2026 -> 7,17 M nov 2026 (Y3010); 3,5 M -> 22,7 M job/settimana ott 2025 -> ott 2026 (Y3011); scikit-learn < 50 $/mese (Y3027); GitHub GPU 0,052 $/min (W4022); Thoughtworks -66%, ~7.800 $/anno (Y3047); cambio 1,0820.
- Collegamenti: Y1_calcoli.out §4, W4022, W4053, Y3009-Y3047.

### `docs/ricerca-idee/calcoli/Y3_calcoli_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: uscita awk di Y3: RunsOn 1.200 aziende, 50.700 EUR/mese = 608.400 EUR/anno, 42,2 EUR/mese medio; Europa 0,77 M job/giorno (5,37 M/settimana); crescita picco 21,9% al mese per 10 mesi = 7,24x; scikit-learn < 57.692 secondi GPU/mese (962 minuti); Thoughtworks risparmio 650 $/mese, spesa prima 985 $/mese; RunsOn 45,7 $/mese contro Blacksmith 417-833 $/mese = 9,1-18,2 volte. Coincide col .py.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y_confronto.awk` (9 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (al mese, poi all'anno) del confronto giro Y.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y_confronto.out` (11 righe) — LETTO TUTTO
- Cosa contiene: uscita di Y_confronto.py: valore annuo per cliente dei tre angoli del giro Y.
- Numeri (STIMATO): A GitLab 5.000-10.000 $/anno; A GitHub 549 / 2.340 / 4.200 $/anno; B Proxmox 50 host 7.500-24.750 $/anno (B/A = 13,7-45,1 / 3,2-10,6 / 1,8-5,9 volte); B 20 host 3.000-9.900 $/anno (B/A 5,46-18,03 / 1,28-4,23 / 0,71-2,36); intervallo intero 1,8-45,1 volte; clienti per 1 M$/anno: A GitHub 238-1.821, B 40-133.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Y_confronto.py` (24 righe) — LETTO TUTTO
- Cosa contiene: giro Y: valore annuo per UN cliente tipo per angolo: A dentro GitHub (tre riferimenti, ognuno con il suo limite), A GitLab, B Proxmox. Contiene le correzioni chieste dal revisore.
- Decisioni con data (2026-12-14, data del primo commit): "Correzione giro 1 del revisore": per A dentro GitHub non c'è un valore provato dell'angolo (GHES, rete isolata, non AWS), quindi tre riferimenti vicini (549 RunsOn medio, solo AWS, fuori angolo; 2.340 = 30% del risparmio Thoughtworks; 4.200 RunsOn Enterprise, "correzione giro 2"); "correzione giro 4": aggiunto il cluster da 20 host. Decisioni prese da Claude su obiezioni del revisore.
- Numeri: A GitLab 5.000-10.000 $ (ricavo medio Blacksmith diviso per TUTTI gli utenti, "non provato per GitLab"); B 150-495 $/host/anno (ipotesi 10-33% host risparmiati); cambio 1,0820.
- Domande aperte: valore dell'angolo GitHub non provato; valore GitLab non provato.
- Collegamenti: Y3_calcoli.out §5-6, Y1_calcoli.out §4, Y2_valore_mercato.out, Y3013.

### `docs/ricerca-idee/calcoli/Y_confronto_awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (13,7-45,1; 3,2-10,6; 1,8-5,9; 7.500-24.750; 1,8-45,1; 238-1.821 e 40-133; 20 host 3.000-9.900 e rapporti).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z1_prezzi_connettori.awk` (27 righe) — LETTO TUTTO
- Cosa contiene: Z1 secondo modo: Merge sommando account per account, Apideck ricavando il prezzo per consumatore dagli scaglioni e confrontandolo con la pagina.
- Decisioni con data: scaglione Apideck 3.600 $ escluso (manca il prezzo per consumatore); 2026-12-14.

### `docs/ricerca-idee/calcoli/Z1_prezzi_connettori.out` (20 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z1_prezzi_connettori.py.
- Numeri: Merge Launch 780 $/account/anno a ogni taglia (10 account 7.800 $/anno, 500 account 390.000 $/anno); Apideck da 287,52 $/consumatore/anno (25 consumatori, 599 $/mese) a 102,00 $ (500 consumatori, 4.250 $/mese) (RIPORTATO listini / STIMATO); scaglione 3.600 $ non ricavabile; crescita Plaid 390 -> 546 M$ (+40,0%) e Zapier 230 -> 310 M$ (+34,8%) (RIPORTATO, stime Sacra).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z1_prezzi_connettori.py` (38 righe) — LETTO TUTTO
- Cosa contiene: Z1 (giro Z, 14/12/2026) - disponibilità a pagare per i connettori: quanto paga oggi, a listino, un'azienda per ogni cliente collegato a un gestionale tramite "unified API". Riga di mercato: connettore (API + MCP) ai gestionali dei commercialisti italiani, venduto a fintech, SaaS e prodotti AI che servono PMI italiane.
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: Merge Launch 650 $/mese fino a 10 account, poi 65 $ ciascuno (Z1050); Apideck listino (Z1051); Plaid ARR 2024/2025 e Zapier (Z1026, Z1030, stime Sacra).
- Collegamenti: Z1026, Z1030, Z1050, Z1051.

### `docs/ricerca-idee/calcoli/Z1_prezzi_connettori_awk.out` (20 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (780 $; prezzi per consumatore calcolati = scritti, scarto 0,00; piccole differenze sull'anno/consumatore: 143,92 contro 143,88, 131,94 contro 131,88, 119,95 contro 120,00, per arrotondamento; Plaid 40,0%, Zapier 34,8%).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z2_calcoli.awk` (23 righe) — LETTO TUTTO
- Cosa contiene: Z2 rifatto da capo in awk (prima le quote, poi gli assoluti).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z2_calcoli.awk.out` (10 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide col .py (Mercor 800/600 M$, 1.228, 558,74; Handshake 70%; News Corp 50; editori 26,87/3,59/13,36%; 4x; Polyshares 1.135.000 / 283.750; Openapi 6,90 M EUR e +40,10%; 14 venditori).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z2_calcoli.py` (54 righe) — LETTO TUTTO
- Cosa contiene: Z2 (dati per agenti): ricavi netti dei mercati di esperti (Mercor, Handshake), prezzi per dati e contenuti con licenza, angolo "dati non in inglese" (editori italiani, Exa, Openapi), broker di dati, venditori di ricerca web per agenti.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (DICHIARATO/RIPORTATO): Mercor >2 mld $ lordi annualizzati giugno 2026, 60-70% ai contractor (Z2005), H1 2026 614 M$, 91% OpenAI+Anthropic (Z2006); Handshake AI lordo ~1 mld $, netto ~300 M$ (Z2037); News Corp-OpenAI 250 M$/5 anni, Amazon-NYT 20 M$/anno, People Inc >= 16 M$/anno, Thomson Reuters 33 M$ (Z2015); editori italiani 97: 27,7% contattati, 3,7% firmato (Z2025); Exa estero 4 $ contro USA 1 $ (Z2029); Polyshares 450k/300k/275k/110k $ (Z2050); Spirit Airlines asta dati 12,5 M$, Google 10 M$ (Z2043/Z2048/Z2049); Openapi 125.000 clienti, ARPU 55,2 (era 39,4) EUR (Z2018, periodo dell'ARPU NON scritto); 14 venditori di ricerca nel benchmark (Z2022).
- Domande aperte: periodo dell'ARPU Openapi non scritto.
- Collegamenti: Z2005-Z2050.

### `docs/ricerca-idee/calcoli/Z2_calcoli.py.out` (36 righe) — LETTO TUTTO
- Cosa contiene: uscita del .py (numeri come sopra: Mercor netto 600-800 M$; H1 x2 1.228 M$; OA+Anthropic 558,74 M$; Handshake 30% netto / 70% contractor; licenze 50/20/16/33 M$; editori 26,87 contattati, 3,59 firmati, 13,36%; Exa 4x; Polyshares media 283.750 $, somma 1.135.000 $; Spirit 12,5 e 10 M$; Openapi 6,90 M EUR, +40,10%; 14 venditori).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z3_calcoli.awk` (31 righe) — LETTO TUTTO
- Cosa contiene: Z3 rifatto partendo dalle singole voci dei documenti SEC (non dai totali), con quadratura del prezzo Prompt e conteggio giorni ACN.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z3_calcoli.out` (30 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z3_calcoli.py.
- Numeri: prezzi di acquisto sicurezza AI: Prompt Security (SentinelOne, 5/9/2025) 159,3 M$; Protect AI (Palo Alto, 22/7/2025) 634,5 M$; Lakera (Check Point, Q4 2025, cassa netta) 190,0 M$; totale 983,8 M$ (RIPORTATO da 10-Q/10-K/comunicati); Prompt relazioni clienti 1,6 M$ = 1,0% del prezzo, tecnologia 20 M$ = 12,6% (vita 2 anni); Protect AI tecnologia 70 M$ = 11,0% (5 anni); Vanta 20.000 $/cliente (dic 2026, tetto) e 18.750 $ (apr 2026); Snyk 326 M$ (stima Sacra feb 2026); ACN esame 60-120 giorni = 2-4 mesi, Salesforce QC2 ~2 mesi, qualifica al massimo 24 mesi; C5 Typ1 18 mesi poi Typ2 (osservazione >= 6 mesi, spesso 12); SecNumCloud 18-30 mesi (Free Pro >30), soci extra-UE max 24% da soli e 39% insieme; costo C5 65.000-205.000 EUR (45.000-145.000 senza consulenza); ISO 27001 10.000-18.000 EUR + 4.000-7.000 EUR/anno; contratti per ripagare il C5: 0,26-1,17 (a 175k$) e 0,56-2,56 (a 80k$), cambio non applicato.
- Decisioni con data: nessuna; 2026-12-14.
- Domande aperte: mesi per ISO 27001+27017+27018 (QC1) "non trovati nelle fonti lette".

### `docs/ricerca-idee/calcoli/Z3_calcoli.py` (78 righe) — LETTO TUTTO
- Cosa contiene: Z3 (14/12/2026) - sicurezza e regole per agenti: prezzi pagati per prodotti di sicurezza AI, tempi e costi delle qualifiche (ACN, C5, SecNumCloud) per un "copiatore" che vuole vendere in un angolo regolato, contratti necessari per ripagare la qualifica.
- Decisioni con data: nessuna; 14/12/2026. Nota "C5 senza consulenza (la fa Claude)".
- Numeri: fonti Z3004 (10-Q Prompt), Z3011 (10-K Protect AI), Z3010 (Lakera), Z3008/Z3009 (Vanta, CEO), Z3037 (Snyk, Sacra), Z3006 (regolamento ACN art.19), Z3016 (Salesforce), Z3022/Z3031/Z3015 (C5), Z3026/Z3027/Z3028 (SecNumCloud), Z3036 (Lakera mediana 175k$ da 5 contratti Vendr "non verificabile"; Prompt 80k$).
- Collegamenti: Z3004-Z3053.

### `docs/ricerca-idee/calcoli/Z3_calcoli_awk.out` (14 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (Prompt 159,3 M$, cassa 83,9%; Protect AI 634,5; totale 983,8; quadratura 159,3; 1,00%; Vanta +14,3 M$/mese; ACN 60-120 giorni, 150 con 2 integrazioni; C5 65.000-205.000 e 45.000-145.000 EUR; 0,26-1,17 e 0,56-2,56; ISO primo anno 14.000-25.000 EUR).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z4_calcoli.awk` (32 righe) — LETTO TUTTO
- Cosa contiene: Z4 rifatto in awk: date con giorno giuliano (Fliegel-Van Flandern), spesa OpenRouter come ricavo x 20, ARR per PR via ARR settimanale.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z4_calcoli.out` (27 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z4_calcoli.py.
- Numeri: Daytona da zero al rilancio 75 giorni (10,7 settimane), < 125 giorni a 1 M$ ARR; OrcaRouter 10 M$ run-rate in ~70 giorni (DICHIARATO venditore); OpenRouter ~40 mesi (~1.218 giorni) prima della vendita; OpenRouter spesa in token 3,2 G$/anno (STIMATO: 160 M$ / 5%); CodeRabbit 5.000 $/cliente/anno, 0,64 $ per PR (indicativi); listini CodeRabbit 1 $ e Qodo ~1,55 $ a revisione; LangChain 78-104 volte l'ARR; E2B x15 in un anno; LiteLLM ~4,2 M$ un anno prima; CodeRabbit self-hosted >= 144.000-432.000 $/anno (500 posti); ACN 60 + 15 = 75 giorni, simile al tempo di copia di un router (~70 giorni); ISTAT Dynatrace 924.490,88 EUR, Red Hat 1.647.754,26 EUR (IVA esclusa, RIPORTATO).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z4_calcoli.py` (53 righe) — LETTO TUTTO
- Cosa contiene: Z4 (14/12/2026) - strumenti per chi sviluppa agenti: tempi di copia dei concorrenti (filtro 1), numeri derivati dai ricavi dichiarati, soglia minima del self-hosted CodeRabbit, tempi istruttoria ACN, esempio di spesa di una PA (ISTAT).
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: fonti G2022 (Daytona), Z4005 (OrcaRouter, OpenRouter), Z4004 (OpenRouter 160 M$ Sacra, ~5%), Z4001 (CodeRabbit >100 M$, >20.000 clienti, >3 M PR/settimana), H3001/H3041 (listini), Z4012 (LangSmith 12-16 M$ a 1,25 G$), G2005 (E2B 8 -> 120 M$), E046 (LiteLLM >25 M$, 6x), Z4021 (self-hosted >= 500 posti), Z4019 (ACN 60 + 15 giorni), Z4048 (ISTAT gare ICT 1° sem. 2026).
- Domande aperte: tempo di preparazione della domanda ACN "non misurato"; prezzo Enterprise CodeRabbit non pubblico.
- Collegamenti: E046, G2005, G2022, H3001, H3041, Z4001-Z4048.

### `docs/ricerca-idee/calcoli/Z4_calcoli_awk.out` (22 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (75/125 giorni; 70 e 1.217 giorni (contro 1.218 nel .py, per 365,25/12 contro 30,44); rapporto ~17 volte; 3,2 G$; 0,64 $/PR; 5.000 $; 78-104x; x15; 4,2 M$; 144.000/288.000/432.000 $; 75 giorni; ISTAT somma 2.572.245,14 EUR).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z6_calcoli.awk` (17 righe) — LETTO TUTTO
- Cosa contiene: Z6 rifatto in awk (giorni giuliani a mano, mesi = giorni/30,4375).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z6_calcoli.out` (37 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z6_calcoli.py (sandbox per agenti).
- Numeri: run-rate E2B 120 + Daytona 100 + Modal Sandboxes 300 = 520 M$ (DICHIARATO; Modal da pagina "scritta da un LLM"); controllo Modal Sandboxes maggio 2026 > 100 M$; E2B x14,1 in 12 mesi, x7,5 in 10 mesi (RIPORTATO Sacra); Daytona rilancio -> 100 M$ 17,8 mesi, nascita -> 100 M$ 37,3 mesi; Modal ~24 mesi; E2B 36 mesi; Daytona 4 CVE "escape" in 24 mesi (1 ogni 6 mesi); sandbox in casa StackAI 1,18-1,59 M$/anno (5-6 ingegneri x 189.000 $ x 1,25-1,40) = 1.629-2.189 sandbox sempre accese a listino E2B (0,0828 $/h per 1 vCPU + 2 GiB); Lovable orchestrazione 15.000 -> 700 righe (-95,3%); Blaxel 2 ingegneri 470-530 k$, on-call minimo 8 persone; prezzi $/vCPU-h E2B 0,0504 = 3,02x Northflank (0,01667), Modal 0,0709 (1,41x), Sprites 0,03825 (0,76x); cloud sovrano Europa 6,9 G$ (2025) -> >20,7 G$ (2027) (RIPORTATO Gartner); +13% sovranità -> 0,0570 $/vCPU-h; limiti di durata: lavoro di 11 giorni = 33x Lambda MicroVM (8 h), 11x E2B Pro (24 h), 264x E2B Base (1 h).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z6_calcoli.py` (67 righe) — LETTO TUTTO
- Cosa contiene: Z6 (giro Z, 14/12/2026) - sandbox per agenti AI. Riga "cosa vendiamo e a chi": servizio di sandbox per agenti (esecuzione isolata del codice scritto dagli agenti) a team che pagano già E2B/Daytona/Modal o se lo fanno in casa.
- Decisioni con data: nessuna; 14/12/2026.
- Numeri: fonti Z6047/G2005 (E2B), G2022 (Daytona), Z6027/Z6028 (Modal), Z6008 (Blaxel, Carta 189.000 $), Z6024 (StackAI 5-6 ingegneri), G2008 (Lovable), Z6038/Z6046 (prezzi), Z6052 (Gartner), Z6050 (GSMA +13%, "solo titolo, report a pagamento"), Z6015/Z6003 (limiti), Z6013 (Cortex 11 giorni).
- Domande aperte: Modal 300 M$ da pagina scritta da un LLM; GSMA letto solo nel titolo.
- Collegamenti: G2005, G2008, G2022, Z6003-Z6052.

### `docs/ricerca-idee/calcoli/Z6_calcoli_awk.out` (7 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (520 e >100 M$; x14,1/12,0 e x7,5/10,0; 17,8/37,3 mesi; 1 CVE ogni 6 mesi; 1,18-1,59 M$; 0,0828 $/h; 1.629-2.189; -95,3%; 3,02x/1,41x/0,76x; >20,7 G$; 0,0570 (3,42x); 33/11/264).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z7_calcoli.awk` (23 righe) — LETTO TUTTO
- Cosa contiene: rifà Z7 in awk con mktime (provato con mawk), leggendo i due file di dati LiteLLM.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z7_calcoli.out` (42 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z7_calcoli.py (gateway dei modelli).
- Numeri: LiteLLM primo rilascio -> v1.113.4 40,6 mesi; Portkey seed -> acquisto chiuso 29/5/2026 33,9 mesi; Kong AI Gateway 34,4 mesi; OpenRouter ~40 mesi; LiteLLM versioni distinte con sdist su PyPI: 2023 450, 2024 28, 2025 219, 2026 279 (5,6 a settimana) (MISURATO col programma sui dati PyPI); dicembre 2026 25 versioni in 13 giorni (1,92 al giorno); costo gateway in casa (numeri TrueFoundry, concorrente): 0,25-0,5 FTE x 250.000 $ = 62.500-125.000 $/anno; totale 132.750-141.750 $/anno, licenza 21-23%; preavvisi di ritiro modelli 14/45/60/90/180 giorni contro migrazione 2-4 settimane (margine -14..0 giorni con 14 giorni); Portkey 182,5 M$/anno di spesa AI gestita; OpenRouter 3,2 G$/anno; LiteLLM ~4,2 M$ un anno prima; Langdock 67 M$ ARR (x4,2); chi c'è già: UE/residenza dati 13 nomi, installazione/air-gap 8, costi per reparto 8, PA italiana 3, prova di uscita DORA 2 (elenchi completi nel file).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z7_calcoli.py` (73 righe) — LETTO TUTTO
- Cosa contiene: calcoli del tema Z7 (gateway dei modelli): tempi dei leader, ritmo di manutenzione di LiteLLM, costo di tenersi in casa un gateway open source, preavvisi di ritiro dei modelli, ordini di grandezza, chi c'è già nell'angolo.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: fonti Z7033 (PyPI), Z7039 (Portkey seed ago 2023, 500.000 $/giorno), Z7004 (acquisto 29/5/2026), Z7020 (Kong feb 2024), Z7031 (changelog dicembre), Z7019 (TrueFoundry 250.000 $/FTE, licenza 30.000, infra 9.000-18.000, migrazione 2-4 settimane, DICHIARATO concorrente), Z7048 (preavvisi), Z4004 (OpenRouter), E046 (LiteLLM), Z7044 (Langdock, Sacra).
- Collegamenti: Z7_dati_rilasci_litellm.txt, Z7_dati_dicembre_litellm.txt, Z5001.

### `docs/ricerca-idee/calcoli/Z7_calcoli_awk.out` (18 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (40,6/33,9/34,4 mesi; 450/28/219/279; 5,6 a settimana; dicembre 25 versioni, 12 giorni, 1,92; 62.500/93.750/125.000 $; 132.750/141.750 $; preavvisi in settimane; 182,5 M$, 3,2 G$, 4,2 M$, x4,2).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z7_dati_dicembre_litellm.txt` (21 righe) — LETTO TUTTO
- Cosa contiene: 20 righe "data numero_versioni" dal changelog LiteLLM (fonti/Z7031 r.75-380), dal 2026-12-01 al 2026-12-13: totale 25 versioni in 12 giorni diversi (RIPORTATO).
- Decisioni con data: nessuna; 2026-12-14. Collegamenti: Z7031, Z7_calcoli.

### `docs/ricerca-idee/calcoli/Z7_dati_rilasci_litellm.txt` (977 righe) — CATALOGATO (letto con programma)
- Cosa contiene: elenco "versione data" dei rilasci LiteLLM con sorgente (sdist) su PyPI, da 0.1.0 (2023-07-27) a 1.113.4 e 1.115.0.dev2 (2026-12-13); 977 righe, tutte con 2 campi; 976 versioni distinte (1.113.4 ripetuta una volta). Righe per anno: 2023 450, 2024 28, 2025 219, 2026 280 (279 versioni distinte nel 2026).
- Serve a: Z7_calcoli.py/.awk §1-§2 (ritmo di manutenzione di LiteLLM, mesi dal primo rilascio). MISURATO sui dati PyPI (fonte Z7033).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z8_calcoli.awk` (14 righe) — LETTO TUTTO
- Cosa contiene: Z8 rifatto in awk (somma con ciclo, mesi a mano).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z8_calcoli.out` (26 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z8_calcoli.py (review del codice con AI).
- Numeri: CodeRabbit fondazione -> 100 M$ ARR 42-46 mesi (3,5-3,8 anni); 15 -> 25 M$ x1,67; 25 -> 100 M$ x4,00; 5.000 $/cliente; self-hosted minimo 144.000-180.000 $/anno; Cloudflare in casa: 131.246 review x 1,19 $ = 156.183 $ in 30 giorni, 1.900.223 $/anno, 3,25 $ per merge request (2,73 review per MR) (STIMATO da RIPORTATO Z8027); a listino Greptile 131.246 $, Qodo 203.431 $ in 30 giorni; Uber 10.000 commit/sett x 10 min = 1.667 ore/sett (Uber scrive ~1.500), 39 anni-persona; GitLab self-managed FY26 649,4-668,5 M$; Qodo 34-45 mesi; Gerrit 11 mesi; Greptile v3->v5 11 mesi; Graphite ~59 mesi; Bitbucket Data Center fino al 28/3/2029: 27 mesi da dic 2026.
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z8_calcoli.py` (49 righe) — LETTO TUTTO
- Cosa contiene: Z8 - review del codice con AI. Riga "cosa vendiamo e a chi": review del codice con AI (tipo CodeRabbit/Qodo) a team che pagano o costruiscono in casa un revisore AI, negli angoli GitLab self-managed, Bitbucket DC, Azure DevOps Server, Gerrit e reti chiuse.
- Decisioni con data: fondazione CodeRabbit "early 2023" -> gen-apr 2023 (ipotesi); 2026-12-14.
- Numeri: fonti Z8043/Z8044 (CodeRabbit ARR 15/25/100 M$), Z4001 (20.000 clienti), Z4021/Z8059 (500 posti), Z8027 (Cloudflare 131.246 run, 48.095 MR, 1,19 $), H3002/H3041 (listini), Z8026 (Uber), Z8024 (GitLab FY26 955 M$, SaaS 32%, "nearly 70%"), Z8022/Z8019/Z8050/Z8001/Z4029/Z4030 (tempi), Z8016 (Bitbucket DC 28/3/2029).
- Collegamenti: Z4_calcoli, fonti citate.

### `docs/ricerca-idee/calcoli/Z8_calcoli_awk.out` (9 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (42-46 mesi; x1,67, x4,00; 5.000 $; 144.000/180.000 $; 156.183 $, 1.900.223 $, 3,25 $; 131.246 $ e 203.431 $; 1.667 ore, 39,0 anni-persona; 649,4/668,5 M$; 34-45, 11, 11, 59 mesi; 27 mesi).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z9_calcoli.awk` (31 righe) — LETTO TUTTO
- Cosa contiene: Z9 controllo indipendente in awk. Nota: il metodo B dell'awk usa la crescita a cambi costanti (18%) più 20 M$ di effetto cambi, mentre il .py usa la crescita "as reported" (17%): danno quasi lo stesso numero (2.053 contro 2.054 M$).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z9_calcoli.out` (37 righe) — LETTO TUTTO
- Cosa contiene: uscita di Z9_calcoli.py (osservabilità e sicurezza degli agenti).
- Numeri: ARR Arize dedotto dalla guida Dynatrace: 40 M$ (metodo A) o 41,1 M$ (metodo B) (STIMATO); multiplo prezzo/ARR 22,3-22,9x, cassa/ARR 19,8-20,4x; mesi ai leader: W&B 100, Arize 81, Galileo 63, LangChain 49, Langfuse 23/36/36, Braintrust 30, Noma 30 -> minimo 23, mediana 36, massimo 100; Datadog LLM Obs 1,60 $ per 1.000 span contro Langfuse 0,08 $ per 1.000 unità (20x, unità diverse); LangChain 78x; Braintrust 5,3x in 16 mesi; PA italiana 120 progetti IA x 3,2 M EUR = 384 M EUR (45 enti, non annuo), quota valutazione 1/3/5% (ipotesi NON verificata) = 3,8/11,5/19,2 M EUR; SecNumCloud UGAP 55 M EUR, parte sovranità 9,2-18,3 M EUR; C5:2026 168 criteri, 462 sottocriteri (2,75 per criterio), obbligo dal 1/6/2027 (6 mesi).
- Decisioni con data: nessuna; 2026-12-14.

### `docs/ricerca-idee/calcoli/Z9_calcoli.py` (68 righe) — LETTO TUTTO
- Cosa contiene: Z9 (14/12/2026) - osservabilità e sicurezza degli agenti. Riga "cosa vendiamo e a chi": valutazione/osservabilità/controllo degli agenti AI, installati o qualificati per clienti europei regolati (PA italiana, Stato francese, sanità tedesca, banche UE).
- Decisioni con data: nessuna; 14/12/2026. Data regola: C5:2026 obbligatorio dal 1/6/2027.
- Numeri: fonti Z9009 (guida Dynatrace FY27 2.393-2.413 M$, +34 M$, cambi 6 M$), Z9008 (Arize ~+200 bps, prezzo 915 M$, cassa 815 M$), Z9001/Z9003/Z9005/Z9013/Z9016/Z9018/Z9019/Z9020 (date), Z9026 (Langfuse), Z3052 (PA 120 progetti, 3,2 M EUR medio), Z3050/Z3026 (UGAP, sovrapprezzo 20-50%), Z9044 (C5:2026).
- Collegamenti: Z3026, Z3050, Z3052, Z9001-Z9044.

### `docs/ricerca-idee/calcoli/Z9_calcoli_awk.out` (17 righe) — LETTO TUTTO
- Cosa contiene: uscita awk; coincide (40 M$; 2.053 M$ e 41,1 M$; 22,9-22,3x e 20,4-19,8x; mesi ordinati 23 30 30 36 36 49 63 81 100, mediana 36; 20x; 78,1x e 5,33x; 384/3,8/11,5/19,2 M EUR; 9,2-18,3 M EUR; 2,75 e 6 mesi).
- Decisioni con data: nessuna; 2026-12-14.


Conteggio: 188 file LEGGI letti per intero su 188; 3 file DATI catalogati su 3 (R2_dati/eurostat_sbs_J631_turnover_2023.json, UE2_dati/catalogo_acn_saas_csp.tsv, Z7_dati_rilasci_litellm.txt); non letti: nessuno.
