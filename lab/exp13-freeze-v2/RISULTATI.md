# Prova: congelamento cgroup v2 su questa macchina (13/12/2026)

Punto 1 della proposta in `docs/memos/prova-b-in-locale.md`. Autorizzazione: passo gratis e reversibile secondo
CLAUDE.md, sezione "Autorizzazione" (commit `2cf3ff0`), regola approvata da Mirco il 13/12 alle 16:58 ora di Roma
("Va bene"), dentro la sequenza proposta che aveva accettato ("Okay dimmi quando ti serve github").

## Cosa si è fatto
`prova_freeze.py` crea due cgroup nuovi, uno v2 (`/sys/fs/cgroup/unified/fenvix-prova-<pid>`) e uno v1
(`/sys/fs/cgroup/freezer/fenvix-prova-<pid>`, lo stesso tipo di congelatore usato dalla prova 6). In ognuno mette solo
un processo di carico creato per la prova (512 MB di memoria toccata pagina per pagina, poi un ciclo che conta e
scrive il contatore su file in modo atomico). Poi:
1. **Funziona?** In 5 cicli congela e controlla in due modi indipendenti che il processo sia fermo: il contatore non
   cambia e il tempo di CPU del processo (`/proc/<pid>/stat`) non cresce. Poi scongela e controlla che riparta.
   Misura anche dopo quanto il processo dà il primo segno di vita (il contatore cambia).
2. **Quanto ci mette?** 200 volte congela e scongela, misurando il tempo tra la richiesta e lo stato raggiunto
   (`cgroup.events` → `frozen 1` per v2, `freezer.state` → `FROZEN`/`THAWED` per v1), leggendo lo stato di continuo
   senza pause.
3. Quattro giri in ordine v2, v1, v1, v2, per non scambiare la deriva della macchina per una differenza tra versioni.

Sicurezza: controllo prima di partire che il carico stia sotto l'80% del tetto di memoria della sessione; nel cgroup
c'è solo il carico (controllato); ogni congelamento si scioglie da solo dopo 10 s (timer); una guardia in un processo
a parte scongela, chiude il carico e toglie il cgroup se lo script muore; alla fine lo script controlla che non
restino cgroup `fenvix-prova` (`cgroup_rimasti_dopo: []` in `risultato.json`).

Comando: `python3 lab/exp13-freeze-v2/prova_freeze.py 200 512` → `risultato.json`.

## Risultati (kernel 6.18.44, 4 CPU, macchina condivisa, 13/12 16:09 UTC)
| Giro | Funziona (5 cicli su 5, due controlli) | Congela: mediana / p99 / max (ms) | Scongela (richiesta): mediana / p99 / max (ms) | Dalla richiesta di scongelare al primo segno di vita (ms, 5 cicli) |
|---|---|---|---|---|
| v2 (1°) | **Sì** | 0,15 / 0,26 / 2,0 | 0,27 / 0,40 / 0,44 | 0,9-1,5 |
| v1 (2°) | Sì | 0,22 / 0,53 / 9,4 | 0,31 / 1,02 / 1,51 | 1,5-1,8 |
| v1 (3°) | Sì | 0,28 / 0,69 / 3,6 | 0,40 / 1,32 / 2,61 | 1,0-2,4 |
| v2 (4°) | **Sì** | 0,13 / 0,33 / 1,1 | 0,24 / 0,46 / 0,53 | 0,8-3,4 |

I 200 campioni di ogni giro sono in `risultato.json` (`campioni_congela_ms`, `campioni_scongela_ms`), con comando e
ora.

**Il congelamento v2 funziona** su questo kernel: in tutti i 10 cicli di controllo il processo si è fermato davvero
(contatore e CPU fermi) e poi è ripartito. I tempi di congelamento sono sotto il millisecondo in oltre il 99% dei casi in ogni giro, e di
pochi millisecondi nei casi peggiori (su 800 congelamenti, uno solo sopra 5 ms: 9,4 ms, su v1). In questa esecuzione v2 ha
tempi un po' più bassi di v1, ma la macchina è condivisa e le differenze sono di decimi di millisecondo: non dico
che una versione sia più veloce dell'altra.

Come leggere i numeri: "scongela" è il tempo della richiesta (il kernel toglie subito il segno di congelato).
L'ultima colonna parte dalla richiesta e arriva al primo cambio del contatore; il carico scrive il contatore una
volta ogni 20.000 giri, quindi è un limite superiore del ritorno al lavoro. La lettura dello stato da Python costa
decine di microsecondi, quindi i tempi molto piccoli sono un po' gonfiati. Il p99 su 200 misure si basa sui 2-3
valori più alti.

## Cosa questa prova non dice
- Un solo processo nel cgroup: con molti processi (un agente vero con i suoi figli) i tempi possono crescere. Non
  misurato. Una sola dimensione di carico (512 MB); mi aspetto che il tempo dipenda più dal numero di processi che
  dalla memoria, ma non l'ho misurato.
- Il carico lavora sempre in CPU; un agente vero aspetta spesso dentro chiamate di sistema: i tempi lì possono
  essere diversi. Non misurato.
- Vale per questa macchina "mista": la gerarchia v2 ha solo il controller `hugetlb`, la memoria è su v1.
- La memoria qui resta su cgroup v1: la prova **non** prova congelamento più svuotamento nello stesso cgroup v2,
  cioè la variante F completa su v2. Quello resta per i punti 2 e 3 della proposta (GitHub Actions o QEMU, poi un
  server vero).
- Macchina condivisa (microVM): i tempi hanno rumore; servono come ordine di grandezza.

## Revisione
**Skill gstack:** `review` in "full review" con `--all-specialists` (10 specialisti più il controllo dei casi limite
con un sotto-agente). Codex non c'è: revisore esterno = un'altra istanza di Claude con solo i file e la domanda.
data-migration, design, simplification: nessun problema. Il revisore esterno: "la prova mostra che il congelamento
v2 funziona qui", con punti minori. Accolto e corretto:
- sicurezza: controllo del tetto di memoria prima di partire; guardia esterna che scongela e pulisce se lo script
  muore; uscita pulita su SIGTERM; attesa di `THAWED` esatto in v1; cgroup rimasti segnalati e scritti nel JSON;
  carico controllato vivo prima di entrare nel cgroup; `wait` con limite;
- misura: 5 cicli di controllo invece di 1; lettura dello stato senza pause; giri in ordine v2, v1, v1, v2; scrittura
  atomica del contatore (la prima esecuzione corretta leggeva a volte il file vuoto, e 1-2 cicli su 5 risultavano
  "non ripartiti" per questo, non per il congelamento); tempo di ritorno al lavoro misurato dalla richiesta;
  campioni grezzi, comando e ora salvati;
- testo: niente "veloce quanto la prova 6" (v1 è misurato qui); niente legame con i 512 MB; limiti scritti sopra.
Accolto dal secondo giro del revisore esterno (numeri ricontrollati sui campioni: tutti giusti): "oltre il 99%",
frase sulla prima esecuzione tolta, guardia che chiude solo i processi del cgroup. Respinto anche lì: "Mirco" è il
nome della persona.
Respinto: "le regole citate non sono in CLAUDE.md" (due revisori). Ci sono: sezione "Autorizzazione", commit
`2cf3ff0`, approvata da Mirco; i revisori hanno letto una versione vecchia o non l'hanno trovata.
Resta come limite: tra l'avvio del carico e quello della guardia c'è un istante senza guardia (il carico non è
ancora congelato, quindi al peggio resta un processo da chiudere a mano); la guardia usa `kill -0` sul pid dello
script (se quel pid venisse riusato, la guardia non scatterebbe) e chiude solo i processi elencati nel cgroup.
Il carico, spostato nel cgroup `freezer` di prova, esce dal cgroup `freezer` della piattaforma per la durata della prova.
