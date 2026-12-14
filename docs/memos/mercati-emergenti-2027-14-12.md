# Prodotti da copiare nei mercati emergenti e nelle scarsità del 2027 (giro X, 14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Metodo scelto con gstack `office-hours` (registro in `docs/ricerca-idee/istruzioni-giroX.md`, scelte "deciso da
  Claude, da rivedere").
- 4 ricercatori (istanze di Claude) con le regole di `istruzioni-ricercatori.md` e `istruzioni-giroX.md`. Schede:
  `docs/ricerca-idee/temi/X1-energia-data-center.md`, `X2-gpu-materiali.md`, `X3-sicurezza-compliance-ai.md`,
  `X4-persone-salute-finanza.md`. Pagine lette per intero, dichiarate dai ricercatori: 36 + 64 + 34 + 43 = 177; bloccate
  15 + 7 + 6 + 10. Fonti salvate in `docs/ricerca-idee/fonti/` (ID `X1xxx`-`X4xxx`).
- Le frasi su cui poggia il verdetto (coppia 1) le ho rilette io nelle fonti: decreto 23/10/2025, art. 1 [X4041
  r.157-170]; controlli Emilia-Romagna 2024 [X4049 r.10-30]; 567 strutture private accreditate [X4048 r.2014];
  Solventum HIS 1.360 M$ nel 2025 [X4056 r.367]; progetto AUSL Bologna "AI for SDO coding" [X4051 r.27-42].
- Calcoli: `docs/ricerca-idee/calcoli/X1_calcoli.*`, `X2_calcoli.*`, `X3_calcoli.*`, `X4_codifica_sdo.*`,
  `X0_sdo_perdita.*`, ognuno in Python e rifatto in awk, uscite uguali. Per la SDO valgono i numeri di `X0` (privati
  al 28% dei ricoveri); `X4_codifica_sdo.*` e la scheda X4 usano ancora il 31,7% dei posti letto (67.284 € per casa di
  cura) e restano come registro.

**NON verificato:**
- Quanto pagano oggi le case di cura per codificare (licenze, consulenti, persone): nessun listino trovato.
- Se un assistente di codifica SDO è un dispositivo medico (MDR) in Italia.
- Che l'Emilia-Romagna rappresenti l'Italia; la quota dei ricoveri privati (28%) è del 2022.
- I ricavi dei prodotti nati nel 2023-2026 sono quasi tutti dichiarati dalle aziende o stimati (Sacra), non bilanci.
- Nessun cliente contattato (escluso). Nessuna prova pratica.

## 1. Risposta breve

**Nessuna coppia passa tutti e cinque i passi ed è fattibile per un fondatore solo con budget minimo.** Il motivo è
lo stesso in tutti i temi: dove la difesa non è codice, è uno status che costa capitale o anni (impianti, GPU,
licenze, accreditamenti, contratti con le società elettriche o con gli editori). Dove un fondatore solo ci arriva, è
solo codice e si copia in settimane.

**La più vicina: codifica automatica dei ricoveri (modello: Solventum, AKASA) → SDO in ICD-10-IM e CIPI per
le 567 case di cura private accreditate italiane.** È buona su due punti e debole su quattro:

- **Cambiamento nuovo, con data certa:** dal 1° gennaio 2027 tutte le SDO passano da ICD-9-CM a ICD-10-IM e CIPI
  [X4041 art. 1]. CIPI esiste solo in Italia: nelle pagine lette di AKASA e Arintra non c'è né CIPI né l'Italia [X4038, X4057] (assenza, non prova).
- **Scarsità di persone, misurata:** ricodificare una SDO richiede 5-60 minuti negli ospedali pilota; a Piacenza
  "la rimanente attività di controllo SDO, purtroppo, ha subito una consistente flessione" [X4044 r.52, X4052 r.60,
  X4053 r.35].
- **Debole, i soldi del prodotto da copiare:** Solventum, segmento Health Information Systems, 1.360 M$ di ricavi nel 2025
  [X4056 r.367]. Ma Solventum (ex 3M) non è nata nel 2023-2026, e AKASA non dichiara ricavi.
- **Debole 0, nessuna prova che paghino:** Domus Nova, casa di cura privata tra le sperimentatrici in
  Emilia-Romagna, codifica con le tabelle ministeriali e "Codfinder pro di Solventum": due impiegate dell'ufficio
  ricoveri "nei ritagli di tempo", circa 10 minuti per i casi più semplici, e per le procedure CIPI "sarà necessario
  chiedere consulto ai medici" [X5001]. Ma CodeFinder glielo dà la Regione ("La Regione ha reso disponibile
  l'applicativo CodeFinder® della Solventum" [X4043 r.23]), come agli ospedali pubblici [X4044, X4053]. Quindi questa
  è una prova del dolore e di un concorrente gratuito, **non** della disponibilità a pagare. Il prezzo di CodeFinder
  non l'ho trovato (2 ricerche su delibere e gare, nessun risultato utile).
- **Debole 1, la difesa:** le tabelle sono pubbliche, quindi il codice si rifà in settimane [stima]. La difesa sono i
  dati "cartella → codici corretti" che si accumulano con ogni cliente (è quello che fa AKASA [X4057]), più le regole
  dei controlli di ogni regione. Il primo giorno non c'è: si costruisce con i primi clienti.
- **Debole 2, i soldi per cliente:** tutti gli abbattimenti dei controlli esterni valgono circa 19.000 € l'anno per casa di cura media, 11 M€ per tutte le 567 [calcolo `X0_sdo_perdita.out`; ipotesi:
  Emilia-Romagna rappresentativa, privati al 28% dei ricoveri come nel 2022 [X4048 r.890]]. Contando anche le
  riqualificazioni interne si arriva a circa 59.000 € [stesso calcolo], ma quelle spostano soldi nei due sensi.
  **Ma solo una parte degli abbattimenti dipende dalla codifica:** tra i controlli esterni, quelli sulla codifica
  (congruenza SDO-cartella, sepsi, DRG maldefiniti, COVID) sono il 27,8% del numero dei controlli, il 36,7% contando i
  DRG con complicanze; il resto è appropriatezza dei ricoveri, che un assistente di codifica non evita [X4049
  r.31-47]. Se gli euro si dividono come i controlli (ipotesi: la fonte non dà gli euro per tipo, né la divisione tra
  pubblico e privato), la parte legata alla codifica è **5.000-7.000 € l'anno per casa di cura** [`X0_sdo_perdita.out`]. A questo si aggiungono le ore di codifica (331-2.980 ore l'anno per casa di cura a 5-45 minuti per SDO, con
  le dimissioni del calcolo X0). Il prezzo che pagano oggi non l'ho trovato.
- **Cosa la chiude:** il fornitore del gestionale ospedaliero lo dà incluso; AUSL Bologna con Engineering ha già un
  progetto di AI per la codifica SDO [X4051]; la Regione Emilia-Romagna dà CodeFinder di Solventum a tutti [X4043].

**Con il filtro 1 preso alla lettera, oggi non passa:** il primo giorno è codice su tabelle pubbliche; la difesa (i
dati) arriva solo con i clienti. La tengo come "la più vicina" e non come "passa".

Il cambiamento non è una scadenza che passa: dal 2027 ogni SDO, ogni anno, si codifica nel sistema nuovo [X4041 art. 1].

Quindi è un risultato vicino, non un fallimento: c'è un cambiamento con data, una scarsità di persone misurata, un
prodotto da copiare con ricavi grandi e un angolo che i prodotti USA non coprono. Ma tre passi su cinque oggi non sono
provati: 1 (difesa), 2 (ricavi di un prodotto **nato nel 2023-2026**: Solventum è vecchia, AKASA, Arintra e XpertDox
non dichiarano ricavi) e 4 (disponibilità a pagare). Il passo 2 non dipende da noi: si accetta come modello un prodotto
più vecchio (Solventum) o la coppia resta fuori dal mandato; lo decide Mirko. Gli altri due si possono cercare: (a) una prova che le case di cura paghino per la codifica (oggi la Regione Emilia-Romagna dà lo strumento
gratis; vanno guardate le altre regioni e le gare per consulenti di codifica); (b) una difesa che esista prima dei dati, per
esempio un accordo con chi vende il gestionale alle case di cura. Tutte e due si cercano con fonti pubbliche (gare,
listini, elenchi dei fornitori dei gestionali); è lavoro nuovo, quindi serve il sì di Mirko.

**Attenzione:** è fuori dall'idea attiva (agenti, `fenvixd`). Cambiare idea è una decisione di Mirko.

## 2. Le altre coppie che passano il filtro 1 (non fattibili per noi)

| Tema | Prodotto e angolo | Difesa non-codice (fonte) | Ricavi | Perché non per noi |
|---|---|---|---|---|
| X1 | Nira Energy: studi di connessione che rifanno quelli degli operatori di rete | modelli della rete protetti (CEII), dati solo a chi chiede la connessione [X1009 r.234, X1014 r.342] | "profitable", nessun numero [X1011 r.467]; nata nel 2021 | in Italia il portale di Terna oggi non è aperto ai richiedenti; lo sarà "secondo le modalità stabilite da ARERA", senza data [X1040 r.3454-3457] |
| X1 | UIG (microreti per data center, comprata da Vertiv per 1,45 mld $) | impianti e ingegneria [X1058] | indiretti (circa 111,5 M$ di EBITDA 2027 atteso) | hardware |
| X2 | Scimplify: materiali chimici da fonti non cinesi | oltre 500 fabbriche partner, laboratori [X2061] | circa 200 M$ di run rate, dichiarato [X2061 r.89] | fabbriche e capitale |
| X2 | Runpod: GPU in cloud senza data center propri (si presenta come "AI Developer Cloud" [X2069]: è al confine con gli strumenti per sviluppatori, esclusi dal mandato) | capacità a contratto, 1,2 M di sviluppatori [X2069] | 325 M$ di ARR, dichiarato [X2069, X2070]; nata a fine 2021 | servono GPU e anticipi fino al 100% [X2050] |
| X3 | Knox Systems: autorizzazione FedRAMP condivisa per software AI | 18 autorizzazioni federali; farlo da soli costa 2-5 M$ [X3005, X3006, X3023] | non dichiarati (calcolo 10-19 M$, deduzione) | in Italia la qualificazione dei servizi cloud per la PA è comune: 596 servizi qualificati da AgID già nel 2020 (oggi la fa ACN) [X3029] |
| X3 | Componenti contro i deepfake per chi identifica a distanza (eIDAS) | test di laboratori accreditati [X3030] | iProov 28,3 M£ nel 2024 [X3033]; nata nel 2011 | biometria e laboratorio |
| X4 | OpenEvidence: medici italiani dopo l'uscita dall'UE (aprile 2026) | licenze degli editori; in UE MDR e AI Act [X4036, X4058, X4060] | circa 300 M$, stima Sacra [X4036] | senza certificazione è codice; con certificazione fuori budget |
| X4 | Reserv: sinistri assicurativi | periti abilitati, contratti con circa 200 assicuratori [X4019] | 100 M$ di ARR [X4019]; nata nel 2022 [X4019 r.77] | persone abilitate e capitale |

**Scartati al filtro 1 (solo codice o dati pubblici):** Paces, Grid Status, Interconnection.fyi (X1); software per
l'origine dei magneti, Zenode, Amplio, indice europeo dei prezzi GPU (X2); Vanta, Drata, Delve, Credo AI, Holistic AI,
Saidot, Zenity, Lakera, Keycard, Astrix, Reality Defender, GetReal (X3); Basis, Rillet, AI per doganalisti, Augment,
Freight Hero, accreditamento al FSE 2.0 come difesa (X4). Delve, nata nel 2023, fa la stessa cosa di Vanta (scheda X3) e ha superato 500
clienti in due anni [X3004 r.82]: è la prova che in questi mercati il codice da solo non difende.

**Due casi con la stessa forma della SDO (difesa fatta di dati che si accumulano con i clienti), fermi ai ricavi:**
- **Yottar** (Regno Unito, 2025): capacità di rete per chi chiede 1-5 MW; il primo giorno è copiabile, poi crescono i
  dati delle connessioni dei clienti; clienti Tesla e NHS; nessun ricavo, pre-seed da 1 M$ [X1041 r.83-90; scheda X1].
- **Perizie delle GPU date in garanzia** per chi finanzia in Europa H100/A100: i prestatori più rigidi accettano solo
  GPU nuove [X2031 r.184]; la difesa (archivio delle vendite) il primo giorno non c'è; nessuno della categoria dichiara
  ricavi [scheda X2].
La SDO resta davanti perché ha una data di obbligo e una scarsità di persone misurate in fonti italiane.

## 3. Cosa insegna questo giro

Con il filtro 1 applicato prima di tutto, i prodotti nati nel 2023-2026 che fanno milioni si dividono in due: quelli
con una difesa fisica, finanziaria o regolatoria (fuori dalla portata di un fondatore solo) e quelli fatti di codice
(copiabili). L'unico spazio trovato tra i due è dove una regola nuova crea lavoro per persone scarse **e** la difesa
sono i dati che si raccolgono servendo i clienti: oggi, nei temi guardati, il caso più forte è la codifica SDO italiana (con Yottar e le perizie GPU più indietro).

## 4. KILL/CONTINUE (proposta, da decidere con Mirko)

Per la coppia SDO: si continua se entro il 31/1/2027 si trovano con fonti pubbliche (a) un prezzo pagato oggi dalle
case di cura per la codifica o i controlli (gare, listini, contratti di consulenza) di almeno 10.000 € l'anno per
struttura, e (b) una difesa che esista prima dei dati, provata con fonti (per esempio un programma pubblico di partner
di un fornitore di gestionali per case di cura). Prima di tutto serve la decisione di Mirko sul passo 2 (accettare
come modello un prodotto nato prima del 2023). Altrimenti si ferma.

## Revisione

- Metodo: gstack `office-hours` (registro in `docs/ricerca-idee/istruzioni-giroX.md`).
- Memo: gstack `plan-ceo-review`, modo HOLD SCOPE, profondità solo strategia (lavoro autonomo, deciso da Claude, da
  rivedere). Rilievi propri: 2 medi (il memo non diceva che col filtro 1 alla lettera la coppia SDO oggi non passa;
  mancava come lavora oggi una casa di cura privata; aggiunta la fonte X5001, poi letta male: vedi giro 1), 1 basso (il cambiamento è
  permanente, non una scadenza). Corretti in sezione 1, con una fonte nuova [X5001].
- Revisore esterno (istanza nuova di Claude, solo file e domanda; Codex non è installato):
  - giro 1: 0 critici, 1 alto, 0 medi, 2 bassi; **non pulito**. Alto: Domus Nova usa CodeFinder dato gratis dalla
    Regione [X4043 r.23], quindi non prova la disponibilità a pagare (accettato con la fonte in mano: corretto, ora è
    "Debole 0"). Bassi: i 596 servizi del 2020 sono di AgID, non di ACN (corretto); la quota dei ricoveri privati è
    28%, non 31,7% (corretto: calcolo X0 rifatto, 19.000 € e 59.000 € per casa di cura).
  - giro 2: 0 critici, 0 alti, 1 medio, 2 bassi; **pulito**. Medio: la sintesi taceva che anche il passo 2 (ricavi di
    un prodotto nato nel 2023-2026) manca per la SDO (corretto). Bassi: Nira (2021) e Reserv (2022) fuori dalla
    finestra senza dirlo (corretto); scheda X4 e calcolo X4 ancora al 31,7% (scritto in testa al memo). Correzioni
    del giro 2: giro 3.
  - giro 3: 0 critici, 0 alti, 1 medio, 2 bassi; **pulito**. Medio: "soldi del prodotto da copiare" era tra i punti
    buoni ma è debole (corretto: due buoni, quattro deboli). Bassi: Runpod al confine con gli strumenti per
    sviluppatori (scritto); "Delve ha copiato Vanta" non è nella fonte X3004 (riscritto come deduzione della scheda).
    Correzioni del giro 3: giro 4.
  - giro 4: 0 critici, 0 alti, 1 medio, 1 basso; **pulito**. Medio: i 19.000 € non sono tutti errori di codifica
    (corretto: la parte legata alla codifica è 5.000-7.000 €, calcolo X0). Basso: la riduzione degli altri controlli
    è solo in X4053 (corretto). Correzioni del giro 4: giro 5.
  - giro 5: 0 critici, 0 alti, 1 medio, 1 basso; **pulito**. Medio: "una sola" non era fedele alle schede (Yottar e
    perizie GPU hanno la stessa forma; aggiunti in sezione 2). Basso: "i prodotti USA non coprono CIPI" era
    un'assenza nelle pagine lette, non una prova (riscritto).
- **Esito dell'ultimo giro: pulito.** Giri: 5 (rilievi critici/alti/medi/bassi: giro 1 0/1/0/2, giro 2 0/0/1/2,
  giro 3 0/0/1/2, giro 4 0/0/1/1, giro 5 0/0/1/1). Le correzioni del giro 5 **non sono state rilette** da un
  revisore: con il limite di 5 giri di CLAUDE.md mi fermo qui e lo dichiaro.
