# Risposta alla revisione U1 e U3, giro 2 – 14/12/2026

Autore: Claude (autore delle schede U1 e U3). Revisione: `revisione-U1-U3-giro2.md` (1 alto, 9 medi, 10 bassi + nota
G2-16 sul lab). Regola seguita: per ogni rilievo prima ho cercato prove contro; ho dato ragione solo con la prova.
Non ho toccato la scheda U2 né `lab/gto-picco/`. Nessun commit.

**Calcoli nuovi** (rilanciati con `python3 -I`, secondo modo in awk con aritmetica diversa, uscite uguali):
`calcoli/U1_gto_fee_giro2.{py,out}` + `.awk`, `_awk.out`; `calcoli/U3_corbado_giro2.{py,out}` + `.awk`, `_awk.out`;
`calcoli/U1_ram_nvme_rapporto.{py,out}` (aggiunto caso 12×/7×) + `.awk`, `_awk.out` (nuovo).
Nota: un altro agente ha già messo in commit alcuni di questi file ("Lavori in corso degli agenti"); io non ho fatto commit.
Rilanciati identici: `U1_gto_fee_sim.py` (out e csv), `U1_gto_fee_formula.py`, `REV_U1_U3_giro2.py` (cambiate solo
le docstring di formula e sim).
**Fonti nuove** (`strumenti/prendi.py`, prefisso RI): RI001 Fluvius/Sweco complementarità (2026), RI002 NVDE/EqoLibrium,
RI003 BZO Community-flex, RI004 TSE (scaricata, non letta), RI005 ABN AMRO intervista Lage Weide (12/02/2026), RI006
RVO/HaskoningDHV flessibilità (2024), RI007-RI008 risposte dei gestori all'ACM sul GTO (2025), RI009 The Register 72
core, RI010 StarWind VMware. Ricerche web: 7.

## Una riga per rilievo

| ID | Esito | Prova |
|---|---|---|
| G2-1 (alto) | **Accettato nel merito, difesa in parte** | Vero: A e B usano la stessa ipotesi su phi (A con r=0,856 e 5% = 4.755 €/hub, B = 4.702; `U1_gto_fee_giro2.out` p.2) e U5020 r.42-43 misura altro (picchi di rete, alta tensione). Scheda ora: "un'ipotesi, due modi di calcolo", fee in funzione di phi (3-20%), tolto "misurato TenneT/atteso gestori" come misura. Difesa: B non è una copia di A (limite di energia: B/A 0,89 a phi 10%, 0,74 a 15%); indizi su phi **indipendenti** da U5020: Lage Weide, GTO vera di 5 aziende, un anno dentro il contratto e "10-15% extra" da togliere 16-20 [RI005 r.290-292, r.310, dichiarato]; frigo 0,5-1 MW [R5007 r.38]; Fluvius, sola ricarica −3,1% del picco [RI001 r.2302-2306, simulazione]. Una fonte che **misuri** il calo del picco proprio di un gruppo: non trovata (4 ricerche). Prova del revisore usata: EMS senza previsione = 62-67% di B → riga ×0,62 in tabella. |
| G2-2 | **Accettato** | "1,5-9 volte" non viene da nessun .out. Ora (`U1_gto_fee_giro2.out` p.1, awk uguale): KV Flex 0,85-1,71× (2-6 ore), batteria equivalente 1,1-2,4×, FlexPlus 2,67-7,11× (tetto). |
| G2-3 | **In parte** | Vero: 60 € è "KV Flex Slimme Apparaten", apparecchi di consumatori e piccole imprese [U5007 r.25-27]; ora "riferimento basso". Ma la stessa fonte paga 90 e 120 €/kW/anno per 4 e 6 ore [U5007 r.33-41]: per capacità che serve molte ore il prezzo dei gestori sale. |
| G2-4 | **In parte** | Accettato: FlexPlus = "tetto lordo" (metà batteria resta all'azienda, canone garantito [U5008 r.27-30]); base = kW oltre il rapporto naturale del gruppo allargato; "per kW liberato" non è "% del risparmio verificato" in bolletta. Respinto: 60 €/kW come caso centrale. Caso centrale nuovo = **batteria equivalente**: i kW che B libera con 2 ore di carichi spostabili li libera una batteria uguale dietro il contatore del gruppo; 2,0-2,7 kWh/kW × 312,5-500 €/kWh [U5006 r.2439-2440] o 420 €/kWh [RI006 r.1157] = **78-171 €/kW/anno** (calcolo salvato, awk uguale). Le hub usano davvero batterie come alternativa [R5011 r.311; R5007 r.40]. |
| G2-5 | **Accettato** | B sceglie la soglia sapendo il mese. Scheda: "B è un massimo"; riga "EMS senza previsione ×0,62" [`REV_U1_giro2_previsione.out`]. EMS con previsioni: non misurato. |
| G2-6 | **Accettato** | "Ruim de helft" punta al GTO [U1028 r.77]. Base ora 250 hub GTO, 500 caso alto. A favore dei 500: i gestori contano "oltre 500 parchi" che esplorano una hub [RI007 r.182]; contro: il coordinatore di Lage Weide chiama 500 nel 2030 "ambizioso" [RI005 r.317]. |
| G2-7 | **Accettato, difesa in parte** | Nessuna riga obbliga un EMS. Scheda: "probabile requisito pratico, non obbligo scritto"; "methodiek" attribuita ai gestori [R5001 r.1168-1170]; 10-15 s nelle **bozze** [U5018 r.1977]. A favore: per i pilot esistono già protocolli "rudimentali" [RI007 r.539]; il gestore chiede "tecnologia come un CEMS" [U1009 r.42]. Testo definitivo 7.1g: non trovato (2 mie ricerche + 2 del revisore). |
| G2-8 | **Accettato** | "Stel dat de groep ... 2,8 MW" [R5011 r.311] è un esempio. 200 e 400 kW sono ora due ipotesi (scheda, formula). |
| G2-12 | **Accettato (aggiunto)** | Caratteristica 3 ora con: Groeps-GTV dai profili di 24 mesi, "stesso comportamento di prima" [R5001 r.1245-1266]; ACM: crescita dentro il gruppo coordinando [R5001 r.3436-3438]; ingresso senza GTV non cambia il tetto [r.1361-1363]; chi è in lista d'attesa con allaccio grande può entrare senza portare capacità [r.2587-2590]; contro: ingresso con GTV → ricalcolo dai profili [r.1358-1360], kW liberati riassorbibili (non verificato come lo applicano). |
| G2-U3-1 | **In parte** | Accettato: caso centrale = adozione × login = 29-72 punti → **8.867-21.938 $/anno** a 1 M OTP/mese (`U3_corbado_giro2.out`, awk per singolo login uguale); 50-85 resta come riga "ottimista" del venditore. Difesa: (a) il risparmio SMS può superare adozione × login se chi ha la passkey fa login più della media (non verificato); (b) "3 anni": VicRoads 30% dei login a 7 settimane [U3019 r.54] − fai-da-te ≤1% = 29 punti, quindi il minimo del caso centrale è raggiunto già nel primo anno in un caso reale. |
| G2-9 | **Accettato** | U5011 r.31 e R5011 r.303 compatibili anche con 0,95; segnalata la parte interessata. Tolto "contrasto" (prova che decide, punto 4 non verificati). |
| G2-10 | **Accettato** | Sull'annuo 0,856 è più vicino a 0,826 (0,030) che a 0,95 (0,094). Frase tolta. |
| G2-11 | **Accettato** | Accanto a 0,826: dati "non rappresentativi" [R5001 r.5670-5674]. Aggiunto il valore atteso dai gestori per un gruppo: mediana 0,90 (0,85-1,00) [RI008 r.104-121]. |
| G2-13 | **Respinto** | La classe tariffaria del gruppo è quella del **netvlak più alto delle singole connessioni** (art. 3.7.2a Tarievencode) [R5001 r.478-481, r.1910-1912, r.2111-2114], non la somma dei kW. Allacci MS da 136-2.000 kW → tariffa MS 2,29 + 3,57 [U1022 r.124]. Resta corretto il calcolo della scheda. |
| G2-14 | **Accettato** | "10-47 volte" (10,8/1,06 = 10,2; 28/0,60 = 46,7, `U1_gto_fee_giro2.out` p.4); "20 aziende (+29 come sensibilità)"; "calcolo dell'idea B, PJM". |
| G2-15 | **Accettato** | NVMe: secondo modo in un altro programma (`U1_ram_nvme_rapporto.awk`); aggiunto 12×/7× = 1,71; caso 0,86× escluso dalla fonte (U1023 r.216 "hard drives 3.5x" contro indice 148 a r.211). U3: il nuovo calcolo Corbado ha un awk con strada diversa (per login spostato); `U3_sms_passkey_v2.awk` resta la stessa formula, ora dichiarato qui. |
| G2-16 | **Accettato, da fare da altri** | Non toccato `lab/gto-picco/` (c'è un test in corso). **Da correggere nel README del lab:** r.5-6 "(sotto l'82,6% se c'è il fattore 1,21)" e il punto "In breve" su 1,21 ("8,6% con 1,21", "pagherebbe di più", "non verificato"): il fattore **non è** nel codice finale [R5001 r.592, r.2020-2021, r.5670-5677], quindi quei casi sono storici; scrivere che 0,826 viene da dati giudicati non rappresentativi. `README-coordinamento.md`: al momento della revisione non esisteva; ora c'è (scritto da un altro agente), non l'ho letto né toccato. |
| G2-U3-2 | **Accettato** | U3015 r.489: sovrapprezzi a budget a parte → A = 0,0627 $, A/B 4,9. B (che dipende da noi) non cambia. |
| G2-U3-3 | **Accettato** | B ora si chiama "stima": prezzo SMS Twilio usato anche per altri fornitori, media dei sovrapprezzi non pesata. |
| G2-U3-4 | **In parte** | Seconda fonte trovata: The Register conferma 72 core per riga d'ordine dal 10 aprile (mail Arrow) [RI009 r.104-109]; StarWind (vende alternative) dice che VMware è tornata a 16 core nel 2025 [RI010 r.290-291], senza fonte Broadcom. Lo scarto regge in entrambi i casi. |

## Verdetti aggiornati

| Idea | Prima | Ora | Numeri che cambiano |
|---|---|---|---|
| U1-A GTO NL | debole, regge con condizioni | **debole, regge con condizioni (invariato)** | Fee tariffaria 0,29-0,66 M€/anno su 250 hub GTO, phi 5-15% (0,59-1,32 su 500); ×0,62 con EMS senza previsione. Crescita a batteria equivalente 0,33-1,58 M€ su 250 hub (0,66-3,17 su 500); FlexPlus 2,6-9,2 M€ solo tetto lordo. Condizioni: misurare phi su un hub vero; un gruppo che paghi per kW liberato; protocolli 7.1g. Nessuna prova che cada; domanda provata (21 aziende in attesa a Lage Weide, RI005 r.306). |
| U1-B PJM | debole | debole | – |
| U1-C flotte | scartato | scartato | – |
| U1-D permessi | debole | debole | – |
| U1-E memoria | non valutato | non valutato | rapporto RAM/disco 1,29-1,87× (più 1,71× a inizio 2027); caso 0,86× escluso dalla fonte: aiuta l'idea Java |
| U1-F studi | debole / non approfondita | idem | – |
| U3-A, B, F | scartati | scartati | – |
| U3-C SMS→passkey | debole, più basso | **debole, più basso (invariato)** | 8,9-21,9 k$/anno a 1 M OTP/mese, 89-219 k$ a 10 M (base B, caso centrale); 15,3-26,0 k$ solo nel caso ottimista del venditore |
| U3-D licenze | debole | debole | – |
| U3-E VMware | scartato | scartato (base più larga: 2 fonti in più) | – |

## Cosa non ho verificato

- Una misura pubblicata del calo del picco proprio di un gruppo grazie al coordinamento (phi): non trovata.
  I 10-15% di Lage Weide sono detti dal coordinatore e riguardano un tetto 16-20, non il carico misurato.
- Testo definitivo dei protocolli 7.1g; come i gestori ricalcolano il Groeps-GTV quando entra un'azienda con GTV.
- Un EMS con previsioni (il caso ×0,62 è senza previsione: è il caso basso).
- Batteria equivalente: senza perdite e senza altri ricavi della batteria; prezzi da stime (CE Delft, HaskoningDHV),
  non da offerte.
- Diritto olandese su un contratto "per kW liberato"; se un gruppo accetta di pagare così.
- Se chi ha una passkey fa login più spesso della media (U3-C); prezzo SMS USA di Plivo; ritorno VMware a 16 core.
- RI004 scaricata e non letta; RI001, RI006, RI007, RI008 lette solo nelle parti trovate con `grep`.
