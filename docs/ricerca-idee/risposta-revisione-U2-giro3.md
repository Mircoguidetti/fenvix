# Risposta dell'autore alla revisione esterna di U2 - giro 3 (14/12/2026)

Autore: Claude (sotto-agente, autore della scheda U2). Revisione: `revisione-U2-giro3.md` (3 alti, 4 medi, 5 bassi).
Scheda corretta: `temi/U2-olix-architetture-storiche.md` (versione 4, riassunto in cima). Niente commit.
Regola seguita: per ogni rilievo **prima ho difeso** (testi interi delle decisioni CBP, 19 CFR, Federal Register,
prassi); ho dato ragione solo con la prova in mano. Non sono un avvocato; un parere legale non c'è. Nessun ruling
chiesto: serve il "sì" di Mirko.

## In breve

- **12 rilievi: 9 accettati, 3 in parte (A1, A2, M1), 0 respinti.** Nessuno chiude V1a.
- **V1a: aperta, la decide un ruling.** Le decisioni contrarie (114199, 115248, H068278, H350722) trattano **servizi fatti
  da un'altra persona** o **strumenti che decidono i dati**; nessuna tratta uno strumento usato dal personale
  dell'importatore. La linea di CBP, con parole sue: "an unlicensed entity cannot decide what data should appear on an
  entry" (J3036:268-269). Il punto aperto è uno: se la logica di calcolo e di controllo scritta da noi sia "decidere i
  dati". Proposta la **condizione 7** e scritta la domanda del ruling (bozza sotto, da NON inviare).
- **Fonte nuova sul mercato V1a:** regola finale CBP "Modernized Drawback" (Federal Register 2/8/2018, RM003): CBP
  ipotizza **290** richiedenti con un proprio sistema ACE di drawback (5% dei 5.790 richiedenti elettronici). È
  un'ipotesi, non un conteggio. Se tutti comprassero: 2,6 M$/anno (costo CBP 9.000 $/anno) o 7,3-43,5 M$/anno (listino
  di un venditore). Mercato V1a **non stimabile con un numero solo**; criterio 4 **non dimostrato**.
- **Quota delle pratiche per tipo:** nessun dato ufficiale (GAO-20-182 bloccata, 403). Indagine KPMG 2018 su 42
  aziende: sostituzione e "direct identification" usate entrambe da circa 4 aziende su 10 (RM007).
- Calcoli rilanciati con `python3 -I` e `awk -f`: **8 su 8 identici** ai `.out` (mercato_software aggiornato).

## Rilievi (una riga ciascuno)

| # | Esito | Prova e correzione |
|---|---|---|
| A1 | **in parte** | **Accetto:** 114199 ("The fact that the client will sign and file them is immaterial", J3037:69) e 115248 (controllo di "duty amounts" prima dell'invio = customs business, RH008) aggiunte alle prove contro; tolto "tutti i casi contrari riguardano lavoro per altri" (falso per H350722, J3036:271-276); la condizione 1 "da sola non basta". **Difendo:** (1) "contrarie quando il software sceglie i dati" è la sintesi di CBP stessa: "an unlicensed entity cannot decide what data should appear on an entry" (J3036:267-269) e holding "tool that identifies what data will appear" (J3036:514-515); (2) "nessuna condizione risponde a 114199" non regge: 114199 riguarda un consulente che lavora sulle pratiche, consiglia e parla con CBP (J3037:55-57, 69-72), cioè proprio ciò che vieta la condizione 4; (3) 115248 riguarda il personale di **un'altra società** che fa il controllo (RH008, FACTS), e dice che il controllo "may only be performed by the importer": vale **a favore** del controllo fatto dal personale dell'importatore. Che uno strumento scritto da noi equivalga a "help clients to prepare": nessuna fonte lo dice né lo esclude → **aperta, la decide un ruling**. Riassunto in cima riscritto. |
| A2 | **in parte** | **Accetto:** 190.14 "is not applicable" alla sostituzione (U6018:12-20); "le regole le fissa la legge" ora vale per le pratiche con metodo contabile; "l'ottimizzazione non è un vantaggio" ristretto. **Difendo:** anche nella sostituzione la legge fissa requisiti (8 cifre, 5 anni, non usata) e **calcolo** ("per unit averaging", "99 percent of the lesser of": RM004 190.32(a)-(b); RM005 190.22(a)(1)); libera resta solo la **designazione** (U4014:14), che con la condizione 2 fa il personale dell'importatore. Regola equivalente a 190.14 per l'ordine di designazione: **non trovata** (parte 190 non letta tutta). Quota per tipo: nessun dato ufficiale; KPMG 2018 (n=42, risposta multipla): Unused Direct ID 43%, Unused substitution 40%, Manufacturing Direct ID 19%, Manufacturing substitution 29% (RM007) - quote di aziende, non di pratiche. Prova tecnica (b) estesa alla sostituzione. |
| A3 | **accettato** | Contraddizione vera e dichiarata nella scheda. Difesa parziale: una parte della logica non è una "decisione" ma legge (formule di 190.22/190.32) o formato CBP uguale per tutti i software ABI. **Condizione 7** (nuova, da verificare): nel nostro codice solo (a) requisiti e formule di legge, ognuno con la norma citata, e (b) controlli di formato CBP; ogni altra regola la scrive o approva per iscritto il personale dell'importatore; il software segnala, non corregge codici o importi (RH008); codice leggibile dal cliente. Con la condizione 7 il valore scende (escono i controlli su classificazione e valore). Software open source o "strumento generico": nessuna fonte dice che cambi l'esito (**non verificato**); H350722 guarda a chi ha sviluppato la matrice (J3036:282-285), non alla licenza del codice. Domanda principale del ruling scritta sotto. |
| M1 | **in parte** | Accetto: tolto "solo"; scritto che 114654 riguarda dichiarazioni d'importazione, fatti "rather vague" (U6002:56), funzione del software non esaminata; aggiunto il riassunto CBP a favore "may provide ABI software to clients" (U4017:82) e l'uso contro in H068278 (U4017:84-88); citato RH006. Difendo solo che resta una prova a favore (U4017:82 è di CBP). |
| M2 | **accettato** | Tolto "basso perché valeva il vecchio regime". Ricalcolato: GAO 1,34 mld $/anno = 107% del chiesto 2018 (py per giorni; awk per mesi 1,333); stima CBP / GAO = 2,17 (awk 2,18), differenza non spiegata. Il secondo modo indipendente è la fonte (GAO contro CBP), non le ore. `U2_mercato_software.*` sez. 1. |
| M3 | **accettato** | Tolto il "tetto 63-377 M$" (conta i broker, fuori riga). Tolto il canone 10 k$ senza fonte (al suo posto il costo CBP 9.000 $/anno, RM003:3332-3334). "0,25-1,5 M$ ogni 10 clienti" ora è "esempio, non stima". Difesa trovata: un numero ufficiale sui possibili clienti (ipotesi CBP 290, RM003:3327-3329, 3352-3362) e un secondo prezzo da altra fonte: V1a 2,6 M$/anno (prezzo CBP) o 7,3-43,5 M$/anno (listino) se tutti comprassero; sul numero di clienti nessuna seconda fonte. Criterio 4 "non dimostrato". |
| M4 | **accettato** | V3 riformulata: "copia completa degli archivi, senza filtri legati al drawback, al cliente o al suo broker; prezzo fisso" (R4008: "purchasing, inventory and sales databases", analisi "solely" del broker; RH008: "gathering of the information" = customs business). Tolto U6002:60 dai pro (vale per "completed entry transactions"). |
| B1 | **accettato** | "rare" citato da U2033:215; U4004:253 resta per privilegi, cauzione, personale. |
| B2 | **accettato** | 19 CFR 143.1(a)(3) aggiunto ai pro, con il limite (non dice dove finisce il "data processing") (U4013:27). |
| B3 | **accettato** | Citato RH006 (testo ufficiale CBP di 114654, "revokedBy" vuoto); tolto il limite "sito terzo". |
| B4 | **accettato** | Citato J3036:422-423 ("on behalf of others"); resta "deduzione mia, non decisa da CBP" (J3036:426 dice "licensed person"). |
| B5 | **accettato** | Sfumatura su H068278 scenario 2 aggiunta (inseriscono broker/spedizionieri canadesi; U4017:64). |

## Verdetto aggiornato (idea A)

- **Forma scritta (noi prepariamo, un broker firma, %): scartata.** Invariato (R4001:26; J3037:69; R4004:17).
- **V1a: aperta, la decide un ruling.** Più debole della versione 3: le prove contro sono quattro decisioni vicine, ma
  nessuna sul caso "strumento usato dal personale dell'importatore che presenta da sé"; a favore 114654 (U4017:82),
  143.1(a)(3) e la prassi (venditori di software di drawback; elenco CBP dei venditori ABI bloccato). Valore stretto
  (grandi importatori con ufficio doganale; con la condizione 7 escono i controlli su classificazione e valore).
  Mercato non stimabile con un numero solo (2,6-43,5 M$/anno se tutti i 290 dell'ipotesi CBP comprassero).
- **V1b:** aperta, la più debole. **V2:** aperta, debole (0,23-0,51 M$/anno). **V3 riformulata:** aperta solo come
  "copia completa senza filtri", debole. **V4:** fuori riga.
- Nessuna forma chiusa senza prova. **La decisione resta a Mirko.**

## Bozza della richiesta di ruling (19 CFR 177) - DA NON INVIARE senza il "sì" di Mirko

Note per Mirko: la può chiedere chi ha "a direct and demonstrable interest" (U6017:44): il fornitore del software.
Richiede un nome, un indirizzo e fatti veri; il contenuto dei controlli di formato CBP (CATAIR drawback, U6005) non
l'ho verificato. Il testo va in inglese.

> **Subject:** Request for binding ruling - meaning of "customs business", 19 U.S.C. 1641(a)(2); drawback software
> licensed to a claimant that files its own drawback claims.
>
> **Requester:** [nome e indirizzo della società], an unlicensed software developer [luogo da indicare]. To the best of
> our knowledge, the issue is not pending before CBP or any court.
>
> **Facts (prospective transaction).** We would license software to a U.S. importer-exporter ("Claimant") that holds
> its own drawback privileges and bond and files its own drawback claims through its own ABI connection, solely on its
> own account (19 CFR 111.2(a)(2)(i)). No broker is involved. The software:
> 1. reads only data the Claimant already has: its own filed entry summary data, its own export data, and its own
>    inventory records; it does not extract data from invoices or other unstructured documents;
> 2. contains only (a) the eligibility requirements and refund formulas stated in 19 CFR part 190 (for example, the
>    8-digit HTSUS substitution standard, the 5-year limit, per-unit averaging and "99 percent of the lesser of" under
>    19 CFR 190.22 and 190.32, the accounting methods of 19 CFR 190.14), each linked to the regulation, and (b) the
>    format validations published by CBP for drawback filers;
> 3. contains no default choices. Every choice that changes a claim (drawback provision, accounting method, which
>    imports to designate and in what order, which exports to include) is written or approved in writing by the
>    Claimant's own employees inside the software, and the software applies it;
> 4. flags data that fails (a) or (b) but does not change HTSUS numbers, values or duty amounts; the Claimant's
>    employees decide any correction;
> 5. runs [on the Claimant's own systems / on our servers - indicare].
> Our personnel do not configure rules for the Claimant, do not review or advise on any particular claim, and do not
> communicate with CBP on the Claimant's behalf; they may give general training on drawback and on the software.
> The fee is [a fixed annual fee / a fixed pilot fee followed by a percentage of the annual savings - indicare].
>
> **Questions.**
> 1. (Main) On these facts, is the developer conducting "customs business" under 19 U.S.C. 1641(a)(2), or is the
>    preparation of the claim performed by the Claimant on its own account, the software being a tool used by the
>    Claimant's employees (compare HQ 114654; HQ 114199; HQ 115248; HQ H068278; HQ H350722)?
> 2. Does the answer change if the software runs on the developer's servers rather than on the Claimant's systems?
> 3. Does the answer change if, for substitution claims, the software offers a list of designation orders (for
>    example first-in-first-out, or highest duty first) from which the Claimant's employee must select one, instead of
>    the employee writing the rule?
> 4. Does the answer change if the fee is a percentage of the Claimant's verified annual savings rather than a fixed
>    fee?

## Calcoli e fonti

- `calcoli/U2_mercato_software.py` e `.awk` (versione 4): sez. 1 (M2) e sez. 3 (M3) riscritte; l'awk usa un altro
  procedimento per i clienti (200 piccoli / 0,69) e due fonti di prezzo; uscite `.out`, `_awk.out`. Rilanciati anche
  `U2_drawback`, `U2_deduzioni`, `U2_edi_freight`: identici.
- Fonti nuove (prefisso RM): RM003 (Federal Register 2018, regola finale; lette righe 2820-3420), RM004 (190.32),
  RM005 (190.22), RM007 (KPMG 2019), RM010 (avviso CBP), RM012 (FR 2003, solo ricerca di parole); bloccate RM001,
  RM002, RM006, RM008, RM009, RM011 (403); RM013, RM014 non usate. Rilette per intero: J3037 (114199), RH008 (115248),
  J3036 righe 150-530 (H350722), U4017 righe 55-95 (H068278), U6002 righe 36-66 (114654).

## Cosa non ho verificato

- Una decisione CBP sul caso preciso di V1a: non trovata (ricerca per parole in CROSS bloccata).
- Che l'elenco CBP dei venditori ABI comprenda il drawback: lo dice solo un riassunto di ricerca; PDF bloccato.
- Che i 290 dell'ipotesi CBP siano proprio i richiedenti con un sistema proprio: lettura mia di RM003.
- Quota delle pratiche per tipo: nessun dato ufficiale; KPMG conta aziende, non pratiche.
- Contenuto dei controlli di formato CBP per il drawback (CATAIR, U6005 bloccata).
- Se il codice aperto o la licenza "strumento generico" cambino la decisione: nessuna fonte.
