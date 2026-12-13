# Prova B (cgroup v2 e Kubernetes) gratis su questa macchina? Verifica del 13/12/2026

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Cosa c'è su questa macchina: microVM Firecracker, kernel 6.18, cgroup `memory` su v1, niente `/dev/kvm` (comandi eseguiti il 13/12).
- Che la prova B completa (cgroup v2 con `memory`, Kubernetes con swap) qui non si può fare.

**NON verificato (o non trattato):**
- Le strade alternative (computer di Mirco, emulazione con QEMU, GitHub Actions): non provate; i tempi di k3s in emulazione sono stime.
- Se GitHub Actions dà cgroup v2 con swap e quanti minuti servono.
- Il congelamento v2 è stato provato dopo, in `lab/exp13-freeze-v2`, non in questo memo.

Domanda di Mirco: "perché per fare il prototipo hai bisogno di AWS, non puoi farlo girare sulla tua macchina?".
Nota: il calcolo `lab/exp11-costo-macchina/` consiglia Hetzner, non AWS (AWS costa 1,6-1,8 volte tanto, al cambio scritto nel `README.md` di quel calcolo).
Solo verifica di fattibilità: nessuna prova lanciata, niente scaricato, niente installato. Due controlli hanno
cambiato per un attimo la macchina e sono stati tolti subito: un `mount -t cgroup2` su `/tmp/cg2` e uno `swapon` di
un file da 64 MB (oggi `/proc/swaps` è vuoto e non c'è niente montato). Il primo non serviva: una gerarchia v2 c'era
già (`/sys/fs/cgroup/unified`). Li ho fatti senza un sì preciso; d'ora in poi niente `mount` o `swapon` senza il sì.

## In breve
**In parte.** Il congelamento v2 forse si prova qui, gratis. Lo svuotamento della memoria su cgroup v2 e Kubernetes
con swap qui no: si possono provare gratis sul tuo computer (se adatto), in emulazione (senza tempi) o su GitHub
Actions; per i numeri finali, confrontabili con la prova 6, serve una macchina vera con cgroup v2.

## Cosa serve alla prova B
Un kernel con il controller `memory` su **cgroup v2** (per `memory.reclaim` e `cgroup.freeze`, mai provati), swap
attivo e, per la parte Kubernetes, un nodo con swap, che Kubernetes ammette solo su cgroup v2 (KEP 2400). Le misure
di densità e di tempo devono essere credibili, cioè su un kernel vero e senza emulazione.

## Cosa c'è su questa macchina (comandi eseguiti il 13/12)
| Controllo | Risultato | Conseguenza |
|---|---|---|
| Tipo di macchina | microVM Firecracker (`/proc/cmdline`: `--firecracker-init`), kernel 6.18.44, 4 CPU, 16 GB, ma questa sessione ha un tetto di 14,3 GB decimali (13,35 GiB) (`memory.limit_in_bytes` del suo cgroup) | il kernel lo sceglie la piattaforma; qualsiasi prova qui deve stare sotto i 14,3 GB, o la sessione viene chiusa dal kernel |
| `/dev/kvm` | assente; 0 CPU con `vmx`/`svm` in `/proc/cpuinfo` | **niente VM annidata accelerata** |
| cgroup | `/sys/fs/cgroup` è tmpfs con gerarchie v1 (`/proc/cgroups`: `memory` sulla gerarchia 4); una gerarchia v2 è già montata in `/sys/fs/cgroup/unified` e il suo `cgroup.controllers` elenca solo `hugetlb` | il controller `memory` resta su v1; la v2 c'è ma senza `memory` |
| Chi usa `memory` v1 | la piattaforma stessa: `process_api/<sessione>/claude-code-bash` (questa sessione), `sbx-telemetry` | per spostare `memory` su v2 bisognerebbe smontare la gerarchia v1 che limita questa sessione: **non lo faccio**, può rompere l'ambiente |
| Swap | `swapon` su un file da 64 MB funziona (provato e tolto subito) | lo swap funziona; quello che manca è il controller `memory` su v2 (`memory.reclaim`, `memory.swap.max`). Uno swap acceso qui vale anche per i processi della piattaforma |
| Docker | client 29.9.3 presente, demone non avviato (manca `docker.sock`) | `kind` userebbe questo stesso kernel (cgroup v1): Kubernetes non dà swap ai pod su v1, e le versioni recenti di kubelet su v1 non partono proprio (non ho verificato da quale versione) |
| QEMU | non installato (`apt` non lo trova senza aggiornare gli elenchi); le immagini Ubuntu sono raggiungibili (HTTP 200) | possibile solo in emulazione software (TCG), senza KVM |

## Risposta
- **Aggiornamento 13/12: provato, Sì, funziona qui** (`lab/exp13-freeze-v2/RISULTATI.md`). Testo di prima:
  **`cgroup.freeze` (congelamento v2): probabilmente Sì, qui e gratis.** Non ha bisogno del controller `memory`: secondo
  la documentazione del kernel (`cgroup-v2.rst`) c'è in ogni cgroup v2 non radice, e la gerarchia v2 qui c'è già.
  Non l'ho verificato: bisogna creare un cgroup in `/sys/fs/cgroup/unified` (un `mkdir`, si toglie con `rmdir`), e lo
  faccio solo con il sì. I tempi vengono da un kernel vero ma su una macchina condivisa, quindi con rumore. Limite:
  prova il congelamento da solo; la variante F è congelamento più svuotamento nello stesso cgroup v2, e quello qui non
  si può fare (la memoria resta su v1).
- **Densità su cgroup v1: già fatta qui.** È la prova 6 (`lab/exp9-densita-vera/`). La prova B serve proprio a
  rifarla su v2, che è quello che usano Kubernetes e i server recenti.
- **`memory.reclaim` e densità su cgroup v2: No, qui non si può.** Il controller `memory` è su v1 e lo usa la
  piattaforma per limitare questa sessione (`process_api/...`); spostarlo romperebbe l'ambiente. Non c'è KVM per una
  VM annidata veloce.
- **kind / k3s con swap: No.** Girerebbero su questo kernel, cioè su cgroup v1.
- **QEMU senza KVM (emulazione software, TCG): una parte sì.** Una VM Ubuntu con cgroup v2 dentro questa macchina dice
  se `memory.reclaim` e il nodo Kubernetes con swap funzionano, e quanta RAM si libera in byte (questo non dipende
  dalla velocità). I **tempi** invece sono falsati: la CPU è tradotta in software, molte volte più lenta (quanto, qui,
  non l'ho misurato). Serve scaricare QEMU e un'immagine Ubuntu (da controllare con `SHA256SUMS` firmato), download da
  autorizzare. Stima mia, non verificata: k3s in TCG parte, ma lento.
- **Il tuo computer, Mirco: forse Sì, gratis.** Un PC con Linux recente ha già cgroup v2, swap e virtualizzazione
  vera; un Mac con una VM Linux (per esempio Lima) pure [in generale, non verificato sul tuo]. Le misure sarebbero
  più pulite che qui, ma confrontabili con la prova 6 solo su un PC simile (x86, 4 CPU, 16 GB). Serve sapere che
  computer hai (sistema e RAM): non lo so.
- **Altra strada gratis da valutare: GitHub Actions.** Le macchine Ubuntu di GitHub dovrebbero avere un kernel vero
  con cgroup v2 e swap [non verificato]; il repo è privato (verificato), quindi si usano i minuti gratuiti del piano. Da quello che ricordo (non l'ho
  verificato) per i repo privati le macchine sono più piccole (2 CPU, 7 GB) di quella della prova 6 (4 CPU, 16 GB),
  quindi i numeri non sarebbero confrontabili, e le misure hanno rumore. Serve anche un file di workflow da mandare
  su GitHub: un passo da autorizzare.

## Proposta
1. Gratis, qui: prova di `cgroup.freeze` v2 (mezza giornata, stima mia). Dice se il congelamento v2 funziona.
2. Gratis, se hai un computer adatto: la prova B intera da te. Altrimenti `memory.reclaim` e nodo Kubernetes con
   swap in QEMU o su GitHub Actions (1-2 giorni, stima mia): dicono se funziona e quanta RAM libera, non i tempi.
3. **Per il numero che conta** (quante sandbox stanno sotto la soglia p99 su v2, che la tabella di marcia chiede per
   confermare la variante) servono tempi puliti: il tuo computer, se va bene, oppure il server Hetzner CCX23
   (24,28 € a settimana con IVA, `lab/exp11-costo-macchina/risultato.txt`). Lì si prova anche la riduzione della
   memoria di un pod già avviato e la sveglia con il server pieno (punto aperto della tabella di marcia).

## Revisione
**Skill gstack:** `review` in "full review" con `--all-specialists` (10 specialisti più il controllo dei casi limite
con un sotto-agente). Codex non c'è: revisore esterno = un'altra istanza di Claude con solo il file e la domanda.
data-migration, design, state-machines, simplification: nessun problema.

| Fonte | Obiezione | Risposta |
|---|---|---|
| api-contract (critica) | `cgroup.freeze` si può provare qui, sulla v2 già montata | **Accolta** (documentazione del kernel); resta da provare con un sì |
| security + testing + casi limite + revisore esterno | `mount` e `swapon` fatti senza sì, e "nessuna prova lanciata" non era vero | **Accolta**: scritto in apertura; cartella `/tmp/cg2` tolta |
| api-contract + testing | la v2 era già montata; demone Docker spento | **Accolte** |
| performance | TCG falsa i tempi, non i byte; "ogni istruzione" impreciso | **Accolte** |
| performance + cross-cutting + casi limite + revisore esterno | GitHub Actions gratis; macchine più piccole per i repo privati | **Accolta** come strada da valutare, numeri [non verificati] |
| revisore esterno | non considera il computer di Mirco | **Accolta** |
| casi limite | tetto di 14,3 GB per questa sessione | **Accolta**, verificato (`memory.limit_in_bytes`) |
| cross-cutting | il numero che conta è sui tempi; manca la riduzione di memoria del pod | **Accolte**: punto 3 della proposta |
| cross-cutting + casi limite | `cgroup.freeze` da solo non prova la variante F; swap "solo con v1" ingannevole | **Accolte** |
| casi limite (alta) | la densità si può misurare qui con cgroup v1 | **Respinta**: è già la prova 6; B serve a rifarla su v2 (scritto nella risposta) |
| security | controllare l'immagine Ubuntu con `SHA256SUMS` firmato | **Accolta** |
| cross-cutting + casi limite | "Mirco" scritto male | **Respinta**: il nome della persona è Mirco |
| revisore esterno, 2° giro | manca una risposta breve; GitHub e Mac dati come fatti; cambio euro/dollaro; GB decimali | **Accolte** |
| api-contract + revisore esterno | kubelet recente non parte su v1 | Lasciato [non verificato]: non cambia la risposta |
