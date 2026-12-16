# Piano: ribilanciare l'alternativa D sul carico vero, 16/12/2026

Sì di Mirko: 16/12, 10:58 UTC. Obiettivo: squilibrio q ≤ 1,22 su Rocket grande con k = 8. Con q = 1,22 lo scambio da
10 µs dà 3× (`conti_velocita.py`). Oggi q vale 1,29 (M2 con peso diviso, `risultati/copia_d_rocket_grande.txt`).

## Cosa si fa

Il modello e le definizioni sono quelli di `copia_d.py` (piano `PIANO-copia-D.md`):
- carico(p) = |ops(p)| + registri posseduti + memorie possedute o copiate;
- q = max carico / (carico senza copie / k).

**Programma.** `ribilancia_d.py` importa `copia_d` (non lo cambia) e parte dai padroni di M2 con peso diviso. Poi
ripete una ricerca locale golosa.

**Contatori.** Per ogni pezzo p tiene:
- `cnt[p][op]`: quanti pozzi di p hanno l'operazione nel loro cono;
- `memr_cnt[p][m]`: quante `memr` sulla memoria m stanno in `ops(p)`.

Da questi contatori ricava il carico in modo incrementale.

**Mossa.** Si prende il pezzo più carico p. Per ogni suo pozzo s e ogni altro pezzo t si calcola il carico dopo lo
spostamento di s da p a t:
- p perde le operazioni del cono di s con `cnt[p] = 1`;
- t guadagna quelle con `cnt[t] = 0`;
- i registri seguono il pozzo;
- le memorie seguono i contatori delle `memr` e il padrone.

Si sceglie la mossa che rende più basso il massimo tra il nuovo carico di p e quello di t. A parità, vince quella con
il carico totale più basso. Si accetta solo se quel massimo scende sotto il carico attuale di p.

**Fine.** Ci si ferma quando nessuna mossa migliora, oppure dopo 2.000 mosse.

**Uscita (MISURATA):**
- q prima e dopo;
- logica copiata;
- bit di memoria copiati;
- bit scambiati per ciclo;
- numero di mosse;
- tempo.

## Controlli (una violazione ferma il programma)

1. **q in due modi.** Il q dei contatori incrementali deve essere uguale a quello di `copia_d.Schema` ricalcolato da
   zero sui padroni finali. `Schema` rifà anche i controlli (a) coni in due modi e (b) chiusura statica.
2. **Prova dinamica.** `copia_d.prova_dinamica` sullo schema finale, 300 cicli uguali all'interprete.
3. **Controllo a ogni mossa** (review giro 1). Dopo ogni mossa accettata si ricalcolano da zero i carichi di p e di t
   e si confrontano con quelli previsti dai contatori. Il controllo 1 confronta l'intero vettore dei carichi, che sono
   interi, non solo q.
4. **Test dedicato alle memorie.** Un circuito sintetico in cui il pozzo di una memoria m si sposta, mentre p ha
   ancora `memr` su m oppure le perde nella stessa mossa. I carichi previsti devono essere uguali a quelli di `Schema`.

Con q finale si rifà la velocità in `conti_velocita.py` (riga "D ribilanciato"), in due modi come oggi.

## Chip

- Rocket grande (obiettivo).
- Rocket piccolo (controllo: oggi q = 1,50).
- PicoRV32 si salta: è piccolo e non è il caso d'uso.

## Stima (da senior)

| lavoro | tempo | motivo |
|---|---|---|
| `ribilancia_d.py` | 2 h | contatori e mossa sono semplici; il resto viene da `copia_d` |
| corse | 0,5 h | una mossa costa circa 0,1 s su Rocket grande (MISURATO dai revisori) |
| review gstack, revisore esterno, correzioni | 2 h | |
| totale | circa mezza giornata | |

## Piano B (se q resta sopra 1,22)

0. **Mosse di gruppo** (review giro 1, ALTO). Su Rocket piccolo la mossa singola si blocca a q 1,431, nella prova del
   revisore. Il motivo è che un pozzo spostato porta con sé quasi tutto il suo cono. Quando nessuna mossa singola
   migliora, si prova a spostare insieme s e tutti i pozzi di p che condividono almeno metà del cono di s.
1. **Più semi di KaHyPar.** Si parte da M2 con i semi 1-10 e si tiene il q migliore dopo la ricerca locale.
2. **Scambi di coppia.** Si scambiano s di p con s' di t, quando una mossa singola non basta.
3. **Peso vero nel grafo.** Si rifà M2 con i pesi dei vertici presi dal carico misurato del primo giro, e si itera
   3 volte.

Se dopo B il q resta fra 1,22 e 1,29, è un risultato vicino. Si riporta con i numeri e con quanto manca, e lo scambio
reale del passo 3a decide.

## Altri numeri che peggiorano (review giro 1, MEDIO)

Nella prova del revisore su Rocket grande, con q da 1,289 a 1,178:
- logica copiata da 14,4% a 18,6%;
- bit scambiati per ciclo da 14.423 a 17.885 (+24%).

Il 3× vale solo se lo scambio costa lo stesso anche con il 24% di bit in più. Lo conferma o lo smentisce il passo 3a.
Si scrive accanto al numero.

## Fuori dal passo

Nessun cambio al motore o al compilatore, nessuna spesa e nessun nuovo chip.

## Revisione

- Giro 1: `plan-eng-review` (1 ALTO: la ricerca si blocca su Rocket piccolo; 2 MEDIO; 2 BASSO). Revisore esterno:
  PULITO (1 MEDIO, 2 BASSO). Tutti e due i prototipi portano Rocket grande a q 1,178. Correzioni fatte sopra.
