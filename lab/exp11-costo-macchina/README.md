# Costo della macchina per la prova B (cgroup v2 + Kubernetes con swap)

Sì di Mirko al calcolo: 13/12/2026. La spesa vera va chiesta a parte. Etichette come in `docs/handoff.md`.

**Cosa vendiamo e a chi:** `fenvixd`, che libera la RAM delle sandbox degli agenti AI mentre aspettano, per aziende che
le fanno girare sui propri server o Kubernetes. Questo calcolo non è un numero di mercato: è il costo di una nostra prova.

## Cosa si conta
Il noleggio di **una** macchina da 4 vCPU e 16 GB (come il banco della prova 6, così i numeri si confrontano), con
disco e indirizzo IPv4 pubblico (serve per collegarsi), per tutte le ore in cui la macchina **esiste**: Hetzner fa
pagare il server "until you delete them, independent of their state" [fonte 2], cioè anche spento. Su AWS una macchina
ferma non paga l'istanza ma paga il disco [non verificato oggi]: per semplicità si conta tutto acceso.
Non si contano traffico, backup, tempo di Claude.

## Risultato [calcolo: `costo.py dati.json` (metodo 1: prezzi orari) e `verifica.sh` (metodo 2: prezzo mensile Hetzner e seconda fonte AWS, conti per giorno)]

| Durata (macchina sempre esistente) | Hetzner CCX23 | AWS m7i.xlarge + 160 GB di disco |
|---|---|---|
| 1 settimana (168 h) | 19,9 € (24,3 € con IVA 22%) | 37,7 $ (46,0 $ con IVA 22%) |
| 2 settimane (336 h) | 39,8 € (48,6 € con IVA 22%) | 75,4 $ (92,0 $ con IVA 22%) |

Il metodo 2 parte da prezzi diversi (mensile invece che orario per Hetzner, DoiT invece di Vantage per AWS) e dà
40,0 € e 75,3 $ per due settimane, contro 39,8 € e 75,4 $ (`risultato.txt`): differenza sotto l'1%. Limiti dichiarati:
i prezzi Hetzner vengono tutti dalla pagina ufficiale (i siti di confronto mostrano prezzi vecchi, prima dei rincari,
per esempio 24,49 €/mese [fonte 6]); Vantage e DoiT copiano lo stesso listino AWS. Con questi prezzi il tetto mensile
di Hetzner scatterebbe solo dopo 86,49 / 0,1178 = 734 ore, quindi per queste durate non conta.

**Confronto:** AWS costa di più anche senza convertire. Con un cambio tra 0,85 e 0,95 € per dollaro [non verificato
oggi], 2 settimane su AWS sono 64-72 €, cioè 1,6-1,8 volte Hetzner.

**Raccomandazione (deciso da Claude, da rivedere):** Hetzner CCX23 a Norimberga (i prezzi letti sono per quella sede), con un limite di spesa di **60 € IVA compresa**.
Le due settimane costano 48,6 €; 60 € coprono fino a circa 415 ore (17 giorni), così un ritardo o qualche ora in più
non sfora. **Il limite è una regola nostra, non automatico:** Hetzner fattura ogni ora iniziata finché il server esiste
[fonte 2]; un blocco automatico della spesa nelle fonti lette non c'è. Si cancella appena la prova finisce: spegnerla
non basta.

## Cosa non è verificato / cosa serve
- Che l'immagine Ubuntu di Hetzner parta con cgroup v2: **non l'ho verificato**. È il primo controllo sulla macchina
  (`stat -fc %T /sys/fs/cgroup` deve dare `cgroup2fs`).
- Lo swap dei nodi Kubernetes funziona solo su cgroup v2 e solo per i pod Burstable [fonte 5].
- **Serve Mirko:** l'account Hetzner (con carta) lo può aprire solo lui; poi una chiave SSH per Claude. Che questa
  sessione di Claude possa collegarsi via SSH a una macchina esterna **non l'ho verificato** (dipende dalla rete
  dell'ambiente).
- Prezzi letti una volta, da copie del servizio di lettura datate 12/12/2026: possono essere cambiati. Le copie non
  sono nel repo, quindi vanno ricontrollati sulla pagina prima di pagare.
- IVA 22% presa come per un privato in Italia; con partita IVA di solito si applica il reverse charge [non verificato].
- AWS: IPv4 pubblico a 0,005 $/h [non verificato oggi]; regione us-east-1 (le regioni europee costano di più, non
  controllato).

## Fonti
1. Hetzner Cloud, CCX23: 4 vCPU AMD dedicate, 16 GB, 160 GB NVMe; 0,1178 €/h; tetto 86,49 €/mese (Norimberga), IVA
   esclusa: https://www.hetzner.com/cloud/general-purpose
2. Hetzner, fatturazione ("We will bill you for your servers until you delete them, independent of their state";
   tetto mensile; ore arrotondate per eccesso): https://docs.hetzner.com/cloud/billing/faq/
3. Hetzner, IPv4 primario 0,50 €/mese IVA esclusa: https://docs.hetzner.com/general/infrastructure-and-availability/ipv4-pricing
4. AWS m7i.xlarge, us-east-1, on-demand: 0,202 $/h (https://instances.vantage.sh/aws/ec2/m7i.xlarge), 0,2016 $/h
   (pagina DoiT che riporta anche il prezzo on-demand: https://www.doit.com/compute/spot/us-east-1/m7i.xlarge). EBS gp3: 0,08 $/GB-mese (esempio della pagina ufficiale,
   regione non nominata): https://aws.amazon.com/ebs/pricing/
5. Kubernetes swap ("this feature is limited to cgroupv2 only"; "Swap access is granted only for pods of Burstable
   QoS"): https://github.com/kubernetes/enhancements/blob/master/keps/sig-node/2400-node-swap/README.md
6. Prezzo vecchio su sito di confronto: https://www.whtop.com/plans/hetzner.com/128291

## Revisione
- Skill gstack `review` in modalità "full review" con `--all-specialists`: 10 specialisti (security, testing,
  maintainability, simplification, performance, data-migration, api-contract, state-machines, design, cross-cutting) e
  audit dei casi limite. Trovati: secondo metodo non indipendente, controllo awk non salvato, 100 ore impossibili
  (Hetzner fa pagare il server anche spento), euro e dollari confrontati senza cambio, tetto mensile solo in un metodo,
  IPv4 non contato, etichetta IVA fissa, mancanza del messaggio d'uso. Tutto corretto.
- Codex non è installato e `review` non ha un revisore esterno di riserva: come chiede `CLAUDE.md`, ho lanciato due
  volte un'altra istanza di Claude con solo i file. 1° giro: limite di 50 € senza margine e non automatico, secondo
  metodo con gli stessi dati, date e parole incoerenti, IVA presunta: tutto corretto. 2° giro: nome della skill e del
  revisore mancanti, "non conta mai" troppo forte, sede non indicata: corretti; "etichette come in `docs/handoff.md`"
  respinta, perché quella sezione delle etichette è ancora valida anche se il resto del file è superato.
