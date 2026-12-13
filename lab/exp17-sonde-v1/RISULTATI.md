# Sonde per la plan-eng-review di fenvixd v1 (13/12/2026)

Prove brevi sulla macchina, fatte per la revisione tecnica (`docs/memos/fenvixd-v1-eng-review.md`). Nessun cambio
alla macchina: cgroup di prova creato e tolto, file in `/tmp`.

1. **Apiserver 1.35 e ridimensionamento.** `setup-envtest use 1.35.0` scarica `kube-apiserver`, `etcd`, `kubectl`.
   Il test in `resize_envtest_test.go.txt` (modulo in `/tmp/envchk/probe`, client-go v0.35.0, controller-runtime
   v0.23.0, Go 1.25.0 scaricato dal proxy) crea un pod con richiesta 1 GiB e lo ridimensiona a 256 MiB con
   `UpdateResize`. Risultato: `--- PASS: TestResize (4.05s)`, `resize ok: 256Mi`.
2. **Controller di cgroup v2 qui:** `cat /sys/fs/cgroup/unified/cgroup.controllers` → `hugetlb`. Memoria solo su v1.
   `/proc/meminfo` → `SwapTotal: 0 kB`. `/dev/kvm` assente. Kernel `6.18.44-fc-v1607`, 4 CPU, 16 GB.
3. **File nei cgroup:** `touch /sys/fs/cgroup/unified/fenvix-sonda-<pid>/scadenza` → `Permission denied`;
   `os.setxattr(cartella, 'user.fenvix.scadenza', b'123')` → riletto `b'123'`. Cartella tolta dopo.
4. **Kernel 6.18, `process_madvise` remoto:** `madvise_v6.18_1555-1567.c.txt` (da `mm/madvise.c`, tag v6.18):
   `MADV_WILLNEED` è tra i comandi ammessi su un altro processo; `madvise_v6.18_283-296.c.txt`: `madvise_willneed`
   percorre le pagine in swap (`swapin_walk_ops`).
5. **Strumenti come moduli Go fissati:** `go list -m -versions` → helm.sh/helm/v3 v3.22.2, kubeconform v0.8.0.
