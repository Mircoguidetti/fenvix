# gstack `office-hours`: idee nuove per la velocità del motore (25/12/2026)

gstack 1.111.7.0, commit `c2a5f2a` di github.com/garrytan/gstack, clonato in `~/.claude/skills/gstack`, non modificato. Avviata con `gstack-skill-start --skill office-hours` (sessione `2386-1798215810-c0227050`). Modo: Builder (ricerca). Le sezioni lette e seguite: preambolo, fase 1, 2B, 3 (premesse), 3.5 (seconda opinione), 4 (alternative). La fase 2.75 (ricerca sul web) non è servita: tutte le fonti sono nel repository. Le fasi 4.25 e 5-6 (disegno visivo, documento di progetto per costruire) non si applicano: l'uscita chiesta da Mirco è il foglio `../IDEE.md`.
Ai punti di approvazione ho scelto la raccomandazione: **deciso da Claude, da rivedere**.

## Fase 1: contesto
Richiesta di Mirco (25/12, 16:18 UTC): al massimo 3 idee nuove, in ordine, con il guadagno contando lo scambio, se si sommano ad A e B, giorni, rischio e prova gratis più piccola. Solo studio e prove gratis. Non rifare: A (da 14 a 5 stadi), B (corsia veloce), scadenze, istruzioni ricche. Con qualcosa di nuovo soltanto: clock, 354 core, due cicli in volo, esecuzione selettiva.
Letti: `STRADA-5.5x-25-12.md`, `verilator-lr10/RISULTATI-MISURA.md`, `luce-giro3`, `luce-giro4`, `luce-giro5-ia`, `idee-fable/LISTA-FABLE.md`, `sovrapposizione`, `esecuzione-selettiva`, `divisione-urgenti`, `compilatore-v4/RISULTATI-lotti-invii.md`, `scambio-pcim/PROGETTO-scambio.md`, `exchange-shell/RISULTATI.md`, `corsia-lr10`, il codice di `compilatore-v4/` e `fase2/compilatore/dividi_fpga.py`, il ramo `claude/project-thread-xdbvsr` (solo tre script della prima prova, nessun risultato ancora).

## Fase 2B: idee, anche strane, poi il controllo
| # | Idea | Controllo nel repository | Esito |
| --- | --- | --- | --- |
| 1 | Dividere fra le FPGA pesando le istruzioni vere, non le operazioni | `dividi_fpga.py`: il peso di un vertice è il numero di operazioni. Le istruzioni per FPGA su lr10 vanno da 426.663 a 540.817 (MISURATO oggi, controllo) | **Tenuta**, provata |
| 2 | Leggere le righe del lotto senza aspettare il campanello | `scambio-pcim/PROGETTO-scambio.md` §4: scritta come riserva, "non si fa adesso" per il Rocket a 64 core. Mai contata su lr10 | **Tenuta**, contata |
| 3 | Spargere il lavoro urgente fra tutti i core | `dividi4.py` lo fa già (primo passo della divisione) | Scartata: già fatta |
| 4 | Mettere vicini i core delle catene urgenti, quando l'attesa è corta | Il posto dei core (`fase2/compilatore/dividi.py`) guarda il traffico, non l'urgenza. Nessuna misura a 5 stadi | **Tenuta come diagnosi** |
| 5 | Spostare il taglio dall'altra parte dei registri di confine (dei 2.399 valori che attraversano, tutti tranne due da 1 bit sono registri dei canali della rete del chip) | Conto dei tempi: dà lo stesso limite delle scadenze | Scartata: è già nelle scadenze |
| 6 | Mandare i dati da FPGA a FPGA senza passare dall'host | `provider/CONFRONTO-PROVIDER-FPGA.md` r. 79: su F2 non esiste | Scartata |
| 7 | Riscrivere per profondità solo le catene critiche (riporti in parallelo) | Tocca le stesse attese di A e B; nessun dato su lr10 | Non tenuta fra le tre: si sovrappone ad A e B |
| 8 | Chiudere la distanza fra il calendario e il suo limite | `corsia-lr10/risultati`: 0,1-6,9 % (corretto al giro 2: prima era scritto 4-7,5 %; conto in `results/bound-gap.txt`); una correzione a giri esiste già e vale l'1 % | Piccola, non fra le tre |
| 9 | Clock: orologi separati per i core e per la parte verso l'host | Il percorso lento vero non si conosce (`SINTESI-V4-24-12.md`); senza quel dato non c'è una prova gratis | Niente di nuovo |

## Fase 3: premesse (confermate da me: deciso da Claude, da rivedere)
1. Il ciclo dura quanto il più lento fra il calcolo e la strada dello scambio: ogni guadagno va detto su una delle due strade, non sommato.
2. A e B tolgono attese. Quello che resta, dopo, è il lavoro del core più pieno e lo scambio.
3. Su lr10 i valori che attraversano sono pochi (2.932 parole) e sono tutti registri di canale: il taglio di oggi è già quello giusto. Non serve un altro modo di tagliare, serve bilanciare il lavoro.

## Fase 3.5: seconda opinione
Un'altra istanza di Claude, con solo i file e la domanda (nessuna mia conclusione). Ha messo prima la stessa idea 1, poi la 2, poi la 4 come diagnosi; ha scartato da sola la 5 e la 6; sul clock non ha trovato niente di nuovo. Il suo rapporto è in `02-seconda-opinione.md`.

## Fase 4: alternative
- **A, la più piccola:** solo l'idea 1 (un peso diverso nella divisione; 1-2 giorni).
- **B, la più completa:** idea 1, idea 2 e la diagnosi 4.
- **C, laterale:** un altro modo di tagliare il chip (per geometria della rete). Scartata dalla premessa 3.

**Scelta: B** (deciso da Claude, da rivedere): le tre idee toccano tre cose diverse (lavoro, viaggio, partenza dei dati) e nessuna chiede di fermare A o B.

**Nota del 25/12 sera:** la prima idea scelta qui (pesare la divisione) è stata provata con un secondo seme della divisione e non è confermata. Al suo posto nel foglio c'è "provare più divisioni e tenere la migliore", che viene dalle stesse prove (`../IDEE.md` §1 e §2). Questa pagina resta com'era, come registro della scelta.
