# Piano: knock-out più fine (R2, decisione D2 di Mirco), 21/12/2026

Richiesta: Mirco, 21/12 11:51 UTC, "Sì a tutto" (D2: sì al knock-out più fine, `controllo-piano/CONTROLLO.md` §3) e
11:52 UTC "Si" al thread. Costo 0 €, questa macchina (4 core, 15 GB). Niente AWS. Nessun file del motore, del
compilatore, dell'interprete, del convertitore né di altri lavori in corso viene toccato: codice nuovo solo in
`lab/rtl-fpga/idee-fable/ko_fine.py`, il suo test `test_ko_fine.py` e il secondo conto `ko_fine_conto.sh`, che usa `knockout.py`, `risveglio.py`, `due_rocket.py` e
`base_stesso_compilatore.py` da fuori, così come sono.

## Cosa esiste già (cercato prima di scrivere)

- `idee-fable/RISULTATI-RISVEGLIO.md` (r. 22-38, 89-107): S' = S (101 istanze) meno le 16 istanze svegliate da
  C0-C7 = 85 istanze; guadagno **1,095** con 266 core (MISURATO), soglia 1,15. Per 1,15 S' deve scendere da 41.323 a
  circa 39.400 istruzioni (circa 1.960 in meno), circa il 60% delle 3.245 istruzioni delle 16 istanze tolte.
  Proposta 1 di quel file: "knock-out più fine" (circa 3 h, 0 €), da misurare. **Non è mai stata fatta**: nessun file
  del repo la contiene (cercato `knock-out più fine`, `fine` in `idee-fable/` e `lab/rtl-fpga/idee-fable/`).
- Codice che si riusa così com'è: `knockout.py` (traccia, costanti, knock-out con pulizia, confronto),
  `risveglio.py` (ROM dei carichi C0-C8 dentro il `.fnx` di A, valori attesi, K_S = 89), `due_rocket.py`
  (compilazione M1 e M2), `base_stesso_compilatore.py` (guadagno con lo stesso compilatore, `velocita`).
- Dati salvati: `risultati/test3-knockout.json` (S), `risultati/risveglio.json` (le 16 istanze tolte, N di ogni
  carico), `risultati/risveglio-base.json` (intero, S, S' con il compilatore del 17/12).
- I file grossi (`.fnx` e `.ist.json` di Rocket grande A e B) non sono nel repo: si rifanno con
  `installa.sh`, `installa-rocket.sh`, `genera_fpu.sh`, `genera_risveglio.sh` e `converti.py firrtl --mappa-istanze`.

## L'idea in una riga

Le 16 istanze tolte (W) si svegliano, ma non tutto quello che c'è dentro si muove. Ogni valore nato dentro W
(operazione o registro) che da K_S alla fine non cambia mai, con lo stesso valore in A, B e C0-C7, si mette a
costante; la logica che serve solo a quei valori sparisce. È lo stesso knock-out di S', solo a grana di segnale
invece che di istanza.

## Passi

1. **Strumenti (0 €).** `installa.sh`, `installa-rocket.sh`, `genera_fpu.sh` come sono. Poi `.fnx` e `.ist.json` di
   A (FIRRTL `gen-default-prova2`) e B (`gen-default-fpu`) con `converti.py firrtl --mappa-istanze`. Due prove prima
   di tutto: (a) `risveglio.py` trova la ROM e la ROM di B nel `.fnx` di A dà esattamente `B.fnx`; (b) l'intero M1
   k = 12 ricompilato dà VCPL 3.954 come `risveglio-base.json`. Se (b) non torna con il compilatore di oggi, si usa
   il compilatore e il convertitore del commit `559e3dca` (quello del 17/12) in una copia a parte (`git worktree`);
   `knockout.py` e `due_rocket.py` caricano compilatore e convertitore dalla propria cartella (r. 21-22 e r. 20),
   quindi in quel caso `ko_fine.py` si copia **dentro la copia a parte** e si lancia da lì, e la prova (b) si rifà
   lì. Si scrive quale dei due vale.
2. **Traccia fuori da S' (MISURATO).** Per ogni carico A, B, C0-C8 (interprete, reset nei primi 20 cicli come
   `knockout.py`) si guardano da K_S = 89 a N tutti i valori nati fuori da S' e fuori dal banco (servono a W e a B1): operazioni (aggiunte come uscite, come fa
   `knockout.traccia`) e registri. Per ognuno e per ogni carico: cambia o no, valore al ciclo K_S (salvati in JSON).
   Le memorie non si mettono a costante. Costante = non cambia in A, B, C0-C7 e ha lo stesso valore in tutti. C8
   resta fuori, come nel test del risveglio. **Le letture di memoria (`memr`) non si mettono mai a costante**, come le
   memorie: `knockout.knockout` scarta una radice che è anche costante (r. 211, r. 258), quindi la `memr` sparirebbe
   dal chip senza andare all'host (revisori giro 2).
3. **Knock-out fine.** `knockout.knockout(f, m, S', costanti di S' ∪ costanti di W, ingressi)` così com'è: le
   costanti tagliano il loro cono, i registri di W messi a costante non sono più radici. Due varianti:
   - **F1**: le regole di pulizia di `knockout.py` (radici: uscite, registri e memorie fuori da S');
   - **F2**: pulizia più forte, scritta in `ko_fine.py`: radici solo le uscite della cima e le memorie del banco
     (`mem`, `mmio_mem`); un registro o una memoria resta solo se qualcosa di vivo lo legge. **La stessa pulizia si
     applica anche all'intero e a S'**, così il guadagno non conta logica che era già morta nell'originale.
   **Ingressi per l'host: una sola regola per tutte le varianti (S', S'-F2, F1, F2), la stessa di `ingressi_di`
   (`knockout.py` r. 173-195) allargata.** Logica tolta = operazioni, registri e memorie **nati dentro le istanze di
   S' e di W**, vivi nell'intero con la stessa pulizia e non vivi nella variante. Ingressi = valori nati fuori dalla logica tolta e letti da essa
   (argomenti, next, scritture), costanti escluse. Se un ingresso è una memoria, al suo posto vanno le `memr` della
   logica tolta che la leggono (l'host riceve il valore letto, con la sua larghezza, non la memoria). Si passano come `radici_in_piu`
   (restano calcolati nel chip e diventano uscite), si costruisce di nuovo e si ripete finché l'insieme non cambia.
   Così nessuna logica nata fuori da S' e W lascia il chip per andare all'host (revisore esterno giro 3: con la
   regola del giro 2 una somma fuori da S' passava all'host e si contava come guadagno). Controllo nel codice: ogni
   operazione viva nell'intero con la stessa pulizia e nata fuori da S' e W deve essere viva anche nella variante,
   se no errore (le `const` sono escluse dal controllo: una `const` letta solo dalla logica tolta muore giustamente,
   revisore esterno giro 4). Si contano i bit per ciclo. S' si ricalcola con questa regola; si scrive anche il suo numero con la regola vecchia
   (1,095) per vedere che non cambia o quanto.
4. **Prova di correttezza.** Per A, B, C0-C8 **ogni FNX-IR che si compila** (intero, intero-F2, S', S'-F2, e le
   quattro del knock-out fine: F-provato e F-tutto, ognuna con F1 e con F2, più le quattro di B1),
   costruito dal `.fnx` del carico e fatto girare da K_S con `knockout.confronta`, deve essere uguale all'originale a
   ogni ciclo (intero-F2 da 0). Su C8 (tenuto fuori) in più: nessuno dei
   valori messi a costante deve cambiare. Se C0-C7 divergono: errore e ci si ferma (vuol dire codice sbagliato).
   Se C8 diverge: si scrive "non regge sul carico tenuto fuori" e il guadagno vale solo come tetto.
5. **Guadagno con lo stesso compilatore.** Le 8 varianti del passo 4 più le 4 di B1 (circa 590 compilazioni) compilate con `due_rocket.misura`, M1 a k = 9-32 e M2 a k = 16-40, e `velocita` di
   `base_stesso_compilatore.py` con C = 266 e C libero. Se una variante sta già al k più piccolo provato, si prova
   k - 1 finché non sta più (per non sottostimare un knock-out che sta in meno core). Ogni variante si confronta con l'intero **con la sua stessa
   pulizia**: F1 e S' contro l'intero, F2 e S'-F2 contro l'intero-F2. La base del guadagno del knock-out fine con F2
   è S'-F2 contro intero-F2 (non 1,095), e la soglia in istruzioni si ricalcola su quella base. Si scrive anche
   quanto vale la sola pulizia F2 (S'-F2 contro intero-F2 rispetto a S' contro intero) e quanto vale il solo cambio
   di regola degli ingressi (S' con la regola nuova contro S' con quella vecchia), con i bit per l'host di ognuno.
5b. **Quanto reggono le costanti fuori campione (lascia-uno-fuori).** C8 da solo prova poco: non sveglia 9 delle 16
   istanze di W, e 5 sono svegliate da un solo carico (`ptw` C3, `fpmu` C1, `wrapped_error_device` C5,
   `TLBroadcastTracker_1` C7, `intsource` C2; revisori giri 1 e 2). Per ognuno degli 11 carichi A, B,
   C0-C8: si imparano le costanti dagli altri 10 e si guarda (dalle tracce salvate, senza nuove corse) quante di
   quelle costanti il carico lasciato fuori rompe (cambia o ha un altro valore), **istanza per istanza** (non carico
   per carico: il metodo a istanza rompe già sempre C1, C2, C3, C5 e C7 e nasconderebbe le rotture, revisori giro 3).
   Si compilano due versioni del knock-out fine: **F-provato**, con le costanti solo dentro le 11 istanze di W
   svegliate da almeno 2 carichi (le altre 5 restano intere, come in S'), e **F-tutto**, con le costanti in tutte e 16.
6. **Secondo modo del conto (regola di CLAUDE.md).** Il guadagno si rifà in un secondo programma indipendente
   (`ko_fine_conto.sh`, awk) dalle righe stampate durante le compilazioni (registro della corsa, non il JSON), e il
   numero di operazioni tolte (in `ko_fine.py` e nel secondo conto, sempre senza le `const`) si riconta dal testo dei `.fnx` salvati: righe di operazione **senza** le `const`
   (le `const` nuove nascono solo per le costanti lette da logica viva e non si confrontano con le costanti messe,
   revisore gstack giro 2); i due conti devono essere uguali.

## Regole di decisione (scritte prima della misura)

- Con 266 core, **il verdetto si decide sul guadagno di F-provato contro l'intero**, con la stessa regola degli
  ingressi e la stessa pulizia usate per S' (la soglia in istruzioni si ricalcola su quella base): **≥ 1,15 VIVA** (la leva R2 entra nella riserva
  con questo numero) solo se il lascia-uno-fuori ha **zero rotture nelle 11 istanze di F-provato** (il metodo a
  istanza ne ha zero per costruzione: ognuna è svegliata da almeno 2 carichi). **Se F-provato è ≥ 1,15 ma con
  rotture**, vale come tetto: "da provare con carichi nuovi tenuti fuori" (0 €). Ogni rottura si scrive con segnale,
  istanza e carico. F-tutto vale solo come tetto: se
  F-tutto supera 1,15 e F-provato no, il verdetto è "da provare con carichi nuovi per le 5 funzioni svegliate da un
  solo carico" (0 €) o con una suite vera (test ISA di RISC-V, 0 €), che si propone con la stima; **1,06-1,15
  piccolo** (resta R2, si scrive quante istruzioni mancano e la strada per arrivarci); **< 1,06 non serve** come
  leva da sola.
- **Attesa scritta prima della misura (STIMATO, revisori giro 3 da `test3-knockout.json`):** le 11 istanze di
  F-provato valgono il 26-36% del costo L2 di W, e per 1,15 serve circa il 60%. Quindi F-provato da solo
  probabilmente **non** arriva a 1,15 anche togliendo tutta la sua logica: il piano B1 (sotto) si misura nella stessa
  corsa, non dopo. **Rotture attese** nel lascia-uno-fuori a grana di segnale (revisori giro 5, letto nei sorgenti, non
  misurato): in `tlb_pmp` il bit L del PMP (solo C4 lo mette) e `prv > S` (cambia solo in C3); per B1 `csr`
  (`satp` scritto solo da C3), `clint` (`timecmp` scritto solo da C2), `divSqrt` (solo B divide). Se ci sono, la
  corsa dà un tetto, non un VIVA: il passo dopo sono carichi nuovi, non un'altra revisione.
- Vale il numero di F2 solo se l'intero con la pulizia F2 è compilato e misurato come gli altri; altrimenti vale F1.
- Un risultato vicino a 1,15 si scrive come buono, con i numeri e la strada per arrivarci, prima di ogni altra cosa.

## Stima (lavoro per lavoro, STIMATO)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Strumenti e `.fnx` di A e B | 40 min | installa-rocket 5 min MISURATO (`fase1/risultati/installa-rocket.txt`); Verilator da sorgente e conversione del Rocket grande sono la parte lunga |
| Codice `ko_fine.py` e test piccolo | 40 min | riusa le funzioni esistenti; nuovo: traccia dei valori interni, pulizia F2, ingressi per l'host |
| Tracce di 11 carichi (tutto fuori da S') | 60-90 min | risveglio: 22-267 s a carico (`risveglio-corsa.txt`); con migliaia di valori in più si va 2-4 volte più lenti (revisore gstack giro 1); 4 processi |
| Confronti e compilazioni | 90 min | 12 varianti × 49 k = 588 compilazioni da 4-11,5 s (circa 25 min in 4 processi, `risveglio-base.json`); 12 varianti × 11 carichi = 132 confronti da circa 100-110 s (`risveglio-corsa.txt`, 1.364 s per 11), circa 60 min in 4 processi |
| Risultato, secondo modo, revisioni | 60 min | gstack `review` sul codice, revisore esterno sui risultati |
| Lascia-uno-fuori, regola degli ingressi uguale per tutti, B1 | 50 min | conti sulle tracce salvate; costruzioni in più |
| **Totale** | **circa 5,5-6 h** | la stima di `RISULTATI-RISVEGLIO.md` r. 104 (3 h) non contava la prova fuori campione e la regola unica degli ingressi |

## Piano B

- Se la conversione del Rocket grande non torna uguale a quella del 17/12: compilatore e convertitore del commit
  `559e3dca` in una copia a parte, gli stessi numeri del 17/12 come controllo.
- (B1, misurato nella stessa corsa perché F-provato probabilmente non basta) costanti su **tutto il chip fuori da
  S'** (banco e `memr` esclusi), stessa traccia. **Logica tolta in B1 = quella di S' e W più solo quello che muore
  per le costanti di B1 rispetto a S'**; controllo nel codice: ogni operazione tolta fuori da S' e W deve stare nel
  cono (verso gli ingressi) di una costante di B1, se no errore. La pulizia di B1 parte dalle stesse radici di S'
  (uscite, ingressi per l'host di S' come `radici_in_piu`, e per F1 registri e memorie fuori da S'), così una somma
  fuori da S' letta solo da S' resta nel chip (esempio del giro 4 nel test piccolo); gli ingressi per l'host seguono la stessa regola
  di `ingressi_di` su quella logica tolta (revisore gstack giro 4: con "tutto il chip" una somma fuori da S' tornava
  a passare all'host). Due versioni, scelte prima della misura e non con il lascia-uno-fuori: **B1-provato**, senza
  costanti nelle 5 istanze di W svegliate da un solo carico (che rompono per forza nel lascia-uno-fuori), e
  **B1-tutto** come tetto; ognuna con F1 e F2, nei passi 4 e 5 (+4 varianti). Verdetto di B1 su B1-provato contro
  l'intero: VIVA solo con zero rotture nel lascia-uno-fuori nelle istanze dove mette costanti, se no tetto; (B2) la proposta 2 di `RISULTATI-RISVEGLIO.md`
  (divisione attenta alla memoria per core) tocca il compilatore: non si fa qui, si propone a Mirco con i numeri.
- Se una traccia è troppo lenta: i carichi lunghi C6 e C7 in processi separati; nessun taglio dei carichi.

- Strada in più se manca poco (revisore gstack giro 1, R8): un K per i valori di W più alto di K_S (dopo il salto in
  RAM) può dare più costanti; si misura solo se il risultato è fra 1,06 e 1,15.

## Revisione del piano

Giro 1: `plan-eng-review` (`gstack-ko-fine/01-plan-eng-review.md`): NON PULITO, 0 CRITICI, 1 ALTO (regola degli
ingressi diversa da S'), 3 MEDI (`memr` su memoria viva; pulizia F2 non provata; costanti con un solo carico fuori),
4 BASSI (tempo delle tracce; secondo modo sullo stesso JSON; soglia con F2; K per W). Revisore esterno
(`gstack-ko-fine/02-revisore-esterno-piano.md`): NON PULITO, 1 ALTO (C8 non prova 9 istanze su 16, il 72-77% del
costo), 1 MEDIO (la copia a parte non userebbe il compilatore vecchio), 3 BASSI (soglia con F2, secondo modo, F2
senza confronto). Corretti tutti nel testo sopra (passi 1-6, regole, stima).
Giro 2: `plan-eng-review` (`03-...`): NON PULITO, 2 ALTI (`memr` a costante scartata da `knockout`; costanti delle 5
istanze svegliate da un solo carico mai provate fuori campione), 2 MEDI (memoria fra gli ingressi; secondo conto sulle
righe `const`), 1 BASSO (11 carichi, non 10). Revisore esterno (`04-...`): NON PULITO, 1 ALTO (lo stesso delle 5
istanze), 1 MEDIO (la stessa `memr`). Corretti: `memr` mai a costante, `memr` come ingresso al posto della memoria,
verdetto deciso con F-provato, secondo conto senza `const`, 11 carichi.
Giro 3: `plan-eng-review` (`05-...`): NON PULITO, 1 ALTO (lascia-uno-fuori per carico nasconde le rotture), 1 MEDIO
(F-provato e F-tutto non portati nei passi 4-5 e in B1; tetto 28-34%), 2 BASSI (conto delle operazioni senza `const`
anche in `ko_fine.py`; riga doppia). Revisore esterno (`06-...`): NON PULITO, 1 ALTO (la regola nuova degli ingressi
toglieva logica fuori da S' e la contava come guadagno; tetto 26-36%), 1 MEDIO (lo stesso del confronto per carico),
1 BASSO (riga doppia). Corretti: logica tolta solo dentro S' e W con controllo nel codice, verdetto contro S' con la
stessa regola, lascia-uno-fuori istanza per istanza con zero rotture, 8 varianti nei passi 4-5, attesa scritta prima,
B1 nella stessa corsa, operazioni contate senza `const` in tutti e due i conti, riga doppia tolta.
Giro 4: `plan-eng-review` (`07-...`): NON PULITO, 1 ALTO (B1 "su tutto il chip" rimandava all'host logica fuori da S'),
1 MEDIO (B1 con le 5 istanze svegliate da un solo carico può dare solo un tetto; B1 non nei passi 4-5), 2 BASSI
(regola leggibile in due modi; 300 compilazioni). Revisore esterno (`08-...`): **PULITO**, 1 MEDIO (lo stesso di B1),
3 BASSI (controllo che si fermava sulle `const`; tempo circa metà del vero; regola in due modi). Corretti: logica tolta
di B1 legata ai coni delle sue costanti con controllo, B1-provato e B1-tutto nei passi 4-5, verdetto "contro
l'intero", `const` fuori dal controllo, stima 5-5,5 h con confronti contati.
Giro 5: `plan-eng-review` (`09-...`): **PULITO**, 1 MEDIO (VIVA chiede zero rotture a grana di segnale, con questi
carichi l'esito possibile è il tetto; manca il caso "≥ 1,15 con rotture"), 4 BASSI (radici di B1; traccia solo di W;
k sotto 9; file del secondo conto non elencato). Revisore esterno (`10-...`): **PULITO**, 1 MEDIO (B1-provato non può
uscire VIVA: `satp`, `timecmp`), 1 BASSO (stesso caso mancante). Corretti: caso "≥ 1,15 con rotture → tetto" e rotture
attese scritte prima, radici di B1, traccia su tutto fuori da S', k - 1, file elencati. Le correzioni del giro 5 si
rileggono con la revisione del codice (revisori nuovi).

## Cosa NON verifica

Il costo dei controlli sull'host (solo i bit per ciclo); la FPGA vera; carichi diversi da questi 11 (una suite vera
come i test ISA RISC-V resta fuori, come nel test del risveglio).
