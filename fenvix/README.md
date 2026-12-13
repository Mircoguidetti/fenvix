# fenvix v1 (Go)

Un solo binario `fenvix` con tre sottocomandi: `nodo` (fenvixd), `controller`, `guardia`. Piano:
`docs/memos/fenvixd-v1-piano.md`; piano di costruzione: `docs/memos/fenvixd-v1-eng-review.md`.

## Stato (13/12/2026)

Costruito: B0 (scheletro, `go.mod` con Go 1.25.0 e moduli a versione fissata), `internal/stato` (chiavi a scrittore
unico e macchina a stati), `internal/cgroup` (v1 e v2, driver cgroupfs e systemd, alberi finti), B7 controller
(abbassa e rialza la memoria riservata dei pod Burstable con il ridimensionamento in place) con prove su un
apiserver 1.35 vero (envtest). Da fare: memoria (B2), congelamento e guardia (B3), protocollo (B4), chi è fermo
(B5), ciclo del nodo (B6), webhook (B8), chart (B9), metriche (B10).

Limite noto: i pod Guaranteed non sono gestiti. Abbassare il loro limite insieme alla richiesta è "best-effort"
(il kubelet lo salta se l'uso supera il nuovo limite), quindi per loro l'ordine deve essere "prima libera, poi
ridimensiona": va aggiunto alla macchina a stati e al piano.

## Prove

    make prove        # unità (cgroup finti, macchina a stati, logica del controller)
    make prove-kernel # root: congelamento v1 e v2 su cgroup creati dalla prova
    make envtest      # scarica kube-apiserver ed etcd 1.35.0 in .envtest/ (una volta)
    make prove-api    # controller contro l'apiserver vero
    make prove-tutte

Un livello che non può girare fallisce: mai un verde finto.

## Revisione

Giro 1: skill gstack `review` completa `--all-specialists`, con gli specialisti fatti in linea (fork senza
subagenti). 2 rilievi critici provati con un test che falliva e ora passa:
- il controller ridimensionava di nuovo una sandbox già addormentata quando fenvixd aggiornava la memoria attiva:
  il kubelet avrebbe riscritto `memory.swap.max = 0` (prova: `TestDecidiController` e `TestCicloDormiSveglia`);
- con la sveglia anticipata fatta da fenvixd (`nodo=sveglio`) le richieste restavano basse (prova:
  `TestDecidiController`).
1 rilievo basso corretto: la prova kernel registrava la pulizia del cgroup dopo i passi che possono fallire.
Il revisore esterno va lanciato dalla sessione principale.
