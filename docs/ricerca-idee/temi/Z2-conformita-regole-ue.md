# Z2 — Conformità, sicurezza, privacy, governance AI: regole UE e italiane che i prodotti americani coprono male

Ricercatore Z2, giro 15. Data: 14/12/2026.

## Fonti

- **Lette per intero (52):** Z2005, Z2006, Z2008, Z2009, Z2010, Z2011, Z2012, Z2013, Z2016, Z2017, Z2018, Z2019, Z2020, Z2021, Z2022, Z2023, Z2025, Z2026, Z2030, Z2031, Z2032, Z2033, Z2039, Z2040, Z2041, Z2042, Z2043, Z2046, Z2049, Z2050, Z2052, Z2053, Z2054, Z2055, Z2056, Z2057, Z2058, Z2060, Z2061, Z2062, Z2063, Z2064, Z2065, Z2066, Z2067, Z2068, Z2069, Z2070, Z2072, Z2073, Z2076, Z2078.
- **Lette in parte (12):** Z2007 (solo art. 1), Z2034 (FAQ fino alla sezione RQT), Z2035, Z2036, Z2037 (pp. 1-14 su 48), Z2038, Z2047 (solo i link), Z2048 (solo Allegato 4), Z2059 (art. 38, parti principali), Z2071 (prima parte), Z2075, Z2077 (pp. 13-15 e 62-64).
- **Bloccate o vuote (14):** Z2001 (404), Z2002 (403), Z2003 (404), Z2004 (403), Z2014 (403), Z2015 (403), Z2024 (404), Z2027 (429), Z2028 (403), Z2029 (paywall), Z2044 (errore), Z2045 (paywall), Z2051 (403), Z2074 (PDF senza testo).
- **Totale: 78 ID.** In più ho scaricato 291 pagine del Catalogo cloud ACN (filtro: fornitori privati, SaaS, livello 1 e 2) per contare le schede. Dati in `calcoli/Z2_dati/catalogo_acn_saas_csp.tsv`.
- **Calcoli:** `calcoli/Z2_estrai_catalogo.py`, `calcoli/Z2_calcoli.py` → `Z2_calcoli.out`, rifatto con `calcoli/Z2_calcoli.awk` → `Z2_calcoli_awk.out`. I due modi danno gli stessi numeri.
- Ricerche web usate: circa 27 su 40.

Cosa è nuovo rispetto al registro: il registro diceva solo "NIS2 debole" (N3: c'era solo il numero di un venditore, e la conformità non fa risparmiare). Qui ci sono fatti nuovi: le determinazioni ACN 2025-2026, i numeri ufficiali ACN (21.800 soggetti NIS), il catalogo cloud ACN contato scheda per scheda, la lista dei framework di Vanta, i fornitori ICT delle banche visti da Banca d'Italia (DORA), le scadenze dell'AI Act rinviate dall'Omnibus. Non ho rifatto CRA/VEX del kernel.

## Prodotti americani di partenza: ricavi provati

| Prodotto | Ricavo | Tipo di numero | Fonte |
|---|---|---|---|
| Vanta | 300 M$ ARR, 16.000 clienti (apr. 2026) | dichiarato dall'azienda | [fonte: Z2012] "$300M ARR" |
| Vanta | 400 M$ ARR, >20.000 clienti (dic. 2026) | dichiarato dal CEO, riportato da terzi | [fonte: Z2013] |
| Drata | 100 M$ ARR, >7.000 clienti (feb. 2025), EMEA +70% | dichiarato dall'azienda | [fonte: Z2050] |
| OneTrust | "si aspetta" >500 M$ ARR, >14.000 clienti | dichiarato, previsione | [fonte: Z2068] |
| SafeBase (questionari) | comprata da Drata per 250 M$, >1.000 clienti; ricavi non dichiarati | prezzo di acquisto, non ricavo | [fonte: Z2052] |
| Delve (YC) | 32 M$ di round a 300 M$ di valutazione, >500 clienti; ARR non dichiarato | non è un ricavo | [fonte: Z2049] |

Ricavo medio per cliente (calcolato, `Z2_calcoli.out`): Vanta ~20.000 $/anno, Drata ~14.300 $/anno, OneTrust ~35.700 $/anno. Coerente con i prezzi di terzi: Vanta 12-28 k$/anno per aziende da 1-50 dipendenti [fonte: Z2053, Vendr, stima di terzi].

Non ho cercato: Secureframe, Thoropass, Hyperproof, Credo AI, Abnormal (ricavi non verificati).

## Cosa coprono davvero Vanta e Drata in Europa

- Vanta ha NIS2, DORA, GDPR, EU AI Act, ISO 27001/27701/27017/27018/42001, TISAX e BSI C5 (Germania). **Nessun framework italiano**: niente misure di base ACN, niente Framework Nazionale (FNCDP), niente qualifica cloud ACN [fonte: Z2009, lista dei framework].
- Il NIS2 di Vanta è un "cross-regional control set" fatto "ahead of local NIS 2 law", cioè un insieme unico di controlli prima delle leggi nazionali [fonte: Z2008]. La pagina NIS2 non parla dell'Italia [fonte: Z2010].
- Drata ha lanciato DORA e NIS 2 nel 2025 [fonte: Z2050]. Le sue pagine sono bloccate (403): il dettaglio non l'ho verificato.
- **Vanta e Drata non sono nel Catalogo cloud ACN** [fonte: Z2040, ricerca "Vanta" nel catalogo: 3 risultati che non c'entrano]. OneTrust c'è, con QC1 dal 18/11/2026 [fonte: Z2041].

Il buco italiano è vero: in Italia l'ACN chiede **misure proprie** (Det. 379907/2025: 87 requisiti per gli "importanti", 116 per gli "essenziali" [fonte: Z2071]; ACN riconosce solo il FNCDP 2.1 [fonte: Z2071]), un **portale con SPID/CIE** [fonte: Z2006, Z2031], e date fisse ogni anno: registrazione 1/1-28/2, aggiornamento 15/4-31/5, categorizzazione 1/5-30/6 [fonte: Z2017, Z2018, Z2021].

## Tabella di tutte le coppie (primo filtro: la difesa)

| # | Coppia (prodotto americano → angolo) | Esito | Motivo in una riga | Fonte |
|---|---|---|---|---|
| 1 | Vanta/Drata → NIS2 italiano per aziende private (misure ACN, categorizzazione, CSIRT) | **Scartata** | Le determinazioni ACN sono pubbliche: si copiano con codice in settimane. Ci sono già Protiviti, Formalize (Milano), Axsym ATENA e altri | Z2019, Z2030, Z2025, Z2071 |
| 2 | Vanta/Drata → software NIS2/GRC per le **PA italiane** soggetti NIS, venduto come SaaS **qualificato ACN** | **Passa, debole** | La PA può comprare solo cloud qualificato: serve ISO 27001+27017+27018 accreditata e qualifica ACN QC1. Vanta/Drata non ce l'hanno. Ma ci sono già ~12 GRC italiani qualificati | Z2048, Z2040, catalogo |
| 3 | Vanta → strumento per i fornitori SaaS italiani che devono prendere o rinnovare la qualifica ACN | **Scartata** | Questionario ACN pubblico, copiabile. Mercato vero (859 fornitori, 1.968 schede) ma nessuna difesa | Z2034, Z2048, catalogo |
| 4 | Vanta/Formalize → Registro delle informazioni DORA per banche e assicurazioni italiane | **Scartata** | Il modello è pubblico (ESA), Vanta e Formalize lo fanno già | Z2005, Z2025, Z2055 |
| 5 | SafeBase/Delve → questionari di sicurezza per i fornitori ICT delle banche (~3.600) e della catena NIS | **Scartata** | Nessuna difesa: è codice | Z2052, Z2058, Z2023 |
| 6 | OneTrust/Credo AI/Vanta → AI Act + Legge 132/2025 | **Scartata** | Nessuna difesa; le scadenze ad alto rischio sono rinviate al 2/12/2027 e 2/8/2028 | Z2062, Z2063 |
| 7 | OneTrust → GDPR e Garante | **Scartata** | Nessuna difesa; OneTrust è già qualificato ACN | Z2041 |
| 8 | → Perimetro di sicurezza nazionale (CVCN, laboratori LAP) | **Scartata** (difesa che blocca anche noi) | Serve accreditamento come laboratorio (DPCM 92/2022); 20 LAP già accreditati (Leonardo, IMQ...) | Z2072, Z2073 |
| 9 | → Certificazione ISO 27001 "in italiano" | **Scartata** (blocca anche noi) | Serve essere ente di certificazione accreditato | Z2054 |
| 10 | → Fornitore del voucher MIMIT cloud/cyber (contributo 50% fino a 20.000 € per PMI) | **Non ora** | Difesa vera (elenco fornitori), ma l'iscrizione si è chiusa il 27/05/2026, chiusa anche per noi | Z2078 |

## Scheda completa: coppia 2

**Vanta/Drata → software NIS2/GRC qualificato ACN per le pubbliche amministrazioni italiane**

### 1. Difesa (primo filtro)

- Una PA che compra un servizio cloud deve sceglierlo tra quelli qualificati ACN [fonte: Z2033, Z2034, Z2048, Regolamento cloud ACN]. Senza qualifica non si vende alla PA.
- Per il livello minimo (QC1) di un SaaS serve [fonte: Z2048, Allegato 4]: autocertificazione ISO 9001; **certificazione ISO/IEC 27001 accreditata con estensioni 27017 e 27018** per quel servizio (o CSA STAR livello 2); le misure dell'Allegato 3; il SaaS deve girare su IaaS/PaaS già qualificati ("catena di qualificazione"); penali e polizza assicurativa nei contratti; API/cruscotto di fatturazione.
- Domanda solo dal portale ACN con SPID/CIE; ACN "fino a 60 giorni" ordinari più eventuali richieste di integrazione [fonte: Z2033: "possono richiedere ordinariamente fino a 60 giorni solari"]; validità 36 mesi con monitoraggio [fonte: Z2033]; ogni sei mesi va mandata la lista dei clienti PA (MON-01) [fonte: Z2048].
- Vanta e Drata **non sono nel catalogo** [fonte: Z2040]. Una società americana può qualificarsi (OneTrust l'ha fatto, tramite la sua società spagnola, dal 18/11/2026 [fonte: Z2041]), quindi non è un muro per sempre, è un costo di mesi.
- **Il punto debole:** la difesa ci separa da Vanta/Drata, **non dagli italiani**. Nel catalogo ci sono già circa 12 SaaS GRC/rischio cyber qualificati: GRC Cora (Compet-e), SUITE GO GRC 2.0 (Opentech), Zeus (Telleconsys), RiskInDeep GRC (NSR), KRC (Keisdata), KEYMAP (GRCteam), OneCompliance (Alacritas, QC2), ProcessFrame GRC (Modus), Risk Dive (Bip), Twin4Cyber (Zenita), Cyberating, Bespoke Risk & Compliance [fonte: catalogo ACN, `Z2_dati/catalogo_acn_saas_csp.tsv`; ricerche Z2042, Z2043].

**Costo e tempo per noi:**
- ISO 27001 iniziale per meno di 10 dipendenti: 1.500-3.000 € [fonte: Z2054, Amtivo, numero di un ente di certificazione = venditore]. Ciclo di 3 anni con verifiche annuali.
- Estensioni 27017/27018, polizza, ISO 9001: **costo non l'ho verificato**.
- Tempo: preparazione ISO (mesi, non l'ho verificato) + istruttoria ACN fino a 60 giorni [fonte: Z2033].
- Ospitare su un cloud già qualificato (obbligo della catena): costo non l'ho verificato.
- Una persona sola ce la può fare con budget minimo [deduzione], ma ci vogliono mesi prima di poter vendere.

### 2. Ricavi del prodotto americano

Vanta 300-400 M$ ARR dichiarati, Drata 100 M$ dichiarati (vedi tabella sopra). Nessuno dei due dichiara ricavi in Italia o nella PA italiana: **non l'ho verificato**.

### 3. Angolo servito male + concorrenti locali

- Servito male dagli americani: provato (niente framework italiani, niente qualifica ACN) [fonte: Z2009, Z2040].
- Servito dagli italiani: sì, almeno 12 prodotti qualificati (sopra), più consulenze con strumenti propri (Protiviti NIS2 Suite su Power Platform [fonte: Z2030]; Axsym ATENA [fonte: Z2071]). Quindi l'angolo **non è vuoto**.

### 4. Disponibilità a pagare

Cosa vendiamo e a chi: software di conformità NIS2 (misure di base ACN), come SaaS qualificato ACN, alle PA italiane che sono soggetti NIS.

- Quante sono: "oltre 300" PA dell'Allegato III e "oltre 200" soggetti dell'Allegato IV [fonte: Z2077, Relazione ACN 2025] su "oltre 21.800" soggetti NIS. Quindi almeno 500, il 2,3% [calcolo: `Z2_calcoli.out`]. Non tutti quelli dell'Allegato IV sono PA: **non l'ho verificato**.
- Multe per le PA: essenziali 25.000-125.000 €; importanti ridotte di un terzo, 16.667-83.333 € [fonte: Z2059, art. 38; calcolo]. È una spinta a pagare, non una prova che paghino.
- Prezzi del mercato: strumenti NIS2 per PMI 5.000-40.000 €/anno [fonte: Z2070, Legiscope, stima di un venditore]. TeamSystem vende controlli cyber a 100/250/799 € l'anno [fonte: Z2069]: c'è anche chi vende a poco.
- Spesa teorica se tutte le 500 comprassero: 2,5-20 M€/anno; con il 5% del segmento (ipotesi mia) 25 clienti → 125.000-1.000.000 €/anno [calcolo: `Z2_calcoli.out`, `Z2_calcoli_awk.out`].
- Prova che una PA abbia pagato uno di questi strumenti (gara, determina): **non l'ho trovata**.

### 5. Perché noi e non per prezzo

Debole. Possibili motivi [deduzione, non verificati con clienti]: aggiornamento lo stesso giorno delle determinazioni ACN (nel 2025-2026 ne sono uscite almeno 4: 379907/2025, 333017/2025, 127437/2026, 155238/2026 [fonte: Z2017, Z2018, Z2021]) e la consultazione di settembre 2026 sulle "misure rafforzate" che sostituiranno quelle di base [fonte: Z2022]; compilazione guidata delle finestre del portale. Ma gli italiani già qualificati possono fare lo stesso.

### 6. Modello di prezzo (pilot fisso, poi % del risparmio verificato)

Lo regge male. Cosa si potrebbe misurare: giornate di consulenza sostituite (500-1.200 €/giorno [fonte: Z2054, venditore]) o multe evitate (non misurabili prima di un'ispezione). La PA compra con gare e affidamenti: una percentuale variabile sul risparmio è difficile da mettere in un contratto pubblico [deduzione, non l'ho verificato]. Il registro aveva già notato: la conformità non fa risparmiare.

## Numeri utili trovati (per altri giri)

- Catalogo ACN, SaaS di fornitori privati: **1.968 schede** raccolte (livello 1: 1.647; livello 2: 321), **859 fornitori distinti** [calcolo su dati del catalogo]. Il catalogo dice 1.974 schede SaaS [fonte: Z2065]: ne mancano 6 nella mia raccolta (pagine che cambiano mentre le scarico, credo; non l'ho verificato).
- Scadenze: 1.391 schede scadono nel 2028, 489 nel 2029, 85 nel 2027 [calcolo]. Ondata di rinnovi nel 2028.
- ACN ha qualificato oltre 1.700 servizi cloud nel 2025 [fonte: Z2077].
- DORA: i registri delle banche italiane contano circa 3.600 fornitori e sottofornitori ICT, 9.600 contratti, oltre 2,6 miliardi € di spesa l'anno (escluse le banche significative) [fonte: Z2058, audizione Banca d'Italia 5/11/2026].
- AI Act: alto rischio "stand-alone" dal 2/12/2027, "incorporato" dal 2/8/2028 (Reg. UE 2026/1744) [fonte: Z2062].

## Verdetto

- Nessuna coppia forte. L'unica che passa il primo filtro è la **coppia 2 (GRC/NIS2 qualificato ACN per le PA)**, e passa **debole**: la difesa (ISO 27001 + qualifica ACN) è raggiungibile per noi (qualche migliaio di euro di certificazione, più costi non verificati, e mesi), ci separa da Vanta/Drata, ma non da circa 12 prodotti italiani già qualificati. Il segmento è piccolo (almeno 500 soggetti) e non ho prove di PA che pagano.
- Non è un "da chiudere": è un "non abbastanza forte per partire ora", con i dati sopra. Il passo per rafforzarla: cercare negli atti pubblici (ANAC/albi pretori) quante PA hanno già comprato GRC qualificati e a che prezzo.
- Da rivedere se riapre l'elenco fornitori del voucher MIMIT (coppia 10): lì la difesa è un elenco ufficiale chiuso.

## Cosa non ho potuto verificare

- Pagine framework di Drata (403) e Vanta NIS2/framework principali (404): ho usato altre pagine Vanta e articoli di terzi.
- Ricavi di Secureframe, Thoropass, Hyperproof, Credo AI, Abnormal, Delve, SafeBase: non cercati o non dichiarati.
- Ricavi di Vanta/Drata in Italia: non pubblicati.
- Costo delle estensioni ISO 27017/27018, della ISO 9001, della polizza richiesta da ACN, dell'hosting su cloud qualificato.
- Quanti dei "oltre 200" soggetti dell'Allegato IV sono PA.
- Se e quanto le PA italiane pagano oggi software GRC/NIS2 (gare, determine): non cercato.
- Testo completo del D.Lgs. 138/2024 (Normattiva ha dato solo l'art. 1 e l'art. 38) e della bozza TRIS 27154 (lette pp. 1-14 su 48).
- Durata delle richieste di integrazione nell'istruttoria ACN.
- Prezzi di Formalize e dei GRC italiani qualificati: non pubblici.
