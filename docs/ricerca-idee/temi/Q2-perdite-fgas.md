# Q2 - Perdite di refrigerante nei supermercati italiani (giro 12)

Ricercatore Q2, 13/12/2026. Scheda di partenza: `temi/N3-scadenze-2027.md` (parte F-gas).

## Pagine

- **Lette per intero, nuove (31):** Q2006, Q2007, Q2008, Q2009, Q2012, Q2013, Q2014, Q2015, Q2016, Q2017, Q2018, Q2019, Q2020, Q2022, Q2024, Q2028, Q2029, Q2030, Q2031, Q2032, Q2033, Q2039, Q2041, Q2042, Q2045, Q2046, Q2047, Q2049, Q2050, Q2055, Q2056.
- **Rilette per intero, dal giro N3 (20):** N3015, N3016, N3018, N3019, N3020, N3023, N3024, N3034, N3035, N3036, N3037, N3038, N3039, N3051, N3053, N3057, N3068, N3071, N3072, N3075.
- **Totale lette per intero: 51.**
- **Lette in parte:** Q2001 (Reg. 2024/573 IT: letti per intero gli art. 3-8 e 13-17 e gli allegati IV, VII e VIII, non il resto); Q2003 (parti sui gas); Q2004 (cercati solo i prezzi, che non ci sono); Q2025 (Danfoss, sensori); Q2035 (guida AREA: obblighi di controllo e Allegato IV); Q2036, Q2048 e Q2054 (pagine Carel che sono quasi solo menu); Q2052 (parla di condizionamento, non di frigo); Q2053 (guida MASE/UE del 2009, solo la sezione 5.4); N3062; N3070.
- **Scaricate e non lette:** Q2002 (testo EN, si è usato quello IT), Q2034.
- **Fuori tema:** Q2058 (tesi sulle perdite d'acqua), Q2038, Q2021.
- **Bloccate o vuote (12):** Q2005 (403), Q2010 (vuota), Q2011 (pagina di verifica), Q2023 (404), Q2026 (000), Q2027 (000), Q2037 (vuota), Q2040 (202 vuota), Q2043 (404), Q2044 (000), Q2051 (403), Q2057 (403).
- **Ricerche usate:** 23 su 40.

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (testo di legge o fonte pubblica):
- il taglio delle quote HFC del 2027;
- le frequenze dei controlli e l'obbligo del sistema di rilevamento sopra 500 t;
- il divieto delle centrali HFC nuove dal 2022;
- il divieto del gas R404A vergine dal 2025;
- il numero di supermercati e ipermercati ISTAT;
- i prezzi online di un rivenditore italiano;
- i protocolli dei supervisori Carel, Dixell ed Eliwell;
- Matelex venduto in Italia da Climalife;
- negli USA l'EPA accetta per iscritto il rilevamento "indiretto" fatto da software;
- la guida UE/MASE del 2009 ammette i sistemi "che rilevano le perdite tramite un'analisi elettronica del livello dei liquidi o altri dati".

**NON verificato** (cercato, non trovato):
- la carica media di una centrale italiana;
- la quota di supermercati italiani già a CO2;
- il costo di un controllo periodico in Italia;
- se in Italia un software senza sensori nuovi sia accettato come "sistema di rilevamento" dal Reg. 2024/573. Il testo del 2024 dice "dispositivo ... tarato", nessuna fonte italiana del 2024-26 lo conferma o lo esclude;
- il prezzo di Matelex PolarBox e di Carel RED;
- quanto costa a una catena grande il gas comprato all'ingrosso (i prezzi trovati sono al dettaglio, per bombole da 5-10 kg, e non dicono se l'IVA è compresa);
- l'effetto della carica bassa sull'energia: N3070 scrive "very little practical information".

## Cosa vendiamo e a chi

Un software che legge i dati dei supervisori già installati nelle centrali frigorifere a HFC (Carel boss, Danfoss AK-SM, Eliwell TelevisGo, Dixell XWEB) e segnala le perdite prima. Lo vendiamo alle catene di supermercati italiane con centrali HFC ancora in funzione, o ai loro manutentori. Ogni numero che non riguarda questo (impianti a CO2, banchi plug-in a propano, condizionatori, magazzini senza conteggio) è escluso.

## Fatti nuovi rispetto a N3

1. **Il taglio del 2027 è vero e vale il 49,5%.** Allegato VII: 42.874.410 tCO2e nel 2025-2026 e 21.665.691 nel 2027-2029, cioè dal 24,3% al 12,3% della base 2015 [fonte: Q2001; calcolo `calcoli/Q2_valore_negozio.*`].
2. **Frequenze dei controlli** (art. 5(6)): sotto 50 t ogni 12 mesi, da 50 a 500 t ogni 6 mesi, da 500 t in su ogni 3 mesi. Con un sistema di rilevamento diventano 24, 12 e 6 mesi [fonte: Q2001; confermato da Q2032, Q2033 e Q2035: "Gli intervalli sono raddoppiati se è installato un sistema di rilevamento delle perdite"].
3. **Sopra 500 tCO2e il sistema di rilevamento è già obbligatorio** (art. 6(1)) e va controllato ogni 12 mesi. 500 t corrispondono a 127,5 kg di R404A o a 357,9 kg di R449A [calcolo Q2]. Le centrali grandi hanno quindi già un sistema, e il risparmio sulle visite c'è soprattutto per gli impianti tra 50 e 500 t; sotto 50 t il controllo passa da 12 a 24 mesi (art. 5(6)(a)), poco per un supermercato [deduzione].
4. **Dal 1/1/2022 sono vietate le centrali multipack nuove ≥40 kW con gas F a GWP ≥150** (Allegato IV punto 6) [fonte: Q2001]. Dal 2025 l'R404A vergine è vietato per la manutenzione: si può usare solo rigenerato o riciclato, fino al 2030. Dal 2032 la stessa regola vale per GWP ≥750, cioè anche per R448A e R449A (art. 13) [fonte: Q2001]. Il mercato è quindi la base HFC installata prima del 2022, e si restringe.
5. **Il software come sistema di rilevamento:**
   - La guida UE in italiano (2009) dice: "Se appropriato, possono essere usati anche altri sistemi, compresi quelli che rilevano le perdite tramite un'analisi elettronica del livello dei liquidi o altri dati" [fonte: Q2053, sezione 5.4].
   - La brochure UE per i tecnici (2024) elenca tra i metodi indiretti "pressure, temperature, compressor current, liquid levels, recharge volumes", ma "If leakage is presumed, a direct measuring method must be applied" [fonte: Q2041].
   - Negli USA l'EPA accetta l'ALD indiretto, descritto così: "Uses predictive software that analyzes data from existing control systems". Deve dare l'allarme a 50 lb o al 10% della carica. Per gli impianti installati dal 2017 diventa obbligatorio entro il 1/1/2027 [fonte: Q2045].
6. **Prezzi in Italia, 13/12/2026, al dettaglio online** [fonte: Q2012, Q2013; Q2006 per la tassa]:
   - R449A: 619 € per 10 kg, cioè 61,9 €/kg;
   - R404A rigenerato: 819 € per 10 kg, cioè 81,9 €/kg;
   - la tassa per la quota sull'R449A è "+ 4.20 €/kg";
   - il prezzo d'acquisto dell'R404A rigenerato è salito ancora nel 1° trimestre 2026 (+12% per le ditte di servizio) [fonte: Q2007].
7. **Supermercati in Italia:** 17.440, più 946 ipermercati, al 31/12/2023 [fonte: Q2008]. Rekeep da sola serve "più di 2.800 punti vendita" della GDO [fonte: Q2046].
8. **Perdite italiane** (numeri di Epta, che vende centrali a CO2, quindi è parte interessata): i vecchi supermercati "ne disperdono in ambiente oltre il 15% all'anno ... (2.500 tonnellate all'anno di refrigerante)"; "Italia oggi da sola contribuisce per il 26% al totale delle emissioni europee di HFC in refrigerazione commerciale" [fonte: Q2055]; "il tasso di perdita dei sistemi HFC esistenti è del 12-15% ogni anno" [fonte: Q2056].
9. **Matelex è già in Italia.** Climalife vende PolarBox/PolarVisor ai supermercati con una brochure in italiano ("Allarmi energia e perdite") [fonte: Q2022]. PolarBox dichiara l'allarme "60,2 days earlier" [fonte: Q2024, numero del venditore].

## 1. Chi lo vende già

**Avvocato del diavolo.** Il campo è affollato, e da chi possiede già i dati:
- **Matelex/Climalife** (gruppo Dehon, che vende anche il refrigerante) è in Italia [Q2022].
- **Carel** (Padova) ha il supervisore boss e la piattaforma cloud RED optimise "per tutta la catena", con la figura del "Refrigeration Manager" come cliente [Q2049]. Ha 973 negozi Mega Image collegati, con 14% di energia risparmiata (numero del venditore) [Q2050].
- **Danfoss** ha Alsense, con API [N3051].
- **Eliwell (Schneider)** ha TelevisGo integrato in EcoStruxure [Q2029].
- **GeneralGas** distribuisce Rac Genius Pro con diagnosi da remoto [Q2003].
- **Axiom** ha raccolto più di 12 M$ ma è solo negli USA [N3 e memo].

**Difensore.**
- Carel e Danfoss vendono il loro hardware. RED optimise è descritto per energia, allarmi e HACCP [Q2047, Q2049]: nelle pagine lette non c'è una funzione di rilevamento perdite con soglie in kg [deduzione dalle pagine lette; non è una prova che non esista].
- Matelex richiede una sua scatola hardware, il PolarBox con 4G, "fino a 4 centrali per box" [Q2024].
- Un software che lavora sopra supervisori di marche diverse, senza hardware, non l'ho trovato in Italia. Le catene italiane hanno parchi misti: Dixell, Eliwell e Carel sono tutte presenti [Q2028-Q2031].
- Nessun prezzo pubblico trovato, né per PolarBox né per RED optimise.

## 2. Se lo fanno in casa

**Avvocato del diavolo.** La catena paga il manutentore a contratto (Rekeep, 2.800 negozi [Q2046]), e il manutentore guadagna sui kg ricaricati e sulle uscite. Il distributore di gas, attraverso Climalife, vende sia il gas sia il rilevatore. Nessuno di loro ha interesse a perdere meno gas [deduzione].

**Difensore.** È proprio questo conflitto che rende vendibile un terzo che misura i kg sulla Banca dati F-gas, i cui registri sono obbligatori (art. 7 [Q2001]; Banca dati [N3053]). La catena non ha un team di dati sul freddo. Carel vende infatti i servizi al "Refrigeration Manager" proprio perché manca dentro la catena [Q2049].

## 3. Chi paga, chi firma, quanto vale (due calcoli)

**Chi firma.** Il responsabile tecnico o del freddo della catena [Q2049 nomina "Refrigeration Manager" ed "Energy Manager"; N3051 "Technical manager"]. Un'alternativa è il manutentore grande, che lo usa per i suoi contratti a canone [deduzione].

**Calcolo A, dal basso** (`calcoli/Q2_valore_negozio.py` e `.awk`, uscite in `.out`):
- formula: carica (150/300/600 kg, IPOTESI) × perdita (8-15%) × riduzione (28% Auchan, 40% Sprouts, numeri dei venditori) × prezzo (61,9-81,9 €/kg);
- risultato: **gas risparmiato 208-2.948 €/negozio/anno; a noi (25%) 52-737 €**.

**Calcolo B, dall'alto:**
- 2.500 t/anno perse (Epta) divise su 9.193-18.386 negozi HFC fanno 136-272 kg persi per negozio;
- risultato: **gas risparmiato 2.357-8.909 €/negozio/anno; a noi 589-2.227 €**.

**I due calcoli non coincidono.** B è da circa 3 a 11 volte più alto di A (2.227/737 e 589/52). I possibili motivi: le cariche di A sono troppo basse, il numero di Epta è gonfiato (Epta è parte interessata), oppure le perdite sono concentrate in meno negozi. Va chiarito con i dati veri di un cliente (Banca dati).

**Visite risparmiate:** 1 controllo all'anno per ogni circuito tra 50 e 500 t, solo se il software è accettato come sistema. Con 1-4 circuiti e 150-400 € a controllo (IPOTESI, nessuna fonte) fanno 150-1.600 €/anno.

**Energia:** 0 nel caso base (nessuna fonte con numeri).

**Caso medio:** 780 € di gas + 300 € di visite = 1.080 €/negozio; a noi 270 €. Una catena di 300 negozi vale 81 k€/anno per noi. Il gas rigenerato sale di prezzo [Q2007] e la quota si dimezza nel 2027 [Q2001], quindi il valore sale.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

**Avvocato del diavolo.** Leggere Modbus/BACnet [Q2018] o un'esportazione CSV [Q2031] e fare la regola "il livello del ricevitore scende" è facile.

**Difensore.** La difficoltà non è il codice. Serve:
- l'accesso ai supervisori di parchi misti;
- una soglia tarata che non dia falsi allarmi (EPA: allarme a 10% della carica o 50 lb [Q2045]);
- l'accettazione come "sistema di rilevamento" per dimezzare i controlli;
- la riconciliazione con la Banca dati F-gas per contare i kg pagati.

Il fossato è debole: lo danno i dati storici delle catene e la prova del risparmio, non la tecnologia [deduzione].

## 5. Domande da investitore, e un metodo diverso

- Il mercato si restringe: niente centrali HFC nuove dal 2022 [Q2001], e in Europa il 34% dei negozi è già a CO2 transcritica [Q2015]. Quanti anni restano? Le stesse fonti dicono che il 2032 (GWP ≥750 solo rigenerato) spinge a sostituire gli impianti, e fino ad allora la base HFC perde gas sempre più caro.
- **Metodo diverso, "stile Olix":** non vendere il software, ma comprare il rischio. Contratto "gas garantito": la catena paga un fisso a negozio, noi paghiamo i kg ricaricati oltre una soglia, e guadagniamo se le perdite scendono. Funziona solo con il dato della Banca dati per ogni negozio [deduzione].
- **Altro metodo:** passare dal manutentore grande (Rekeep, 2.800 negozi) e non dalle catene una a una.

## 6. Cosa va testato

1. Un registro reale della Banca dati di una catena: kg ricaricati per negozio e carica. Serve a chiudere la differenza tra il calcolo A e il calcolo B.
2. Se un ente di certificazione italiano o il MASE accetta il software come "sistema di rilevamento" ai sensi dell'art. 3(26) e 6.
3. Il costo reale di un controllo periodico e di un'uscita per perdita.
4. Se i supervisori installati danno il livello del ricevitore: molte centrali vecchie non hanno il sensore. Questo non l'ho verificato, nessuna fonte trovata.
5. Il tasso di falsi allarmi sui dati storici.

## 7. Verdetto: **regge con condizioni**

Il solo gas vale 52-737 € all'anno a negozio per noi (calcolo A), o fino a 2.227 € (calcolo B). Basta solo per catene grandi. Le condizioni sono tre:
- (a) i kg veri di una catena confermano il calcolo B, o almeno la parte alta di A;
- (b) il software vale come sistema di rilevamento, cosa che aggiunge le visite risparmiate;
- (c) si vende attraverso un canale (manutentore grande o catena con parco misto) che Carel, Danfoss e Matelex non coprono già con il loro hardware.

La condizione (c) di N3 ("Matelex non è in Italia") cade: Matelex è in Italia [Q2022]. Non è un motivo di scarto.
