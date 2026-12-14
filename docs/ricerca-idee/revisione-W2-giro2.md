# Revisione esterna - W2 "Esperti scarsi" (giro 2, 14/12/2026)

Revisore: Claude (sotto-agente, revisore nuovo). Non ho scritto la scheda né la risposta. Non le ho modificate, nessun
commit. Oggetto: `temi/W2-esperti-scarsi.md` versione 2 ("scheda r.N"), `risposta-revisione-W2-giro1.md`
("risposta r.N"), calcoli `calcoli/W2_*`, fonti `fonti/W*`.

**Fonti nuove (prefisso RJ, `prendi.py`):** RJ001 (Cass. SS.UU. 8230/2019, testo su miolegale), RJ002 (Ordine Ingegneri
Bologna, nota sulla RTI, 20/3/2019), RJ003 (Ordini tecnici di Bologna, comunicato sul protocollo con i notai,
24/7/2017), RJ004 (art. 46 DPR 380, Brocardi), RJ006, RJ007 (scaricate, non usate), RJ009 (pagina Camera: il
contenuto cercato non c'è), RJ010 (LavoriPubblici, guida all'art. 9-bis), RJ011 (edilizia.com, la RTI è
obbligatoria?), RJ012 (studio tecnico di Firenze, RTI), RJ014 (BSI, scadenze del Reg. UE 2023/607).
**Bloccate o vuote:** RJ005 (art. 40 L. 47/85, HTTP 404), RJ008 e RJ008b (Regulor, HTTP 000: il proxy risponde 502),
RJ013 (BSI: arriva una pagina HTML, non il PDF).

**Calcoli del revisore:** `calcoli/REV2_W2_verifica.py` (→ `.out`) e `calcoli/REV2_W2_verifica.awk` (→ `_awk.out`),
con un procedimento diverso nei due file. Le uscite coincidono.

---

## 1. Calcoli W2 rilanciati (python3 -I, awk)

Ho rilanciato tutti i 14 programmi (`W2_mdr`, `W2_edilizia`, `W2_fv`, `W2_rete`, versioni 1 e 2, Python e awk) e ho
confrontato le uscite con `diff`: **le 14 uscite sono identiche ai `.out` e ai `_awk.out` salvati.**

## 2. Controlli fatti (52), con file e riga

| # | Cosa dice la scheda | Dove l'ho controllato | Esito |
|---|---|---|---|
| 1 | Correzioni B1-B9, A1-A4, C1, D1-D2, G1 (risposta r.18-187) | scheda r.147-321, r.60-143, r.347-348, r.357-365, r.34-37 | Fatte. Restano i problemi nuovi dei rilievi R3-R6 |
| 2 | 2025: 32-221 M€ "in due modi" (r.83, r.116) | W2_mdr_v2.out r.6; _awk.out r.5 | 34,6-220,7 e 32,3-206,1: numeri OK |
| 3 | Rapporto 1,07 nel 2025, 3,2 nel 2024 (r.114) | W2_mdr_v2_awk.out r.7-8 | OK (1,07 e 3,23) |
| 4 | 8.462 (2024), 4.840 (2025) domande (r.109-110) | W2_mdr_v2.out r.2; W2005 r.383-405 | OK. Lettura S#19..S#1 corretta (le note * in S#13 e S#19 tornano, W2005 r.432) |
| 5 | Certificati QMS S#7 2.690, S#13 4.301, S#18 7.069 (awk r.5) | W2005 r.474-488 | OK (13°, 7° e 2° valore della serie) |
| 6 | Certificati prodotto S#7 1.487, S#13 2.494, S#18 3.493 | W2005 r.489-506 | OK |
| 7 | 2.618 (2024), 4.520 (2025) certificati; 19-119 M€ (r.112-113) | W2_mdr_v2_awk.out r.2-4 | OK |
| 8 | Johner 22-24 M€, TEF 104-111 M€ (r.117-118) | W2_mdr_v2.out r.7-8; _awk.out r.6 | OK |
| 9 | TEF 23.000 € "scontabile fino al 100%" (r.98) | W3032 r.118-119 | OK; esempio a prezzo ridotto 2.300 € (sconto 90%): vedi R10 |
| 10 | Tetto 648 h per domanda contro 18-179 h (r.122) | W2_mdr_v2.out r.9 | OK |
| 11 | Giro NB evitato 2.550-16.250 € (r.120) | W2_mdr_v2.out r.10-13 | OK, ore = ipotesi dichiarata |
| 12 | Eurofins 7.140-39.900 €, 255-285 €/h (r.85-86) | W2031 r.44-60 | OK |
| 13 | TÜV Nord 7.200-45.600 €, 406,25 €/h | W2032 r.381-384 | OK |
| 14 | Flinn "ulteriore finanziamento" (r.84) | W2017 r.90 | OK ("additional funding") |
| 15 | Riforma MDR senza "IIa/IIb" (r.130-134) | W2033 r.61-73 | OK |
| 16 | Bologna 2017-2025: 77.470 titoli, PdC 718 = 0,93% (r.150-151) | W3013 r.100; W2_edilizia_v2.out r.1 | OK. CILA+SCIA+PdC = 77.470 esatti |
| 17 | PdC 0,65-1,33% 2015-2019 (r.152-153) | W3015 r.97-99; W2_edilizia_v2_awk.out r.1-5 | OK |
| 18 | Bologna 2018: 15.919 accessi "contro 12.785 titoli" (r.164) | W3015 r.81, r.89-111 | **No**: 12.785 è il totale di tutte le pratiche online (agibilità 3.651, depositi sismici, pareri, "altro"). I titoli sono 7.159 → **2,22** accessi per titolo (R3) |
| 19 | Archivio 958.266 pratiche, da 90 a 10-15 giorni (r.165-166) | W3015 r.56, r.77-80 | Numeri OK; ma la fonte data i 90 giorni "subito dopo settembre 2017", cioè dopo il protocollo RTI dei notai (R3) |
| 20 | W3015 descritta come "slide sulle sanatorie" (r.20) | W3015 r.48-50 | È una presentazione del Comune su "Relazione Tecnica Integrata: principali ricadute sull'attività ordinaria" (R3) |
| 21 | Aut. paesaggistiche 0,7-7,2 per PdC (r.169-171) | W3015 r.94, r.98 | Numeri OK; nel 2019 sono meno dei PdC (55 contro 76): vedi R11 |
| 22 | CRIF RES 450 € + IVA, +200 € accesso agli atti, fino a 1.600 € (r.230-231) | W3023 r.44-45, r.85-86, r.150-157 | Prezzi OK, **ma 450 € è la "Relazione di conformità", che "differisce dalla RTI"** (r.62-66). La RTI richiede l'accesso agli atti: 650 € + IVA. I 1.600 € sono per uffici e negozi fino a 1.000 mq (R2) |
| 23 | Immodoc 99 + 391 = 490 € (r.231-232) | W3022 r.38-39, r.238, r.250 | OK, ma **IVA inclusa** (circa 402 € netti), accesso agli atti compreso. La scheda non lo dice |
| 24 | Immodoc: oltre 100 tecnici (r.232) | W3022 r.215 | OK |
| 25 | "Sempre richiesta dal notaio" in Emilia-Romagna e Toscana (r.233-234) | W3023 r.67-72 | La frase c'è. **Non è un obbligo di legge** (controlli 26-30) |
| 26 | Obbligo di legge al rogito? | RJ004 r.203 (art. 46 DPR 380); RJ001 r.290, r.301-302 (SS.UU. 8230/2019) | La legge chiede solo gli **estremi del titolo**, a pena di nullità. Il contratto è valido "a prescindere dal profilo della conformità o della difformità della costruzione" |
| 27 | Conformità catastale | RJ003 r.23-28; RJ002 r.25-29 | Obbligatoria solo la dichiarazione catastale del venditore (L. 122/2010); il tecnico può sostituirla, non è obbligato |
| 28 | RTI obbligatoria? | RJ002 r.30-31 | Ordine Ingegneri di Bologna: "Non esiste pertanto alcun obbligo normativo di redazione della Relazione Tecnica Integrata, né di allegare tale documento agli Atti" |
| 29 | Prassi a Bologna (a favore della scheda) | RJ003 r.43-45, r.52 | Il Consiglio Notarile di Bologna ha deciso che dal 1/9/2017 "tutti gli atti ... dovranno essere preceduti" da una relazione tecnica; "nel solco di un accordo più ampio in sede regionale". **La frase del venditore è sostenuta per Bologna, come prassi dei notai** |
| 30 | Prassi altrove | RJ011 r.211, r.233-234; RJ012 r.64-67 | Forlì-Cesena: protocollo dal 2017, ma per il Notariato "la decisione finale spetta alle parti"; "Non è corretto concludere che una Regione imponga automaticamente la relazione in ogni Comune". Firenze: "i notai si rifiutano di procedere" (uno studio tecnico, non un notaio). Protocollo toscano: **non trovato** |
| 31 | Art. 9-bis (stato legittimo) | RJ010 r.410-430 | Definisce lo stato legittimo; nelle fonti lette non c'è un obbligo di verificarlo al rogito |
| 32 | Chi paga oggi la RTI | RJ003 r.124-125; RJ012 r.137 | Bologna: chi ha i diritti sull'immobile (il venditore); Firenze ed Empoli il venditore, Pisa e Prato l'acquirente. La scheda non lo dice |
| 33 | Quanto costa oggi | RJ012 r.132; RJ011 r.394 | Studio di Firenze: 800-2.000 € per un appartamento; edilizia.com: "alcune centinaia di euro", oltre 1.000 se complessa (R2) |
| 34 | Compravendite 2025: ER 68.348, Toscana 51.566, Italia 766.757 (r.234-235) | W3026 r.311, r.4537, r.4548 | OK (righe esatte) |
| 35 | 54-78 M€ (r.236) | W2_edilizia_v2.out r.11 | Aritmetica OK (119.914 × 450-650). Il minimo usa il prezzo di un altro prodotto (R2) |
| 36 | Tetto Italia 345-690 M€ (r.237) | W2_edilizia_v2.out r.8-10 | Aritmetica OK; 900 € è la fascia "uffici fino a 600 mq" (W3023 r.155), non una casa |
| 37 | Bologna 6.089 compravendite | W3026 r.4903 (Tab. 35) | OK: comune di Bologna, 2025 |
| 38 | 2,6 accessi per compravendita → 2,0 M accessi in Italia (r.238-240) | W2_edilizia_v2_awk.out r.13-14 | Aritmetica OK; estensione all'Italia non valida (R4) |
| 39 | Normo.ai 1,3 M€, quasi 1.500 contratti (r.242-243) | W3018 r.91 | OK; 870 €/contratto è una deduzione dichiarata |
| 40 | Blumatica 99 € + IVA (r.241-242) | W3016 r.230 | OK |
| 41 | SUE: "motore di regole urbanistiche" (r.255-256) | W3017 r.220 | OK |
| 42 | Piccoli Comuni 3.600-4.100 € + IVA; 5.898,31 € PNRR; sotto 140.000 € (r.285-287) | W3019 r.91, r.206-208, r.236, r.246; W3020 r.191, r.212 | OK (Longi 3.577,66 → 3.600) |
| 43 | Condono non è legge; accordo 13/12; commissione martedì 15/12; Aula 18/12 "difficile" (r.186-189) | W3012 r.238-240; W3011 r.89-91 | OK; 15/12/2026 è martedì, 18/12 venerdì (controllato) |
| 44 | Ultima versione: domande entro 31/12/2027, 12/24 mesi (r.190-192) | W3011 r.118 | OK, ma è la bozza riportata da ANSA, non un testo depositato (la scheda lo dice) |
| 45 | **Regola dei 10 mesi** (r.192, r.279, r.290-291) | W3011 r.99-104, r.110-111; W3010 r.198, r.240, r.262; W3012 r.239 | OK. Vale per le pratiche che chiedono pareri sui vincoli o verifiche sismiche (quelle da 24 mesi); se il Comune non trasmette entro 10 mesi restituisce il contributo con gli interessi; danno erariale "non inferiore al triplo". Piccola differenza: per Ingenio i 10 mesi partono dalla "domanda di riattivazione", per il Fatto dalla "domanda di sanatoria" |
| 46 | Silenzio "in deroga ai requisiti sostanziali" ed esclusioni (r.195-197) | W3006 r.417-425 | OK |
| 47 | Vincoli: fonti in contraddizione (r.197-200) | W3001 r.188, r.196; W3008 r.50 | OK |
| 48 | Diritto di istruttoria 1.000-2.000 €, metà ai Comuni (r.201) | W3003 r.122-124 | OK (bozza) |
| 49 | Bozza: niente verifica dei titoli pregressi (r.205-207) | W3006 r.467; RJ010 r.420-424 | OK: oggi l'art. 9-bis richiede che il Comune "abbia verificato la legittimità dei titoli pregressi"; la bozza toglierebbe la condizione. Rischio descritto bene |
| 50 | Condoni: 6.600-37.300 / 2.250-12.800 / 1.700-9.800 persone (r.212-213) | W2_edilizia_v2.out r.2-7 | OK |
| 51 | 258-366 volte la velocità di Bologna 1985 (r.214-216) | W3013 r.85; W2_edilizia_v2_awk.out r.6, r.11-12 | Aritmetica OK; 13 anni forse troppi (R7) |
| 52 | FV: 2,8-7,5 h, 85-450 € a caso (r.362-363) | W2029 r.88-91; W2011 r.35; W2_fv_v2*.out | OK; ma le fonti parlano di tempo di attesa, non di ore di lavoro (R12) |

Altri controlli: elenco fonti della scheda (r.18-30): 14 + 8 + 1 (W3031) + 10 = 33 ID, giusto; stati HTTP delle bloccate
(W3002 403, W3014/W3021/W3028 000, W3029 403, W3030 404, W3033 403) giusti. Honolulu, Seattle, Louisville, GreenLite
(W2006 r.70, r.79-80, r.85, r.89-91; W2028 r.176, r.199-200; W2001 r.34): riscritti come chiedeva il giro 1, OK.

---

## 3. Risposte alle domande

**"Sempre richiesta dal notaio": è vera per legge?** **No.** La legge chiede nell'atto solo gli estremi del titolo
edilizio, a pena di nullità (art. 46 DPR 380, RJ004 r.203; art. 40 L. 47/85, testo non scaricato: RJ005 404). Per le
Sezioni Unite 8230/2019 la nullità è "testuale": se il titolo indicato esiste ed è di quell'immobile, il contratto è
valido anche se la costruzione è difforme (RJ001 r.290, r.301-302). L'obbligo che c'è è la dichiarazione catastale del
venditore (RJ003 r.23-28). Ordine Ingegneri di Bologna: "Non esiste ... alcun obbligo normativo di redazione della
RTI" (RJ002 r.30-31). **Come prassi** però la frase regge in parte: dal 1/9/2017 il Consiglio Notarile di Bologna chiede
la relazione per "tutti gli atti" (RJ003 r.43-45), con un accordo regionale citato ma non letto (r.52). Per la Toscana
ho solo uno studio tecnico di Firenze (RJ012 r.64-67). Per il Notariato (Forlì-Cesena 2026) "la decisione finale
spetta alle parti" (RJ011 r.211).

**Chi paga oggi e quanto?** Paga il cittadino: venditore o acquirente secondo l'uso della città (RJ012 r.137; RJ003
r.124-125). La RTI con accesso agli atti costa circa 400 € netti (Immodoc 490 € IVA inclusa, W3022 r.38-39), 650 € + IVA
(CRIF RES, W3023 r.62-66, r.82-86), 800-2.000 € (studio di Firenze, RJ012 r.132). Esclusi i diritti del Comune, che si
pagano a parte (W3022 r.239-240).

**Ci sono già software italiani per lo stato legittimo?** Sì, almeno uno da verificare: **Regulor**. Secondo il motore
di ricerca è una piattaforma per geometri, architetti e ingegneri con un "fascicolo digitale dell'immobile" in cui l'AI
estrae tipo, numero, data ed ente dai PDF dei titoli e ricostruisce la storia dell'immobile. Pagina **bloccata** (RJ008,
RJ008b: HTTP 000): non verificato. Immodoc annuncia un "Fascicolo Digitale" ("COMING SOON", W3022 r.223-225).
Normo.AI legge già i documenti allegati (W2023 r.204-205). Nessuno, nelle pagine lette, dichiara il confronto titoli /
catasto / rilievo con l'esito "conforme, difforme, tollerato". Ma Regulor si avvicina, e la scheda dice "non trovate"
(r.321).

**Bologna 0,93% e 15.919 contro 12.785:** il primo numero è letto bene (W3013 r.100). Il secondo no: vedi R3.

**Condono al 14/12/2026 e regola dei 10 mesi:** letti bene (controlli 43-48). Non è legge; c'è un accordo politico.

**MDR: i due modi sono indipendenti?** In parte. Contano due serie diverse della stessa indagine (domande e
certificati, W2005), con lo stesso listino. È un secondo modo accettabile. Però coincidono solo nel 2025 e la
spiegazione della differenza nel 2024 è debole: vedi R5.

---

## 4. Rilievi

Severità: **critico** = l'idea o il verdetto si basa su un fatto falso; **alto** = cambia un verdetto; **medio** = cambia
un numero o un'affermazione che regge una caratteristica o la classifica; **basso** = forma, precisione.
**Nessun rilievo critico o alto.**

### B-progettisti

**R1 - medio. "Spesa provata, sempre richiesta" presentata senza la sua condizione.** Scheda r.233-237 (corretto:
"se la frase del venditore è vera"), ma r.251, r.271-272 ("sempre richiesti in due regioni") e r.380 ("unica spesa
italiana provata: 54-78 M€/anno") la tolgono. Prove: nessun obbligo di legge (controlli 26-28); Bologna prassi dei notai
dal 2017 (RJ003 r.43-45); "la decisione finale spetta alle parti" (RJ011 r.211, r.234). Inoltre 54-78 M€ è la spesa per
il **servizio** del tecnico, non per un software (la riga "cosa vendiamo e a chi" dice "a tecnici e reti").
**Correzione:** in r.251, r.272 e r.380 scrivere "tetto della spesa per la RTI in Emilia-Romagna e Toscana; la RTI non è
obbligatoria per legge (art. 46 DPR 380; SS.UU. 8230/2019); a Bologna la chiedono i notai dal 2017 per tutti gli atti
(RJ003); in Toscana prassi non verificata; quota reale non verificata". Aggiungere nella sezione "Chi paga" la parte
legale e chi paga per città (RJ012 r.137). **L'idea non cade:** la prassi di Bologna è una prova a favore.

**R2 - medio. Il prezzo minimo è di un altro prodotto.** Scheda r.230-231, r.236; `W2_edilizia_v2.py` r.41. CRIF RES:
450 € è la "Relazione di conformità urbanistica e catastale", che "differisce dalla RTI" (W3023 r.62-66); la RTI (quella
"sempre richiesta") ha l'accesso agli atti: 450 + 200 = 650 € + IVA (r.82-86). Immodoc 490 € è IVA inclusa (W3022
r.38-39). **Correzione:** RTI con accesso agli atti: circa 400 € (Immodoc, netto) - 650 € (CRIF RES) IVA esclusa →
**48-78 M€/anno di tetto** in ER + Toscana (`REV2_W2_verifica.out` r.2-3; `_awk.out` r.2-3); fino a 96-240 M€ ai prezzi
di uno studio fiorentino (800-2.000 €, RJ012 r.132; un solo studio). Scrivere "IVA inclusa" accanto a Immodoc.

**R3 - medio. "12.785 titoli" non sono titoli.** Scheda r.164-165; `W2_edilizia_v2.awk` r.8, r.26-27; `_awk.out` r.13.
W3015 r.89-111: 12.785 è il totale delle pratiche entrate online nel 2018, comprese 3.651 agibilità, 560 depositi
sismici, 500 pareri, 760 "altro". I titoli (CILA + SCIA + PdC) sono 7.159 → **2,22 accessi per titolo**, non 1,25
(`REV2_W2_verifica.out` r.1). La somma delle righe 2018 fa 12.897, non 12.785 (lettura del PDF da ricontrollare).
Inoltre W3015 è una presentazione del Comune sulle "ricadute" della RTI (r.48-50), e i 90 giorni sono "subito dopo
settembre 2017" (r.77-80), cioè dopo il protocollo dei notai. **Correzione:** "15.919 accessi contro 7.159 titoli
(2,2 per titolo); il Comune lega il carico sull'archivio alla RTI; i tempi a 90 giorni sono dopo settembre 2017".
Questo **rafforza** B-progettisti: è una prova che la RTI crea lavoro sull'archivio.

**R4 - medio. 2,0 milioni di accessi in Italia: rapporto di Bologna esteso dove la RTI non si fa.** Scheda r.238-240;
`W2_edilizia_v2.awk` r.28. A Bologna l'accesso agli atti è spinto dal protocollo dei notai (RJ003 r.43-45; W3015
r.48-50, r.77-80); fuori da ER e Toscana non c'è prova che si faccia (Immodoc: "È la verifica che nessuno fa", W3022
r.148; RJ011 r.234). **Correzione:** togliere il numero italiano o scriverlo "solo se tutta Italia facesse come Bologna:
non verificato e improbabile per le fonti lette".

**R5 - medio (idea A). I due modi coincidono in un solo anno; il 2024 e il 2025 sono anni di transizione.** Scheda
r.83, r.114-116, r.142, r.381; `W2_mdr_v2.awk` r.18-20. La scheda spiega il 3,2 del 2024 con "modifiche e pratiche
aperte", ma queste ci sono in tutti e due gli anni. Spiegazione più probabile: il Reg. UE 2023/607 dava i tempi lunghi
solo a chi depositava la domanda MDR entro il 26/5/2024 (dal motore di ricerca, BSI; non letto per intero: RJ013) e
firmava l'accordo scritto entro il 26/9/2024 (RJ014 r.410). I dati lo mostrano: domande da 20.704 (S#8, febbraio 2024)
a 26.497 (S#10, giugno 2024) in 4 mesi (W2005 r.383-405); accordi scritti 6.465 nel 2024 contro 3.904 nel 2025
annualizzato (lettura mia della serie W2005; `REV2_W2_verifica.out` r.6). I certificati del 2025 sono in buona parte
l'uscita delle domande del 2024 (altra annata). Quindi la coincidenza del 2025 può essere un caso, e il 2025 è ancora
gonfiato dalla transizione (fine nel 2027/2028, RJ014 r.404). **Correzione:** "tra 19 e 386 M€/anno nel 2024-2025, due
anni gonfiati dalle scadenze del Reg. 2023/607; i due modi coincidono nel 2025 (1,07), non nel 2024 (3,2); spesa a
regime dopo il 2028: non stimata". Il verdetto "debole" non cambia.

**R6 - medio. Concorrente italiano non citato.** Scheda r.257-259, r.320-321 ("Startup italiane ... non trovate").
Regulor (motore di ricerca: AI che estrae i dati dai PDF dei titoli e ricostruisce la storia dell'immobile; pagina
bloccata, RJ008/RJ008b) e il "Fascicolo Digitale" annunciato da Immodoc (W3022 r.223-225), che è anche un cliente
previsto. **Correzione:** citarli come "da verificare (pagina bloccata)" nella regola severa, e mettere come primo passo
della prova gratuita la verifica di Regulor. Un concorrente prova la domanda: non chiude l'idea.

### B-comuni

**R7 - basso. Velocità storica di Bologna: 13 anni forse troppi.** `W2_edilizia_v2.awk` r.19; scheda r.215. Le domande
del condono 1985 si presentavano dopo il 1985 (fino al 1986-87: **non l'ho verificato**). Con 11-12 anni: 218-338 volte,
non 258-366 (`REV2_W2_verifica.out` r.9-11). La conclusione ("a mano non si fa") non cambia. **Correzione:** dare
l'intervallo 218-366 e dire da quale anno si conta.

**R8 - basso. Finestre di tempo contate in modi diversi.** `W2_edilizia_v2.py` r.23-25: bozza 9/12 contata dalla
scadenza delle domande (0,5 anni), accordo 13/12 dalla prima domanda (2-3 anni), MIT 20 mesi senza spiegare da quando.
**Correzione:** usare lo stesso inizio per tutte, o scriverlo accanto a ogni bozza.

### Idea A

**R10 - basso. TEF è un servizio pubblico sovvenzionabile fino al 100%.** Scheda r.97-99, r.118. Al prezzo ridotto
dell'esempio (2.300 €, W3032 r.119) il mercato è 10-11 M€ (`REV2_W2_verifica.out` r.7-8). È anche un concorrente quasi
gratuito per le PMI. **Correzione:** dirlo accanto ai 104-111 M€.

### Altri

**R9 - basso.** "Servizi a 450-800 €" (scheda r.272) contro "450-900 €" (risposta r.115) e 900 € nel calcolo (fascia
uffici, W3023 r.155). Uniformare dopo R2.

**R11 - basso.** "Il passaggio dal vincolo è più frequente del permesso" (scheda r.170-171): falso nel 2019 (55 contro
76, W3015 r.94, r.98); il 2019 arriva solo a settembre (W3015 r.113-115). Scrivere "in 4 anni su 5".

**R12 - basso (idea D).** Capgemini e Graph AI parlano di tempo di lavorazione ("turnaround", W2029 r.88-91; W2011 r.35),
non di ore di lavoro della persona. Gli 85-450 € a caso presumono che siano la stessa cosa: scriverlo come ipotesi.

**R13 - basso.** "Firma il tecnico abilitato (RTI, asseverazione)" (scheda r.227): nella RTI il tecnico non assevera la
conformità urbanistica; la dichiara il venditore (RJ002 r.32-38). Scrivere "firma la RTI il tecnico; la dichiarazione
nell'atto è del venditore".

**R14 - basso, non verificato.** Il motore di ricerca indica una delega in Parlamento per un "fascicolo digitale delle
costruzioni" con lo stato legittimo estratto in automatico (RJ009 scaricata, ma il testo non c'è). Se diventa legge,
colpisce B-progettisti. Da segnare in "Cosa non ho potuto verificare".

---

## 5. Verdetto per idea

- **A - fascicolo MDR:** "candidato debole" **regge**. Correzioni del giro 1 fatte. Resta R5 (medio: i due modi
  coincidono in un solo anno di transizione) e R10 (basso). **Non pulita.**
- **B-progettisti:** "debole, il più promettente" **regge come posizione in classifica** (unica idea con un servizio
  italiano pagato davvero, e ora con una prova in più: i notai di Bologna chiedono la RTI per tutti gli atti dal 2017,
  RJ003 r.43-45). Ma i numeri e le parole vanno corretti: R1, R2, R3, R4, R6 (medi). **Non pulita.** L'idea non cade.
- **B-comuni:** "debole, condizionato alla legge" **regge**. Stato del condono e regola dei 10 mesi letti bene. Solo R7,
  R8 (bassi). **Pulita** (solo rilievi bassi).
- **C - studi di rete:** **regge**; calcoli identici; nessun rilievo nuovo. **Pulita.**
- **D - farmacovigilanza:** **regge**; solo R12 (basso). **Pulita.**

## 6. Verdetto finale: **NON PULITO**

Nessun rilievo critico o alto. Restano **6 rilievi medi** (R1-R6: cinque su B-progettisti, uno su A) e 8 bassi.
Tutti i calcoli W2 sono riproducibili (14 uscite identiche). Nessuna idea va chiusa: i rilievi chiedono di correggere
numeri e parole. Su B-progettisti le fonti nuove (RJ003, W3015 letta bene) **sostengono** l'idea.

## 7. Cosa non ho potuto verificare
- Regulor: cosa fa davvero e quanto costa (pagina bloccata, HTTP 000).
- Protocollo dei notai in Toscana e "accordo regionale" in Emilia-Romagna (RJ003 r.52): non trovati.
- Data di chiusura delle domande del condono 1985 (per R7).
- La scadenza del 26/5/2024 nel testo del Reg. UE 2023/607: solo dal motore di ricerca (RJ013 non è il PDF).
- Lettura della serie "written agreements" in W2005: ricostruita dall'ordine dei valori, come la scheda per le altre serie.
- Delega per il "fascicolo digitale delle costruzioni" (R14).
