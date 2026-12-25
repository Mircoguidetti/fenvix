# gstack `review`, tutti gli specialisti, giro 2: le correzioni alla misura di Verilator (25/12/2026)

**PULITO: 0 critici, 0 alti, 0 medi, 3 bassi.** I rilievi di 36 e 37 sono corretti nei file di questo lavoro. Nessun numero sbagliato, nessun programma rotto.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato (programma mio, `/tmp/rev38/calc.py`):** 114 righe, 58 corse, velocità × secondi = ciclo giusto in tutte. Rifatti i numeri dei §1, 2, 3 e 4 e il prezzo all'ora (3,89 €): uguali al documento e a `aws-c8a-reading.txt`.
- **Verificato:** `choose.py` e `allcores.py`, rilanciati sulle righe grezze, ridanno 19,9225, 19,9605, 19,7293, 16,2489, `UNSTEADY` e "NOT DECIDED".
- **Verificato in copia:** `compare_c8a.sh` dà 82 righe uguali e lo stesso file salvato, byte per byte. Con 9,27 cambiato in 9,28 nel file awk mostra la differenza ed esce con 1.
- **Verificato in copia, con programmi finti:** il passo `run` di `version_test.sh` (tabella sotto).
- **NON verificato:** il passo `build` e le corse vere di Verilator (vietati in questo giro); l'articolo di Parendi (niente rete: mi baso su 36 e 37); ora di accensione e fattura AWS.
- **gstack:** letti `SKILL.md`, `sections/`, `gate-integrity.md` e l'unico file in `specialists/` (`cross-cutting.md`), applicato da me senza un secondo agente. Codex non è installato: nessun secondo modello in questo giro. Telemetria, registro e programmi `gstack-*` non lanciati, su richiesta. Segreti nei file nuovi: nessuno trovato. Commit di partenza: `df35b2e0`.

## `version_test.sh`, passo `run`
| Programma finto | Risposta | Uscita |
| --- | --- | --- |
| giusto (3x3 e lr10) | "cycle and fingerprints right" | 0 |
| cade con 134 | "ERROR 5054: exit code 134" | 1 |
| ciclo 389457 invece di 389456 | "ERROR 5054: not the expected result" | 1 |
| una cifra cambiata nell'impronta dei 64 KiB | "ERROR 5054: not the expected result" | 1 |
| senza impronte, muto, o programma assente | "ERROR 5054: ..." | 1 |

Limite, non contato come rilievo: accetta il risultato di lr10 anche con `CHIP=3x3`. Succede solo se si sceglie a mano la stessa cartella `WORK` per i due chip; di serie sono separate.

## Rilievi provati
**1. BASSO - `RISULTATI-MISURA.md` §6: "corretti tutti" e "Nessun numero dei §1, 3, 4 e 5 è cambiato" non sono esatti.**
Prova: 36 (n. 5) e 37 (n. 4) citano nel §1 "4,5% più lento"; ora c'è "4,3%". E il rilievo 3 di 36 chiedeva anche due righe di `TABELLA-DI-MARCIA.md`: la 103 dice ancora "non l'abbiamo mai misurato noi", la 139 "lanciare la misura di Verilator".
Testo: "corretti tutti nei file di questo lavoro; le righe 103 e 139 di `TABELLA-DI-MARCIA.md` sono segnalate a chi la cura. Alto: "più thread è la parte più grande" si reggeva su una corsa sospetta. I numeri principali non sono cambiati; nel §1 il 4,5% di clang è diventato 4,3%"

**2. BASSO - `PIANO-97-CORE.md`, riga 3: "La misura non è ancora partita".** Non è più vero, e questo è l'unico dei documenti del kit senza il rimando ai risultati.
Prova: `grep RISULTATI-MISURA` trova `PIANO.md`, `RISULTATI-KIT.md` e `COME-SI-LANCIA.md`, non `PIANO-97-CORE.md`.
Testo, al posto di quella frase: "Queste regole sono scritte prima della misura. **Misura fatta il 25/12:** 19,42 kHz con tutti i core contro 19,96, mediana delle coppie −2,2%, "non deciso" (`RISULTATI-MISURA.md`)."

**3. BASSO - §1, tabella: "nelle 3 corse di scelta" indica la tappa sbagliata.** Le tre corse sono della tappa delle opzioni; `PIANO.md` §3, punto 10, le distingue ("3 corse di scelta, 3 di opzioni o 5 finali").
Prova: nelle righe grezze `RUN|select|guide-gcc` compare 0 volte, `RUN|options|guide-gcc` 3 volte (19,3639, 19,8435, 19,7293). Il numero 19,73 è giusto. La parola veniva dal testo proposto in 37.
Testo: "La stessa configurazione nelle 3 corse della tappa delle opzioni (la riga `NO_PROFILES` del kit)"

## I rilievi di 36 e 37, uno per uno
- **Corretti:** 36 n. 1, 2, 4-11 e 37 n. 1-6. L'alto è chiuso: due punti di partenza (× 1,69 e × 1,21; × 1,40 e × 1,46), e "quale parte sia la più grande non è stabilito". Versione e opzioni insieme: 1,49-1,86, conto rifatto.
- **36 n. 3:** corretto in `COME-SI-LANCIA.md`; resta `TABELLA-DI-MARCIA.md`, fuori da questo lavoro.

Pre-Landing Review: 3 rilievi (0 critici, 3 informativi). Gate edits: none, nessuna prova tolta o allentata.

**PULITO**
