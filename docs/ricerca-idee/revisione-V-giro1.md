# Revisione esterna V1, V2, V3 (giro "OLIX da zero", giro 1) – 14/12/2026

Revisore: Claude (sotto-sessione revisore). Ruolo: trovare errori, non confermare.
Da rivedere: `temi/V1-soglie-agenti.md`, `temi/V2-colli-fisici.md`, `temi/V3-obblighi-ue.md`, `calcoli/V1_*`,
`calcoli/V2_*`, `calcoli/V3_*`, `fonti/V1*`, `fonti/V2*`, `fonti/V3*`. Criteri: `istruzioni-giro-olix-da-zero.md`.
Confronto richiesto: `revisione-U1-U3-giro1.md` (fatti su GTO: fattore 1,21, Bergeijk, 7,9 aziende per hub,
concorrenti, strumenti pubblici).

## Metodo e limiti (onesto)

- **Controlli puntuali, non letture complete.** Ho letto con `grep` + `sed -n` le righe che reggono i numeri delle
  schede, più le righe vicine. Non ho riletto per intero le 100+ fonti. V1006 (15.482 righe) l'ho letto solo nelle
  sezioni sui numeri usati da V1.
- **Fonti nuove scaricate con `prendi.py`** (in `fonti/`): R6001 (QuoMare Energy Hub Optimizer, Solar Magazine),
  R6003 (RVO samenwerken energiehub), R6004 (Energy Hub Platform di EIGEN, Binnenlands Bestuur), R6005 (RVO "hoe ver
  zijn energiehubs"), R6006 (Holontool), R6007 (circolare AdE 10/E 2011: non pertinente), R6009 (Taxually), R6010
  (Yokoy/Perk: non utile). **Bloccate:** R6002 (RVO stappenplan tools, 404 come V2041/R5005), R6008 (pmi.it, 403),
  R6011/R6012 (Guida CONAI 2025 su federlegnoarredo, 404/000), R6013 (conai.org, 403).
- **Calcoli:** rilanciati tutti i `.py` con `python3 -I` e tutti gli `.awk`; uscite identiche ai `.out` salvati
  (sezione C). Miei ricalcoli in `calcoli/REV_V_verifica.py` (uscita `.out`) e secondo modo in
  `calcoli/REV_V_verifica.awk` (uscita `_awk.out`).
- Non ho modificato le schede, non ho fatto commit, non ho contattato nessuno.

---

## A. Controlli sulle fonti (76 controlli)

Legenda: OK = c'è, con quel senso; ≠ = la fonte dice altro; parz. = c'è, ma con una condizione che la scheda non
riporta; vend. = numero di un venditore.

### V2 (38 controlli)

| # | Affermazione V2 (riga) | Fonte e riga | Esito |
|---|---|---|---|
| 1 | 14.000 aziende in attesa, dic. 2025 (r.32) | V2007 r.113 | OK |
| 2 | 14.044 richieste, 9.131 MW; TenneT 212 per 38 GW (r.33) | V2008 r.57-65 | OK (dato metà 2025) |
| 3 | Piccolo allaccio 44 settimane (r.34) | V2008 r.38-47 (kleinverbruik) | OK |
| 4 | "Un contratto richiede spesso più di un anno" (r.91, usato per il GTO) | V2008 r.550-552 | parz.: riguarda i contratti di limitazione di capacità (CBC), non il GTO |
| 5 | Attese 5-10 anni (r.35, r.83) | V2038 r.78 | OK |
| 6 | UK 96 GW + 29 GW, +460% (r.37) | V2018 r.208 | OK |
| 7 | Porti fino a 15 anni (r.38) | V2031 r.43 | OK |
| 8 | Fresno 3,6 MW contro ~1 MW, potenziamento metà 2028 (r.41) | V2002 r.51-52 | OK |
| 9 | BKZ 108-154 €/kW; +117 €/kW (r.43) | V2013 r.36-39 | OK |
| 10 | Bayernwerk −70% BKZ (r.57) | V2013 r.29 | OK (riportato da dvlp) |
| 11 | Diritto volledig variabel ~−50% (r.52) | V2029 r.157-167 | parz.: per chi chiede capacità in area congestionata |
| 12 | Tijdsduurgebonden 85% delle ore (r.53) | V2029 r.173-180 | parz.: solo rete di trasmissione (TenneT) |
| 13 | GTO in vigore 1/1/2026, obbligo per i gestori dal 2027 (r.54) | V2029 r.208-223; V2009 r.55 | OK |
| 14 | UIOLI dal 3° trimestre 2026 (r.56) | V2030 r.34 | OK |
| 15 | Spectral: generatori usati 2 volte in 2 anni; "sovrastimano" (r.65) | V2011 r.42-44 | OK, vend. |
| 16 | Limite GTO 60-80% della somma (r.67, r.87, r.145) | V2010 r.143 | parz., vend.: "usually", sulla capacità **contrattata**, e "based on historical profiles": lo fissa il gestore |
| 17 | 480 iniziative, ~3.800 aziende, più di metà punta al GTO, 8 GTO firmati (r.84, r.207) | V2042 r.75-80 | OK |
| 18 | Processo manuale, strumenti frammentati, "scan → analisi → progetto → contratto → operazione" (r.90) | V2042 r.178-188, r.352-355 | OK, ma le stesse righe dicono che gli strumenti **esistono già** ("energiehub-scaninstrumenten en optimalisatiesoftware", r.178-181) |
| 19 | Il gestore "non sa se i patti sono rispettati e verificabili" (r.113, usato per l'idea 1) | V2042 r.188-191 | parz.: riguarda gli EMS in esercizio (idea 2), non il dossier |
| 20 | Scan 5.000 / 8.500 € (r.94) | V2039 r.75-78 (≤5 / ≥6 aziende) | OK; V2040 r.32 dice ≤4 / ≥5: le due fonti non coincidono |
| 21 | Studio 70%, fino a 42.000 € (r.94) | V2039 r.89 | OK; manca il caso "ampliamento": 40%, max 32.000 € (r.90) |
| 22 | Fondo 9,6 M€ (r.94) | V2039 r.34; V2040 r.22 | OK (domande 1/10/2026-1/5/2027, in ordine di arrivo) |
| 23 | 166 M€ e 500 hub nel 2030 (r.94) | V2040 r.38 | OK |
| 24 | Tariffe Liander 2026: kWcontract 2,29 / kWmax 3,57 €/kW/mese (MS 136-2000 kW) (r.143) | V2028 r.123-127 | OK |
| 25 | Tibo 6 M€, >30 siti, via Stantec (r.123) | V2021 r.22, r.29, r.35 | OK, vend. |
| 26 | Eddy Grid 7,5 M€, >500 MW (r.124) | V2020 r.13, r.25 | OK, vend.; ma r.23: ottimizza e vende sul mercato l'energia di parchi solari/eolici e batterie: **non è software GTO** |
| 27 | Gridcog 10 M$, >16.000 progetti, Shell (r.125) | V2036 r.97, r.110, r.113 | OK, vend. |
| 28 | ACC + Withthegrid a Pannenweg, 14 aziende (r.121-122) | V2010 r.138, r.151-155 | OK |
| 29 | Deleghe EAN, >60% degli EAN con dati (r.111) | V2038 r.694-701 | OK |
| 30 | Il gestore valida (r.78) | V2038 r.46, r.263 (stap 9-10) | OK |
| 31 | Primo GTO col kit Invest-NL il 9/7/2026 (r.207) | V2012 r.34 | OK (è Bergeijk) |
| 32 | PG&E 100 MW al 2031; ComEd 240 MW (r.243-244) | V2016 r.70, r.68 | OK |
| 33 | PepsiCo +1,5 MW 18 mesi prima, ~1 M$ (r.237) | V2003 r.195-196 | OK |
| 34 | Trasformatori: −30% potenza, −10% distribuzione nel 2025 (r.275) | V2004 r.157, r.170 | OK (previsione WoodMac) |
| 35 | "Un trasformatore da 1 MVA **usato al 25-50%** regge 4 caricatori" (r.279) | V2026 r.139-140 | ≠: 25-50% è l'utilizzo **dei caricatori**, non del trasformatore |
| 36 | "I passanti spesso reggono solo il 120%" (r.282) | V2027 r.82-84 | ≠: non trovato; la fonte dà 150% (IEC) e cita i passanti senza numero |
| 37 | Monitoraggio 10-20 mila NZ$ (r.283) | V2027 r.136 | OK |
| 38 | Dover 8 MW contro 160 MW potenziali (r.309) | V2032 r.29 | OK |

**Fatti contrari che V2 non cita** (tutti in fonti del repo o scaricate ora):
- Il Groeps-GTV lo fissa il gestore **sommando i profili storici**; il minor costo per il gruppo "è la conseguenza del
  modo in cui si fissa il Groeps-GTV" (R5001 r.5644-5653). Il fattore 1,21 è stato tolto (R5001 r.2018-2021), ma
  l'ACM si riserva di correggere "disproportionele tariefvoordelen" e chiede una valutazione entro 2 anni
  (R5001 r.2022-2031).
- Le componenti kW del gruppo si fatturano sul profilo netto del gruppo ogni 15 minuti (R5001 r.495-502): la
  deduzione di V2 r.320 è giusta.
- I kW tagliati **tornano al gestore** ("teruggegeven aan netbeheerder", R5011 r.301-302); per le aziende il minor
  costo è un "financieel beperkt voordeel" (R5011 r.310); a Bergeijk il picco di gruppo è "nauwelijks lager" della
  somma e il 30-35% chiesto da Enexis è "onmogelijk" (R5011 r.303, r.311).
- Hub reali: Bergeijk 14 allacci in 2 hub, 2,8 MW (R5011 r.300, r.311) → ~200 kW per allaccio; Hapert 5 → 12
  aziende (R5011 r.299); Lage Weide 5 aziende (R5007); Pannenweg 14 (V2010 r.138); media nazionale
  3.800/480 = 7,9 aziende per iniziativa (V2042 r.76-77). Tutti sullo stesso anello/campo (R5011 r.316;
  V2039 r.171).
- Strumenti già esistenti per la stessa fase (scan/dimensionamento): QuoMare **Energy Hub Optimizer**, fatto su
  incarico di RVO e TKI, testato su 12 aziende del porto di Amsterdam (R6001 r.27); EIGEN
  **Energy Hub Platform**, "beschikbaar gesteld aan alle marktpartijen" (R6004 r.99); Holontool, gratuita ma solo
  "inspiratiefase" (R6005 r.48-50; R6006); i **moduli Excel RVO** per il profilo collettivo e i pacchetti di misure
  (V2039 r.177-180, r.193-197, r.208-209); Kenter Groendus segue ~200 iniziative (R5007); Alius ha guidato
  Bergeijk (R5013); Withthegrid ha raccolto 3,5 M€ (R5008).
- Il sussidio **non** copia i costi per conoscere i consumi della propria azienda né la "procesbegeleiding"
  (V2039 r.66-70).

### V1 (20 controlli)

| # | Affermazione V1 (riga) | Fonte e riga | Esito |
|---|---|---|---|
| 39 | 670.157 domande nel 2016, EU-26 senza DE e UK (r.73) | V1006 r.4036-4042 | OK |
| 40 | Valore medio 4.900 € (r.74) | V1006 r.3940-3941, r.4083 | parz.: media di 19-20 amministrazioni; la media EU-24 è **5.900 €** (r.3941-3942) |
| 41 | "3,3 miliardi l'anno", "soldi ufficiali" (r.74, r.170) | V1006: nessun totale "presentato"; **valore approvato EU-26 2016 = 4,2 mld** (r.6509-6516, r.6824); la sintesi dice "695,000 claims amounting to EUR 109.4 million" (r.757-758) | ≠: 3,3 non è un dato ufficiale, è un prodotto fatto da V1 e sta **sotto** il solo approvato; la fonte si contraddice da sola (109,4 M) |
| 42 | In 15 Paesi su 19 più di metà delle domande sotto 1.000 € (r.76) | V1006 r.4270-4272 | OK |
| 43 | Slovenia 57% del numero, 9% del valore (r.77, r.127) | V1006 r.4321-4324 | parz.: r.4333-4336 dice che la Slovenia è il caso **meno** concentrato; in quasi 74% dei Paesi le domande >30.000 € fanno >50% del valore (r.4331-4333; r.3945-3946: 80%) |
| 44 | 2-5 ore per domanda (r.56) | V1006 r.770 | OK |
| 45 | ~70% riceve "spesso o quasi sempre" richieste di informazioni (r.57) | V1006 r.828-829 | parz.: stessa pagina r.818-821: il fisco ha interrogato il **9%** delle domande e la domanda interrogata media vale 23.400 € (fonti in contraddizione, non dichiarata) |
| 46 | Agenzie dal 5-10% al 20-25% (r.78) | V1006 r.5122-5126 | OK (campioni: 6 imprese in Grecia, 21 in Polonia) |
| 47 | 3 agenzie, 30.000 domande, 71,7 M€; rifiuti 3,1% contro 6% (r.107-108) | V1006 r.7447-7449, r.7514, r.7695 | OK |
| 48 | 71% fa in casa con software; 29% di 304 usa un'agenzia (r.115-116) | V1006 r.6205, r.5102-5103 | OK |
| 49 | "Il 30% di chi non ha mai fatto domanda dice che gli importi erano troppo piccoli" (r.117) | V1006 r.5343-5350 | ≠: "too small **to be eligible**" (sotto il minimo di legge); la fonte conclude "simply not eligible". Il costo come motivo: **8%** (r.5356-5357, r.778-779), su 26 rispondenti (r.5335-5336) |
| 50 | VAT IT: minimo 200 GBP a invio, soglia a sua discrezione, si tiene gli interessi (r.23-24, r.103-104) | V1022 r.30, r.56-59, r.94-98 | OK |
| 51 | VAT IT 50% standard, 40% scontato (r.24, r.78) | V1014 r.155-162 | parz.: pagina della convenzione con un'associazione di **Singapore** (AutomationSG); lo studio UE dà 5-25% (riga 46 qui sopra) |
| 52 | AppZen, agenti IVA, 80%+, da gennaio 2027 (r.105) | V1013 r.5, r.12, r.18 | OK, vend. ("helping enterprises") |
| 53 | Minimo 50 € annuale, 400 € trimestrale (r.25) | V1002 r.563-564 | OK |
| 54 | Stripe: 15.000 $ "probabilmente non conviene" in casa (r.60) | V1015 r.423 | OK, vend. |
| 55 | Chargeflow 20.000+ commercianti, 35 M$ (r.33) | V1019 r.149, r.246; V1020 r.5 | OK, vend. |
| 56 | EU261: 4.362 dovuti, 2.410 pagati nel 2025 → 1,95 mld (r.29, r.192) | V1005 r.323-334, r.428 | parz.: è una **previsione** costruita col tasso di richiesta 2018 (38%); la stessa fonte stima oggi il 45-50% (r.72, r.222) |
| 57 | ARERA 2025: 30.235 domande; 34% cliente, 24% associazioni, 42% delegati (r.235, r.254) | V1016 r.347-348 | OK |
| 58 | Italia: "soggetti delegati in possesso di adeguata capacità…" (r.151-154) | V1012 r.96-100 (fonte secondaria 2018) | non verificato sul testo: non ho trovato il provvedimento 1/4/2010 prot. 53471 (ricerca fatta; R6007 non pertinente) |

### V3 (18 controlli)

| # | Affermazione V3 (riga) | Fonte e riga | Esito |
|---|---|---|---|
| 59 | EUDR si applica dal 30/12/2026 (r.28) | V3001 r.876; V3002; V3005 | OK |
| 60 | Micro e piccole costituite entro 31/12/2024: 30/6/2027, tranne prodotti EUTR (r.28) | V3001 r.877 | OK in tabella; **sbagliato in r.69** (vedi V3-1) |
| 61 | EUTR abrogato dal 30/12/2026; legno prodotto prima del 29/6/2023 resta EUTR fino al 31/12/2029 | V3001 r.865-867 | non citato dalla scheda (utile per l'idea A) |
| 62 | Prodotti aggiunti a luglio 2026: dal 30/12/2027 (r.28) | V3005 r.94 | OK |
| 63 | A valle: solo raccogliere e conservare (r.28, r.82) | V3001 r.549-550 | OK |
| 64 | Paesi a basso rischio (r.43, r.69) | V3009 r.121-131 (Cina basso rischio); V3016 r.177 (Brasile e Argentina "rischio standard") | parz.: vedi V3-2 |
| 65 | Trasparenza: in vigore 7/6/2026; ≥150 dip. entro 7/6/2027 (≥250 ogni anno, 150-249 ogni 3 anni); 100-149 entro 7/6/2031 (r.29) | V3006 r.284-293, r.421-424 | OK; la legge dice "i dati sono **raccolti** entro" (r.286-287) |
| 66 | Decreto ministeriale su dati INPS entro 90 giorni (r.29) | V3006 r.235, r.242 | OK |
| 67 | ViDA 1/7/2030; allineamento interno entro 1/1/2035 (r.30) | V3003 r.1814-1824 | OK |
| 68 | Omnibus CSRD: GUUE 26/2/2026, in vigore 18/3/2026, recepimento 12 mesi; >1.000 dip., >450 M€ (r.31) | V3027 r.74-75, r.82-83 | OK |
| 69 | AI Omnibus: GUUE 24/7/2026; allegato III al 2/12/2027, allegato I al 2/8/2028 (r.34) | V3028 r.85, r.95, r.167-169 | OK |
| 70 | PPWR dal 12/8/2026 (r.32) | V3020 r.109 | OK |
| 71 | LiveEO 3.990 €/anno, 5 fornitori, 50 DDS, +15 €/mese per fornitore (r.60) | V3012 r.146, r.151-152 (1.197 + 2.793 €) | OK, vend. |
| 72 | osapiens 100 M$, >1,1 mld$, 147 M$ prima, ~500 dipendenti (r.53, r.59) | V3014 r.77, r.92, r.94 | OK, vend. |
| 73 | CONAI: forfait per tara 110 €/t; plastica B1.2 228 €/t (r.133) | V3035 r.27, r.56-65 | parz.: 110 €/t è la procedura **semplificata per le importazioni** di imballaggi pieni, non il contributo per materiale (vedi V3-3) |
| 74 | ~650.000 imprese CONAI (r.32, r.118) | V3039 r.37 | OK ("circa 650mila") |
| 75 | Procedure export facoltative (6.5, 6.6, 6.10), contributo "da indicare in fattura", controlli a campione (r.116-121, r.139) | V3041 r.197-206, r.276, r.289 | OK |
| 76 | Rimborso semplificate "era fino a 7.500 €/anno" (r.122); passaporto batterie 18/2/2027 (r.33) | V3042 r.191; V3040 r.172-173 | parz.: 7.500 € è il tetto del contributo dichiarato **per poter accedere**; la data batterie è in un riquadro di notizie sul registro DPP, non in un testo legale |

---

## B. V2 davanti ai fatti della revisione U1

| Fatto della revisione U1 | Effetto su V2 |
|---|---|
| Fattore 1,21 tolto dall'ACM (R5001 r.2018-2021) | V2 non lo usa: nessun errore diretto. Ma lo stesso codice dice che il risparmio di tariffa del gruppo nasce **dal modo in cui il gestore fissa il Groeps-GTV** (R5001 r.5646-5653) e che l'ACM può correggerlo se diventa "sproporzionato" (r.2025-2031). Il calcolo C di V2 conta quindi un valore che arriva **firmando il GTO**, non dal nostro dossier. |
| Bergeijk: picco di gruppo "nauwelijks lager" (R5011 r.303) | Contraddice il 60-80% di V2 (r.67, r.87) come regola generale. Il 60-80% è una frase di un venditore (Withthegrid, "usually"); dove la diversità è bassa il gruppo rifiuta il taglio (R5011 r.311). |
| Hub medio 7,9 aziende (V2042 r.76-77) | L'hub di esempio di V2 (10 × 500 kW = 5 MW) è ~3 volte l'hub medio in kW (7,9 × 200 kW ≈ 1,6 MW). Vedi C. |
| Concorrenti Tibo, Withthegrid, Kenter Groendus, QuoMare, Alius | V2 cita Tibo e Withthegrid (senza i 3,5 M€), ma **non** Kenter Groendus, QuoMare (che fa proprio il dimensionamento per RVO, R6001), Alius, EIGEN EHP (R6004). Cita invece Eddy Grid, che non fa GTO. |
| Strumenti gratuiti RVO | V2 li vede come "rischio" futuro (r.133). Oggi esistono già i moduli Excel RVO obbligatori per il sussidio (V2039 r.177-180, r.193-197) e strumenti finanziati da RVO/TKI (R6001) o pubblici (R6004-R6006). |

**"Stile OLIX" o consulenza automatizzata?** Consulenza automatizzata. Prove:
1. L'architettura nuova (il GTO) l'ha creata l'ACM ed è disponibile a tutti (V2029 r.208-223); il limite di gruppo lo
   calcola il gestore dai profili storici (R5001 r.5646-5653; V2010 r.143). Il nostro software prepara i dati e il
   dossier: è il lavoro dello "studio" che oggi fa un consulente tecnico (V2038, stap 1-10).
2. V2 stessa: "Non c'è una barriera tecnica forte" (r.92), "la matematica è semplice" (r.159), "il fossato sarebbe
   l'accettazione da parte dei gestori, non il codice" (r.165).
3. Il pagamento descritto è uno studio **una tantum** sovvenzionato (r.96, r.191), non una percentuale ricorrente di un
   risparmio che il software crea.
4. Non toglie una dipendenza scarsa: i kW tagliati vanno al gestore (R5011 r.302); la crescita delle aziende viene
   dalla condivisione dentro il gruppo (V2010 r.144), che il GTO dà anche senza di noi.

Questo **non** fa cadere l'idea: la domanda c'è (480 iniziative, 8 GTO firmati, decine in arrivo, sussidio pubblico),
e un concorrente prova la domanda. Fa cadere solo il "candidato forte".

---

## C. Calcoli rilanciati

| Calcolo | python3 -I | awk | Note |
|---|---|---|---|
| V1_soglie | identico al .out | identico | A1bis usa la quota degli agenti (2,3% EU-28, V1006 r.4889) dallo **stesso rapporto**: controllo utile, ma non scopre l'errore di metodo (V1-1). |
| V2_capacita_evitata | identico | identico | Il secondo modo **non è indipendente**: stesse formule e stessi dati, scritti con cicli e sottrazioni (come U1-5). |
| V3_valore_per_cliente | identico | identico (con `V3_valore_per_cliente_casi.txt`) | Secondo modo non indipendente: stessa formula, dati in un file. |
| **REV_V_verifica** (mio) | `REV_V_verifica.out` | `REV_V_verifica_awk.out`, stessi numeri | Per V2: hub costruito azienda per azienda e budget/0,7; per V1: ricerca del pareggio euro per euro. Unica differenza: 54 contro 55 € (arrotondamento di 54,5). |

**Cosa ho contato e risultati (`calcoli/REV_V_verifica.out`):**
- **V2, hub realistico** (7,9 aziende × 200 kW = 1.583 kW; taglio 20-40%): 317-633 kW ceduti, cioè
  **8,7-17,4 k€/anno** se si conta solo il kWcontract (2,29 €/kW/mese) e 22,3-44,5 k€/anno col metodo di V2
  (kWcontract + kWmax). Il calcolo C di V2 (70,3-140,6 k€) è da **1,6 a 16 volte** più alto. Bergeijk reale
  (2.800 kW, Enexis chiede 30-34%): 23-26 k€/anno solo kWcontract, e il gruppo lo considera "onmogelijk".
  Tutto questo arriva firmando il GTO, non dal dossier.
- **V2, mercato studi**: con 9,6 M€ di sussidio si finanziano 190-320 hub; la spesa totale per studi nel giro
  2026-27 è **~13,0 M€** in entrambi i casi (secondo modo: 9,6/0,7 = 13,7 M€), non 19,5-32,9 M€. Se il software
  vale il 10-30% di uno studio (ipotesi mia, non verificata): **1,3-3,9 M€ una tantum**.
- **V1, valore delle domande**: 670.157 × 4.900 = 3,28 mld (metodo V1); con la media EU-24 5.900 € = 3,95 mld; il
  rapporto dà **4,2 mld già approvati** (EU-26, 2016). Il metodo V1 è almeno il 22% sotto.
- **V1, coda sotto 1.000 €**, stimata dal numero di domande (50-67% delle domande × 300-500 € medi, ipotesi):
  **101-225 M€ = 3-7% del valore**, non ~10%. Al 20%: 20-45 M€/anno di commissioni in tutta l'UE, se le prendessimo
  **tutte**, e sono domande che oggi vengono **già presentate**.
- **V1, pareggio**: se l'agente paga anche le risposte alle richieste di informazioni (10-40 € l'una, ipotesi), il
  pareggio al 20% va da **54-68 €** (quota richieste 9%, dato del fisco) a **85-190 €** (quota 70%, dato delle
  imprese), non 50 €.

---

## D. Rilievi

### V2

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| V2-1 | **critico** | V2 r.98-100, r.145, r.151; calcoli/V2_capacita_evitata.py r.27-32 | Il valore ricorrente (calcolo C, 70-141 k€/anno) e il modello "percentuale del risparmio in bolletta" attribuiscono al nostro dossier un risparmio che nasce **firmando il GTO**: il Groeps-GTV lo fissa il gestore dai profili storici (R5001 r.5646-5653; V2010 r.143). I kW tagliati tornano al gestore (R5011 r.302) e le aziende lo vedono come "financieel beperkt voordeel" (R5011 r.310). L'ACM può rivedere il vantaggio entro 2 anni (R5001 r.2025-2031). Il valore attribuibile a un dossier è il costo del consulente risparmiato, una tantum. | Togliere C come valore "nostro"; contare solo ore di studio risparmiate; dire che il modello a percentuale qui non si applica. |
| V2-2 | **alto** | V2 r.181-192 | "Candidato forte" non regge con l'analisi della scheda stessa (caratteristiche 3, 4, 5 "in parte"; difendibilità debole; mercato piccolo e una tantum; rischio strumento pubblico) e con il precedente U1 (stessa idea GTO abbassata a "debole con condizioni" per gli stessi motivi). | "Debole, regge con condizioni" (vedi E). |
| V2-3 | **alto** | V2 r.145, r.154, r.322 | Hub di esempio irrealistico: 10 × 500 kW. Le fonti danno 7,9 aziende per iniziativa (V2042 r.76-77), ~200 kW per allaccio a Bergeijk (R5011 r.300, r.311), 5 aziende a Lage Weide (R5007), 5→12 a Hapert (R5011 r.299). Tutti devono stare sullo stesso anello (R5011 r.316; V2039 r.171). "Dimensioni vere non trovate" (r.322) è falso: erano nelle fonti del repo. | Caso centrale 7,9 × 200 kW (8,7-44,5 k€/anno, REV_V_verifica); 10 × 500 solo come caso alto. |
| V2-4 | **alto** | V2 r.114, r.116-126, r.133 | "Nessun EMS esistente produce il dossier" [deduzione] è contraddetto dalla fonte citata: esistono già "energiehub-scaninstrumenten en optimalisatiesoftware" (V2042 r.178-181). Mancano: QuoMare Energy Hub Optimizer fatto per RVO/TKI (R6001), EIGEN Energy Hub Platform aperto a tutti (R6004), Kenter Groendus (~200 iniziative, R5007), Withthegrid 3,5 M€ (R5008), Alius (R5013), moduli Excel RVO obbligatori (V2039 r.177-180, r.193-197). Sono prove di domanda, non motivi di scarto. | Aggiornare (1) e la regola severa; togliere la frase su "nessun EMS". |
| V2-5 | **alto** | V2 r.94-96, r.126, r.147; calcoli V2 r.40-47 | Mercato degli studi letto male. (a) 19,5-32,9 M€ moltiplica tutte le 480 iniziative, ma il giro di sussidio finanzia 190-320 hub per ~13 M€ di spesa totale (lo dice il controllo di V2 stessa, non usato nella conclusione). (b) Gli studi di ampliamento hanno 40% e max 32.000 € (V2039 r.90), ignorati. (c) Le iniziative già firmate o in pipeline (V2042 r.79-80) non comprano uno scan. (d) "Costo 40.714-68.500 € per hub" è dedotto dai limiti del sussidio, non è un prezzo osservato. (e) I costi per conoscere i consumi della propria azienda non sono sovvenzionati (V2039 r.66-69): non verificato se un software di raccolta dati ci ricade. | Riportare ~13 M€ per giro e 1,3-3,9 M€ di quota software (ipotesi); segnare (e) come rischio. |
| V2-6 | medio | V2 r.113 | La frase "non sa se i patti sono rispettati e verificabili" (V2042 r.188-191) parla degli EMS in esercizio (idea 2), non del dossier (idea 1). | Spostarla nell'idea 2. |
| V2-7 | medio | V2 r.67, r.87, r.172 | Il 60-80% è di un venditore, "usually", sulla capacità contrattata; a Bergeijk la diversità è quasi nulla (R5011 r.303). La "prova tecnica" (r.172) cerca di riprodurre il 60-80%: è circolare e non misura il valore del software. | Segnare "vend."; nella prova misurare le ore di studio risparmiate e l'accettazione del gestore. |
| V2-8 | medio | calcoli/V2_capacita_evitata.awk | Secondo modo non indipendente (stesse formule). | Secondo modo con dati diversi (es. REV_V_verifica: Bergeijk, budget/0,7). |
| V2-9 | medio | V2 r.143, r.145 | Ogni kW di contratto ceduto è valutato 70,32 €/kW/anno (kWcontract + kWmax). Il kWmax scende solo se scende il picco reale, che a Bergeijk è "nauwelijks lager" (R5011 r.303). Senza kWmax: 27,48 €/kW/anno. | Dare i due valori. |
| V2-10 | basso | V2 r.91 | ">1 anno" (V2008 r.550) riguarda i contratti CBC, non il GTO. | Correggere il riferimento. |
| V2-11 | basso | V2 r.53 | Tijdsduurgebonden 85% vale solo sulla trasmissione (V2029 r.173-180). | Aggiungere "solo TenneT". |
| V2-12 | basso | V2 r.279, r.282 | "Usato al 25-50%" è l'utilizzo dei caricatori (V2026 r.139-140); "passanti 120%" non è in V2027 (r.82: 150%; r.84: passanti senza numero). | Correggere; togliere il 120%. |
| V2-13 | basso | V2 r.94-95, r.124, r.216 | Fasce scan in conflitto (V2039 r.77-78 contro V2040 r.32). Eddy Grid non fa GTO (V2020 r.23). | Segnare il conflitto; togliere Eddy Grid dai concorrenti diretti. |
| V2-14 | basso | V2 r.7, r.21 | 37 "lette per intero" dopo filtri `awk 'length>N'`/`grep -v`: come U3-2, non è lettura completa. | Spostarle in "lette in parte". |

### V1

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| V1-1 | **alto** | V1 r.73-75, r.126, r.170; calcoli/V1_soglie.py r.14-17 | "3,3 miliardi l'anno", "soldi ufficiali": non è un dato della fonte. È un prodotto tra il numero EU-26 e la media di 19-20 Paesi, per il **2016** (dati di 10 anni fa, senza Germania). Il rapporto dà direttamente 4,2 mld **approvati** nel 2016 (V1006 r.6509-6516, r.6824) e nella sintesi scrive "109.4 million" (r.757-758): la fonte si contraddice e V1 non lo dice. | "Circa 4 mld € approvati nel 2016 (EU-26 senza DE); fonte con un errore in sintesi". Togliere "ufficiali" e "l'anno" senza anno. |
| V1-2 | **alto** | V1 r.117-118 | Il 30% "troppo piccoli" significa "troppo piccoli **per avere diritto**" (sotto il minimo di legge): la fonte conclude "simply not eligible" (V1006 r.5345-5350). Il costo come ostacolo è l'**8%** (r.5356-5357), su 26 rispondenti (≈2 imprese). La tesi centrale ("pratiche piccole che nessuno fa per il costo fisso") non ha una prova diretta in questa fonte. | Riscrivere con 8% e la frase della fonte; segnarla come prova debole. |
| V1-3 | **alto** | V1 r.76-77, r.127 | La "coda vale circa il 10%" viene dalla Slovenia, che la fonte indica come il caso **meno** concentrato (V1006 r.4333-4336); nella maggior parte dei Paesi le domande >30.000 € fanno oltre metà del valore (r.4331-4333). Stima dal numero: 3-7% (101-225 M€; fee 20% = 20-45 M€/anno UE, tetto teorico). E queste domande piccole **sono già presentate** (sono la maggioranza del numero): non sono "lasciate sul tavolo". | Usare 3-7% con il calcolo REV; dire che la coda misurata è già servita, quella non presentata resta non verificata. |
| V1-4 | medio | V1 r.23-24, r.78-86 | Il 50% di VAT IT viene da una convenzione con un'associazione di Singapore (V1014 r.155-162). Lo studio UE dà 5-25% (V1006 r.5122-5126). La "nuova economia" (A3/A6) è calcolata contro il caso peggiore; con un'agenzia al 20-25% il nostro 20% non dà vantaggio, salvo dove c'è un minimo fisso. | Aggiungere il caso agenzia 20% senza minimo. |
| V1-5 | medio | V1 r.84-86; calcoli V1 r.33-37 | Il pareggio a 50 € ignora il costo delle risposte alle richieste di informazioni; inoltre il 70% (imprese) contraddice il 9% (fisco) della stessa pagina (V1006 r.818-829) e V1 non lo dice. Pareggio 54-190 € (REV). **A favore di V1**: la domanda interrogata media vale 23.400 € (r.820-821), quindi le piccole sono interrogate poco. Manca il costo di acquisizione del cliente. | Dare l'intervallo e le due fonti; aggiungere il costo cliente. |
| V1-6 | medio | V1 r.148-154 | "Soggetti delegati con adeguata capacità…": ancora solo fonte secondaria 2018; ho cercato il provvedimento 1/4/2010 senza trovarlo. Se il requisito c'è, è una barriera d'ingresso per un fondatore solo. Via d'uscita da verificare: la PMI invia da sé (Fisconline/Entratel) e noi prepariamo. | Lasciare "non verificato"; aggiungere la via "invia il cliente". |
| V1-7 | medio | V1 r.99-110 | Concorrenti incompleti: Taxually (dichiara 20.000+ aziende, guida ai rimborsi UE, R6009 r.6, r.49-72; servizio di rimborso non verificato), VAT IT "eezi" in cloud (titolo nei risultati di ricerca, non letto). Prova di domanda, non scarto. | Aggiungere, segnati come venditori. |
| V1-8 | basso | calcoli/V1_soglie.awk r.6 | A1bis mescola la quota degli agenti sul totale EU-28 (2,3%, V1006 r.4889) con il numero EU-26 (4,5%, r.7449): basi diverse. | Dirlo. |
| V1-9 | basso | V1 r.29, r.192 | EU261 "stima della Commissione 2025": è una previsione del contraente con tasso di richiesta 38% (2018), mentre la stessa fonte stima oggi 45-50% (V1005 r.72, r.222, r.323-334). Non cambia il verdetto (scartata). | Dirlo. |
| V1-10 | basso | V1 r.105, r.175 | AppZen: comunicato del venditore, "for enterprises" (V1013 r.5). | Segnare "vend.". |

### V3

| ID | Sev. | File:riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| V3-1 | medio | V3 r.69 | "Il 30/6/2027 per le piccole": per **legno e mobili** (prodotti EUTR), che sono il bersaglio dell'idea A (r.45), il rinvio non vale (V3001 r.877; V3005 r.111: "micro and small operators already covered by the EU Timber Regulation" dal 30/12/2026). La scadenza per loro è il 30/12/2026, cioè 16 giorni dopo la scheda. La tabella r.28 è giusta, la frase del difensore no. | Correggere r.69; aggiungere V3001 r.865-867 (legno prodotto prima del 29/6/2023). |
| V3-2 | medio | V3 r.28, r.43, r.69 | L'idea A è "per PMI che importano da paesi a basso rischio", ma gli import citati (caffè, soia dal Brasile; palma dall'Indonesia) vengono da Paesi a **rischio standard** (V3016 r.177). Il segmento basso rischio è soprattutto legno dalla Cina e dall'UE (V3009 r.121-131). Il mercato è più stretto di come appare. | Dirlo e restringere il "chi". |
| V3-3 | medio | V3 r.133-135; calcoli/V3_valore_per_cliente.py r.39 | 110 €/t è la procedura **forfettaria per tara sulle importazioni** di imballaggi pieni (V3035 r.56-65), non il contributo per materiale di chi compra imballaggi in Italia. Solo il 228 €/t (plastica B1.2) è un contributo per materiale (V3035 r.27). Inoltre il recupero si ottiene già chiedendolo (procedure facoltative, V3041 r.197): una fee sul **totale** recuperato vale solo per chi oggi non lo chiede, dato che manca (lo dice la scheda, r.131). | Usare i contributi per materiale (da verificare); fee solo sul recupero in più. |
| V3-4 | medio | calcoli/V3_valore_per_cliente.awk | Secondo modo non indipendente (stessa formula, input in file). | Secondo modo con altri dati (es. contributo per fattura). |
| V3-5 | basso | V3 r.122 | "Rimborso fino a 7.500 €/anno": la fonte dice che possono chiedere il rimborso le aziende che hanno dichiarato con procedure semplificate **fino a 7.500 €/anno** (V3042 r.191): è un tetto di accesso. | Correggere. |
| V3-6 | basso | V3 r.33 | Passaporto batterie 18/2/2027: la fonte è un riquadro di notizie sul registro DPP (V3040 r.172-173), non il regolamento. | "Data da verificare sul Reg. 2023/1542". |
| V3-7 | basso | V3 r.29 | "Primo report entro il 7/6/2027": la legge dice "i dati sono raccolti entro il 7 giugno 2027" (V3006 r.286-287). | Usare le parole della legge. |
| V3-8 | basso | V3 r.143 | "5 bilanci pubblici" non contengono tonnellate di imballaggi né contributo CONAI [deduzione]: la prova 2 non misura quello che serve. | Usare dati di settore o casi pilota. |
| V3-9 | basso | V3 r.142 | La Guida CONAI 2025 suggerita su federlegnoarredo: ho provato, 404/000 (R6011, R6012); conai.org 403 (R6013). Resta bloccata. | Segnalare. |

**Date V3 sul testo legale:** tutte confermate (controlli 59-70), salvo la frase di r.69 (V3-1) e la formulazione di
r.29 (V3-7). I due "deboli" (A EUDR, D CONAI) restano deboli: nessuna prova che cadano, ma valore per cliente basso
(A) e dato chiave mancante (D).

---

## E. Verdetto per idea

| Idea | Verdetto scheda | Verdetto revisore | Motivo |
|---|---|---|---|
| V1-1 IVA estera UE domande piccole | debole, "il più vicino" | **debole** (più basso) | Domanda e pagamento esistono (agenzie, AppZen, VAT IT). Ma: 3,3 mld non è un dato ufficiale (V1-1); la prova del "costo fisso" è l'8% di 26 risposte (V1-2); la coda misurata vale 3-7% ed è già presentata (V1-3). Condizione per salire: misurare su fatture vere quanta IVA estera una PMI **non** chiede oggi. |
| V1-2 EU261 aziende | scartato | scartato | Confermato (mercato pieno, riforma 2027). |
| V1-3 utenze Italia | scartato | scartato | Confermato (V1016 r.347-348). |
| V1-4 corrieri | debole | debole | Confermato. |
| V2-1 dossier GTO/flessibili | **candidato forte** | **debole, regge con condizioni** | Domanda provata (V2042, V2039), ma è consulenza automatizzata pagata una tantum (~13 M€ di studi per giro, quota software ignota); il risparmio ricorrente arriva firmando il GTO (V2-1); hub di esempio gonfiato (V2-3); concorrenti e strumenti pubblici già presenti (V2-4). Condizione: 3-5 hub-regisseur/consulenti che dichiarano un prezzo per il dossier automatico, e un gestore che lo accetta. Non è scartata: nessuna prova che cada. |
| V2-2 operatività GTO | debole | debole | Confermato. |
| V2-3 depositi USA | debole | debole | Confermato. |
| V2-4 trasformatore | debole | debole | Confermato; correggere 25-50% e 120% (V2-12). |
| V3-A EUDR da documenti | debole | debole | Date OK; correggere scadenza legno (V3-1) e segmento basso rischio (V3-2). |
| V3-B EUDR a valle | scartato | scartato | Regola severa con prova (V3001 r.549-550). |
| V3-C trasparenza | scartato | scartato | Valore per cliente piccolo (V3023), calcolo dai dati paghe. |
| V3-D CONAI export | debole | debole | Manca il dato che decide; correggere 110 €/t (V3-3). |

## Verdetto finale: **NON PULITO**

Motivi: un rilievo critico (V2-1: il valore ricorrente di V2 viene dal GTO firmato, non dal software) e sette alti
(V2-2, V2-3, V2-4, V2-5, V1-1, V1-2, V1-3). Il "candidato forte" di V2 non regge sulle fonti; le date di V3 reggono;
V1 resta debole ma con numeri da correggere.

**Cosa non ho verificato:** provvedimento AdE 1/4/2010 sui soggetti delegati; Guida CONAI 2025 e dati CONAI sui
rimborsi export (siti bloccati); prezzi dei concorrenti GTO e quota software in uno studio EHUB; se un software di
raccolta dati è spesa sovvenzionabile EHUB; servizi di rimborso di Taxually e VAT IT "eezi" (pagine non lette per
intero); R5001 e V1006 letti solo nelle righe usate, non per intero.
