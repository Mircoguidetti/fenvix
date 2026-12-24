# Revisore esterno: che cosa sblocca E2 (24/12/2026)

Ogni giro: un'altra istanza di Claude, nuova, con solo i file e la domanda. Ha provato in copie fuori dal repository.

## Giro 1: 0 critici / 2 alti / 4 medi / 7 bassi. Non pulito
| Gravità | Rilievo | Che cosa è cambiato |
| --- | --- | --- |
| alto | l'innesto di E3 non aveva prove: i comandi AWS di oggi non portano i vincoli e non misurano un secondo orologio | §2, prova 9 e una trappola; l'innesto lo fa lo stesso thread |
| alto | nessuna prova che core, memoria e maschera dati ai comandi arrivino a Vivado: L2 si pagherebbe a 64 core | §1, prova 3 |
| medio | `guasti4.py` si ferma con il core nuovo e nessuna prova lo rilancia (provato) | §1, prove 2 e 6 |
| medio | il workflow di E2 parte solo dal ramo comune: spingeva a salvare un lavoro a metà | trappola e testi |
| medio | mancavano gli strumenti nei testi: Yosys e `tclsh` 8.6 | testi. Poi `tclsh` compilato qui dai sorgenti: `test_macchina.sh` passa |
| medio | due documenti restavano falsi | file permessi del §1 |
| basso | sette dettagli: lettori della lista dei guasti, `fnx_cl_mappa.h`, righe finte per `regola.py`, `memory_mask.py` che da solo non parte, passi da saltare in H1, memorie da file nell'host, `prova_mappa` | corretti tutti |

Confermato dal revisore: nessuno scontro fra i tre lavori né con i sette rami recenti; 7 prove su 7 con il core nuovo; con la coda nelle LUT Yosys passa da 5 a 4,5 Block RAM per core. I tre lavori possono partire: sì.

## Giro 2: 0 critici / 1 alto / 3 medi / 6 bassi. Non pulito
| Gravità | Rilievo | Che cosa è cambiato |
| --- | --- | --- |
| alto | la prova sulla taglia leggeva il testo: con il valore scritto nel file ma non usato dal top i core restano 64 (provato con Yosys) | §1, prova 3: si conta nel circuito costruito, senza passare parametri |
| medio | stesso difetto per i vincoli dell'orologio: il kit legge i file per nome | §2, prova 9 |
| medio | valori di serie e "valore mancante" si contraddicevano | trappola: `lancia.sh` non ha valori di serie |
| medio | mancava `fai_ponte.py --controlla`: rilanciandolo il registro 0x30 sparisce senza avvisi (provato) | §1, prova 1 |
| basso | coda: il massimo visto è 85 e non 60; H1 non è il più lungo prima di T2; quattro documenti in `regola.py`; permessi di E3 per l'innesto; H1 e il circuito del giorno; percorso di K1 6-8 % più lungo in Yosys | corretti tutti |

Terza volta che una prova non vede il suo errore: aggiunta una regola per tutte le prove dei tre lavori. Si guarda il circuito costruito, e ogni prova si vede fallire con l'errore apposta.
Confermato: nessuno scontro, 7 prove su 7, `guasti4.py` con un solo testo da rifare su 179, 4,5 Block RAM per core. I tre lavori possono partire: sì.

## Giro 3: 0 critici / 0 alti / 2 medi / 3 bassi. Pulito
| Gravità | Rilievo | Che cosa è cambiato |
| --- | --- | --- |
| medio | con il generatore di orologi di AWS servono le sue IP e la porta SDA; il Vivado finto non se ne accorge | §2, trappola e prova 9 |
| medio | H1, prova 8, se E3 è già sul ramo | §3, prova 8 e ultima trappola |
| basso | costanti di `guasti4.py`; `FNX_TIENI=1`; `regola.py --prova` anche per E3 | corretti |

Confermato: nessuno scontro con 7 rami, 7 prove su 7, 4,5 Block RAM per core. I tre lavori possono partire: sì.
