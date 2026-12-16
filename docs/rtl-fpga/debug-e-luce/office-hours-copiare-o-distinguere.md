# office-hours (gstack): nel debug dobbiamo copiare ZeBu o distinguerci?

Data: 15/12/2026. Skill: gstack `office-hours`, fasi 3 (premesse) e 4 (alternative), commit `f0b7675`, sezioni lette e
seguite a mano (gstack non installato in questa sessione). Fonti: `memo-debug-v4.md` e `ceo-review-innovazione.md`
nella stessa cartella.

Domanda di Mirco (19:04): "Dobbiamo trovare una soluzione che lo faccia in modo migliore, o che ci faccia distinguere,
o dobbiamo copiarlo e basta? Se basta copiare non c'è neanche da fare la prova."

## Premesse

1. **La funzione va copiata.** Fotografia + replay con forme d'onda è il requisito minimo: ZeBu lo vende dal 2019
   (DICHIARATO, [SemiWiki](https://semiwiki.com/eda/synopsys/8046-synopsys-tackles-debug-for-giga-runs-on-giga-designs/)).
   Senza, siamo peggiori. Questo non distingue.
2. **"Copiare" non vuol dire "senza prova".** Il metodo è noto, ma sul nostro motore tre cose non sono provate
   (`memo-debug-v4.md`): i fili combinatori oggi non hanno nome in FNX-IR (righe 36-44 del contratto); il rilancio è
   fedele solo con banco deterministico o ingressi registrati; la lettura dello stato dal motore su FPGA non è
   progettata. Il test gratis (7,5 g, STIMATO) serve a scoprire questi problemi a fase 2, non in fase 5.
3. **[SUPERATA dal giro 1, vedi in fondo]** **Dove ZeBu è debole (DICHIARATO dalla stessa fonte, 2019):** il flusso è **manuale e a più passate**. Sceglie
   l'utente i segnali prima della compilazione, poi restringe la finestra con checker e monitor; "gli esempi dei
   clienti ci sono arrivati in 2-3 passate". La fonte non parla di CI né di debug automatico per ogni test fallito.
   Limite: è un riassunto di un webinar del 2019, oggi può essere diverso (non verificato).

## Alternative

- **A. Copiare e basta.** Stessa funzione di ZeBu, più economica. Distinzione solo su prezzo e assenza di sintesi.
  Rischio: se ZeBu Cloud abbassa i prezzi, non resta niente.
- **B. [SUPERATA dal giro 1: ZeBu, VeriFire e Verdi RDA coprono gran parte di questo] Copiare la funzione e renderla automatica (distinzione).** Ogni test che fallisce nella CI arriva già con le
  forme d'onda della finestra dell'errore, senza passate manuali e senza scegliere segnali prima: il motore fotografa
  sempre, il replay parte da solo. Il cliente apre la segnalazione della CI e trova la FST pronta.
  Perché è possibile per noi e difficile per un emulatore: il nostro stato è in memoria e non serve ricompilare per
  cambiare cosa si guarda (premessa 3 del memo, STIMATO); su un emulatore i segnali si scelgono prima della compilazione
  (fonte sopra).
- **C. Fare un debug "migliore" come tecnica (es. trovare la causa da solo, confrontare con il commit precedente).**
  Più ambizioso; nessuna prova oggi che sia fattibile; si valuta più avanti (B è superata).

**[SUPERATA dal giro 1, vale l'esito corretto in fondo] ~~RACCOMANDAZIONE: B.~~** La funzione si copia (non c'è da inventare), la differenza sta nel renderla automatica dentro
la CI, che è proprio il nostro cliente (`PIANO-v4.md` riga 35). Il test gratis resta necessario perché prova che il
nostro motore la sa fare, non che l'idea funzioni. *Deciso da Claude, da rivedere.*

Cosa non so [in parte SUPERATO dal giro 1]: se oggi ZeBu (o VeriFire) faccia già il debug automatico in CI. Fonte del 2019; prima di contarla come
differenza va cercata una fonte recente.

## Revisore esterno, giro 1: NON PULITO (2 ALTO, 2 MEDIO) e correzioni

1. **ALTO, accettato dopo verifica.** Premessa 3 **SUPERATA**. Fonte DVCon (autori Synopsys, DICHIARATO, letta da me):
   "ZeBu debug enables failure window detection in single pass during regression", con salvataggio e ripristino dello
   stato e "full visibility waveform capture" ([PDF](https://dvcon-proceedings.org/wp-content/uploads/Finding-Hidden-Bugs-In-Deep-Cycles_Advanced-Debug-Methodologies-for-Software-first-System-Validation.pdf)).
   Già nel 2014 Synopsys dichiarava il rilancio da checkpoint con visibilità completa "without recompilation"
   (RIPORTATO dal revisore, non letto da me). Quindi "manuale, a più passate, segnali scelti prima" non è più vero.
2. **ALTO, accettato.** VeriFire "rigioca i test falliti in simulazione" (DICHIARATO, AWS, già nel memo v4): il rilancio
   automatico dei test falliti esiste già in un servizio cloud.
3. **MEDIO, accettato.** Verdi RDA (Synopsys, 2022, RIPORTATO dal revisore): i test falliti si rilanciano da soli in
   simulazione con le forme d'onda. L'automatismo da solo non distingue.
4. **MEDIO, accettato.** "Il motore fotografa sempre" = fotografie periodiche (alternativa B del memo v4, costo non
   misurato). Il test gratis gira sul modello C++: prova solo che fotografia + ricalcolo danno le forme d'onda giuste,
   non la FPGA, il determinismo o i banchi DPI.

Cosa non è stato trovato (revisore, fonti 2023-2026): nessun emulatore che consegni da solo le forme d'onda per ogni test
fallito dentro una CI. Cadence 2025 su Palladium: "Sometimes it takes more iterations of emulation runs" (RIPORTATO).

## Esito corretto

- **Il debug si copia.** Né A né B lo rendono una differenza difendibile (C, trovare la causa da sola, non è smentita da nessuna fonte ma
  non ha nessuna prova di fattibilità: resta aperta per dopo): la funzione esiste (ZeBu),
  il passaggio unico in regressione esiste (ZeBu, DVCon, anno non indicato nel PDF), il rilancio automatico dei test falliti esiste (VeriFire, DICHIARATO; Verdi RDA,
  RIPORTATO dal revisore, non letto da me). L'unico pezzo non trovato, "forme d'onda pronte per ogni test fallito dentro la CI, su acceleratore", è troppo
  piccolo per basarci la distinzione (giudizio, STIMATO).
- **La distinzione va cercata altrove:** niente sintesi a ogni modifica, uso come Verilator dentro la CI, prezzo chiaro.
  Tutte e tre da dimostrare (fase 4 per la prima).
- **Il test gratis serve lo stesso**, ma per un motivo diverso: non per provare l'idea (è nota), ma per scoprire presto
  se il nostro formato (FNX-IR senza nomi dei fili, rilancio deterministico) impedisce di copiarla. Si può fare dentro
  la fase 2 o spostare più avanti: decide Mirco.
- RACCOMANDAZIONE: copiare la funzione (come in A), senza investirci come differenza; la distinzione è sul punto
  precedente (sintesi, CI, prezzo), non dentro A. *Deciso da Claude, da rivedere.*

## Revisore esterno, giro 2: NON PULITO (1 ALTO, 3 MEDIO), corretti

1. ALTO: segni SUPERATA messi al loro posto (premessa 3, B, prima raccomandazione, "Cosa non so").
2. MEDIO: tolto "2022" per il PDF DVCon (anno non indicato); il 2022 di Verdi RDA resta, RIPORTATO.
3. MEDIO: Verdi RDA etichettato RIPORTATO, non letto.
4. MEDIO: C resta aperta; raccomandazione riscritta.
Nome "Mirco": voluto (nome del progetto).

## Revisore esterno, giro 3: PULITO (3 BASSO, corretti)
