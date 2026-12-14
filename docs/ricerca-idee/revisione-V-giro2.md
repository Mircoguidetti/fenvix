# Revisione esterna V1, V2, V3 – giro 2 – 14/12/2026

Revisore: Claude (sotto-sessione revisore nuova). Ruolo: trovare errori, non confermare.
Da rivedere: `temi/V1-soglie-agenti.md`, `temi/V2-colli-fisici.md`, `temi/V3-obblighi-ue.md`; `calcoli/V1_*`, `V2_*`,
`V3_*`, `REV_V_*`; fonti `V*`, `R5*`, `R6*`. Letti `revisione-V-giro1.md` e `risposta-revisione-V-giro1.md`.

## Metodo e limiti

- Controlli puntuali con `sed -n`/`grep` sulle righe citate e su quelle vicine. Non ho riletto per intero R5001,
  V1006, V2026.
- **Fonte nuova scaricata con `prendi.py`:** `fonti/RE001-stcrt-2026-31575-ehub.txt` (Staatscourant 2026 nr. 31575,
  il testo della regola EHUB con la spiegazione; HTTP 200, 1.538 righe). È la fonte primaria del sussidio: le schede
  usavano solo la pagina RVO (V2039) e Solar Magazine (V2040).
- Una ricerca web (stato del fondo EHUB a dicembre 2026): nessuna notizia su fondo esaurito o sorteggio. Non
  verificato.
- Miei ricalcoli: `calcoli/REV_V_giro2.py` → `REV_V_giro2.out`; secondo modo `calcoli/REV_V_giro2.awk` →
  `REV_V_giro2_awk.out` (conta per sottrazione e per kg; dati in comune: tetti del sussidio e valori BDO).
- Non ho modificato le schede, non ho fatto commit, non ho contattato nessuno.

---

## A. Controlli sulle fonti (75 controlli)

Legenda: OK = c'è, con quel senso; ≠ = la fonte dice altro; parz. = c'è, ma con una condizione non riportata.

### V2 (40)

| # | Affermazione (scheda, riga) | Fonte e riga | Esito |
|---|---|---|---|
| 1 | Brabant 60.000 € per studio (V2 r.104, r.143) | V4004 r.336-338 | parz.: "**maximaal** 60.000", è un tetto del contributo, non un costo osservato |
| 2 | Di cui 50.000 processo e 10.000 tecnica/digital twin (V2 r.143, r.190) | V4004 r.346-347 | parz.: "is **bedoeld** voor": ripartizione di bilancio prevista, non osservata |
| 3 | Digital twin con dati Enexis (V2 r.140) | V4004 r.348-351 | OK; la fonte dice anche "veelal in een al bestaande digitale omgeving" (strumento già esistente) |
| 4 | 30 studi previsti (V2 r.104) | V4004 r.336-337, r.590 (20+10) | OK |
| 5 | Fondo provinciale (V2 r.104) | V4003 r.57-59 | OK; plafond 720.000 € = 12 studi nel giro 2026, non 10 |
| 6 | Fondo EHUB 9,6 M€ (V2 r.104) | V2039 r.34; RE001 r.306 | OK |
| 7 | Studio 70% 25-42 k€, ampliamento 40% 25-32 k€ (V2 r.104) | V2039 r.89-90; RE001 r.104-107 | OK |
| 8 | Scan 5.000/8.500 € (V2 r.104) | V2039 r.77-78; RE001 r.99-102 | OK (≤4 partner + aanvrager = ≤5 aziende: il "conflitto" con V2040 r.32 è solo di conteggio) |
| 9 | "Se si chiedono insieme la scan sta dentro il tetto dello studio" (V2 r.189, r.197; risposta r.33) | V2039 r.104 "Het maximale subsidiebedrag voor de studie **geldt dan niet**"; r.106 esempio 28.000 + 5.000 = 33.000 | **≠** |
| 10 | idem | RE001 r.109-112 (art. 4.16.3 lid 2): la scan si somma **solo per raggiungere il minimo** di 25.000 | **≠** (vedi G2-V2-1) |
| 11 | idem, fonte usata | V2040 r.33 (Solar Magazine, secondaria) | parz.: frase ambigua, smentita dalla fonte primaria |
| 12 | Esclusi costi di "inzicht" e "procesbegeleiding" (V2 r.151) | V2039 r.66-70; RE001 r.122-124 | OK; RE001 precisa: esclusi i profili **individuali**, non quello collettivo |
| 13 | "Se il software di raccolta dati ricade nell'esclusione: non verificato" (V2 r.151, r.374) | RE001 r.505-525, r.746-756 | **verificabile ora**: il profilo collettivo è il cuore della scan sussidiata; i profili individuali vanno nel Flex-e |
| 14 | (non citato) costi della scan | RE001 r.746-751: "hoofdzakelijk om kosten voor het gebruik van rekentools en programma's … van externe aanbieders" | fatto **a favore** non usato (G2-V2-3) |
| 15 | (non citato) base dei tetti | RE001 r.791-795: tetti da costi medi di ROM e province, "procesondersteuning … niet meegenomen" | fatto contro la quota Brabant (G2-V2-2) |
| 16 | Groeps-GTV dal gestore, profili 24 mesi (V2 r.97) | R5001 r.1226-1262 | OK |
| 17 | Ruolo del gemachtigde (V2 r.123) | R5001 r.1273-1316 | OK |
| 18 | Minor costo "conseguenza del modo in cui si fissa il groeps-GTV" (V2 r.108, r.231) | R5001 r.5649-5651 | OK; **ma** r.5653-5655 e r.1995-1997: "door onderlinge afstemming" il gruppo può ridurre il picco |
| 19 | (non citato) premio al coordinamento | R5001 r.2052-2055 (ACM): "Groepen met alleen afnemers behalen een financieel voordeel door de groepspiek te verlagen" | fatto contro "tutto arriva firmando" (G2-V2-5) |
| 20 | kW fatturati sul profilo netto del gruppo (V2 r.175, r.370) | R5001 r.490-502 | OK |
| 21 | ACM può rivedere i vantaggi, valutazione entro 2 anni (V2 r.186) | R5001 r.2022-2031 | OK |
| 22 | 14 allacci a Bergeijk (V2 r.181-183) | R5011 r.300 | OK ("eerste tranche", due hub) |
| 23 | 2,8 MW a Bergeijk (V2 r.181-183) | R5011 r.311 "**Stel dat** de groep nu gezamenlijk 2,8 MW contracteert" | parz.: è un esempio ipotetico, non un dato (G2-V2-4) |
| 24 | Hapert cede 30-40% (V2 r.77, r.182) | R5011 r.302 | OK |
| 25 | Bergeijk "nauwelijks lager"; Enexis 30-34% (V2 r.77, r.183) | R5011 r.303 | OK |
| 26 | 10% discutibile, 30-35% "onmogelijk" (V2 r.77) | R5011 r.311 | OK |
| 27 | "financieel beperkt voordeel" (V2 r.186) | R5011 r.310 | OK |
| 28 | (non citato) | R5011 r.297: programma KOP ~2 M€ "voor softwareontwikkeling, hardware…" | fatto a favore non usato |
| 29 | 480 iniziative, 3.800 aziende, 8 GTO (V2 r.94, r.235) | V2042 r.76-80 | OK |
| 30 | Strumenti esistono, "versnipperd" (V2 r.100, r.125) | V2042 r.178-183 | OK |
| 31 | Tariffa 2,29 + 3,57 €/kW/mese (V2 r.175) | V2028 r.125 | OK; ma è **Liander**, gli hub d'esempio sono in area **Enexis** (R5011; V2010) |
| 32 | 60-80% "usually", su capacità contrattata (V2 r.77) | V2010 r.143 | OK |
| 33 | QuoMare per RVO/TKI, 12 aziende (V2 r.136) | R6001 r.27 | OK |
| 34 | Holontool "gratuita, fase di ispirazione" (V2 r.140) | R6005 r.44-52; R6006 r.60-62 | parz.: "gratuita" non trovato; R6006 r.62: per la fase di piano "zijn andere tools geschikter" |
| 35 | EIGEN EHP aperta a tutti (V2 r.139) | R6004 r.97-99 | OK |
| 36 | Kenter Groendus ~200 iniziative, Lage Weide 5 (V2 r.137) | R5007 r.32-34 | OK |
| 37 | Withthegrid 3,5 M€; Eneco, Vattenfall, Essent (V2 r.134) | R5008 r.118, r.153 | OK, vend. |
| 38 | **V2-12 respinto, metà 1**: 1 MVA "usato al 25-50%" dal carico esistente (V2 r.329) | V2026 r.919-926 ("existing non-EV load utilisation"), tabella 7, r.953-957 | **OK: la difesa regge**. Il revisore del giro 1 aveva letto solo r.134 |
| 39 | **V2-12 respinto, metà 2**: passanti "may fit … rated at 120%" (V2 r.332) | V2027 r.82 | **OK: la difesa regge** (la riga è lunga; il 120% c'è) |
| 40 | Monitoraggio 10-20 k NZ$ (V2 r.333) | V2027 r.135-136 | parz.: c'è anche l'opzione da ~5 k NZ$; e i 10-20 k comprendono "thermal modelling and interpretation": è il prezzo del servizio dell'idea 4 |

### V1 (22)

| # | Affermazione (scheda, riga) | Fonte e riga | Esito |
|---|---|---|---|
| 41 | 4,2 mld approvati = 93,6% del trattato (V1 r.91) | V1006 r.6494-6496 | OK |
| 42 | 629.000 approvate su 669.000 (V1 r.94) | V1006 r.6416-6417 | OK |
| 43 | Media approvata ~7.000 € (V1 r.94) | V1006 r.6530-6536 | parz.: è EU-**25** (senza Austria e Germania), applicata a conteggi EU-26 |
| 44 | Media respinta ~7.700 € (V1 r.94) | V1006 r.6542-6543 | OK (stessa base EU-25) |
| 45 | 4.900 € media di 20 amministrazioni (V1 r.96) | V1006 r.4078-4083 | OK |
| 46 | Sintesi "695,000 claims … EUR 109.4 million" (V1 r.99) | V1006 r.758-759 (anche r.1558, versione francese) | OK |
| 47 | (non citato) altro valore nella stessa fonte | V1006 r.4888-4889: agenti = 2,3% del valore EU-28; con 71,7 M€ (r.7447) → 3,12 mld | fatto non usato: la fonte ha **tre** livelli (G2-V1-3) |
| 48 | 26 rispondenti (V1 r.163) | V1006 r.5335-5336 | OK |
| 49 | 30% "too small to be eligible", "simply not eligible" (V1 r.164-165) | V1006 r.5343-5350 | OK |
| 50 | 12% controllo, 8% "too expensive" (V1 r.166) | V1006 r.5353-5357; r.779-780 | OK |
| 51 | Traduzioni "uneconomic" per gli agenti (V1 r.73-74) | V1006 r.5274-5275; r.12451-12455 | OK; r.12452-12455 aggiunge: perché gli agenti lavorano a commissione con margini stretti |
| 52 | Domande piccole: rispondere "not commercially viable" (V1 r.75-76) | V1006 r.14833-14835 | OK |
| 53 | 9% interrogate, media 23.400 €; ~70% imprese (V1 r.68-71) | V1006 r.818-829 | OK |
| 54 | Agenzie: media 2.400 €, "low value, high volume" (V1 r.149-151) | V1006 r.3598-3605; r.7360-7365 | OK (la fonte dice "27 EU Member States" a r.3596, "EU-26" a r.7449) |
| 55 | Slovenia meno concentrata (V1 r.105) | V1006 r.4331-4336 | OK |
| 56 | 15 Paesi su 19 sotto 1.000 € (V1 r.103) | V1006 r.4270-4272 | OK |
| 57 | Agenzie 5-10% / 20-25% (V1 r.33, r.107) | V1006 r.5122-5126 | OK |
| 58 | VAT IT 35% "normal rate" (V1 r.32, r.142) | V4001 r.155-160 | parz.: pagina per operatori aerei **USA "Part 91"** (clienti extra-UE) |
| 59 | VAT IT 50% "standaardtarief" (V1 r.31, r.141) | V1014 r.150-162 | parz.: associazione di **Singapore** (clienti extra-UE) |
| 60 | Minimo 200 GBP per invio; soglia a discrezione (V1 r.109, r.123) | V1022 r.55-58; r.94-98 | OK |
| 61 | Fiscoetasse 2010: delegati "non residenti" (V1 r.215-217) | V4002 r.179 | OK |
| 62 | Taxually 20.000+ e guida (V1 r.147); AppZen "enterprises" (V1 r.46) | R6009 r.6, r.49-51; V1013 r.10 | OK, vend. |

### V3 (13)

| # | Affermazione (scheda, riga) | Fonte e riga | Esito |
|---|---|---|---|
| 63 | Vetro 40, legno 9, acciaio 5, alluminio 12 €/t (V3 r.147) | V4005 r.47-53 | OK |
| 64 | Carta 45 (fascia 1) fino a 285 (V3 r.147) | V4005 r.61-75 | OK |
| 65 | Plastica B1.2 228→304, B2.2 724→856 dal 1/10/2026 (V3 r.147) | V4005 r.42, r.97, r.103 | OK; ma il calcolo usa i valori **vecchi** (G2-V3-1) |
| 66 | Date dei valori | V4005 r.42 ("1° ottobre") contro r.45 (colonna "Dal 1/7/2026") | la fonte secondaria è incoerente con sé stessa |
| 67 | 110 €/t = forfait per tara import (V3 r.145) | V3035 r.56-65 | OK |
| 68 | Procedure export facoltative; "rapportando il tempo … con il beneficio" (V3 r.132) | V3041 r.195-202 | OK |
| 69 | 7.500 € tetto di accesso (V3 r.131) | V3042 r.191 | OK |
| 70 | EUTR fino al 31/12/2029 per legno pre-29/6/2023 (V3 r.35) | V3001 r.865-867 | OK |
| 71 | Rinvio micro/piccole tranne prodotti EUTR (V3 r.35, r.78) | V3001 r.877; V3005 r.111 | OK |
| 72 | Paesi a rischio standard e basso (V3 r.54) | V3016 r.172-177 | OK |
| 73 | Cina basso rischio, DD semplificata (V3 r.54, r.78) | V3009 r.121-132 | parz.: solo se "**tutte** le materie prime provengano esclusivamente da aree a basso rischio" e senza miscelazione (r.129-131): condizione non riportata |
| 74 | Passaporto batterie 18/2/2027 (V3 r.40) | V4008 r.164-165 | OK |
| 75 | "I dati sono raccolti entro il 7 giugno 2027" (V3 r.36) | V3006 r.285-287 | OK |

---

## B. Correzioni del giro 1: fatte?

- **Fatte e corrette:** V2-1, V2-3 (salvo G2-V2-4), V2-4, V2-6, V2-7, V2-9, V2-10, V2-11, V2-13, V2-14; V1-1 (salvo
  G2-V1-3), V1-2, V1-3, V1-4 (salvo G2-V1-1), V1-5, V1-6, V1-7, V1-8, V1-9, V1-10; V3-1…V3-9 (salvo G2-V3-1).
- **V2-12 (respinto): la prova regge in entrambe le metà** (controlli 38-39). Il revisore del giro 1 aveva sbagliato.
- **V2-5, dettaglio respinto (50.500 €/hub): la prova NON regge** (controlli 9-11). La fonte primaria dice che con la
  domanda unica (scan + studio) il tetto dello studio "geldt dan niet" e la regola conta la scan solo per il minimo: il revisore del
  giro 1 aveva ragione.

## C. Calcoli rilanciati (14 dicembre 2026)

| Calcolo | python3 -I | awk | Secondo modo indipendente? |
|---|---|---|---|
| V1_soglie | identico a `.out` | identico a `_awk.out` | no (già detto, superato) |
| V1_correzioni | identico | identico | A: sì nel metodo (per esito), stessa fonte, basi EU-25/EU-26 miste. B: metodo diverso ma non confermano (8-11% contro 3-7%). C e D: **stessa formula** risolta per ricerca, è un controllo numerico, non un secondo modo |
| V2_capacita_evitata | identico | identico | no (dichiarato) |
| V2_correzioni | identico | identico | (1) **no**: "Bergeijk reale" usa kW/allaccio definiti da Bergeijk stessa (`V2_correzioni.py` r.19), quindi per azienda/allaccio esce lo stesso 550 € per costruzione. (3) simulazione: metodo diverso, stessi tetti (dichiarato) |
| V3_valore_per_cliente | identico (`.awk` con `_casi.txt`) | identico | no (dichiarato) |
| V3_correzioni | identico | identico | parz.: casi diversi (750 t di vino contro 200-500 t), CAC per tonnellata 40,5 (awk) contro 54 (py) non riconciliato |
| REV_V_verifica | identico | identico | sì (giro 1) |
| **REV_V_giro2 (mio)** | `REV_V_giro2.out` | `REV_V_giro2_awk.out` | stessi risultati (229 contro 228 hub: arrotondamento contro troncamento) |

Risultati miei: tetto 50.500 € → **190** hub nuovi (non 229); scan sussidiate se il 10-15% del fondo va in scan:
**113-288 scan, 0,96-1,44 M€** (costi "soprattutto strumenti di calcolo", RE001 r.746-751); CAC medio coi valori in
vigore dal 1/10/2026: vino 54→57, secco 249→**288** (+16%), PET 216→**280** (+29%).

---

## D. Rilievi

### V2

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| G2-V2-1 | **medio** | V2 r.189, r.197; `V2_correzioni.py` r.34-35, r.54; risposta r.33 | Il dettaglio respinto di V2-5 è sbagliato. RE001 r.109-112: la scan si somma allo studio **solo per il minimo** di 25.000; V2039 r.104: "Het maximale subsidiebedrag voor de studie geldt dan niet"; esempio r.106: 28.000 + 5.000. Il massimo per hub nuovo è 42.000 + 8.500 = 50.500 €. Effetto: **190-384** hub, non 229-384 (`REV_V_giro2.out`). | Accettare il rilievo del giro 1; correggere r.189, r.194, r.197 e la riga 54 del `.py`. |
| G2-V2-2 | **alto** | V2 r.143, r.190, r.195-196, r.201, r.232; risposta r.30, r.33 | La "parte tecnica 16,7%" (Brabant) è applicata a costi EHUB che **escludono** proprio la voce che fa l'83% del budget Brabant: i 50.000 € di "proceskosten" corrispondono alla "procesbegeleiding" che l'EHUB non paga e rimanda alle province (RE001 r.124, r.761-766; V2039 r.67-70), e i tetti EHUB sono calcolati senza "procesondersteuning" (RE001 r.791-795). Inoltre i 60.000/10.000 sono tetti e destinazioni di bilancio ("maximaal", "bedoeld voor", V4004 r.338, r.346), non costi osservati. Quindi 6-10 k€/hub e **2,3-4,0 M€ per giro** sono un **minimo**, non la stima centrale; il numero vero non è noto [deduzione]. | Scrivere "parte tecnica: almeno 2,3-4,0 M€ per giro; quota vera non verificata (lo studio EHUB copre tecnica, organizzazione, finanza, diritto: V2039 r.203)". Togliere "unico dato osservato". |
| G2-V2-3 | **alto** | V2 r.151, r.194, r.374; `V2_correzioni.py` r.52-53 | Fatto a favore non usato, nella fonte primaria: i costi della scan sono "hoofdzakelijk" strumenti di calcolo e programmi, "doorgaans … van externe aanbieders" (RE001 r.746-751). La scheda tratta le scan solo come controllo del fondo e non le conta nel mercato software. Con il 10-15% del fondo in scan: 113-288 scan, 0,96-1,44 M€ per giro (`REV_V_giro2.out`; la simulazione della scheda dà 169-192 scan). Risolve anche il "non verificato" di r.151/r.374: il profilo **collettivo** è dentro la scan sussidiata; esclusi solo i profili individuali, coperti dal Flex-e (RE001 r.122-123, r.519-522, r.752-756). | Aggiungere le scan al mercato (una tantum, prezzo fisso 5.000/8.500 €, coerente col "pilot a prezzo fisso"); chiudere il "non verificato" con RE001. |
| G2-V2-4 | medio | V2 r.181-183, r.372; `V2_correzioni.py` r.19; `.awk` r.12 | "~200 kW per allaccio" viene da "Stel dat de groep nu gezamenlijk 2,8 MW contracteert" (R5011 r.311): un esempio ipotetico, non un dato misurato. E il "secondo modo Bergeijk" è circolare: i kW per azienda dell'hub medio sono definiti da Bergeijk, quindi 550 €/azienda esce uguale per costruzione. | Scrivere "2,8 MW è un esempio dell'intervistato"; dichiarare che per il caso medio non c'è un secondo modo indipendente. |
| G2-V2-5 | medio | V2 r.108, r.169, r.186, r.231; idea 2 r.258 | "Il risparmio in bolletta arriva firmando il GTO" è vero solo per il kWcontract. Per il kWmax l'ACM scrive che il gruppo "behaalt een financieel voordeel door de groepspiek te verlagen en hun individuele piekverbruik te spreiden" (R5001 r.2052-2055; anche r.1995-1997, r.5653-5655). La riduzione del picco reale oltre la diversità storica viene dal **coordinamento** (il lavoro dell'idea 2), vale fino a 42,84 €/kW/anno (3,57 × 12, V2028 r.125) ed è misurabile sui dati di 15 minuti. | Dividere (a): kWcontract = firma; kWmax sotto la base storica = coordinamento, "risparmio verificabile". Idea 2, caratteristica 5: "in parte, con base ACM". Non cambia l'esito dell'idea 2 (hardware, responsabilità). |
| G2-V2-6 | basso | V2 r.161, r.175 | Tariffe Liander per hub in area Enexis (Bergeijk, Hapert, Pannenweg). | Dirlo, o usare le tariffe Enexis. |
| G2-V2-7 | basso | V2 r.140 | Holontool "gratuita" non è nelle fonti; R6006 r.62 dice che per la fase di piano servono altri strumenti: concorrente più debole di come appare. | Togliere "gratuita" o citarla; aggiungere r.62. |
| G2-V2-8 | basso | V2 r.333 | Omessa l'opzione da ~5 k NZ$ (V2027 r.135); i 10-20 k NZ$ (r.136) includono la modellazione termica: è un prezzo pagato per il servizio dell'idea 4. | Aggiungerlo come prova di prezzo. |
| G2-V2-9 | basso | V2 r.235 | Fatti a favore non citati: Brabant si aspetta 25 GTO con Enexis entro il 2027 (V4004 r.586, previsione); programma KOP ~2 M€ anche per sviluppo software (R5011 r.297). | Aggiungere come domanda (segnando "previsione"). |
| G2-V2-10 | basso | V2 r.238 | Il dossier del gemachtigde serve ad **alzare** il groeps-GTV (R5001 r.1273-1316): più capacità, meno risparmio di tariffa. Il valore è "capacità tenuta per crescere", non un risparmio in bolletta. | Riscrivere la strada di salita con il valore giusto. |

### V1

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| G2-V1-1 | medio | V1 r.29-32, r.108-114, r.120-123, r.141-142; `V1_correzioni.py` r.56-57 | Le due tariffe VAT IT (35% e 50%) vengono da pagine per clienti **extra-UE** (operatori aerei USA, V4001 r.155-160; associazione di Singapore, V1014 r.150-162): sono rimborsi per non UE, non domande 2008/9/CE di PMI italiane. Il confronto D ("lo spazio nuovo è dove c'è un minimo fisso") usa queste tariffe per il cliente italiano. Il minimo di 200 GBP (V1022 r.55-58) è invece nelle condizioni generali. | Scrivere "tariffe VAT IT per clienti extra-UE; per PMI UE non verificato"; tenere solo il minimo 200 GBP come dato generale. |
| G2-V1-2 | basso | V1 r.94-95; `V1_correzioni.awk` r.5-7 | A bis moltiplica conteggi EU-26 per medie EU-25 (senza Austria e Germania, V1006 r.6530-6532): basi diverse, come V1-8. | Dirlo accanto al 4,71. |
| G2-V1-3 | basso | V1 r.96-101 | "Lo ritiro" (3,28 mld) non è del tutto sostenuto: la stessa fonte dà un terzo livello, 2,3% del valore EU-28 = 71,7 M€ → **3,12 mld** (V1006 r.4888-4889, r.7447). La fonte ha tre valori incoerenti (0,11 / 3,1-3,3 / 4,2-4,5), non due. | "3,1-4,5 mld a seconda della tabella (2016); fonte incoerente". |
| G2-V1-4 | basso | V1 r.240 | L'esito dice "coda 2-7%" e lascia fuori l'unico rapporto misurato (Slovenia → 8-11%, r.185-186), che è alto ma è un dato; il 3-7% viene da un'ipotesi (300-500 €). | "2-11%: misurato solo in Slovenia (alto), il resto da ipotesi". |
| G2-V1-5 | basso | V1 r.118, r.422; `V1_correzioni.awk` r.17-27 | C e D "euro per euro" sono la stessa formula del `.py`: è un controllo numerico, non un secondo modo indipendente. | Dirlo. |

### V3

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| G2-V3-1 | medio | `V3_correzioni.py` r.14; V3 r.147-153 | Il calcolo usa i valori di plastica in vigore fino al 30/9/2026 (228 e 724 €/t), ma la scheda è del 14/12/2026 e i valori validi sono 304 e 856 (V4005 r.42, r.97, r.103). Sottostima, **contro** l'idea: CAC secco 249→288 (+16%), PET 216→280 (+29%) (`REV_V_giro2.out`, `_awk.out`). | Rifare tabella e awk coi valori dal 1/10/2026. |
| G2-V3-2 | medio | V3 r.54, r.78 | La DD semplificata per la Cina vale solo se "tutte le materie prime provengano esclusivamente da aree classificate a basso rischio" e senza miscelazione (V3009 r.129-131): la scheda cita r.124-127 senza questa condizione. Mobili fatti in Cina con legno di altra origine non rientrano [deduzione; quota non verificata]. | Aggiungere la condizione; il segmento A si stringe ancora. |
| G2-V3-3 | basso | `V3_correzioni.awk` r.7-10 contro `.py` r.16 | Il secondo modo calcola un caso diverso; per tonnellata il vino vale 40,5 €/t (awk) contro 54 (py) per la plastica del 2% nel `.py`: non riconciliato. | Rifare lo stesso caso nei due modi, o dirlo. |
| G2-V3-4 | basso | V3 r.147, r.187 | BDO è incoerente con sé stessa sulla data (V4005 r.42 "1° ottobre" contro r.45 "Dal 1/7/2026"). | Segnarlo nel "non verificato". |

---

## E. Verdetto per idea

| Idea | Verdetto scheda | Verdetto revisore giro 2 | Motivo |
|---|---|---|---|
| V1-1 IVA estera UE | debole | **debole: sostenuto** | Correzioni fatte; resta il dato che decide (IVA non chiesta). G2-V1-1 toglie forza al "vantaggio sul minimo fisso", ma nessuna prova che l'idea cada. |
| V1-2 EU261 | scartato | scartato: sostenuto | Invariato. |
| V1-3 utenze | scartato | scartato: sostenuto | Invariato. |
| V1-4 corrieri | debole | debole: sostenuto | Invariato. |
| V2-1 dossier GTO/EHUB | debole, regge con condizioni | **debole, regge con condizioni: sostenuto come esito, motivazione da rifare** | Il mercato software è sottostimato (G2-V2-2, G2-V2-3: la regola stessa dice che la scan paga soprattutto strumenti di calcolo esterni). Resta una tantum, legato a un giro di sussidio, affollato (QuoMare, Kenter Groendus, moduli RVO): non basta per "forte". Condizione in più: prezzo di mercato di uno strumento di scan. |
| V2-2 operatività GTO | debole | debole: sostenuto | La caratteristica 5 migliora (G2-V2-5: risparmio sul kWmax verificabile), ma restano hardware in campo, responsabilità, requisiti EMS. |
| V2-3 depositi USA | debole | debole: sostenuto | Invariato. |
| V2-4 trasformatore | debole | debole: sostenuto | La difesa di V2-12 regge. |
| V3-A EUDR | debole | debole: sostenuto | Segmento più stretto (G2-V3-2). |
| V3-B, V3-C | scartati | scartati: sostenuti | Regola severa con prova. |
| V3-D CONAI export | debole | debole: sostenuto | Valore sottostimato del 16-29% (G2-V3-1); manca ancora la quota non chiesta. |

## Verdetto finale: **NON PULITO**

Motivi: 2 rilievi **alti** (G2-V2-2 quota Brabant applicata a costi che ne escludono l'83%; G2-V2-3 la regola EHUB dice
che la scan paga soprattutto strumenti di calcolo, fatto a favore non usato) e 6 **medi** (G2-V2-1, G2-V2-4,
G2-V2-5, G2-V1-1, G2-V3-1, G2-V3-2). Nessun critico. Tutti i calcoli rilanciati danno uscite identiche. Nessun
verdetto di idea cambia; due rilievi alti sono **a favore** di V2 idea 1.

**Cosa non ho verificato:** stato del fondo EHUB a dicembre 2026 (sorteggio o no); prezzi degli strumenti di scan;
quota di mobili cinesi con legno di altra origine; se un costo di licenza software rientra nella
"vaste-uurtarief-systematiek" (RE001 r.126-127); tariffe Enexis 2026.
