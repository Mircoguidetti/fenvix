# Revisione dell'innesto B (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** le modifiche 4, 5, 6 e quella di `host-v4` sul ramo comune al commit 35f024ff, con esperimenti dei revisori: circuiti e programmi a caso con e senza immagini, libreria dell'host con i controlli di memoria, chi usa le funzioni cambiate.
**NON verificato dai revisori:** le prove lunghe, che hanno il loro risultato in `INNESTO-B.md`; una FPGA vera.

Skill gstack: `review` completa (1.114.1.0, con `--all-specialists`: un solo lettore trasversale). Codex non è installato: il revisore esterno è ogni volta un'istanza nuova di Claude che riceve solo i file e la domanda.

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | lettore trasversale + esterno | 0 | 1 | 2 | 4 | sotto |
| 2 | esterno nuovo, sulle correzioni e su tutto il commit | 0 | 0 | 0 | 3 | **pulito** |
| 3 | esterno nuovo, sul commit finale con le impronte e sulle note | 0 | 0 | 0 | 3 | **pulito** |

**Giro 1**
- ALTO: `core-v4-shell/banco/specchio.py` non copiava `loadable`, e le prove dello scambio si fermavano (visto anche su GitHub, corsa 51811269030). **Corretto.** Cercati tutti quelli che fanno o cambiano un programma v4 o v5: nessun altro caso.
- MEDIO: l'elenco delle impronte dello scambio non aveva tre file che le prove ora leggono. **Corretto.**
- MEDIO: la libreria dell'host taceva se due memorie partono dallo stesso file e se ne può cambiare una sola, contro il contratto. **Corretto**, con nuovi casi in `run_tests.py`.
- BASSO: `ISA.md` §9 diceva che senza immagini non cambia niente: nelle versioni 4 e 5 i depositi vogliono `loadable`. Corretto.
- BASSO: il titolo di `ISA-v4.md` diceva ancora revisione 4.2. Corretto.
- BASSO: il commit cita una nota che entra con l'unione, non prima. Scritto nel commit.
- BASSO, **non corretto e scritto in `INNESTO-B.md`**: `genera.py` finisce con un errore di Python in un caso raro.

**Giro 2**
- BASSO: `ISA.md` §9 diceva "una cosa sola": anche il ripristino è più severo. Corretto.
- BASSO: la stessa nota citata dal commit (vedi sopra).
- BASSO, **non corretto e scritto in `INNESTO-B.md`**: file immagine con un nome che non è UTF-8.

**Giro 3**
- BASSO: `INNESTO-B.md` diceva 6 impronte cambiate nello scambio, sono 7. Corretto.
- BASSO: diceva che gli errori nella libreria dell'host sono "tutti visti o già spiegati": uno si ferma solo per il limite di tempo. Corretto.
- BASSO: `form` e `mailbox` su GitHub non erano mai passati, per un percorso di yosys che `run.sh` non dava. Corretto: ora passano anche lì (corsa 51824591727).
