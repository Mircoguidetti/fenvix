# Revisore esterno, risultati della corsia su lr10 (23/12/2026)

**Verdetto: PULITO** — 0 CRITICO, 0 ALTO, 3 MEDIO, 2 BASSO. Le due risposte reggono sui calendari e con i t_x stimati; tre frasi dicono più di quello che è misurato.
Lavoro in `/tmp/est5` (`c.py`, `par.py`, `all.py`, `sim.py`). Non ho letto gli altri rapporti in `gstack/`. Nessun file del repo cambiato, tranne questo.

## Confermati

- **Tabelle §1 e §2, margini, LUT, registri:** rifatti con un programma mio dai 96 JSON: tutti i VCPL, le velocità, le mediane e i casi al limite sono uguali. `conti.txt` e `conti-awk.txt` sono uguali fra loro.
- **Regola, punti 1 e 2:** 315 con la corsia contro 331 senza 1,123 / 1,213 / 1,122 (mediana 1,123); 420 contro 315 con la corsia 1,100 / 1,095 / 1,104 (mediana 1,100). Tutti sopra 1 e mediane sopra il 5%.
  Le soglie sono le stesse nei commit `e9cbbb31` e `a14af8fb`.
- **Tutti i 96 calendari, controllo mio dai `.cal`** (senza `ricontrolla.py`): VCPL uguale alla fine dell'ultimo nodo, al più 1 istruzione per ciclo nei core normali e 8 nella corsia, core usati entro k, Lf 4, salto 4: 0 sbagliati.
- **Tre calendari eseguiti con valori a caso** (il `sim.py` riletto, `.cal` letti con `ricontrolla.leggi_cal`): FPGA 6, 420 core con la corsia, seme 3; FPGA 1, 315 con la corsia, seme 3; FPGA 5, 331 senza corsia, seme 2: `ERRORI {}` in tutti,
  nessun registro oltre il tetto (corsia 254 e 256 su 256).
- **Il confronto senza corsia non è svantaggiato:** 600 giri di priorità invece di 30 sulla FPGA 5 danno 2.813 (era 2.814, seme 2) e 2.550 (era 2.555, seme 3) a 331 core. Anche con il 331 al suo limite la corsia resta a 1,074-1,086.

## Da correggere

**M1 (MEDIO), §2 "Il caso peggiore", risposta 2.** Il `limite` con la corsia non è il minimo "di quella divisione": dipende da quali istruzioni la ricerca ha messo nella corsia. Prova: stessa divisione (`p0-k315-N4-s1.bin`), limite 2.099 nel JSON
  principale e **2.059** in `risultati/banchi512-s1.jsonl`; `limite()` in `corsia.cpp` non usa il numero di registri, quindi cambia solo l'insieme. Prendendo per ogni FPGA il più basso dei due, la macchina del seme 1 ha limite 2.059, non 2.099:
  i 420 core andrebbero 1,048 volte più veloci, non 1,063, cioè sotto la soglia del 5%. La risposta 2 misurata resta (1,100): cade solo il "caso peggiore".
  Correzione: "Il `limite` è il VCPL sotto il quale quella divisione, **con quelle istruzioni nella corsia**, non può scendere. Senza corsia vale per ogni calendario; con la corsia un altro insieme può avere un limite più basso
  (FPGA 0, seme 1: 2.059 invece di 2.099). Quindi per la risposta 2 1,061-1,068 è un'indicazione, non il caso peggiore."

**M2 (MEDIO), "In breve" 3 e §3, primo punto.** "Core in più non accorciano né l'una né l'altra" è smentito dai dati: senza corsia, da 331 a 420 core il VCPL scende in **22 coppie su 24** (rapporto mediano 0,91). La macchina non migliora perché la
  ferma la FPGA 5 (2.685, 2.674, 2.476). E, a differenza della risposta 1, questa dipende dal calendario: i limiti della macchina scendono da 2.441 / 2.424 / 2.416 a 2.195 / 2.230 / 2.282 (1,085 / 1,067 / 1,045 volte, t_x 2,74).
  Con 600 giri la FPGA 5 a 420 resta comunque a 2.684 e 2.627, quindi il risultato misurato regge.
  Correzione, In breve 3: "Senza corsia, **con questo calendario**, i core in più non servono alla macchina: 0,96, 1,04 e 1,03 volte. Quasi tutte le FPGA scendono (22 coppie su 24), ma la 5 no." §3: "Core in più non accorciano la fila, e nella FPGA 5
  neanche la coda."

**M3 (MEDIO), riga 4 e "In breve" 1.** "Regola scritta prima" senza dire che il punto 4 (quale numero entra nella regola) è cambiato dopo aver visto le FPGA 5 e 6 a 315 core, seme 1. Il `PIANO.md` lo dice, `RISULTATI.md` no
  (`git diff e9cbbb31 a14af8fb -- docs/rtl-fpga/corsia-lr10/PIANO.md`). Il cambio pesa: con la ricerca prevista prima la FPGA 6 era a **2.541** (`risultati/python/p6-k315-N4-s1.json`) contro 2.549 della macchina senza corsia,
  cioè al più 1,003 volte nel seme 1; con la ricerca lunga è a 2.194. La conclusione regge lo stesso, perché il calendario da 2.194 esiste ed è giusto, ma chi legge deve saperlo.
  Correzione, riga 4: "Soglie e punti 1-3 scritti prima; il punto 4 (vale il numero della ricerca lunga) è cambiato dopo le FPGA 5 e 6 a 315 core, seme 1: con la ricerca di prima la FPGA 6 era a 2.541, con quella lunga è a 2.194 (`PIANO.md`, 'Cosa è cambiato')."

**B1 (BASSO), "In breve" 1.** I valori 1,12 / 1,09 / 1,16 stanno accanto a "da 2.570 a 2.200", ma sono quelli contro il 331 con la priorità corretta. Da 2.570 a 2.200 fa 1,128 / 1,097 / 1,168.
  Correzione: "In velocità è **1,13 volte** (t_x 2,74; 1,10 con 6,38; 1,17 senza scambio). Contro lo stesso 331 core con la priorità corretta, che è il confronto della regola: 1,123, 1,213 e 1,122, mediana 1,12."

**B2 (BASSO), §7.** Restano i segnaposto `@@REV@@` e `@@FINE@@`: da riempire prima del commit.

## Aperti (senza prova, non contano nel voto)

- `PIANO.md` dice che il nuovo punto 4 è "scritto prima di ogni numero a 420 core". Git non lo può mostrare: il commit `a14af8fb` (04:03 UTC) contiene insieme la regola nuova e i primi risultati a 420 core (FPGA 6 alle 03:59, FPGA 5 alle 04:01 UTC).
- I 512 registri per banco sono provati con un seme solo, il 1: "i registri non sono il freno" vale per quello.
- Non ho rifatto le divisioni (`prepara.py` vietato) né il confronto nodo per nodo con Python; t_x, LUT e core per FPGA restano stime, come scrive il documento.
