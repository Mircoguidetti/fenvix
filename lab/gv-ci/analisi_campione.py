"""Modo 2: per ogni JOB Linux nei workflow del campione, cerca cio' che su gVisor e' difficile.
Cosa si conta: job (non minuti) con runs-on che non nomina macOS/Windows.
Categorie:
  servizi   = job con 'services:' (container di servizio: Postgres, Redis...; usano rete Docker e porte)
  container = job con 'container:' (job dentro un container)
  docker    = job che nei passi usa docker (run: con 'docker' / 'buildx' / 'compose', o uses: docker/*)
  priv      = 'privileged' o kind/minikube/k3d o setup-qemu (VM/kernel annidati, emulazione)
Uscita: tabella su stdout + analisi_campione.tsv (una riga per job)
"""
import os, sys, re, yaml
base = sys.argv[1]
rows = []
for repo in sorted(os.listdir(base)):
    for f in sorted(os.listdir(os.path.join(base, repo))):
        try:
            doc = yaml.safe_load(open(os.path.join(base, repo, f), encoding="utf-8", errors="replace"))
        except Exception:
            continue
        if not isinstance(doc, dict) or not isinstance(doc.get("jobs"), dict):
            continue
        for jn, j in doc["jobs"].items():
            if not isinstance(j, dict) or "runs-on" not in j:
                continue  # job che richiamano altri workflow (uses:) non hanno runs-on
            ro = str(j.get("runs-on")).lower()
            if re.search(r"macos|windows", ro) and not re.search(r"ubuntu|linux", ro):
                continue
            txt = yaml.safe_dump(j).lower()
            steps = j.get("steps") or []
            stxt = yaml.safe_dump(steps).lower()
            servizi = "services" in j
            container = "container" in j
            docker = bool(re.search(r"\bdocker\b|buildx|docker-compose|uses: docker/", stxt))
            priv = bool(re.search(r"privileged|kind-action|\bkind create\b|minikube|k3d|setup-qemu|/dev/kvm", txt))
            rows.append((repo, f, jn, servizi, container, docker, priv))
with open("analisi_campione.tsv", "w") as o:
    o.write("repo\tfile\tjob\tservizi\tcontainer\tdocker\tpriv\n")
    for r in rows:
        o.write("\t".join(map(str, r)) + "\n")
n = len(rows)
def q(i): return sum(1 for r in rows if r[i])
qualsiasi = sum(1 for r in rows if any(r[3:]))
print(f"job Linux: {n}  repo: {len(set(r[0] for r in rows))}")
for nome, i in (("servizi", 3), ("container", 4), ("docker", 5), ("priv", 6)):
    print(f"{nome:10s} {q(i):5d}  {q(i)/n:6.1%}")
print(f"{'qualsiasi':10s} {qualsiasi:5d}  {qualsiasi/n:6.1%}")
repos = {}
for r in rows:
    repos.setdefault(r[0], False)
    repos[r[0]] |= any(r[3:])
print(f"repo con almeno un job difficile: {sum(repos.values())}/{len(repos)} = {sum(repos.values())/len(repos):.1%}")
