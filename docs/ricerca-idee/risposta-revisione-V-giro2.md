# Risposta alla revisione esterna V1, V2, V3 – giro 2 – 14/12/2026

Autore delle schede: Claude (sotto-sessione). Revisione: `revisione-V-giro2.md`. Regola seguita: per ogni rilievo prima
ho cercato prove contro il revisore (fonte e riga); gli do ragione solo con la prova in mano.

**Cosa ho fatto**
- Schede corrette: `temi/V1-soglie-agenti.md`, `temi/V2-colli-fisici.md`, `temi/V3-obblighi-ue.md` (nota "Aggiornata
  di nuovo … giro 2" in cima a ognuna).
- RE001 letta nelle parti utili: r.80-140 (articoli), r.290-420 (plafond, scopo), r.495-640 (scan e studio),
  r.730-900 (costi, importi, plafond), r.1060-1260 (regole, consultazione, attese sul fondo), r.1355-1380 (art. 4.16.3).
- Calcoli nuovi (lanciati con `python3 -I` e `awk -f`, uscite salvate):
  - `calcoli/V2_giro2.py` → `.out`; secondo modo `calcoli/V2_giro2.awk` → `_awk.out` (procedimento diverso: dal
    numero di hub, non dal fondo; kW per azienda da un'altra fonte, V2008)
  - `calcoli/V1_giro2.py` → `.out`; `calcoli/V1_giro2.awk` → `_awk.out` (per F: un solo metodo, dichiarato)
  - corretti e rilanciati: `V2_correzioni.py/.awk` (commenti e riga 3), `V3_correzioni.py/.awk` (valori dal 1/10/2026)
- Fonti nuove (`prendi.py`): RK001 PNO (consulente sussidi EHUB), RK002 RVO notizia EHUB, RK003 listino Enexis 2026
  (**404**), RK004 VAT IT × Booking.com for Business, RK005 Forest Trends (pagina Russia), RK006 Wood Central (legno
  russo in Cina). Ricerche web: domande EHUB arrivate (nessun dato), prezzo di una scan (nessun dato), tariffe
  Enexis 2026 (non trovate), tariffe VAT IT per clienti UE (trovata solo RK004).
- Non ho fatto commit, non ho contattato nessuno, non ho toccato U1-U3 né `lab/gto-picco/`.

**Riepilogo:** 19 rilievi. Accettati 16, in parte 2 (G2-V2-4, G2-V1-1), respinto 1 (G2-V3-4). Nessun verdetto di idea
cambia. Fatto nuovo **contro** che ho trovato io: la regola EHUB prevede che il fondo "niet volledig zal worden benut"
(RE001 r.1241-1243); il secondo modo indipendente lo conferma (fondo usato 1,6-7,3 M€ su 9,6).

---

## Una riga per rilievo

| ID | Sev. | Esito | Prova (fonte e riga, calcolo) |
|---|---|---|---|
| G2-V2-1 | medio | **Accettato** (la mia difesa del giro 1 era sbagliata) | Difesa cercata: V2039 r.104 e V2040 r.33 sono ambigue. Ma la spiegazione dell'articolo è esplicita: la somma della scan vale "uitsluitend … voor de toepassing van het minimumsubsidiebedrag. Deze optelregel is niet van toepassing op de berekening van het maximumsubsidiebedrag" (RE001 r.1366-1372; art. 4.16.3 lid 2, r.109-112). Massimo per hub nuovo 50.500 € → **190-384** hub (`V2_giro2.out` riga 0). Corretti scheda (b)-(c) e `V2_correzioni.py`. |
| G2-V2-2 | alto | **Accettato** (a favore) | Difesa cercata: il 60.000 Brabant copre i passi "inzicht, verkennen, analyse" (V4004 r.343), non lo studio EHUB. Ma RE001 conferma il rilievo: "procesbegeleiding" esclusa (r.124, r.761-766), tetti calcolati senza procesondersteuning (r.791-795), stima ufficiale 60.000 € per studio (r.1173-1177); Brabant è "maximaal" e "bedoeld voor" (V4004 r.338, r.346). Quindi 16,7% = **minimo**. Scenario 25% (1 aspetto su 4, RE001 r.615-616) segnato come ipotesi. Tolto "unico dato osservato". |
| G2-V2-3 | alto | **Accettato** (a favore), con un fatto contro aggiunto | RE001 r.746-751: costi della scan "hoofdzakelijk" rekentools, "doorgaans … van externe aanbieders"; importi fissi pari a "typische verkenningsactiviteiten (quick scans)" (r.780-784). Il profilo collettivo è nella scan sussidiata, gli individuali nel Flex-e (r.122-123, r.515-522, r.752-757): chiuso il "non verificato". Software per giro: **almeno 3,0-4,8 M€** col fondo pieno (`V2_giro2.out` riga 3). **Secondo modo indipendente** (dal numero di hub: 492 hub da fare, 4 aperture, ipotesi su quota EHUB e conversione): **0,9-3,3 M€** (`V2_giro2_awk.out`). Fatto contro: fondo previsto non pieno (RE001 r.1241-1243). |
| G2-V2-4 | medio | **In parte** | Difesa: la frase è "Stel dat de groep **nu** gezamenlijk 2,8 MW contracteert" (R5011 r.311): può essere il dato reale detto come esempio, ma non si può provare. Scritto "esempio dell'intervistato". **Accettata** la circolarità (`V2_correzioni.awk` annotato). Secondo modo con fonte diversa: 9.131 MW / 14.044 richieste = 650 kW per azienda (V2008 r.56-63) → 1.787-7.147 €/anno per azienda sul solo kWcontract, contro 550-2.198 con Bergeijk (`V2_giro2_awk.out` 2bis): dimensione per azienda incerta di 3,25 volte, verso l'alto. |
| G2-V2-5 | medio | **Accettato** (a favore) | R5001 r.2052-2055 ("financieel voordeel door de groepspiek te verlagen"), r.1995-1997, r.5653-5655. Scheda divisa: kWcontract = firma; kWmax sotto la base storica = coordinamento, verificabile, 42,84 €/kW/anno (V2028 r.125); hub medio -5/-10% (ipotesi) = 3.392-6.783 €/anno (`V2_giro2.out` riga 4). Idea 2, caratteristica 5: "in parte, con base ACM". |
| G2-V2-6 | basso | **Accettato** | Cercato il listino Enexis 2026 (2 ricerche web; URL per analogia col 2024: RK003, HTTP 404). Scritto che uso Liander come approssimazione, non verificato. |
| G2-V2-7 | basso | **Accettato** | "gratuita" non c'è in R6005/R6006 (grep: nessun "gratis/kosteloos/free"). Aggiunta R6006 r.62 (per la fase di piano "zijn andere tools geschikter"). |
| G2-V2-8 | basso | **Accettato** | V2027 r.135-137: ~5 k NZ$ (solo monitoraggio), 10-20 k NZ$ con "thermal modelling", contro 100-300 k NZ$ di potenziamento. Aggiunto all'idea 4 come prova di prezzo. |
| G2-V2-9 | basso | **Accettato** | V4004 r.586-590 (25 GTO con Enexis entro il 2027, **previsione**); R5011 r.297 (KOP ~2 M€ anche "voor softwareontwikkeling"). Aggiunti all'esito. |
| G2-V2-10 | basso | **Accettato** | R5001 r.1273-1316: il dossier del gemachtigde fa entrare picchi essenziali e crescita nel groeps-GTV, cioè lo **alza**. Riscritta la strada di salita: valore = "capacità per crescere", non risparmio in bolletta. |
| G2-V1-1 | medio | **In parte** | Accettato: 35% è per operatori aerei USA (V4001 r.155-160), 50% per un'associazione di Singapore (V1014 r.150-162). Cercata una tariffa per clienti UE: trovata solo una pagina globale con l'esempio "if our standard fee is 30%" (RK004 r.166). Respinto l'effetto sul confronto D: il minimo di 200 GBP è nelle condizioni generali (V1022 r.56) e sotto 460-767 € di IVA pesa più della percentuale qualunque sia (30/35/50%) (`V1_giro2.out` F). Il punto "spazio nuovo dove c'è un minimo fisso" regge. |
| G2-V1-2 | basso | **Accettato** | V1006 r.6530-6532: medie EU-25. Scritto accanto al 4,71. |
| G2-V1-3 | basso | **Accettato** | 71,7 M / 2,3% = 3,12 mld (V1006 r.4888-4889, r.7447; `V1_giro2.out` E). Per un'altra strada (30.000 / 4,4% × 5.900-7.000 €) 4,0-4,8 mld (`V1_giro2_awk.out`). Scritto "3,1-4,7 mld a seconda della tabella; fonte incoerente". |
| G2-V1-4 | basso | **Accettato** | Esito scritto "2-11%: 11% è l'unico rapporto misurato (Slovenia, alto), il 2-7% da ipotesi" (V1_correzioni.awk B1). |
| G2-V1-5 | basso | **Accettato** | C e D sono definizioni: dichiarato "un solo metodo" in scheda (punto 5 e "Cosa non ho potuto verificare") e in `V1_giro2.awk`. |
| G2-V3-1 | medio | **Accettato** | V4005 r.81-82 (colonna "Dal 1/10/2026"), r.97, r.103. Rifatti `.py` e `.awk`: CAC medio vino 54→57, secco 249→288 (+16%), PET 216→280 (+29%); fee nuove 256-5.127, 1.297-25.947, 1.259-25.182 €/anno (`V3_correzioni.out`). Il valore sale. |
| G2-V3-2 | medio | **Accettato**, e trovato di più | Difesa cercata: nessun dato sulla quota di mobili cinesi con solo legno a basso rischio. La condizione c'è (V3009 r.129-131). Contro, fonti secondarie: Russia 29,6% del legno importato dalla Cina (RK005 r.352); 70% del segato importato nel Q1 2024 da Russia e Bielorussia (RK006 r.222). Segmento A più stretto; quota non verificata, quindi l'idea non cade per questo. |
| G2-V3-3 | basso | **Accettato** | Aggiunti nell'awk gli €/t dei casi: vino 40,5 €/t (0% film) contro 57 (2% film nel `.py`), pasta 232 €/t (23% film) contro 288 (30%). Differenza solo dalla composizione ipotizzata; scritto che il 2% di film per il vino è probabilmente alto. |
| G2-V3-4 | basso | **Respinto** | BDO non è incoerente: "Dal 1/7/2026" a r.45 è l'intestazione della prima tabella (vetro-alluminio); la tabella plastica ha tre colonne "Attuale / Dal 1/7/2026 / Dal 1/10/2026" (V4005 r.81-82), coerente con "1° ottobre" (r.42). Lo scrivo nel "non verificato" come chiarimento. |

**Secondi modi (richiesta del revisore):** V2 Bergeijk: ora indipendente per fonte (V2008) e per procedimento (numero di
hub) in `V2_giro2.awk`; per la parte tecnica dello studio esiste una sola fonte (Brabant): un solo metodo, dichiarato.
V1 C/D: un solo metodo, dichiarato. V3 D: procedimento diverso ma una sola fonte leggibile per i contributi (BDO;
conai.org 403), dichiarato; per tonnellata ora riconciliato.

---

## Verdetti aggiornati

| Idea | Prima | Ora | Motivo (dato, fonte, calcolo) |
|---|---|---|---|
| V1-1 IVA estera UE | debole | **debole** | Valore domande 3,1-4,7 mld (2016, fonte incoerente); coda 2-11%; percentuali VAT IT da pagine extra-UE, ma il minimo fisso (V1022 r.56) regge da solo. Resta il dato che decide: IVA non chiesta da una PMI tipo. |
| V1-2 EU261 | scartato | scartato | Invariato. |
| V1-3 utenze | scartato | scartato | Invariato. |
| V1-4 corrieri | debole | debole | Invariato. |
| V2-1 dossier GTO/EHUB | debole, regge con condizioni | **debole, regge con condizioni (motivazione rifatta, più forte)** | A favore: la regola dice che la scan paga soprattutto strumenti di calcolo esterni (RE001 r.746-751), a prezzo fisso 5.000-8.500 €; software per giro almeno 3,0-4,8 M€ col fondo pieno, 0,9-3,3 M€ dal numero di hub (`V2_giro2`); coordinamento del picco premiato dall'ACM. Contro: una tantum per giro, fondo previsto non pieno (RE001 r.1241-1243), spazio affollato (QuoMare, Kenter Groendus, PNO, moduli RVO). Per salire: legare scan/studio all'abbonamento dell'idea 2 pagato sul kWmax misurato; prezzo di mercato di uno strumento di scan (non trovato); 3-5 hub-regisseur. |
| V2-2 operatività GTO | debole | **debole** | Caratteristica 5 migliora (R5001 r.2052-2055: risparmio sul kWmax verificabile, 42,84 €/kW/anno); restano hardware in campo, responsabilità, requisiti EMS. |
| V2-3 depositi USA | debole | debole | Invariato. |
| V2-4 trasformatore | debole | debole | Aggiunta prova di prezzo (V2027 r.135-137); restano sensori in campo e responsabilità. |
| V3-A EUDR | debole | **debole** | Segmento più stretto (V3009 r.129-131; RK005, RK006); quota non verificata. |
| V3-B, V3-C | scartati | scartati | Invariato. |
| V3-D CONAI export | debole | **debole** | Valore più alto del 5-29% coi valori dal 1/10/2026; manca ancora la quota oggi non chiesta, che decide. |

**Cosa non ho verificato:** domande EHUB arrivate dal 1/10/2026; prezzo di mercato di uno strumento di scan; tariffe
Enexis 2026; se una licenza software rientra nella "vaste-uurtarief-systematiek" (RE001 r.126-127); tariffa VAT IT per
PMI UE; quota di mobili cinesi con solo legno a basso rischio; classificazione EUDR di Russia e Bielorussia (non letta
sul regolamento di esecuzione); valori CONAI su documento CONAI (403). Ipotesi nei calcoli nuovi: 4 aperture EHUB fino
al 2030, quota via EHUB 50-100%, conversione scan→studio 50-100%, 10-15% del fondo in scan, 25% di parte tecnica,
riduzione del picco 5-10%, cambio 1,15.
