# Revisione esterna U1 e U3 (giro "OLIX da zero", giro 1) – 14/12/2026

Revisore: Claude (sotto-sessione revisore). Ruolo: trovare errori, non confermare.
Da rivedere: `temi/U1-olix-scarsita.md`, `temi/U3-olix-dipendenze-care.md`, `calcoli/U1_*`, `calcoli/U3_*`,
`fonti/U1*.txt`, `fonti/U3*.txt`. Criteri: `istruzioni-giro-olix-da-zero.md` + `istruzioni-ricercatori.md`.
Confronto richiesto: scheda M5 sul ramo `origin/claude/agenti` (`docs/ricerca-idee/temi/M5-candidati-sfuggiti.md`)
e sue fonti (M5005, M5006, M5017, M5018, M5020, M5021, M5023, M5024, M5026, M5029, M5030, M5031, M5070 e il
calcolo `M5_nl_tariffa.*`), lette dal ramo con `git show`.

## Metodo e limiti (onesto)

- Fonti nuove scaricate con `prendi.py` (in `fonti/`): **R5001** (Staatscourant 2025-43262, codebesluit GTO ACM
  dell'11/12/2025, 6.043 righe), **R5002** (Staatscourant 2026-4110, trasposizione nella Systeemcode 2026),
  R5003 (pagina ACM del codebesluit), R5004 (parere VNO-NCW/MKB), R5006 (sussidio EHUB RVO), R5007 (Kenter Groendus,
  c-EMS), R5008 (Withthegrid 3,5 M€), R5009 (quickscan Eerste Kamer, non utile), R5011 (ABN AMRO, intervista KOP su
  GTO Hapert/Bergeijk), R5012 (IO+ Bergeijk), R5013 (Bergeijk firma GTO). **Bloccate:** R5005 (RVO, 404),
  R5010 (opwegnaarzes, 404).
- **Non ho letto R5001 dall'inizio alla fine**: è di 6.043 righe; ho letto per intero le parti su date (r.520-540,
  598-632), gemachtigde (r.1017-1070), doelgroep (r.792-830), tariffe e correctiefactor (r.1905-2030, 5578-5685),
  trovate con `grep`. Lo stesso per le altre fonti: lettura mirata con `grep`/`sed`, e per alcune pagine web ho tolto
  le righe corte (menu) con `awk 'length>N'`. Quindi i miei controlli sono **controlli puntuali**, non letture
  complete come chiede il metodo dei ricercatori.
- Calcoli: rilanciati tutti i `.py` e `.awk` di U1 e U3 con `python3 -I` e `awk` e confrontati con i `.out`
  (sezione C). Miei calcoli di verifica salvati in `calcoli/REV_U1_gto_verifica.{py,awk,out}` e
  `calcoli/REV_U3_sms_verifica.{py,awk,out}`.
- Non ho modificato le schede, non ho fatto commit.

---

## A. Controlli sulle fonti (58 controlli)

Legenda esito: OK = il numero c'è nella fonte, con quel senso; ≠ = la fonte dice altro; parz. = c'è ma con una
condizione che la scheda non riporta.

### U1 (40 controlli)

| # | Affermazione U1 (riga) | Fonte e riga | Esito |
|---|---|---|---|
| 1 | GTO obbligatorio per i gestori dal 1/1/2027 (r.32) | U1034 r.117; U1009 r.29; **primaria** R5001 r.626-627 (implementatietermijn di un anno, "nog geen verplichting") + R5002 art. II e III-B ("Artikel II treedt in werking per 1 januari 2027") | OK |
| 2 | Fattore 1,21 "non verificato che sia nel codice finale" (r.97, 232) | **R5001 r.592 e r.2020-2021**: l'ACM "neemt de voorgestelde correctiefactor ... niet over"; confermato r.5642-5676 dopo i pareri | ≠ (verificabile, e **tolto**) |
| 3 | 1,21 proposto da Netbeheer NL nel 2024 su kWcontract e kWmax (r.97) | U1033 r.157, r.269; R5001 r.1977 | OK |
| 4 | Terzo che gestisce il gruppo deve passare "processo di riconoscimento" (r.107-108) | U1033 r.207-209 (proposta 2024); **R5001 r.1028-1035**: l'ACM toglie ogni requisito aggiuntivo sul gemachtigde, basta la volmacht art. 3:60 BW | ≠ |
| 5 | Chi può essere gemachtigde | R5001 r.1045-1053 (persona fisica, persona giuridica, vof); U1034 r.120-121 (anche una parte esterna) | OK (manca nella scheda) |
| 6 | Componenti kW fatturate sul profilo netto del gruppo per quarto d'ora (r.60-61) | U1034 r.131; R5001 r.495-502 (art. 3.7.18) | OK |
| 7 | kWh resta per allaccio (implicito nel calcolo) | R5001 r.502-503; U1034 r.131 | OK |
| 8 | Esempio 800/500/650/150 kW (r.61-62) | U1034 r.110 | OK |
| 9 | Nuovo membro dentro il tetto "non va in lista d'attesa" (r.63-64) | U1033 r.143-145 e r.265-267 (proposta 2024); **U1009 r.46** stesso giro letto: "geen simpele ontsnappingsroute voor bedrijven op de wachtlijst" | parz. (prova contraria nella fonte U1009, non citata) |
| 10 | Oltre il tetto si torna in coda (r.64) | U1033 r.269-270 | OK |
| 11 | Gruppo non automatico = somma GTV individuali | U1034 r.107 | OK (la scheda non lo usa nel calcolo) |
| 12 | Responsabilità solidale (r.105) | U1034 r.133 | OK |
| 13 | Sospensione e perdita del diritto per sforamenti ripetuti (r.106) | U1034 r.129 (art. 7.11 Systeemcode) | OK |
| 14 | 14.000 aziende in attesa + 8.600 per immettere, dic. 2025 (r.32, 57) | U1007 r.113 | OK |
| 15 | ~3.800 parchi quasi tutti in congestione (r.32) | U1017 r.264-269 (venditore che cita TNO 2023) | OK, venditore |
| 16 | ~480 iniziative, ~3.800 aziende (r.65) | U1028 r.76-77 | OK |
| 17 | 8 GTO firmati (r.65) | U1028 r.79-80 ("sinds publicatie ... december 2025 ... 8 getekende GTO's") | OK |
| 18 | Obiettivo 500 hub nel 2030 (r.65) | U1028 r.20, r.94 | OK |
| 19 | Processo "in gran parte manuale", "gruppo limitato di esperti", strumenti "frammentati", "verificabile" (r.72-74) | U1028 r.177-191 | OK |
| 20 | Olanda: "nessuno strumento integrato" (r.40) | U1028 r.345-372: RVO **stessa** propone di costruire una "integrale toolketen" pubblica | parz. (il pubblico costruisce lo strumento: concorrente non citato) |
| 21 | 166 M€ di sussidi (r.66) | U1017 r.147-149 | OK |
| 22 | EIGEN: fornitori aggiungono moduli proprietari "previsioni, mercato, liquidazione" (r.78-79) | U1030 r.106 | OK |
| 23 | EIGEN aperta a tutti i fornitori (r.77) | U1030 r.97-99, r.103 | OK |
| 24 | Pannenweg 20 aziende, Teleport (r.82) | U1017 r.464-471; U1016 r.25 | OK (ma è un hub con molto fotovoltaico, non solo prelievo) |
| 25 | Pannenweg: due fornitori separati (r.89) | U1016 r.42 | OK |
| 26 | Banco di prova c-EMS 2,7 M€ (r.85) | U1018 r.37-38 | OK |
| 27 | "Prezzi nessuno pubblico, soldi raccolti non trovati" (r.84-85) | **R5008** r.105-112 (Withthegrid 3,5 M€, clienti Eneco, Vattenfall, Essent); M5070 r.42-44 (Tibo 6 M€) | ≠ (trovabili) |
| 28 | Liander MS >136 t/m 2.000 kW: kWcontract 2,29, kWmax 3,57 €/kW/mese (r.93) | U1022 r.116-125 | OK |
| 29 | Hub di 20 aziende come base del calcolo (r.93-94) | U1028 r.76-77: 3.800/480 = **7,9 aziende per iniziativa**; R5011 r.299-300: Hapert 5→12, Bergeijk 14 allacci in 2 hub | ≠ (20 è il caso grande) |
| 30 | Picco 400 kW per azienda (ipotesi, r.94) | R5011 r.300, 311: Bergeijk 2,8 MW su 14 allacci = 200 kW medi | parz. |
| 31 | Picco di gruppo 60-70% della somma (r.98-100) | R5011 r.302: Hapert tiene "60 tot 70 procent" del **contratto** sommato; r.303: Bergeijk, picco di gruppo "nauwelijks lager dan de som der individuele pieken" | parz. (vale per il contratto, non per il kWmax) |
| 32 | Valore della capacità non contato (r.102) | R5011 r.310: "met het inleveren van capaciteit dalen de netwerkkosten ... financieel beperkt voordeel" | conferma che la tariffa non è il valore principale |
| 33 | DRAM convenzionale +58-63% t/t 2T26 (r.30) | U1002 r.126-129 ("expected/projected") | OK (è una previsione) |
| 34 | DRAM server +13-18% 3T26; RDIMM 2027 +15-20% (r.30) | U1001 r.5, r.129 | OK (solo U1001, non U1002) |
| 35 | Moduli da 96/128 a 32/64 GB (r.30) | U1001 r.133 | OK |
| 36 | OVH: RAM 6× giugno 2026, 9× settembre, 12× inizio 2027 (r.30) | U1023 r.212 | OK, numeri di Octave Klaba (la fonte dice "founder", r.207; U1 scrive "CEO") |
| 37 | **NVMe 7×** (r.30, r.201) | U1023 **r.216**: "He adds that NVMe drives are at 7x and hard drives at 3.5x" – detto da Klaba (fondatore OVHcloud), su X in francese, tradotto da piattaforma (r.209-210), riferito agli acquisti OVHcloud; **stessa pagina r.211**: indice giugno 2025→giugno 2026 "memory 604, SSDs 323, hard drives 148" | parz. (data non chiara; contraddice l'indice SSD 3,23× della riga 211) |
| 38 | Lead time DRAM >40 settimane; "server con metà memoria"; tiering VCF 9 (r.30, 199-203) | U1020 r.106, r.118, r.120 | OK |
| 39 | VPS europei fino a +49% (r.30) | U1021 r.103-105 | OK, venditore |
| 40 | Altre scarsità: Duke 76 GW / 0,25% (U1004 r.46); PJM 8 anni (U1004 r.37); Goldman 50-60% (U1006 r.69); Texas pausa (U1006 r.129, 191); trasformatori 30%/10%, 80% importati, +116% (U1005 r.5, 362-363); 2-3 anni (U1006 r.162); GE Vernova >100 GW (U1006 r.165-166); 500.000 lavoratori (U1006 r.186); PJM 333,44/325/554,72 (U1014 r.58-70) e "terza asta al tetto" (U1013 r.58); 6.831 MW sotto (U1013 r.86); 118.625 e 110.000 $/MW-anno (U1013 r.59, 69); >3.000 siti, 7.017 MW DR (U1013 r.110, 114); email 9:00 (U1014 r.92); PepsiCo 30→50 camion 18 mesi prima (U1011 r.183); CivCheck 67%, 73→32,5, 3,4→1,4, 19 vs 17 (U1024 r.120-124); 60-90→15-20 min (U1025 r.121); 2,4 TW, 200×, 300 GW, 7.700 clienti (U1026 r.29, 33, 40); paga −3,7% 2021-24 (U1029 r.192) | come indicato | tutti OK |

### U3 (18 controlli)

| # | Affermazione U3 (riga) | Fonte e riga | Esito |
|---|---|---|---|
| 41 | Twilio Verify 0,05 $ per verifica + 0,0083 $ per SMS USA (r.110) | U3015 r.409-410, r.439 | OK, ma vedi rilievo U3-1: 0,05 $ è la tariffa della piattaforma Verify, uguale per Push/TOTP/email (r.447-457) |
| 42 | Tentativi SMS pagati anche se non completati (r.111) | U3015 r.468-469, r.475 | OK |
| 43 | Twilio "Passkeys: Pilot program" (r.127) | U3015 r.479 | OK |
| 44 | NHS 6,7 M passkey, 6 M login/mese, fino a 1,2 M£, 43→5 s (r.116-117) | U3016 r.146-154 | OK ("up to") |
| 45 | NHS: WebAuthn "straightforward", sfida UX (r.123-124) | U3016 r.343-344 | OK |
| 46 | NHS tiene password+SMS (r.131) | U3016 r.367-370 | OK |
| 47 | Conditional UI 1,7× (r.138) | U3016 r.308 | OK |
| 48 | Yahoo 11% (18% smartphone), 25,6→41,0% (r.118, 137) | U3017 r.126-127, r.214 | OK |
| 49 | Corbado 5-10% vs 50-80% adozione, 60-90% risparmio SMS (r.135-136) | U3018 r.76-87 | OK, venditore; **su 3 anni** (r.77, 81), non detto in U3 |
| 50 | VicRoads 80% mobile, 30% login in 7 settimane (r.120) | U3019 r.52-54 | OK, caso scritto col venditore |
| 51 | RevenueCat: 3.127/3.191/3.113 utenti; 9.324/7.865/6.508 $; netto (r.79-82) | U3009 r.226-240, r.300-318 | OK; il prezzo web della variante D è uguale all'IAP (r.449) |
| 52 | Mercato IAP USA 52 G$ (r.92) | U3009 r.416 | OK, numero RevenueCat |
| 53 | Apple non incassa sui link da 4/2025; Corte Suprema rivede; stay negato 13/08/2026 (r.83-84) | U3013 r.111-113; U3012 r.148, 172 | OK |
| 54 | Paddle +15-24%, +10-17%; Appcharge 89 M$, >100 giochi, 14×; serie A 26 M$ (r.86-90) | U3008 r.184-190; U3010 r.10, 47; U3011 r.5 | OK, venditori |
| 55 | Splunk activity-based pricing, "add a zero", clienti "ancora preoccupati" (r.44-46, 53) | U3006 r.78-92, r.104 | OK; la frase sui costi è dell'analista Moor (r.104), non di Splunk come scrive r.53 |
| 56 | Sentinel data lake GA 30/09/2025; scelta per tabella (r.48-49) | U3004 r.29, 47; U3005 r.118-124 | OK (il percorso di menu "Data management > Tables" non è nella fonte) |
| 57 | Cribl >300 M$ ARR, ~50% Fortune 100; Observo ~225 M$ (r.50-51) | U3002 r.152, 170; U3003 r.114 | OK, venditore |
| 58 | SQL Server 15.123/3.945 perpetua, 5.434/1.418 abbonamento; 2025 senza aumenti; SA per VM dal 2022; Standard 32 core/256 GB; "circa 175.000 $" (r.177-189); Microsoft 44 su 78 (r.193); AWS "fino al 90%", 0,03-0,07 $ (r.185-186); Datometry 28 M$ (r.206); VMware 16→72 core dal 10/4, penale 20% (Arrow) (r.223-225); KIP-1150 accettato 2/03/2026 con 9 voti (r.242); WarpStream 13 persone, 20 M$ (r.241) | U3030 r.191-195, 220, 259-260, 267, 272, 299-302; U3021 r.277; U3022 r.200, 229; U3020 r.61; U3023 r.104, 111-112; U3027 r.60; U3028 r.88-89 | tutti OK |

---

## B. U1 contro M5 (congestione di rete NL)

**Cosa dicono.** M5 (13/12, r.39, 183-213): "debole, regge solo con condizioni" – problema enorme, mercato affollato,
piattaforma pubblica aperta, risparmio per sito piccolo (~35 k€/anno su 1 MW, quota 7 k€). U1 (14/12, r.49-123):
"candidato forte" – architettura nuova imposta per legge dal 2027, risparmio leggibile in fattura, 10,8-28 M€/anno di
fee su 500 hub.

| Punto | M5 | U1 | Chi ha ragione (con prova) |
|---|---|---|---|
| Data del GTO | "GTO in vigore dal 1/1/2026" [M5006 r.223] | "obbligatorio da offrire dal 1/1/2027" | **U1**. Il codebesluit è in vigore dal giorno dopo la pubblicazione (R5001 r.528-529, 19/12/2025); nel 2026 il gestore *può* offrirlo; l'obbligo vale dal 1/1/2027 (R5001 r.626-627; R5002 art. II e III-B). M5 copia la riga di sintesi ACM ("In werking per 1 januari 2026", M5006 r.223) ma ha letto M5005 r.6 ("verplichting ... vanaf 1 januari 2027") e non lo scrive. |
| Fattore 1,21 | non ne parla | "non verificato" | **Nessuno dei due ha controllato**. Il fattore è stato **tolto** dall'ACM (R5001 r.592, 2020-2021, 5642-5676). Il risparmio "lordo" del gruppo è quindi la colonna "senza correzione" di U1. |
| Chi gestisce il gruppo | non ne parla | terzo con "processo di riconoscimento" | **Nessuno**: chiunque abbia la volmacht (art. 3:60 BW), persona fisica o giuridica; il gestore non può chiedere altri requisiti (R5001 r.1028-1035, 1045-1053). La difesa (b) di U1 (r.107-108) cade. |
| Quale risparmio | ATR non-firm −50% su 1 MW (M5_nl_tariffa.py; M5006 r.163) | GTO, picco di gruppo 60-70% | **Nessuno dei due misura il risparmio GTO giusto.** M5 calcola un altro prodotto (non-firm, non GTO). U1 calcola il GTO ma attribuisce al software tutto il risparmio, anche quello che il gruppo ottiene solo firmando (diversità naturale; il gestore fissa il Groeps-GTV dai profili storici, R5001 r.5646-5653, U1009 r.40). Per MW, U1 è perfino più basso di M5: 21,1 k€/MW (f=0,7) contro 35,2 k€/MW. |
| Concorrenti | Tibo (6 M€), Withthegrid, Eddy Grid (7,5 M€), Currentt, VEMS, QuoMare, EIGEN, Arnhem | EIGEN, Withthegrid; "soldi non trovati" | **M5 più vicino**, ma con 2 errori: "Tibo 30+ siti" non è in M5070 (r.46 dice ~30 *persone*); Eddy Grid (M5020) ottimizza e vende sul mercato l'energia di parchi solari/eolici e batterie: non è software per GTO. U1 ha mancato Tibo, QuoMare (Energy Hub Optimizer fatto per RVO, M5021), Kenter Groendus (c-EMS già in esercizio, R5007), Withthegrid 3,5 M€ (R5008), Alius (R5013). |
| Domanda | 14.000 in attesa, 500 hub | idem + 480 iniziative, 8 GTO | **Entrambi**: la domanda c'è (U1028 r.76-80; Netbeheer NL: i fornitori privati sono "onmisbaar", U1009 r.44; sussidio EHUB fino a 42 k€ per studio, R5006). |
| "Via d'uscita dalla lista d'attesa" | "geen simpele ontsnappingsroute" [M5005] | "toglie la dipendenza dalla lista d'attesa" (r.63) | **M5**: è la stessa pagina (U1009 = M5005, stesso URL); U1 r.46 la riga c'è e U1 non la cita. |

**Conclusione del confronto.** Sui fatti legali (data, fattore, gemachtigde) U1 è più preciso di M5 sulla data ma
sbaglia/lascia aperti gli altri due, che si chiudono con la fonte primaria. Sul giudizio economico **M5 è più vicino ai
dati** che ho trovato: nei GTO reali il taglio di tariffa è chiesto dal gestore in cambio della capacità ceduta, ed è
visto dalle aziende come "financieel beperkt voordeel" (R5011 r.310); a Bergeijk il picco di gruppo è "nauwelijks
lager" della somma (R5011 r.303). Né M5 né U1 hanno però una prova che l'idea cada: la domanda è provata, il segmento
"dimensionamento + divisione giusta" ha concorrenti ma anche sussidi che lo pagano. Verdetto mio: **debole, regge con
condizioni** (non "forte", non "scartata").

---

## C. Calcoli rilanciati

| Calcolo | python3 -I | awk | Note |
|---|---|---|---|
| U1_gto_risparmio | identico al .out | identico | Il secondo modo **non è indipendente**: stessa formula, stessi dati, solo scritta come somma (rilievo U1-5). |
| U1_pjm_plc | identico | identico | 325×365 = 118.625 coincide con Enel (U1013 r.59). OK. |
| U3_sms_passkey | identico | identico | Il .awk non ricalcola l'"incrementale" né le quote 5/10/60/90%: controlla solo il 30%. |
| U3_appstore_web | identico | identico | 74,5% vs 74,5%; 90,4% vs 90,5% (arrotondamento del passo 0,1). OK. |
| U3_licenze_core | identico | identico | 178.848 $ coincide con "circa 175.000" (U3030 r.272). 74% = (43.472−11.344)/43.472 = 73,9%. OK. |
| **REV_U1_gto_verifica** (mio) | vedi .out | stessi numeri | Metodo per kW e per componente, dati da R5011/U1028/R5001 (sotto). |
| **REV_U3_sms_verifica** (mio) | vedi .out | stessi numeri | Solo canone SMS, senza tariffa Verify. |

Risultati del mio ricalcolo U1 (`calcoli/REV_U1_gto_verifica.out`, cosa si conta: €/anno di tariffa kW Liander MS
2026, 70,32 €/kW/anno [U1022 r.125]):
- con i dati delle fonti (contratto di gruppo 60-70% della somma [R5011 r.302], kWmax di gruppo tra 0,826 – la
  "diversità casuale" dei gestori, 1/1,21 – e 0,95 – Bergeijk "nauwelijks lager"), un hub 20×400 kW risparmia
  83-148 k€/anno (15-26%), **ma lo ottiene firmando il GTO, senza software**;
- la parte che si può attribuire al coordinamento del software (kWmax da 0,826 a 0,70, l'obiettivo della "prova che
  decide" di U1) vale **43 k€/hub 20×400** → fee 25% = **10,8 k€/hub/anno**; su un hub medio delle fonti
  (7,9 aziende × 400 kW) **17 k€ → fee 4,3 k€**; ×500 hub = **2,1 M€/anno**, non 10,8-28 M€.
- U1 scrive 10,8-28 M€ (r.101): è **5-13 volte** il mio valore centrale.

Ricalcolo U3 C (`calcoli/REV_U3_sms_verifica.out`): il 85,8% del costo per OTP usato da U3 è la tariffa Twilio
Verify; con il solo canone SMS (0,0083 $) 1 M OTP/mese = 99.600 $/anno, incrementale 20 punti = 19.920 $, nostra
quota 20% = **3.984 $/anno** (U3 r.142-143: 27.984 $).

---

## D. Rilievi

### U1

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| U1-1 | **critico** | U1 r.92-101, r.121-123; calcoli/U1_gto_risparmio.py | La fee è calcolata sul **risparmio totale** del gruppo rispetto ai contratti individuali. Ma il Groeps-GTV lo fissa il gestore dai profili storici con la diversità naturale (R5001 r.5646-5653; U1009 r.40), e senza 1,21 quel risparmio arriva al gruppo **firmando**, senza il nostro software. La base "percentuale del risparmio verificato" deve essere solo il risparmio da coordinamento (in più rispetto al GTO firmato). Con i dati delle fonti la fee scende a ~4-11 k€/hub/anno e ~2 M€/anno su 500 hub. | Rifare (3) con base = GTO senza coordinamento; riportare 2,1 M€ (centrale) e il calcolo REV_U1; togliere "10,8-28 M€". |
| U1-2 | **alto** | U1 r.97-99, 222-224, 232 | Il fattore 1,21 è verificabile e **non c'è**: l'ACM lo ha tolto (R5001 r.592, 2020-2021, 5647-5676). Gli scenari con 1,21 e la soglia 82,6% vanno tolti. Nota a favore di U1: il risparmio lordo del gruppo è più alto. Nota contro: l'ACM scrive che se nascono "disproportionele tariefvoordelen" potrà intervenire, valutazione entro 2 anni (R5001 r.2025-2031, 5677-5683): la base della fee è a rischio regolatorio. | Sostituire "non verificato" con il dato e la fonte; aggiungere il rischio di revisione. |
| U1-3 | **alto** | U1 r.49, r.104-109, r.225 | Difesa (b) "processo di riconoscimento" falsa nel codice finale (R5001 r.1028-1035). Difesa (a) responsabilità solidale: nei casi reali si copre con cooperativa + assicurazione (Rabobank, Achmea, NN), non con un fornitore software (R5011 r.312-314). | Togliere (b); riscrivere (a) con R5011. |
| U1-4 | **alto** | U1 r.82-86, 233 | Concorrenti mancati, trovabili con una ricerca: Tibo (6 M€, M5070 r.42-44), Withthegrid 3,5 M€ (R5008), Kenter Groendus (c-EMS di hub già operativi, Lage Weide, ~200 iniziative seguite, R5007), QuoMare Energy Hub Optimizer (dimensionamento fatto per RVO, M5021), Alius (R5013), e RVO che costruisce una toolketen pubblica (U1028 r.345-372). Sono prove di domanda, **non** motivi di scarto; ma "nessuno strumento integrato" e "soldi non trovati" vanno corretti, e la parte "dimensionamento" (il "modo diverso" r.111-113) ha già concorrenti e sussidi a studio (EHUB 5-42 k€, R5006). | Aggiornare (1) e "il modo diverso". |
| U1-5 | **alto** | calcoli/U1_gto_risparmio.awk r.1-3; U1 r.95 | Il "secondo modo indipendente" è la stessa formula scritta con cicli: non può trovare un errore di modello (come U1-1). | Secondo modo con dati diversi (es. REV_U1: per componente, dati Hapert/Bergeijk) o simulazione su profili. |
| U1-6 | medio | U1 r.93-94, r.101 | Ipotesi di hub gonfiate: 20 aziende × 400 kW, contro 7,9 aziende per iniziativa (U1028 r.76-77) e 200 kW medi a Bergeijk (R5011 r.300, 311). Il gruppo deve stare sullo stesso "stroomveld" (R5011 r.316): limita la dimensione. | Usare 7,9 aziende come caso centrale, 20 come caso alto. |
| U1-7 | medio | U1 r.63-64 | "Toglie la dipendenza dalla lista d'attesa" omette la riga contraria della fonte già letta: "geen simpele ontsnappingsroute" (U1009 r.46) e che la diversità esistente "niet zonder meer extra transportvermogen" dà (U1034 r.107). A Bergeijk il gestore chiedeva di cedere 30-34% della capacità (R5011 r.303). | Caratteristica 3 da "sì" a "in parte", con le due righe. |
| U1-8 | medio | U1 r.59-62 | Caratteristica 2 "architettura alternativa – sì": l'architettura nuova è il contratto, creato dall'ACM e disponibile a tutti; il nostro software è un c-EMS come quelli dei concorrenti. | "In parte". |
| U1-9 | medio | U1 r.30, r.201-202 | **NVMe 7×**: fonte U1023 r.216, detto da Octave Klaba (fondatore OVHcloud; U1 scrive "CEO"), post su X tradotto da piattaforma, prezzi d'acquisto OVHcloud, data non chiara. La stessa pagina (r.211) dà l'indice giugno 2026: memoria 604, SSD 323 (3,2×). La deduzione "spostare i dati freddi su disco costa più di prima" è sbagliata come conclusione: conta il rapporto RAM/disco, che è **salito** di ~1,87× (604/323) a giugno 2026; anche con NVMe 7× e RAM 9× (settembre) il rapporto sale di 1,29×. Questo **rafforza** l'idea Java attiva, non la indebolisce. | Riportare entrambe le righe e il rapporto. |
| U1-10 | basso | U1 r.30 | RDIMM 2027 +15-20% è solo in U1001 (r.129), non in U1002. +58-63% è una previsione (U1002 r.126). | Correggere citazioni. |
| U1-11 | basso | U1 r.216 | Idea F "scartata" con motivo principale "concorrente già comprato": per la regola, un concorrente prova la domanda e non scarta. Gli altri motivi (modelli di rete non disponibili, pagamento a % non evidente) sono "non verificato". | "Debole / non approfondita", non "scartata". |
| U1-12 | basso | U1 r.9-11, r.19 | U1032 contata tra le "lette per intero" pur essendo una pagina generica quasi vuota. | Spostarla tra le non utili. |

### U3

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| U3-1 | **alto** | U3 r.110-112, r.142-144; calcoli/U3_sms_passkey.py r.10-12 | Il "pedaggio SMS" usato è per l'86% la tariffa della piattaforma Twilio Verify (0,05 $ per verifica, uguale anche per Push/TOTP/email, U3015 r.447-457), non il costo dell'operatore (0,0083 $, r.439). Un cliente può togliere gran parte del costo cambiando fornitore OTP, senza passkey (non verificato il prezzo dei concorrenti di Twilio). Con il solo canone SMS il valore per noi a 1 M OTP/mese è 3.984 $/anno, non 27.984 (REV_U3_sms_verifica). Il verdetto "debole" resta, ma "il migliore del giro" e la regola severa vanno rivisti. | Separare tariffa Verify e canone SMS; aggiungere l'alternativa "cambio fornitore" alla regola severa. |
| U3-2 | medio | U3 r.15-16, r.8-13 | Sei fonti (U3015, U3020, U3021, U3022, U3023, U3030) lette togliendo righe con `awk 'length>N'` ma elencate tra le "lette per intero": il metodo (istruzioni-ricercatori.md r.18) chiede `sed -n` a blocchi fino all'ultima riga. U3 lo dichiara, ma il conteggio "24 per intero" è gonfiato. | Spostarle in "lette in parte". |
| U3-3 | medio | U3 r.135-136, r.142 | Corbado 50-80%/60-90% sono valori **a 3 anni** (U3018 r.77, 81); l'incrementale confronta il 30% VicRoads a 7 settimane (con Corbado) con il 10% fai-da-te a 3 anni. Metriche diverse. | Dirlo; usare la stessa finestra. |
| U3-4 | basso | U3 r.240-245 | F "scartata" anche perché "fatto da altri" (WarpStream): un concorrente non scarta. Il motivo valido è l'open source Inkless e il KIP accettato (U3027 r.60, 95-102), ma il KIP accettato non è ancora una configurazione rilasciata. | "Scartata con condizione: quando Diskless è in una release Kafka". |
| U3-5 | basso | U3 r.53 | "Splunk stesso dice ... preoccupati": è l'analista di Moor (U3006 r.104). | Correggere attribuzione. |
| U3-6 | basso | U3 r.49 | Percorso "Data management > Tables" non è in U3005; la fonte dice solo "tables with retention set to data lake tier only" (r.124). | Citare la riga. |
| U3-7 | basso | calcoli/U3_sms_passkey.awk | Il secondo modo non controlla l'incrementale né le quote 5/10/60/90%. | Aggiungerle. |

---

## E. Verdetto per idea

| Idea | Verdetto scheda | Verdetto revisore | Motivo |
|---|---|---|---|
| U1-A GTO NL | candidato forte | **debole, regge con condizioni** | Domanda provata (U1028, U1009 r.44, R5006); ma risparmio attribuibile al software piccolo (U1-1), difese b/a deboli (U1-3), concorrenti e strumenti pubblici (U1-4). Condizione per risalire: misurare su dati veri quanto il coordinamento abbassa il kWmax **oltre** il GTO firmato, e trovare un modo di farsi pagare sulla **crescita** (capacità resa disponibile), che è il valore che le aziende cercano (R5011 r.303, 310-311). Non è scartata: nessuna prova che cada. |
| U1-B PJM PLC | debole | debole | Confermato (regola severa, U1014 r.92). |
| U1-C flotte | scartato | scartato | Regola severa con fonti U1011 r.183, U1012 (venditore). Accettabile. |
| U1-D permessi | debole | debole | Confermato. |
| U1-E memoria | non valutato | non valutato | Ma correggere la deduzione NVMe (U1-9): i dati **aiutano** l'idea Java. |
| U1-F studi connessione | scartato | **debole / non approfondita** | Motivo di scarto = concorrente (U1-11). |
| U3-A SIEM | scartato | scartato (Splunk, Sentinel) | Regola severa con prova (U3005 r.124; U3006 r.78-95). Datadog aperto. |
| U3-B App Store | scartato | scartato | Regola severa (U3009 r.411-416) + valore misurato negativo in un caso. |
| U3-C SMS→passkey | debole | **debole, più basso** | U3-1: il pedaggio è soprattutto la tariffa Verify. |
| U3-D licenze core | debole | debole | Numeri verificati (controllo 58). |
| U3-E VMware | scartato | scartato | Regola severa (Proxmox/KVM). |
| U3-F Kafka diskless | scartato | scartato con condizione | U3-4. |

## Verdetto finale: **NON PULITO**

Motivi: un rilievo critico (U1-1, base della fee sbagliata → numeri di mercato U1 5-13 volte troppo alti) e sei
alti (U1-2, U1-3, U1-4, U1-5, U3-1, più U1-7/U1-8 medi che toccano le caratteristiche OLIX). Il verdetto "candidato
forte" di U1-A non regge sulle fonti primarie; l'idea resta viva come "debole con condizioni".

**Cosa non ho verificato:** R5001 non letto per intero (6.043 righe); prezzi dei concorrenti di Twilio per OTP; dati
misurati di picco di gruppo pubblicati (Bergeijk e Hapert sono dichiarazioni in un'intervista, R5011); prezzi dei
c-EMS (nessuno trovato pubblico); se i 8 GTO firmati usano software di terzi; R5005 e R5010 bloccate (404).
