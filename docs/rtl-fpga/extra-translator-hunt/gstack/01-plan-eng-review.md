# Revisione gstack del piano corto (plan-eng-review)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: la skill `plan-eng-review` del clone di gstack (fuori dal repository) è stata seguita a mano, sul file `PIANO.md`. Ogni rilievo qui sotto ha una prova.
- NON fatto: i passi della skill che vogliono i suoi programmi installati (preambolo, memoria di gstack, registro, telemetria) e le domande a chi legge. Il lavoro è già approvato e l'ordine è di non fermarsi a chiedere: le scelte sono segnate "deciso da Claude, da rivedere".
- Da sapere: il revisore esterno ha letto il piano prima della caccia. Questo foglio è stato scritto durante la caccia, quando alcune prove c'erano già. Dove una scelta è venuta dopo, è detto.

## Passo 0: è il lavoro giusto?
- Che cosa c'è già: 13 generatori a caso e il giudice `front/check.py`. Il piano li usa e non li rifà.
- È il più piccolo possibile? Sì: programmi che chiamano il giudice e circuiti. Il codice del traduttore non si tocca.
- Esito: accettato così com'è.

## 1. Architettura

```
circuito scritto a mano (cases/) ──┐
coppie e forme (sweep, packs.py) ──┼─> front/check.py ──> esito ──> tabella (.tsv) ──> RISULTATI.md
                                   │        ▲
                                   │        └── giudice cambiato: -Os, -hold (copia fuori dal repository)
                                   └─> esito "diverso": caso minimo (findings/) ──> conto a mano ──> lettore nuovo
```

- [CRITICAL] (sicurezza 10/10) `PIANO.md`, "Dove cercare": il piano si fida di un giudice solo, ma quel giudice compila con `-O0` e cambia quasi tutti gli ingressi a ogni passo. Prova: `findings/int_multiply.sv` dà `0 differenze` con il giudice normale e `DIFFERENZA` con `-Os`. Deciso: due giudici in più, `-Os` e `-hold`. Fatto.
- [CRITICAL] (sicurezza 10/10) Le tre zone del piano non comprendono l'ordine fra processi. Prova: l'errore più grave, `wire_before_blocking.sv`, è venuto da coppie di processi, non dalle tre zone. Deciso: quarta zona, `orders.py`, `drivers.py`, `two_writers.py`. Fatto.
- [INFORMATIONAL] (sicurezza 10/10) Gli errori di Verilator prima del passo `active` non si vedono. Serve un altro simulatore. Rimandato: è fuori dalla definizione di errore dell'incarico, ed è scritto fra i limiti.
- Due forme possibili per le prove sistematiche: un programma per ognuna, oppure un pezzo comune (`packs.py`) e solo la lista delle forme in ognuna. Scelta la seconda: cinque programmi su sei usano lo stesso pezzo. `sweep.py` è nato prima e resta a parte.

## 2. Qualità
- [INFORMATIONAL] (sicurezza 9/10) Il piano dice "due casi con la stessa causa sono un errore solo, con più forme". Il risultato conta undici errori con otto radici. Deciso: si scrivono tutti e due i numeri, perché le forme si correggono in punti diversi.

## 3. Prove

| Che cosa può andare male | Prova |
|---|---|
| Il cacciatore non vede un errore che c'è | Mancava. Aggiunto `test_hunt.py`: i circuiti di `findings/`, e pezzi sbagliati nascosti fra pezzi giusti, devono essere segnalati |
| Un esito vecchio resta in tabella dopo che il circuito è cambiato | `run.py` tiene l'impronta di ogni circuito e toglie le righe vecchie |
| Una prova a metà sembra intera | La tabella dice "solo in parte" e la colonna dei circuiti non provati |

- [CRITICAL] (sicurezza 10/10) Mancava la prova che il cacciatore vede. Alla prima esecuzione `test_hunt.py` ha trovato un'idea sbagliata mia: la coppia "differenza di elementi da 32 bit" non mostra l'errore 7, quella con elementi da 8 bit sì. La tabella la contiene già, quindi nessuna prova è da rifare. Fatto.

## 4. Velocità
- Ogni giudizio costa da 1 a 4 secondi, quasi tutti nel compilatore. Per questo le prove sistematiche mettono da 8 a 12 pezzi in un circuito e li separano solo se qualcosa non torna. Nessun rilievo.

## Voce esterna
Un'altra istanza di Claude, che ha ricevuto solo i file e la domanda, ha trovato 5 difetti provati: vedi `02-revisore-esterno-piano.md`.

## Come può fallire senza che nessuno se ne accorga
- Il giudice e il traduttore leggono lo stesso albero: un errore comune resta invisibile. È scritto fra i limiti di `RISULTATI.md`.

## Fuori dal lavoro
Correggere il traduttore, scrivere a chi fa Verilator, chip pubblici, un secondo simulatore come giudice fisso.

## Riassunto
- Passo 0: accettato. Architettura: 3 rilievi, 2 corretti, 1 rimandato. Qualità: 1. Prove: 1, corretto. Velocità: 0.
- Decisioni ancora aperte: nessuna. Voce esterna: fatta.
