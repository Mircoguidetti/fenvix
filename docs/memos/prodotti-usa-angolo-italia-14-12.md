# Prodotti americani da milioni con un angolo italiano servito male (14/12/2026)

Richiesta di Mirco (14/12, 13:20): "copia un prodotto che fa milioni e trova un angolo che serve male, con mercato e
willingness to pay". Area: software B2B americani con ricavi provati, dove una regola o un sistema italiano/europeo è
insieme l'angolo e la difesa. Lavoro di sola ricerca: niente codice, niente contatti con clienti, niente spese.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (fonti scaricate intere in `docs/ricerca-idee/fonti/`, schede in `docs/ricerca-idee/temi/`):**
- ricavi dei prodotti americani di partenza (numeri dichiarati dalle aziende o riportati da terzi, sempre distinti);
- frequenza dei cambi di regola (atti e date contati) per le 4 coppie che passano;
- chi c'è dentro ogni angolo, con nomi, cosa fanno dalle loro pagine, clienti e soldi raccolti quando pubblici;
- vincoli di legge (professioni riservate, accreditamenti) e costo per noi quando pubblico;
- ogni numero calcolato con un programma in `docs/ricerca-idee/calcoli/` (prefissi UE1-UE3, UE4-UE7), rifatto in awk.

**NON verificato (e perché):**
- nessun cliente sentito: vietato in questo giro. Quindi "il cliente paga noi" non è provato per nessuna coppia;
- prezzi dei concorrenti italiani quasi tutti non pubblici (Formalize, TeamSystem incentivi, AgeVola, connettori FSE);
- se Formalize raccoglie le prove in automatico (pagina integrazioni 404, UE4048);
- quante strutture sanitarie private sono ancora scoperte, regione per regione (trovata solo la Calabria);
- quanto dell'esonero non usato si recupera davvero dopo (nessun dato pubblico);
- il tempo per noi a costruire il prodotto vero di ognuna: stimato dagli esempi dei concorrenti, non misurato.

**Cosa NON cambia:** l'idea attiva del progetto resta quella degli agenti (`CLAUDE.md`). Questo memo è una ricerca
chiesta da Mirco a parte; nessuna coppia diventa un lavoro senza il suo sì.

## Il filtro usato

Giro 15 con il filtro vecchio ("se si copia in settimane, scarta"). Dalle 14:16 il filtro di Mirco è cambiato e tutto
è stato rivalutato: le 4 coppie più promettenti a fondo con ricerche nuove (giro 16, schede UE4-UE7), le altre 34 con le prove già raccolte nelle schede UE1-UE3 (sezione "Rivalutazione di tutte le coppie scartate"). Una coppia passa se: (1) il mercato paga, con ricavi provati; (2) il prodotto vero chiede
mesi o anni (la versione base non conta); (3) il cliente non se lo fa in casa, anche perché mantenerlo è pesante: la
manutenzione è una difesa, provata contando i cambi di regola; (4) c'è un angolo servito male, con un modo diverso che
non è il prezzo, verificando con numeri chi c'è già dentro.

## Verdetto

**Quattro coppie passano, nessuna forte sul punto 4 (angolo): debole per la 1 e la 3, "in parte" per la 2, "probabile, non provato" per la 4.** Nessuna è "forte" oggi; ognuna ha una prova precisa
che la porterebbe a forte. Classifica (deciso da Claude, da rivedere):

| # | Copiare | Angolo italiano | 1 Mercato | 2 Mesi/anni | 3 Manutenzione | 4 Angolo | Prezzo a % |
|---|---|---|---|---|---|---|---|
| 1 | **Vanta** (400 M$ ARR, >20.000 clienti, dato riportato da Sacra) | NIS2 italiano: misure ACN con raccolta **automatica** delle prove da M365/Google/cloud, per i ~21.800 soggetti NIS | sì | sì | **forte**: 5-6 cambi ACN in 18 mesi | debole: Formalize vicino | debole |
| 2 | **MainStreet / crediti WOTC** (20% del recuperato, >15 M$ nel 2021) e Gusto | software per consulenti del lavoro che trova esoneri INPS spettanti e non usati, su tutti i dipendenti, da qualsiasi gestionale | sì | sì | **forte**: 19 atti (15 date) in 30 mesi | in parte: TeamSystem solo per i suoi clienti | **regge bene** |
| 3 | **Abridge / Redox** (Abridge ~100-117 M$, stime di terzi) | referti delle strutture sanitarie private nel FSE 2.0 senza cambiare gestionale | sì | sì (mesi, non anni) | **forte**: 33 versioni del Gateway dal 2022 | debole: 43 connettori di 38 fornitori, ~5 vicini, LeanFSE già con AI | solo in Sicilia |
| 4 | **EvenUp** (150 M$ di ricavi a contratto, >2.000 studi) | richiesta danni alla persona + confronto voce per voce con l'offerta della compagnia, per agenzie di infortunistica e avvocati | sì | sì per il prodotto vero | debole: 4-5 cambi l'anno, calcolo già gratis | probabile, non provato | regge bene |

### 1. Vanta → NIS2 italiano (scheda `temi/UE4-vanta-nis2-italia.md`)

- **Mercato:** Vanta 400 M$ ARR a novembre 2026 e >20.000 clienti (dichiarato, riportato da Sacra) [UE4037]; Drata 100 M$
  dichiarati (2025) [UE2050], 160 M$ a gennaio 2026 secondo Sacra [UE4020]; in UE Formalize
  >8.000 clienti e 50 M€ raccolti, Complaion (Milano) >900 clienti. Software NIS2 per PMI 5-40 k€/anno (venditore);
  consulenza 25-120 k€ per PMI.
- **Mesi/anni:** Vanta ha >400 integrazioni e ha impiegato 6 anni per i primi 100 M$.
- **Manutenzione:** in 18 mesi ACN ha fatto 7 interventi [UE4 r.110-122]: 5-6 cambiano davvero obblighi o portale (uno
  ogni 3-3,7 mesi), gli altri sono FAQ e l'avvio della consultazione. Le regole del portale sono state sostituite due
  volte in 10 mesi; arrivano le misure "rafforzate". In Italia la ISO 27001 non basta per NIS2.
- **Angolo:** chi automatizza (Vanta, Drata, Secfix, Kertos) non ha le misure ACN né l'italiano; chi ha le misure ACN
  (Formalize, TeamSystem, Protiviti, ATENA) è soprattutto documenti e questionari. **Il rischio è Formalize**, che ha
  già clienti italiani e API: non sappiamo se raccoglie prove in automatico.
- **Modo diverso:** le prove si raccolgono da sole dai sistemi del cliente, già mappate sulle 87/116 misure ACN, e il
  prodotto si aggiorna lo stesso giorno di ogni atto ACN.
- **Prezzo:** pilot fisso, poi percentuale delle ore o fatture di consulenza sostituite: misurabile, ma debole.
- **Rischio in più:** Vanta localizza i mercati grandi (ha già BSI C5 per la Germania e TISAX [UE2009]); potrebbe fare
  lo stesso con l'ACN. Oggi non c'è nessun segnale che lo stia facendo [UE2009, UE2040].
- **Prova per arrivare a forte:** contare quante delle 87/116 misure ACN si provano in automatico da M365 e Google
  Workspace, e leggere la documentazione delle integrazioni di Formalize.

### 2. MainStreet/Gusto → esoneri INPS non usati (scheda `temi/UE7-esoneri-contributivi.md`)

- **Mercato:** negli USA MainStreet prende il 20% del recuperato (>15 M$ di ricavi nel 2021, poi -30% del personale nel
  2022); 1,6 milioni di certificazioni WOTC nel 2024. In Italia: Efficienza Contributiva (servizio umano a
  percentuale), il modulo incentivi di TeamSystem, AgeVola. Ricavi e prezzi italiani non pubblici.
- **Mesi/anni e manutenzione:** 20 agevolazioni attive, ognuna con i suoi codici UniEmens; 19 atti in 30 mesi, in 15
  date diverse (circa una data ogni 2 mesi) [UE7 r.100-118]; l'INPS revoca anche esoneri già goduti, quindi serve dire anche "questo non spetta".
- **Angolo:** l'INPS scrive che l'esonero giovani ha raggiunto "una frazione limitata" degli aventi diritto; Bonus donne
  7.874 assunzioni contro 35.700 previste. Esoneri a requisiti: 3,8 mld € nel 2025. TeamSystem lo fa solo dentro
  TeamSystem; per Zucchetti, Inaz, Sistemi nessuna prova trovata.
- **Modo diverso:** legge l'UniEmens di qualsiasi gestionale e controlla tutti i dipendenti ogni mese, anche contro le
  revoche; lo studio resta chi invia (L. 12/1979).
- **Prezzo:** il migliore dei quattro per il vincolo del progetto: percentuale del credito INPS riconosciuto.
- **Valore per noi:** 10-50 M€/anno di commissioni in tutta Italia secondo l'ipotesi di recupero (calcolo UE7, due modi),
  380-1.900 € l'anno per consulente iscritto. È la stima più incerta.
- **Prova per arrivare a forte:** provare su flussi UniEmens veri di uno studio (serve un sì e uno studio), e leggere le
  pagine prodotto di Zucchetti e Inaz.

### 3. Abridge/Redox → FSE 2.0 per strutture private (scheda `temi/UE6-fse-strutture-private.md`)

- Difesa e manutenzione provate meglio di tutte: lista ufficiale letta (469 applicativi di 281 fornitori accreditati
  fino al 07/05/2026); 33 versioni delle specifiche dal 2022, 10 nel 2026; 94 applicativi hanno dovuto ripassare la
  convalida. In Sicilia ~157,7 M€/anno di budget SSN dipendono anche dalla quota di referti al FSE.
- Contro: entrare costa mesi, non anni (anche ditte individuali accreditate); 43 applicativi con nome da connettore, di
  38 fornitori (calcolo UE6-accreditati), di cui ~5 i più vicini al nostro angolo, e LeanFSE
  lo fa già con l'AI; i fondi PNRR finiscono ad agosto 2026; lavoro in gran parte una tantum.

### 4. EvenUp → danni alla persona (scheda `temi/UE5-evenup-danni-italia.md`)

- Le compagnie pagano 7,0 mld €/anno ai danneggiati; chi li assiste prende il 10-20% (consulente del settore, non
  statistica ufficiale). Nessuno in Italia vende il pezzo EvenUp (richiesta + confronto con l'offerta). Docsy (72 €/mese)
  ci ha messo un anno con 30 medici legali e serve già le società di risarcimento.
- Contro: la manutenzione difende poco (il calcolo è gratis online); si vende solo a professionisti, l'AI solo come
  supporto (L. 247/2012, L. 132/2025).

## Rivalutazione di tutte le coppie scartate col filtro nuovo

Ogni coppia del giro 15 è riguardata con i 4 punti del filtro nuovo, usando le prove già nelle schede UE1-UE3. Il motivo è
quello della scheda; dove il filtro nuovo cambia il giudizio, è scritto. "Da approfondire" vuol dire che le prove non
bastano né per promuovere né per scartare: **non è uno scarto**.

| Scheda | Coppia | Filtro nuovo | Motivo (prova) |
|---|---|---|---|
| UE1-1 | Ramp/Brex → carte aziendali | non passa | blocco anche per noi: il ricavo vero è l'interchange, serve un emittente con licenza [UE1046] |
| UE1-2 | BILL → pagamenti fornitori | non passa | 70,3% dei ricavi da commissioni di pagamento (licenza) [UE1003]; la parte software è servita: Fatture in Cloud 48-612 €/anno [UE1042], TeamSystem 2,5 M clienti [UE1043] (punto 4) |
| UE1-3 | Avalara → IVA/SdI | non passa | angolo servito: Avalara vende già la fattura elettronica italiana accreditata [UE1041] (punto 4) |
| UE1-4 | conservazione sostitutiva | non passa | per la PA blocca anche noi (ISO, polizza 1 M€) [UE1045]; per i privati è già dentro i gestionali [UE1042] (punto 4) |
| UE1-5 | Peppol access point (ViDA 2030) | da approfondire | obbligo dal 1/7/2030 [UE1053]: oggi nessuno paga (punto 1 non provato); manutenzione e concorrenti non cercati |
| UE1-6 | Pilot → contabilità | non passa | trasmissioni e deleghe riservate a commercialisti/CAF: blocco anche per noi (verificato in Q1) |
| UE1-7 | Gusto in servizio | non passa | riservato ai consulenti del lavoro, art. 348 c.p. [UE1030, UE1031]. La versione per i consulenti è la coppia 2 |
| UE1-8 | Deel → EOR | da approfondire | non guardata (licenza di agenzia per il lavoro non verificata) |
| UE1-9 | agenti di sollecito crediti | non passa | angolo servito: Agicap in italiano via e-mail o PEC [UE1021], Intrum Italia a percentuale con agenti AI [UE1022] (punto 4) |
| UE1-9b | mora sulle fatture PA | non passa col filtro nuovo | punto 1: nessun prodotto americano con ricavi provati (Stuut, Fazeshift, AgentCollect senza ARR) [UE1004, UE1005, UE1026]; punto 3: poca manutenzione, il tasso cambia due volte l'anno [UE1010; deduzione]; ~1.560 €/anno a cliente [UE1 calcolo (2)] |
| UE1-10 | crediti R&S | non passa | certifica solo chi è nell'albo MIMIT: blocco [UE1048] |
| UE2-2 | GRC qualificato ACN per le PA | **assorbita nella coppia 1** | è lo stesso prodotto con in più la qualifica ACN: è il segmento PA della coppia 1. Prova di pagamento: una PA (OGS) paga per la conformità NIS2 documentale [UE4034]; ~12 GRC italiani già qualificati [catalogo ACN, UE2] |
| UE2-3 | strumento per i fornitori SaaS che chiedono o rinnovano la qualifica ACN | da approfondire | punto 1 in parte (859 fornitori, 1.968 schede, 1.391 scadono nel 2028 [UE2 calcolo]); punti 2-4 non cercati |
| UE2-4 | registro DORA | non passa | angolo servito: Vanta e Formalize lo fanno già [UE2005, UE2025] (punto 4) |
| UE2-5 | questionari di sicurezza (SafeBase) | da approfondire | punto 1 provato (SafeBase comprata per 250 M$ [UE2052]); chi c'è in Italia non cercato |
| UE2-6 | AI Act | non passa ora | alto rischio rinviato al 2/12/2027 e 2/8/2028 [UE2062]: oggi il cliente italiano non ha l'obbligo (punto 1) |
| UE2-7 | GDPR/Garante | non passa | angolo servito: OneTrust c'è ed è già qualificato ACN [UE2041] (punto 4) |
| UE2-8/9 | Perimetro di sicurezza, ISO 27001 | non passa | blocco anche per noi [UE2072, UE2054] |
| UE2-10 | voucher MIMIT | non passa ora | elenco fornitori chiuso il 27/05/2026 [UE2078] |
| UE3-1 | scriba AI in italiano | non passa | angolo servito: MioDottore Noa Notes, AlfaDocs Scribe, Heidi gratis [UE3058, UE3013, UE3055] (punto 4) |
| UE3-3 | medici di famiglia (profilo sintetico) | da approfondire | non guardata a fondo (tetto di ricerche) |
| UE3-4 | spese al Sistema TS | non passa | servito: Fatture in Cloud a 300 €+IVA l'anno [UE3056] (punto 4) |
| UE3-5 | ricetta bianca | non passa | portale gratis dello Stato, nessuna sanzione [UE3061, UE3062] (punto 1) |
| UE3-6 | Harvey → ricerca legale | non passa | servito: Lexroom oltre 20.000 studi e professionisti, 23 M€ ARR [UE5033 r.221] (punto 4) |
| UE3-7 | punto di accesso PCT | non passa | 1 M€ di capitale versato: blocco [UE3034] |
| UE3-9 | GovDash → gare e MEPA | non passa | punto 1 debole (ricavi "x16" senza cifra [UE3025]); punto 4: mercato italiano "affollato nell'ultimo anno" [UE3028] |
| UE3-10 | PagoPA partner tecnologico | non passa | punto 4: PagoPA S.p.A. stessa può fare da partner [UE3060] |
| UE3-11 | PermitFlow → pratiche edilizie | da approfondire | non approfondita |
| UE3-12 | pratiche auto STA | non passa | licenza dell'agenzia abilitata: blocco [UE3023] |
| UE3-13 | sinistri assicurazioni (EvolutionIQ) | da approfondire | non approfondita |
| UE3-14 | Basis → commercialisti | da approfondire | non approfondita |
| UE3-16 | farmacie | da approfondire | non guardata (tetto di ricerche) [UE3 r.49] |
| UE3-15 | RENTRI | non passa | manutenzione vera, ma punto 4: API e app gratuite dello Stato, l'89% delle registrazioni già via API [UE3065], TeamSystem lo vende [UE3063] |

Nove coppie restano "da approfondire" (UE1-5, UE1-8, UE2-3, UE2-5, UE3-3, UE3-11, UE3-13, UE3-14, UE3-16): nessuna è chiusa. Sono il
materiale di un giro successivo, se Mirco lo vuole.

Il conflitto vero è con il vincolo di prezzo del progetto: i prodotti di abbonamento (Vanta, FSE) reggono male "pilot
fisso poi percentuale del risparmio". Gli unici dove la percentuale è naturale sono la 2 e la 4.

## Rapporto con gli altri memo dello stesso giorno

- `docs/memos/mercati-emergenti-2027-14-12.md` (giro X, altro thread) ha scartato Vanta/Drata/Delve e "accreditamento al
  FSE 2.0 come difesa" con il **filtro vecchio** ("solo codice"). Qui sono rivalutati con il filtro nuovo di Mirco (mesi
  o anni per il prodotto vero, manutenzione come difesa) e passano deboli, per i motivi e con le prove sopra. Non è una
  contraddizione sui fatti: cambia il filtro.
- `docs/memos/copia-prodotto-angolo-14-12.md` (giro W, altro thread) guarda 7 coppie di infrastruttura (Blacksmith,
  ScaleOps, VMware, Turbonomic, Nutanix, Spot/Zesty, Blacksmith UE) e sceglie Blacksmith + GitLab: nessuna
  sovrapposizione con queste.
- Gli ID delle fonti di questo memo usano i prefissi UE1-UE7 (giro 15: UE1-UE3; giro 16: UE4-UE7), perché W, X e Z erano già
  usati da altri thread per altre pagine.

## Raccomandazione

Approfondire **la 1 (NIS2 tipo Vanta)** e **la 2 (esoneri INPS)** con le due prove scritte sopra. La 1 ha il mercato più
grande e la manutenzione più provata; la 2 è l'unica che regge bene il nostro modello di prezzo. Ognuna delle prove è un
passo nuovo: serve il sì di Mirko. Deciso da Claude, da rivedere.

**KILL/CONTINUE:** entro il 15/01/2027. Coppia 1: continua se almeno il 40% delle misure ACN si prova in automatico da
M365/Google e Formalize non lo fa già. Coppia 2: continua se su uno studio vero il non usato trovato vale almeno 1.000 €
per 100 dipendenti seguiti. Le soglie sono una scelta di Claude, da rivedere.

## Revisione

Skill gstack usate: `office-hours` (premesse e istruzioni dei giri 15-16), `plan-ceo-review` su questo memo. Revisore
esterno: vedi la sezione "Registro della revisione" in fondo (aggiornata a ogni giro).

## Registro della revisione

- **Giro 1** (revisore esterno, altra istanza di Claude con solo file e domanda): 0 critici, 1 alto, 1 medio, 3 bassi.
  NON PULITO. Alto: la rivalutazione col filtro nuovo era dichiarata completa ma fatta solo sulle 4 coppie migliori, e
  alcuni scarti avevano un motivo diverso dalle schede → aggiunta la sezione "Rivalutazione di tutte le coppie
  scartate" (32 coppie, motivo della scheda, 8 "da approfondire"). Medio: "7 cambi ACN" contava FAQ e consultazione →
  "5-6 cambi in 18 mesi". Bassi: connettori FSE 43 di 38 fornitori (non ~10); Lexroom oltre 20.000 (non 8.000); 19 atti
  INPS in 15 date. Tutti corretti. I calcoli rieseguiti dal revisore coincidono.
- **Giro 2** (revisore nuovo): 0 critici, 0 alti, 0 medi, 2 bassi. **PULITO.** Bassi: mancava la coppia UE3-16
  (farmacie) nella rivalutazione → aggiunta come "da approfondire" (ora 9); il verdetto diceva "tutte debole" sul punto
  4 mentre la tabella dice "in parte" e "probabile" → frase allineata alla tabella.
- **Giro 3** (revisore nuovo): 0 critici, 0 alti, 0 medi, 3 bassi. **PULITO.** Bassi, tutti fuori dal memo: la revisione
  CEO diceva 36 coppie (sono 38); la scheda UE6 diceva "circa 10 concorrenti" (43 applicativi di 38 fornitori); la
  scheda UE5 diceva "quasi 2.000 studi" per EvenUp (la fonte dice più di 2.000). Corretti.
- **Giro 4** (revisore nuovo, solo sulle correzioni del giro 3): 0 errori. **PULITO.**
- **Giro 5** (revisore nuovo, sulla sezione "Rapporto con gli altri memo" aggiunta dopo l'unione con il lavoro degli
  altri thread e sul cambio dei prefissi in UE1-UE7): 0 critici, 0 alti, 1 medio, 1 basso; pulito per la regola (zero
  critici o alti). Medio: il numero "94 applicativi riconvalidati su 476" (scheda UE6) aveva solo il calcolo in Python;
  l'uscita awk salvata conteneva una riga che il programma awk non calcolava → scritto
  `calcoli/UE6-mercato-riconvalide.awk` (dà 94 su 476 come il Python) e rigenerato `UE6-mercato_awk.out`. Basso: l'altro
  memo guarda 7 coppie, non solo Blacksmith + GitLab → frase corretta.
- **Giro 6** (revisore nuovo, sulle correzioni del giro 5): 0 critici, 0 alti, 0 medi, 2 bassi. **PULITO.** Bassi: questa
  riga era un segnaposto (ora scritta); non era nominato `calcoli/UE6-mercato-riconvalide_awk.out` (stessa riga, 94 su
  476). Nota del revisore: l'awk usa la stessa regola del Python in un altro linguaggio; un suo terzo controllo con
  grep/sort/uniq dà lo stesso 94 su 476.

Totale: 6 giri; rilievi (critici/alti/medi/bassi): 0/1/1/3, 0/0/0/2, 0/0/0/3, 0/0/0/0, 0/0/1/1, 0/0/0/2. Esito
dell'ultimo giro: pulito. I due bassi dell'ultimo giro sono corretti qui e riguardano solo questo registro.


Nota dopo il giro 6: unendo il ramo, un altro thread aveva usato anche i prefissi Z1-Z9 per le sue pagine. I file di
questo memo sono stati rinominati da Z1-Z7 a UE1-UE7 (solo nomi e riferimenti; contenuti e calcoli uguali, ricontrollati
con `diff`). I giri 5-6 sopra parlano di "Z1-Z7": sono gli stessi file, oggi UE1-UE7.
