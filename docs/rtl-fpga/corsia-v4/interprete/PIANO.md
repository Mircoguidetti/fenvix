# Piano: la corsia nell'interprete del motore (C3), 23/12/2026, versione 4

Corretto dopo il giro 1 (`gstack/01`, `gstack/02`) e il giro 2 (`gstack/03`, `gstack/04`) e il giro 3 (`gstack/05`, `gstack/06`, solo bassi): tutti i rilievi accettati, con la loro prova. Le modifiche stanno in fondo.

**Cosa vendiamo e a chi** (`../../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

**Passo del piano:** C3, `../../PIANO-v4.md` r. 497. Sì di Mirco del 23/12 ("si fai partire"). Costo 0 €. Regole: `../CORSIA-v4.md` (C1, chiuso). C2, C5 e C7 non si fanno qui.

**L'interprete** è il programma che dice qual è il risultato giusto di un programma del motore: `lab/rtl-fpga/isa-v4/modello_v4.py`, ISA v4. Il compilatore (C2, C5a) e il circuito (C7) si confrontano con lui. Oggi rifiuta `isa` = 5.

## Cosa esce
| File, in `lab/rtl-fpga/corsia-v4/` | Cosa |
| --- | --- |
| `modello_v5.py` | l'interprete per `isa` = 5: carica i tre file di un programma (§7), fa i 13 controlli insieme a quelli della v4, esegue core normali e corsia, pausa del §6, mappa dei nomi con registri 0-4.095 nella corsia |
| `genera_v5.py` | circuiti a caso compilati con la corsia, solo per le prove. **Non è C2:** circuiti da poche decine di operazioni, nessuna cura per la velocità |
| `prove_v5.py`, `guasti_v5.py`, `cambi_automatici.py`, `risultati/`, `LEGGIMI.md` | le prove qui sotto |

Un programma `isa` = 4 passa ancora da `modello_v4.py`, che non cambia.

**Non si fa qui:** `banco4.cpp`. Il contratto (§10) dava a C3 anche la pausa minima dentro quel banco, che oggi accetta ogni pausa da max(1, hmax) in su. Il file sta in `lab/rtl-fpga/core-v4/`, dove un altro lavoro è in corso, e serve solo per provare il circuito: passa a C7. È scritto anche nella riga C7 del contratto, così non resta di nessuno.

## Cosa c'è già (cercato in `lab/`, `docs/`, `git log`)
"isa 5", "corsia" insieme a "interprete" o "modello": nessun interprete che esegua corsia e core normali insieme. Ci sono, e si usano da fuori senza cambiarli (commit `1928850c`):
- `isa-v4/modello_v4.py`: core normali, lotti, cassette, pause, host. `isa-v4/genera_v4.py`, `prove_v4.py`: circuiti a caso (senza catene di riporto vere: vedi P2), interprete RTL, vita intera di un programma (corse, fermate, depositi, fotografie, veleno);
- `../prova/corsia_isa.py`: lettore della codifica e controlli K1-K13. `../prova/prove.py`: 87 guasti e i programmi già confrontati con `corsia.v`;
- `core-v4/modello/carica4.py`: limiti del core costruito;
- `corsia-calendario/registri/prova_corsia.py`: modello della sola corsia, senza core normali, senza pause, senza stato.

## Scelte (decise da Claude, da rivedere)
| # | Scelta | Perché | Scartata |
| --- | --- | --- | --- |
| 1 | `modello_v5.py` **estende** `modello_v4.py` da fuori, su una copia privata del modulo in memoria | lotti, pause, host, fotografia restano una cosa sola; chi importa `modello_v4` non vede cambi | copiare 866 righe; cambiare `modello_v4.py` (`isa-v4/` non è nostro) |
| 2 | La corsia sta nella mappa dei core con il numero NX · NY, con 4.096 registri e senza memoria né cassetta | deposito, fotografia, copie e uscite funzionano già per nome | un oggetto a parte |
| 3 | I controlli si fanno **due volte, in due modi scritti a parte**: sul programma, prima di partire (`corsia_isa.controlla`, K1-K13), e mentre gira, dentro l'interprete (K4-K12) | un errore in uno dei due si vede perché non sono più d'accordo. Restringe il dubbio lasciato da C1 su K8. **Non dimostra che la regola sia quella del circuito:** il collegamento fra corsia e core lo confronta C7 | fidarsi del solo controllo statico |
| 4 | La pausa lunga vale per le FPGA che hanno la corsia; le altre tengono hmax | è quello che dice il §6; la pausa più corta permessa è la prova più dura | la stessa per tutte |
| 5 | Un `XSEND` della corsia arriva alla raccolta a s + L | §5, "Valori che escono" | s + Lf |
| 6 | I limiti di `carica4.py` (parole per core, code, tabelle) si controllano anche per `isa` = 5, con una funzione a parte. Il valore della corsia entra in coda a s + Lf | il §9 chiede a C3 di unire i controlli dei due programmi. X, scritture dell'host e tabelle per il circuito restano a C7 | lasciarli tutti a C7: C2 non saprebbe se un programma entra |
| 7 | Solo Python, niente modello C++ | serve a C5a su PicoRV32 e Rocket piccolo: la velocità si misura qui (P7) | il C++ subito: lo vorrà il banco di C7 |

### Dove `modello_v4.py` va esteso
| Punto della v4 | Perché non basta | Come |
| --- | --- | --- |
| `_leggi`, `isa` = 4 e parole da 64 bit | la corsia ha 8 programmi da 72 bit | si leggono prima la corsia (K13) e K1-K12, poi la v4 fa i suoi controlli |
| `_nome_posti` | rifiuta i registri da 2.048 in su | per la corsia vale 0-4.095 |
| `_statico`, `_esegui` | un `SEND` verso NX · NY è rifiutato, e la sua strada nel toro non finirebbe mai | per la corsia niente toro: una porta d'arrivo per banco |
| `colleg` e le note di ogni Vcycle | non si buttano fino a fine corsa: circa 85 MB per Vcycle sul circuito di P7 (MISURATO, giro 2) | si buttano a ogni Vcycle |
| numeri del documento | la v4 guarda solo l'intervallo: 7.5 passa | in tutto il documento solo interi (K13) |
| `prog`, una istruzione per ciclo | la corsia ne ha 8 | mappa a parte, posto per posto |
| `avvelena` | avvelena 2.048 registri: i temporanei della corsia (banchi 8-15) resterebbero puliti | tutti e 4.096, valore e riporto |
| pausa (hmax) | con la corsia può servire più lunga | minimo del §6, per FPGA |

Si entra con delle sottoclassi. **Ordine dei controlli:** K13, poi K1-K12, poi quelli della v4, poi (a richiesta) i limiti.

## Prove (passa o non passa)
| Prova | Cosa dimostra | Deve fallire se |
| --- | --- | --- |
| P1 stessi risultati del circuito | i 20 programmi che C1 ha confrontato con `corsia.v`: stesse scritture e stessi invii, con ciclo, registro, valore e riporto. **Prova solo l'esecuzione della corsia.** Tre adattamenti, solo qui: K10 spento (leggono riporti a caso, apposta), riporti iniziali scritti nel modello (nel file valgono 0), un registro costante per ogni `SEND` dei core. Con K10 acceso devono essere rifiutati tutti e 20. In più, a mano: letture a t + 19 e t + 9 accettate, un ciclo prima K9. Verilator non si rilancia: la misura c'è già (`../prova/risultati.txt`, P2) | si cambia un ritardo o un'operazione |
| P2 circuiti a caso | 400 circuiti **con catene di riporto vere**, metà con i registri riscritti appena si liberano, come farà il compilatore (1-3 FPGA, qualcuna senza corsia, Lf 2-6, Sc 1-6, L fino a 14): stato, memorie e uscite uguali all'interprete RTL a ogni fermata, con ritardi e pause a caso, clock fermo, corse ferme, a flusso e reattive, fermate, depositi, fotografie, veleno su tutti e 16 i banchi | si rompe una regola, o non si arriva ai minimi: 100 programmi con catene nella corsia, 50 con un riporto a 1, 50 con `XSEND` della corsia, 50 con stato nella corsia, 100 con `SEND` nei due versi |
| P3 i 13 controlli | gli 87 guasti di C1, ognuno preso dal controllo con lo stesso numero. Quelli di programma si scrivono nei tre file e si rileggono; i 4 del registro 21 si chiamano a parte (si legge dal circuito); "sette posti", dal file, dà K13 e non K1; una codifica che non si può scrivere resta ai controlli di C1. In più i guasti che si vedono solo sul documento: nomi oltre 4.095, memoria o cassetta nella corsia, uno stato scritto due volte, una copia non scritta, `isa` diverso da 5 | un guasto preso da un altro controllo o da nessuno |
| P4 due modi, stessa risposta | 500 programmi giusti, ognuno rotto a caso in un punto 25 volte. Si confrontano **solo K4-K12, per numero**: il controllo prima di partire rifiuta se e solo se l'interprete, senza quei controlli, segna almeno una violazione, e il numero dev'essere fra quelli visti. Le regole solo della v4 (temporanei, fili del toro, copie) si contano a parte. Si gira **un Vcycle con gli ingressi fermi, senza pause**: una pausa può nascondere uno scontro. Ogni controllo da K4 a K12 almeno 20 volte; K8 almeno 100 per ognuno dei tre tipi: porta della corsia, corsia contro core, corsia contro corsia | i due modi non sono d'accordo |
| P5 pausa | con la pausa del §6 nessuno scontro, con le pause vere (ingresso in ritardo, credito, fermata). Con un ciclo in meno almeno uno, su tori diversi, per il ritardo e il credito. Per la fermata si chiede solo zero scontri: con V = 1 a fine Vcycle non c'è più niente in volo | la pausa torna a hmax |
| P6 nomi | stato, copie, uscite e pacchi nella corsia, in tutti e due i tipi di banco fino al registro 4.095: letti, depositati, fotografati e ripristinati | |
| P7 velocità | tempo per Vcycle con un circuito finto da 14.252 operazioni, quante ne ha il Rocket piccolo (`../../contratti/ISA.md`), fatto da `genera_v5.py`. 20 Vcycle in una corsa sola, e i 200 si calcolano da quelli. Non è un confronto di velocità: serve solo a dire se C5a può usare questo interprete (200 cicli in meno di 30 minuti, meno di 1 GB di memoria) | |
| P8 prove delle prove | ogni regola nuova di `modello_v5.py`, limiti compresi, tolta o sbagliata una alla volta: le altre prove se ne accorgono sempre. L'elenco è scritto a mano; per non dimenticare niente, una volta si fanno anche i cambi **automatici** su ogni riga (ogni confronto, numero, segno, condizione e chiamata), e ogni cambio che sfugge o entra nell'elenco con una prova nuova, o si spiega | un cambio che nessuno vede |
| P9 limiti (scelta 6) | parole, code e tabelle: un programma al numero esatto entra, con uno in meno viene rifiutato. Per la coda, 60 `XSEND` di fila da un core, dalla corsia e da tutti e due, con il conto rifatto in un secondo modo; anche con la corsia sulla FPGA 1 | la coda della corsia si conta a s + L |

## Dove gira
Contenitore di Claude, non GitHub Actions.
- **Quanto dura** (STIMATO dalle prove della v4: 20 circuiti per 2 voli in 3,4 s, MISURATO qui): P1, P3, P5, P6 secondi; P2 circa 1 minuto; P4 circa 2 minuti; P7 circa 1 minuto; P8 circa 20 minuti su 4 core (6 l'elenco, 13 i cambi automatici). P8 si divide per guasto, P2 e P4 per seme.
- **Installazione:** niente da installare, Python 3 e basta, in tutti e due i posti. GitHub non farebbe guadagnare: anche là 4 core.
- **Memoria:** sotto 1 GB su 15. **Stesso risultato nei due posti:** sì, passa o non passa e conteggi con semi fissi. P7 è un tempo: si scrive la CPU.

## Stima
Il piano dice 2 g, cioè circa 4 ore e mezza al ritmo del piano (2,2 ore per giorno). C1, stimato uguale, è durato 1 ora (MISURATO).
| Lavoro | Ore | Motivo |
| --- | --- | --- |
| Interprete e caricamento | 0,7 | circa 300 righe, quasi tutto è estensione |
| Generatore con la corsia | 0,7 | circa 250 righe: posti, banchi, porte, catene di riporto intere |
| Prove e guasti | 0,8 | P4 è la parte nuova |
| gstack e revisore, 3 giri | 1,0 | come C1 |
| **Totale** | **3,2** | STIMATO |

## Piani B
- **Della scelta 1:** se `modello_v4.py` cambia sotto di noi, le prove lo dicono (impronta dei file di fuori) e si resta al commit fissato.
- **Della 3:** se i due modi non danno la stessa risposta e la causa sta in `corsia_isa.py` o nel contratto, si scrive il caso minimo e lo si corregge lì, dentro C1, con un'altra revisione: `../prova/` non è di nessun lavoro in corso.
- **Della 7:** se P7 dice che C5a non ci sta, si estende `motore4.cpp` da fuori: circa 1 g.
- **Se la sintesi sceglie la strada B** (core di oggi, ISA v2): restano corsia, banchi, porte, riporti, prove P1 e P4; cadono pausa, cassetta e lotti.

## Cosa è cambiato dopo il giro 1
| Rilievo | Correzione |
| --- | --- |
| P1: i 20 programmi di C1 violano K10 apposta (alto, esterno; medio, gstack) | detto cosa prova P1 e i tre adattamenti |
| P4: "se e solo se" falso con un codice giusto (alto, gstack; medio, esterno) | confronto per numero, solo K4-K12, senza pause |
| P2: quasi nessun riporto (medio) | catene vere e minimi |
| Scelta 6 senza prove (medio, tutti e due) | P9, e i suoi guasti in P8 |
| Punti della v4 da estendere (medio) | tabella sopra |
| P3: 5-6 guasti non danno lo stesso numero dal file (medio e basso) | casi scritti uno per uno |
| `banco4.cpp` di nessuno (medio) | passa a C7, scritto nel contratto |
| P5 e la fermata; P7 senza origine; scelta 3 troppo forte (bassi) | corretti |

## Cosa è cambiato dopo il giro 2
| Rilievo | Correzione |
| --- | --- |
| Memoria che cresce a ogni Vcycle (medio, tutti e due) | le note si buttano a ogni Vcycle; P7 fa 20 Vcycle in una corsa e controlla la memoria |
| P8 non copriva ogni regola (medio, tutti e due) | casi nuovi in P3, P6 e P9, registri riusati in P2 e P4, elenco da 77 a 100 guasti (101 dopo il giro 3), e i cambi automatici su ogni riga (`cambi_automatici.py`) |
| Numeri di P7 diversi dal file; `guasti.txt` composto da due corse (bassi) | rilanciati, copiati dall'uscita |
| Un valore non intero in un core normale; `F` enorme (bassi) | rifiutati |
| `Limiti` chiedeva le istruzioni a parte, che chi legge i file non ha (basso) | le prende dal programma |
| `strada`: codice che nessuno usa (basso) | tolta |
| Scelta vuota delle prove che esce 0; minimo dei riporti 48 e non 50 (bassi) | corretti |

## Cosa è cambiato dopo il giro 3 (pulito per tutti e due, solo bassi)
| Rilievo | Correzione |
| --- | --- |
| Un numero non intero nei nomi, nei lotti o nelle memorie passava, poi un errore di Python (tutti e due) | un controllo solo su tutto il documento, con i casi in P3 |
| Nessuna prova con la parte della rete diversa da 1.792-2.047 (gstack) | tre programmi con R e Rn diversi in P6, due guasti in più |
| `cambi_automatici.py` contava come visto un cambio fermato dal tempo, e saltava le condizioni fatte di un nome solo (gstack; esterno) | contati a parte; condizioni aggiunte |
| 139 programmi con riporto a 1: contati su 200, non su 400 (esterno) | scritto in `RISULTATI.md` |
