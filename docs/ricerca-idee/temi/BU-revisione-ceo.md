# Revisione gstack plan-ceo-review del memo `docs/memos/angolo-blacksmith-ubicloud-14-12.md` (14/12/2026)

- Skill: gstack `plan-ceo-review`, modo **HOLD SCOPE**, profondità **solo strategia** (scelta di Claude, da rivedere:
  il memo è una scelta di angolo, non un piano di costruzione). Nessuna domanda a Mirko: il coordinatore ha chiesto di
  decidere da soli; le scelte sono segnate "deciso da Claude, da rivedere".
- Metodo prima del memo: gstack `office-hours` in modo memo (nessun cliente, nessun risultato reale: niente domande ai
  clienti, regola di Mirko). Premesse usate: (1) copiare un prodotto da milioni (Blacksmith); (2) un cliente che il
  prodotto non serve; (3) macchine noleggiate; (4) solo fonti pubbliche. Alternative di azione: A) prova AD-0 a 0 €
  sull'API pubblica (scelta); B) prototipo di agenti su Hetzner a ore (spesa: serve il sì); C) stessa prova su
  Bitbucket. Scelta A: dà un numero senza spendere.

## Step 0
- 0A Premessa: il problema è "un angolo nel mondo Blacksmith/Ubicloud o un 'non c'è'". Il memo risponde direttamente.
  Costo del non fare: nessuna direzione nel mondo scelto da Mirko.
- 0B Riuso: memo e schede W4, Y1, Y3 (angoli già visti), calcoli W4 (stesso modello di pareggio Hetzner).
- 0C Stato ideale a 12 mesi: un servizio con clienti paganti su Azure DevOps; il memo porta solo alla prima prova.
- 0E Modo: HOLD SCOPE (il memo non deve allargarsi: tre idee al massimo, una scelta).
- 0I Ore 1-6 di chi fa la prova AD-0: elenco dei progetti pubblici (dove trovarli: non ancora cercato), limite di
  richieste dell'API, come riconoscere nei registri il tempo di scaricamento e di cache.

## Sezioni 1-10 (a livello di strategia)
1. Architettura (del servizio): agenti in microVM su Hetzner, cache accanto, collegati ad Azure DevOps con token del
   cliente. Rilievo MEDIO: custodia del token non citata → aggiunta in "Rischi".
2. Errori e recuperi: code del pool Microsoft [BU006] sono il dolore; il nostro guasto equivalente (macchine Hetzner
   giù) va coperto con macchine di riserva, già "non contate" in `BU_calcoli`. Nessun nuovo rilievo.
3. Sicurezza: codice di altri 24/7 e token → aggiunto (ALTO come rischio pratico, non come errore del memo).
4. Casi limite dei dati: quote di sondaggio, non conteggi; il memo lo dice. Nessun rilievo.
5. Qualità: nessun codice. Calcoli in due modi coincidono.
6. Test: la prova AD-0 ha soglie scritte prima; limite "progetti open source" scritto.
7. Prestazioni/costi: Windows non contato → aggiunto in "Rischi" (MEDIO). Aumenti Hetzner → aggiunto.
8. Osservabilità: n/a (nessun sistema).
9. Rilascio: prima AD-0 (0 €), poi prova con spesa solo con il sì.
10. Traiettoria: reversibilità 5/5 (solo ricerca). Rilievo BASSO: modello di prezzo al minuto contro la regola del
    progetto → aggiunta nota "Attenzione".
11. UI: SKIPPED (nessuna interfaccia).

Rilievi propri: 0 critici, 1 alto (sicurezza/24h, come rischio), 2 medi (token, Windows), 1 basso (prezzo). Corretti
nel memo.

## Giro sulle correzioni del revisore esterno (giro 1 → giro 2)
Stessa skill (`plan-ceo-review`, HOLD SCOPE, solo strategia) riapplicata alle sole parti cambiate: numero principale
dell'angolo (11,7% invece del 15% "Server"), caso BU006 (760 $), BU007 come ipotesi, data e stato dei GitHub-hosted
agents (BU023). Sezione 6 (test) e 10 (traiettoria): la classifica non cambia; il valore per proporzione scende da
15-16 a ~15 M$. Nessun nuovo rilievo proprio.

## Giro sulle correzioni del giro 2 → giro 3
Stessa skill riapplicata alle parti cambiate (tabella della sezione 1, punto 2 della sezione 2, refuso). Nessun nuovo
rilievo proprio: sono allineamenti, la scelta e la classifica non cambiano.

## Giro sulle correzioni del giro 3 → giro 4
Stessa skill riapplicata alle parti cambiate (Bitbucket punto 1, punti 4 e 5 separati, motivo della tabella dell'idea 3, date della media Blacksmith, riga BU005). Nessun nuovo rilievo proprio.

## Giro sulle correzioni del giro 4 → giro 5
Stessa skill riapplicata alle parti cambiate (cache Cache@2, limiti della prova AD-0, limite dell'11,7%). Rilievo proprio: la cache di Microsoft restringe il motivo "velocità" alla sola cache calda vicina e senza configurazione; la scelta resta, perché lo stesso vale su GitHub dove Blacksmith vende. La soglia della prova va misurata al netto di Cache@2.
