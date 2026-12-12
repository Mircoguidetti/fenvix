# Prova 3: attese lunghe (utente via per minuti)

Deciso da Claude, da rivedere.

## Perché

Il calcolo C0 (`lab/exp5-densita/RISULTATI.md`) dice che il nostro metodo R può valere soldi solo quando l'attesa dura minuti: l'utente si è allontanato e la sandbox resta accesa prima dello spegnimento per inattività della piattaforma. Lì R entra 6,0x contro 4,1x dello swap, ma quel numero è estrapolato da attese di 12 s.

Le domande da misurare:
1. In un'attesa di 5 minuti la RAM con lo swap resta bassa, oppure il dev server fermo ritocca le pagine e la riporta su?
2. Quanto costa tornare dopo 5 minuti, con R e con lo swap?

## Condizioni (stesso banco della prova 1, script di exp4)

Attesa di 300 s, 5 ripetizioni ciascuna, ordine casuale, seme 6:
- N, niente;
- S-disco-pigro: swap su disco senza rilettura, il caso più vicino allo swap dei nodi Kubernetes;
- S-disco: con rilettura 1,5 s prima;
- R-tardi: spento all'inizio, riacceso alla fine. Dopo minuti il preavviso non esiste.

## Misure

Le stesse della prova 1 (RAM principale, tempo per tornare pronti, CPU, swap), più la RAM per minuto dell'attesa (minuti 0-1, 1-2, 2-3, 3-4, 4-5) per vedere se sale.

## Previsioni (scritte prima)

- RAM di S-pigro sale nel tempo di 10-60 MiB (dev server e Node fanno lavoro periodico).
- R resta a circa 15-25 MiB.
- Ritorno: S-pigro circa 0,1-0,3 s; R-tardi circa 2,4 s.

## Regola (fissata prima)

R vale per questo regime se la sua RAM media in attesa è più bassa di quella di S-disco-pigro di almeno il 10% di N. Il ritardo al ritorno è tollerato fino a 3 s, perché dopo minuti di assenza E2B dichiara "several seconds" per il reboot.

## Limiti noti

- Banco con una sandbox sola e macchina scarica: lo swap dei nodi Kubernetes agisce solo sotto pressione, qui è imitato con un'uscita in swap fatta subito.
- cgroup v1.

## Revisione del piano (revisore esterno) e piano corretto

Il revisore ha trovato cinque problemi gravi, tutti accettati:
1. La regola sulla sola RAM era già soddisfatta dai dati della prova 1 (R-tardi 15,5 contro S-pigro 55,6 MiB) e ignorava la CPU, che è ciò che decide.
2. Con il limite del cgroup tenuto basso, la RAM di S non può salire: il ritocco si vede solo come swap continuo.
3. S-pigro non è lo swap passivo di Kubernetes.
4. Mancano i concorrenti veri per le attese lunghe: la pausa di tutta la sandbox e il congelamento (F).
5. La CPU di tutta la macchina è troppo rumorosa su 300 s.

Condizioni corrette, attesa di 300 s, 10 ripetizioni ciascuna, ordine casuale con seme 6:
- **N**: niente.
- **S-libero**: uscita in swap su disco all'inizio, poi limite tolto. Il dev server può riportare su le pagine, come con lo swap dei nodi senza limite tenuto. Nessuna rilettura.
- **F-pigro**: uscita in swap più congelamento; alla fine si scongela, senza rilettura. È l'equivalente in container della pausa con memoria (E2B pause, Agent Sandbox suspend): tiene vivi processi e anteprima.
- **R-tardi**: spento all'inizio, riacceso alla fine. In container è anche l'equivalente del "reboot dal disco" di E2B per la parte dev server.

La pausa senza memoria di tutta la sandbox (stop e riavvio a freddo del container) non si misura a parte: per il dev server è R-tardi, più la perdita dell'agente.

Misure in più:
- CPU del solo container (`cpuacct.usage`, browser e script esclusi);
- swap in/out per minuto;
- RAM per minuto.

Regola, fissata prima:
- Si rifà il calcolo di densità C0 per il regime "attese di 300 s, quota di attesa 0,9" con i valori misurati: RAM in attesa, CPU del container per ciclo, e RAM dopo il ritorno = N per tutti.
- R vale per questo regime se, con u = 0,1 core, fa entrare più sandbox sia di S-libero sia di F-pigro.
- Si riporta anche la soglia di pareggio u*.
- Il ritardo al ritorno e la perdita di stato dell'anteprima (R) si riportano a parte.
