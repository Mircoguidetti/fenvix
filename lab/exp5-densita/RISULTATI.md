# C0: densità per server con RAM e CPU insieme (calcolo, stima)

Programmi:
- `densita.py`: valore atteso su una griglia di quantili.
- `densita.awk`: estrazione casuale.

Le due uscite coincidono (al massimo 1 sandbox e 0,01x di differenza). Il revisore esterno nota che l'awk usa le stesse formule e costanti: è un controllo aritmetico, non un metodo indipendente.

Cosa si conta e le ipotesi sono scritte in testa a `densita.py`:
- dati RAM e CPU dalla prova 1;
- server da 8 vCPU e 30 GiB;
- quota di attesa da Ambar;
- preavviso perfetto per tutti.

## Risultato

- **Attese del modello (secondi)**: il nostro metodo R perde sempre. Riaccendere costa 4,1 s di CPU per risveglio, contro 0,6-1,4 s dello swap, quindi la CPU finisce prima della RAM. Con u = 0,05 core: R 0,28x, swap pigro di Kubernetes 1,61x.
- **Attese di 1 minuto**: lo swap vince (3,84x contro 1,39x).
- **Attese di 10 minuti (utente via)**:
  - Dopo minuti di assenza non c'è preavviso, quindi il dato giusto è R-tardi (15,5 MiB, 6,4 s di CPU, ritardo 2,45 s, massimo 2,58). Ricalcolo del revisore: con u = 0,05, R 560 sandbox contro 324 dello swap pigro; con u = 0,1, 412 contro 324.
  - R vince solo se la sandbox usa meno di circa 0,15 core mentre lavora (soglia di pareggio). u non è misurato.
  - Correzione dopo la revisione: la prima versione usava R con preavviso e scriveva "ritardo 0,8 s trascurabile". Era sbagliato.
- **Il concorrente vero per le attese di minuti non è lo swap.** È la pausa o lo spegnimento dell'intera sandbox:
  - E2B pausa e reboot;
  - Agent Sandbox suspend con snapshot;
  - spegnimento per inattività dopo 15 s - 5 min (Blaxel, CodeSandbox, DigitalOcean: memo di mercato).
  - Questi liberano quasi il 100% della RAM. Contro di loro R non è confrontato.

## Limiti (dichiarati)

- La CPU per risveglio è quella di tutta la macchina. Include la ricarica di Chromium, la rilettura in Python di S e un giro di prescaldo in più di R: è gonfiata per tutti, di una quantità che non si conosce. Anche con la sola CPU certa di Vite (circa 2,9 s dal profilo di exp4), R sulle attese brevi fa 30 sandbox contro 126 dello swap pigro: quella conclusione regge.
- La RAM nella fase di lavoro è messa uguale per tutti (354 MiB). Non è misurata: dopo il ritorno R ne usa meno (154-163 MiB a 1 s).
- La RAM di S su 10 minuti è estrapolata da 12 s: se il dev server ritocca altre pagine nel tempo, S peggiora. Non misurato.
- Nessuna prova con più sandbox insieme.

## Conseguenza

- Sulle attese del modello (secondi) il nostro metodo R perde contro lo swap in ogni caso calcolato.
- Sulle attese di minuti vince contro lo swap solo con poca CPU in lavoro. Però lì il confronto giusto è la pausa dell'intera sandbox, oppure F (swap più congelamento), che tiene vivi l'agente e l'anteprima.
- Prossimo passo: la prova 3, attese lunghe, con questi concorrenti e la CPU misurata per container.
