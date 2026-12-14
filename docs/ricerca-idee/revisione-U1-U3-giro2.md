# Revisione esterna U1 e U3 (giro "OLIX da zero", giro 2) – 14/12/2026

Revisore: Claude (sotto-sessione revisore, nuovo, non autore). Ruolo: trovare errori, non confermare.
Da rivedere: `temi/U1-olix-scarsita.md`, `temi/U3-olix-dipendenze-care.md`, `calcoli/U1_*`, `calcoli/U3_*`,
`calcoli/REV_U1_*`, fonti `U1*`, `U3*`, `U5*`, `R5*`; `revisione-U1-U3-giro1.md`, `risposta-revisione-U1-U3-giro1.md`;
prova sui dati `lab/gto-picco/` (README.md, risultati.md). `lab/gto-picco/README-coordinamento.md` **non esiste**.

## Metodo e limiti (onesto)

- Lettura mirata delle righe citate (con `sed -n`, `grep -n`), non lettura completa delle fonti lunghe
  (R5001 6.046 righe, U5006 2.679, U5018 2.986).
- Rilanciati **tutti** i calcoli U1, U3, REV_U1, REV_U3 con `python3 -I` e `awk`, compresa la simulazione
  `U1_gto_fee_sim.py` (1 min 45 s); rilanciati `lab/gto-picco/verifica.sh` e `statistiche.sh`.
  `lab/gto-picco/picco_gruppo.py` **non** rilanciato (riscrive i suoi file di uscita).
- Miei calcoli nuovi (con secondo modo): `calcoli/REV_U1_U3_giro2.{py,awk,out}` + `REV_U1_U3_giro2_awk.out`;
  `calcoli/REV_U1_giro2_previsione.{py,out}` (EMS senza previsione, stessi dati KIT; secondo modo dentro il file).
- Fonte nuova: `fonti/RC001-ovhcloud-leadership-klaba.txt` (prendi.py). Ricerche web: protocolli di verifica
  GTO (art. 7.1g) **non trovati** (2 ricerche); Klaba CEO nel 2026 confermato.
- Non ho modificato schede, non ho fatto commit.

---

## A. Le correzioni del giro 1 sono state fatte? (19 controlli)

| # | Rilievo giro 1 | Dove ora | Esito |
|---|---|---|---|
| 1 | U1-1 base della fee (critico) | U1 r.115-144; risposta r.29, r.139-172 | **Fatto**: "10,8-28 M€" tolto, risparmio naturale fuori dalla fee. Ma il "secondo metodo" non controlla il parametro che decide (rilievo G2-1) |
| 2 | U1-2 fattore 1,21 | U1 r.117-118, r.164, r.285 | Fatto. R5001 r.2020-2021 ("neemt ... niet over"), r.5678-5684 (valutazione entro 2 anni): letto bene |
| 3 | U1-3 (b) riconoscimento | U1 r.147-148, r.291 | Fatto. R5001 r.1028-1035: letto bene |
| 4 | U1-3 (a) responsabilità | U1 r.148-152 | Fatto. U5018 r.246 ("tussen de deelnemende bedrijven en de EMS-partij"), r.1934-1937: letto bene |
| 5 | U1-4 concorrenti | U1 r.99-110, r.51 | Fatto. R5007 r.32-34, U5014 r.90-100, R5008 r.118, U5013 r.27, R5013 r.30-31: letti bene |
| 6 | U1-5 secondo modo non indipendente | U1 r.119-126 | **In parte**: B è indipendente solo sul rapporto naturale, che non entra nella fee (G2-1) |
| 7 | U1-6 hub gonfiati | U1 r.128 | Fatto, ma i 200 kW vengono da un esempio ipotetico (G2-8) |
| 8 | U1-7 lista d'attesa | U1 r.77-80 | Fatto (U1009 r.46; U1034 r.107, r.111: letti bene) |
| 9 | U1-8 architettura | U1 r.75-76 | Fatto |
| 10 | U1-9 NVMe | U1 r.41, r.247-252; `U1_ram_nvme_rapporto.out` | Fatto; numeri rifatti uguali (1,87 / 1,29 / 0,86) |
| 11 | U1-9 "CEO" (respinto) | U1 r.41 | **Il respingimento regge**: U5024 r.125 ("appoint Octave Klaba as Chairman of the Board and Chief Executive Officer of OVH Group, effective October 20, 2025"); confermato oggi da RC001 r.117 ("Founder, Chairman and CEO") e r.121 |
| 12 | U1-10 citazioni DRAM | U1 r.41 | Fatto |
| 13 | U1-11 F non scartata | U1 r.266-267 | Fatto |
| 14 | U1-12 U1032 | U1 r.9-12 | Fatto (28 lette) |
| 15 | U3-1 Verify contro SMS | U3 r.114-127, r.157-165 | Fatto; resta un "non verificato" che la fonte già letta chiude (G2-U3-2) |
| 16 | U3-2 conteggio fonti | U3 r.8-17 | Fatto: contate 20 voci nell'elenco r.8-12 |
| 17 | U3-3 finestre diverse | U3 r.159-163 | **In parte**: la stessa finestra c'è, ma la riga "risparmio" di Corbado è incoerente con adozione × login (G2-U3-1) |
| 18 | U3-4/5/6 | U3 r.269-272, r.57-58, r.52-53 | Fatti |
| 19 | U3-7 awk completo | `U3_sms_passkey_v2.awk` | Fatto (ricalcola tutte le righe); è però la stessa formula (G2-15) |

## B. Controlli sulle fonti (30 controlli)

| # | Affermazione (file:riga) | Fonte e riga | Esito |
|---|---|---|---|
| 20 | Netcode 7.1g: il gestore si accerta che il gruppo possa garantire il tetto (U1 r.86-88) | R5001 r.313-316 | OK |
| 21 | "una metodica", protocolli, audit (U1 r.87-88) | R5001 r.1165-1173 | parz.: "methodiek" è quello che **dicono i gestori** nella loro reazione (r.1168-1170), non il testo della Netcode come scrive U1 r.86-87 |
| 22 | EMS entro 10-15 s nei contratti pilota (U1 r.88-89) | U5018 r.1910-1912 ("pilotcontracten"); r.1977 ("**concept** pilotcontracten") | OK, ma bozze di contratti pilota, non regola generale |
| 23 | "senza un EMS di gruppo il GTO non si firma" (U1 r.274-275) | R5001 r.313-316, r.1165-1173; U5018 r.1912 | **≠ come fatto**: nessuna riga dice che l'EMS è obbligatorio; U1 stesso r.286-287 dice "non so se chiedono un EMS" (G2-7) |
| 24 | Gestori: riescono i gruppi con "hardware, software e sturing EMS giusti" (U1 r.90-91) | R5001 r.4775-4777 | OK |
| 25 | Diversità naturale fuori dalla fee (U1 r.115-117) | R5001 r.5645-5654 | OK |
| 26 | Gruppo di soli prelievi: vantaggio abbassando il picco (risposta r.68-69) | R5001 r.2054-2056 | OK |
| 27 | kWmax di gruppo sul massimo del mese (sim, docstring) | R5001 r.2048-2050 ("per maand of week") | OK (o settimana) |
| 28 | Delta 5,2% "atteso dai gestori", 7,1% "misurato TenneT" (U1 r.121-122) | U5020 r.42-43 | **≠ come misura**: 7,1% = calo del carico **nei momenti di picco della rete** dei clienti TenneT in **alta tensione** con tariffe orarie; 5,2% = "tot 5,2 procent vraagverschuiving uit de piek" atteso dal 2028. Non è quanto un gruppo di PMI abbassa il **proprio** picco coordinandosi (G2-1) |
| 29 | 60 €/kW/anno "prezzo dei gestori per 1 kW" (U1 r.135, r.297) | U5007 r.25-29 | parz.: è il prezzo di disponibilità di "KV Flex **Slimme Apparaten**" (batterie di casa, pompe di calore, colonnine di consumatori e piccole imprese), 2 ore (G2-3) |
| 30 | FlexPlus: 300 kW in più → batteria 600 kW / 2,4 MWh (U1 r.84, r.136) | U5008 r.27-29 | OK, ma metà batteria resta all'azienda e c'è un canone mensile garantito (r.27, r.30): il costo per kW è un tetto (G2-4) |
| 31 | Sussidio fino al 40% (U1 r.144) | U5008 r.31-34 | OK (Flex-E, "tot 40 procent") |
| 32 | Batteria 2,5-4,0 M€ per 2 MW / 8 MWh, O&M 2,5%, 10 anni (U1 r.136) | U5006 r.2438-2440 | OK; CE Delft non conta altri ricavi della batteria (r.2443-2449) |
| 33 | Sturing 1-2 €/m²/anno (U1 r.106-107) | U5006 r.1409-1412 | OK; è la sturing **dietro il contatore** della singola azienda, non un c-EMS di hub |
| 34 | Hub + GTO 10-20, + sturing 20-60 €/MWh (U1 r.107-108) | U5006 r.2024-2027 | OK; derivati per hub da 5-20 MW (r.1897-1906), non da 1,6 MW |
| 35 | Bergeijk "nauwelijks lager" (U1 r.121, r.161) | R5011 r.303 | OK, ma detto da KOP **mentre contesta** la richiesta Enexis di cedere 30-34% (stessa riga): parte interessata |
| 36 | Bergeijk "mai i picchi insieme" (U1 r.161-162) | U5011 r.31 | OK, ma **non contraddice** R5011: "mai insieme i picchi più alti" vale anche con rapporto 0,95 (G2-9) |
| 37 | 2,8 MW su 14 allacci = 200 kW (U1 r.128; formula r.29-30) | R5011 r.300, **r.311 "Stel dat de groep nu gezamenlijk 2,8 MW contracteert"** | **≠ come dato**: è un esempio ("supponiamo") (G2-8) |
| 38 | 7,9 aziende per iniziativa, 8 GTO, 500 hub (U1 r.81) | U1028 r.76-80, r.101 | OK; ma "ruim de helft" delle iniziative punta al GTO (r.77) (G2-6) |
| 39 | 0,826 come rapporto naturale "dei gestori" (formula r.23-24) | U1033 r.269; R5001 r.5670-5674 | parz.: l'ACM scrive che i dati dietro 1,21 **non sono rappresentativi** (un solo gestore, dati d'esempio) (G2-11) |
| 40 | Kenter Groendus ~200 iniziative, 6-7 operative; frigo 0,5-1 MW (U1 r.82, r.99-100) | R5007 r.32-34, r.38 | OK. Nota a favore dell'idea: in un hub di 5 aziende il frigo sposta 0,5-1 MW, quindi phi può superare il 15% dove ci sono celle frigo (non usato nella scheda) |
| 41 | Nuovo membro e tetto (non citato) | R5001 r.1356-1363, r.2582-2590 | **Mancante**: a favore, un'azienda con allaccio grande ma in lista d'attesa può entrare nel gruppo senza portare GTV, e il Groeps-GTV non cambia (r.1361-1363, r.2587-2590); contro, se entra un'azienda **con** GTV il Groeps-GTV si ricalcola dai profili (r.1358-1360) (G2-12) |
| 42 | Bergeijk GTO firmato (U1 r.104; risposta r.128) | R5013 r.20-22 (6/08/2026) | OK |
| 43 | 15.000 in coda, NH 10 anni (U1 r.72-74) | U5020 r.22; U5019 r.41 ("zeker tien jaar") | OK |
| 44 | Tibo 6 M€, >30 siti; Withthegrid 3,5 M€ | U5014 r.90, r.100; R5008 r.118 | OK |
| 45 | Liander MS 2,29 + 3,57 €/kW/mese | U1022 r.125 | OK; ma gruppi sopra 2.000 kW (7,9×400 ≈ 2.700 kW di picco, 20×400) cadono nella classe TS/MS 3,99 + 6,24 (r.127) se la classe segue il Groeps-GTV (non verificato) (G2-13) |
| 46 | OVH: indice giugno 2026 RAM 604, SSD 323; NVMe 7× (U1 r.41, r.247-251) | U1023 r.211-216 | OK. In più: nella stessa riga 216 "hard drives at 3.5x" contro indice 148 di giugno (r.211): quindi 7×/3,5× **non** sono di giugno, e il caso 0,86× di U1 r.251 è contraddetto dalla fonte (a favore della scheda) |
| 47 | Twilio Verify 0,05 + 0,0083 $ (U3 r.114-116) | U3015 r.409-410, r.439, r.475 | OK |
| 48 | "Se il canone 0,0083 includa i sovrapprezzi: non verificato" (U3 r.126, r.280) | U3015 r.489: "budgeting separately for carrier surcharges"; r.464 | **Verificabile**: i sovrapprezzi sono a parte → costo A = 0,0627 $ (G2-U3-2) |
| 49 | Plivo "$0 Verification fee" (U3 r.123) | U5021 r.52-55, r.185 | OK; prezzo SMS USA di Plivo assente (pagina su Bielorussia, r.62-66) |
| 50 | Sovrapprezzi long code 0,0035/0,0045/0,005/0,005/0,0042 (U3 r.119-120) | U5023 r.589-608 | OK (anche toll-free quasi uguali, r.612-625) |
| 51 | Corbado 5-10% / 50-80% / 60-90%, "3 yrs" (U3 r.159-161) | U3018 r.76-87 | parz.: adozione × login dà 30-72% (Corbado) e 0,25-1% (fai-da-te), non 60-90% e 5-10%; la riga risparmio dice "possible" (G2-U3-1) |
| 52 | VicRoads 30% a 7 settimane (U3 r.162) | U3019 r.54 | OK |

## C. Calcoli rilanciati (12 controlli)

| # | Calcolo | python3 -I | awk | Note |
|---|---|---|---|---|
| 53 | U1_gto_fee_formula | identico al .out | (nessun awk) | Il .awk manca: il "secondo modo" dichiarato è la simulazione |
| 54 | U1_gto_fee_sim (+ .csv) | identico (out e csv, sha256 dati uguali) | – | B ripete A sul parametro chiave: A con r=0,856 e 5% dà 4.755 €/hub contro B 4.702 (`REV_U1_U3_giro2.out` punto 2) |
| 55 | U1_ram_nvme_rapporto | identico | – | "secondo modo" exp(log a − log b) = a/b: stessa operazione |
| 56 | U1_gto_risparmio, U1_pjm_plc | identici | identici | storici |
| 57 | U3_sms_passkey_v2 | identico | identico | awk = stessa formula sommata 12 volte |
| 58 | U3_sms_passkey, U3_appstore_web, U3_licenze_core | identici | identici | – |
| 59 | REV_U1_gto_verifica, REV_U3_sms_verifica | identici | identici | – |
| 60 | lab verifica.sh, statistiche.sh | – | identici a verifica.out, statistiche.out | dati KIT del lab = dati U1 (sha256 uguali); 0,798 (2016 tutte) e 0,708/0,709 (2017 N=20) coincidono |
| 61 | "crescita vale 1,5-9 volte la tariffa per kW" (U1 r.141, r.275-276; risposta r.170) | **non riproducibile** da nessun .out | – | `REV_U1_U3_giro2.out` punto 1: 60 → **0,85×**; 187,5 → 2,67×; 312,5-500 → 4,44-7,11× (awk uguale) |
| 62 | "10-45 volte troppo alti" (U1 r.140) | 10,8/1,06 = 10,2; 28/0,60 = 46,7 | – | "10-47" (basso) |
| 63 | EMS senza previsione (mio, `REV_U1_giro2_previsione.out`) | 40 gruppi da 8, KIT 2016 | secondo modo nel file: 0 disaccordi | Un EMS che non conosce il mese ottiene in media il **62-67%** (mediana 68-83%, p10 0-19%) del taglio del picco mensile che B attribuisce al software (G2-5) |
| 64 | Corbado coerente (mio, punto 4) | – | uguale | 29-72 punti in più → **8.867-21.938 $/anno** (U3 usa 50-85 → 15.288-25.990) |

---

## D. Rilievi

### U1

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| G2-1 | **alto** | U1 r.119-126, r.133, r.166-167; formula r.25-28; sim r.19-20; risposta r.146-154 | La fee dipende quasi solo da delta/phi (kW tolti = S × r × delta; r conta poco). Delta/phi è **la stessa ipotesi** nei due metodi (5-7% da U5020), quindi "0,6-1,1 M€ con due metodi" è un accordo per costruzione: A con il rapporto misurato da B (0,856) e 5% dà 4.755 €/hub, B 4.702 (`REV_U1_U3_giro2.out`). E la fonte di delta misura altro: U5020 r.42 = carico **nei picchi di rete** di clienti TenneT in alta tensione con tariffe orarie; r.43 = "fino a 5,2%" di domanda spostata, atteso nel 2028. Non è il calo del picco proprio di un gruppo di PMI. La regola "rifatto in un secondo modo indipendente" (CLAUDE.md) non è rispettata sul numero che conta. U1 r.163 dice "fonti indirette", ma r.121-122 e r.166-167 lo presentano come dato e come conferma. | Scrivere: "un'ipotesi (phi), due modi di calcolo; il valore di phi non è verificato". Mostrare la fee come funzione di phi (5-15%, e oltre: Lage Weide R5007 r.38 dice 0,5-1 MW in un hub di 5). Togliere "misurato TenneT" e "atteso dai gestori" come misure di coordinamento. |
| G2-2 | medio | U1 r.141, r.275-276; risposta r.170 | "La crescita vale 1,5-9 volte la tariffa per kW": nessun .out lo dà. Con i prezzi della scheda: 0,85× (gestori 60 €), 2,67× (batteria con sussidio), 4,4-7,1× (batteria). Al prezzo dei gestori la crescita vale **meno** della bolletta. | Sostituire con 0,85-7,1×, calcolo salvato. |
| G2-3 | medio | U1 r.135, r.297; formula r.15 | 60 €/kW/anno è il prezzo di "KV Flex Slimme Apparaten" (apparecchi di consumatori e piccole imprese) [U5007 r.25-27], non un prezzo per capacità industriale in un hub. | Dirlo; usarlo solo come riferimento basso. |
| G2-4 | medio | U1 r.136, r.143-144, r.155-158, r.167 | Base "per kW liberato" con batteria evitata: (a) il FlexPlus dà all'azienda 300 kW di rete **più** metà batteria per sé **più** un canone garantito [U5008 r.27-30]: 8 kWh/kW × prezzo è un tetto, non un risparmio; (b) la batteria evitata è un controfattuale, non un "risparmio verificato" in fattura (CLAUDE.md, Vincoli); (c) contare i kW delle aziende ammesse paga anche la **diversità naturale** del nuovo membro, che la scheda esclude dalla fee per la bolletta (r.115-117): stessa regola, applicata solo a metà. Legittimo farsi pagare così? Come contratto privato sì (nessuna riga lo vieta, non verificato in diritto), ma come "percentuale del risparmio verificato" no. | Chiamare 2,6-7,6 M€ "tetto lordo"; base di prezzo = kW liberati **oltre** il rapporto naturale del gruppo allargato; tenere 0,5-0,9 M€ (60 €/kW) come caso centrale finché un hub non accetta. |
| G2-5 | medio | U1 r.123-126; sim r.55-73, r.96 | B sceglie la soglia di ogni mese **conoscendo il mese intero**. Un EMS senza previsione, partendo dall'ottimo del mese prima, ottiene in media il 62-67% del taglio del picco mensile (p10 0-19%) [`REV_U1_giro2_previsione.out`]. Le bollette da coordinamento di B sono un **massimo**. Un EMS con previsioni starà in mezzo (non misurato). | Dichiarare B "limite alto"; aggiungere un caso causale. |
| G2-6 | medio | U1 r.133, r.166-167; formula r.34 | "× 500 hub" conta tutti gli hub del 2030 al 100% di quota; ma solo "ruim de helft" delle iniziative punta al GTO [U1028 r.77]. Regola "cosa vendiamo e a chi": c-EMS per gruppi **GTO** → 0,30-0,53 M€/anno (`REV_U1_U3_giro2.out` punto 3). | Ridurre la base o scrivere "100% degli hub, anche non GTO". |
| G2-7 | medio | U1 r.86-88, r.274-275; risposta r.29, r.59 | "Senza un EMS di gruppo il GTO non si firma" è scritto come fatto. Le righe dicono: il gestore "si accerta" che il gruppo possa garantire il tetto (R5001 r.313-316); "una metodica" è una frase **dei gestori** (r.1168-1170), non della Netcode; 10-15 s è nei "**concept** pilotcontracten" (U5018 r.1977). U1 r.286-287 dice il contrario ("non so se chiedono un EMS"). I protocolli (dovuti entro 1/7/2026, R5001 r.318-321) non li ho trovati nemmeno io. | "Probabile, non verificato"; attribuire "metodica" ai gestori. |
| G2-8 | medio | U1 r.128; formula r.29-30; risposta r.126-127 | I 200 kW medi del caso centrale vengono da "**Stel dat** de groep nu gezamenlijk 2,8 MW contracteert" (R5011 r.311): un esempio, e di contratto, non di picco. Il caso centrale è un'ipotesi come i 400 kW. | Scriverlo; dare 200 e 400 kW come due ipotesi. |
| G2-12 | medio | U1 r.65-68, r.141-143, r.155-158 | Mancano le regole di ingresso del codice finale: a favore, un'azienda con allaccio grande in lista d'attesa può entrare senza GTV e il Groeps-GTV non cambia (R5001 r.1361-1363, r.2587-2590) → il modello "crescita" è possibile; contro, se entra un'azienda **con** GTV il Groeps-GTV si ricalcola dai profili (r.1358-1360): i kW liberati possono essere riassorbiti; e in congestione chi è nuovo deve già avere l'allaccio grande (r.2582-2587). | Aggiungere le tre righe a caratteristica 3 e a "il modo diverso". |
| G2-9 | basso | U1 r.161-162, r.293-294; risposta r.125-126 | Le due fonti su Bergeijk **non sono in contrasto**: "mai insieme i picchi più alti" (U5011 r.31) vale anche con rapporto 0,95; "nauwelijks lager" (R5011 r.303) è detto da chi contesta la richiesta Enexis. | Togliere "contrasto"; segnalare la parte interessata. |
| G2-10 | basso | U1 r.126; risposta r.135 | "0,856 ... più vicino a Bergeijk che a 0,826": sull'annuo è il contrario (0,030 da 0,826; 0,094 da 0,95); solo il mensile (0,893) è un po' più vicino a 0,95. | Correggere. |
| G2-11 | basso | formula r.23-24; U1 r.121 | 0,826 = 1/1,21 viene da dati che l'ACM giudica non rappresentativi (R5001 r.5670-5674). | Dirlo accanto al numero. |
| G2-13 | basso | U1 r.138-139 | Gruppi da 7,9×400 e 20×400 superano 2.000 kW: tariffa Liander TS/MS 3,99 + 6,24 €/kW/mese (U1022 r.127), non 2,29 + 3,57, se la classe segue il gruppo (non verificato). | Nota o calcolo a parte. |
| G2-14 | basso | U1 r.140, r.292, r.304 | "10-45 volte" è 10-47; "KIT, 50 aziende" ma la simulazione usa 20 (+29); "calcolo B (PLC 3 MW)" si confonde con il nuovo "metodo B". | Correggere le parole. |
| G2-15 | basso | `U1_ram_nvme_rapporto.py` r.13-14; `U3_sms_passkey_v2.awk` | I "secondi modi" sono la stessa operazione (a/b = exp(log a − log b); somma di 12 mesi uguali). Nel NVMe manca il caso 12×/7× = 1,71. A favore: U1023 r.216 (dischi 3,5×) contro r.211 (148) mostra che 7× non è di giugno: il caso 0,86× si può chiudere. | Secondo modo vero o dichiararlo; chiudere 0,86×. |
| G2-16 | basso | `lab/gto-picco/README.md` r.5-6, r.19-26 | Il README del lab dice ancora "1,21 non verificato" e ragiona con 1,21, che è stato tolto (R5001 r.592). README-coordinamento.md non esiste. | Aggiornare il README. |

### U3

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| G2-U3-1 | medio | U3 r.159-161; `U3_sms_passkey_v2.py` r.25-27 | Corbado: la riga "risparmio SMS 60-90% / 5-10% possible" non torna con le sue stesse righe: adozione × tasso di login = 30-72% (Corbado) e 0,25-1% (fai-da-te) [U3018 r.77-83]. Il risparmio SMS non può superare la quota di login con passkey. Punti in più: **29-72**, non 50-85 → 8.867-21.938 $/anno a 1 M OTP/mese (base B), non 15.288-25.990 (`REV_U1_U3_giro2.out` punto 4, awk uguale). E sono valori a 3 anni usati come valore annuo da subito. | Usare 29-72 punti; dire che a 1 anno il valore è più basso. |
| G2-U3-2 | basso | U3 r.126, r.280 | "Se il canone 0,0083 include i sovrapprezzi: non verificato": la fonte già scaricata dice di mettere a budget i sovrapprezzi a parte (U3015 r.489). Costo A = 0,0627 $, A/B 4,9 (non 4,6). Il valore che dipende da noi (B) non cambia. | Chiudere il punto con la riga. |
| G2-U3-3 | basso | U3 r.119-124 | B usa il prezzo SMS di **Twilio** (0,0083) per chi passa a Plivo; media dei sovrapprezzi non pesata per operatore. Già detto "non verificato" per Plivo. | Lasciare, ma chiamare B "stima". |
| G2-U3-4 | basso | U3 r.251-252 | E (VMware) scartata con 1 sola fonte letta. Lo scarto regge sulla regola severa, ma la base è sottile. | Nessuna, o una seconda fonte. |

---

## E. Verdetto per idea

| Idea | Verdetto scheda | Verdetto revisore | Motivo |
|---|---|---|---|
| U1-A GTO NL | debole, regge con condizioni | **debole, regge con condizioni (confermato)** | Domanda provata (U1028 r.76-80; U1009 r.44; R5007 r.32). Nessuna prova che cada. Ma la fee non è verificata in nessuna direzione: dipende da phi (G2-1), B è un massimo (G2-5), base GTO ~metà (G2-6). Pro non usati: frigo 0,5-1 MW (R5007 r.38), ingresso senza GTV (R5001 r.1361-1363). Condizione nuova: misurare phi su un hub vero e trovare il testo dei protocolli 7.1g. |
| U1-B PJM | debole | debole | – |
| U1-C flotte | scartato | scartato | regola severa con prove (U1011, U1012) |
| U1-D permessi | debole | debole | – |
| U1-E memoria | non valutato | non valutato | dati a favore dell'idea Java confermati (1,29-1,87×; caso 0,86× contraddetto da U1023 r.211/216) |
| U1-F studi | debole / non approfondita | idem | – |
| U3-A SIEM | scartato | scartato (Splunk, Sentinel) | U3005 r.124; U3006 |
| U3-B App Store | scartato | scartato | regola severa + valore negativo misurato (U3009) |
| U3-C SMS→passkey | debole, più basso | **debole, più basso** | valore per noi 8,9-21,9 k$/anno a 1 M OTP/mese (G2-U3-1) |
| U3-D licenze core | debole | debole | numeri rifatti uguali; Standard cattura il 74% |
| U3-E VMware | scartato | scartato | regola severa; base sottile (G2-U3-4) |
| U3-F Kafka | scartato con condizione | idem | U3027 r.60 |

## Verdetto finale: **NON PULITO**

1 rilievo **alto** (G2-1: i due metodi della fee coincidono per costruzione sul parametro che decide, preso da
una fonte che misura altro), 9 **medi** (G2-2, G2-3, G2-4, G2-5, G2-6, G2-7, G2-8, G2-12, G2-U3-1), 11 bassi.
Nessun critico. Nessun rilievo porta a scartare un'idea: i verdetti delle schede restano, i numeri della fee U1
e del valore U3-C vanno corretti come sopra. Il respingimento su "CEO" regge.

**Cosa non ho verificato:** testo dei protocolli art. 7.1g (non trovato con 2 ricerche); quale classe tariffaria
Liander si applica a un gruppo; diritto olandese su un contratto "per kW liberato"; un EMS con previsioni
(il mio test è senza previsione: dà il caso basso, non quello realistico); `lab/gto-picco/picco_gruppo.py` non
rilanciato; R5001, U5006, U5018 letti solo nelle righe citate e vicine.

Fonti web consultate (ricerche): [ACM codebesluit GTO](https://www.acm.nl/nl/publicaties/codebesluit-groepstransportovereenkomst),
[zienswijze VNO-NCW/MKB](https://www.acm.nl/system/files/documents/zienswijze-vno-ncw-mkbnederland-codebesluit-groepstransportovereenkomst.pdf),
[OVHcloud leadership Klaba](https://corporate.ovhcloud.com/en/company/leadership-team/octave-klaba/) (scaricata come RC001).
