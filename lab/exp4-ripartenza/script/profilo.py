"""Profilo della ripartenza di Vite (scenario R: dipendenze già preparate). Riavvia Vite con DEBUG e somma il tempo
per plugin (vite:plugin-transform) e per file (vite:time). Uso: python3 -I profilo.py"""
import sys, time, os, re, subprocess, collections
sys.path.insert(0, "/home/user/fenvix/lab/exp3-contro-scaleops/script")
import prova as P
os.environ["no_proxy"] = "127.0.0.1,localhost"
for k in ("http_proxy", "https_proxy", "HTTP_PROXY", "HTTPS_PROXY"): os.environ.pop(k, None)
cg = P.avvia_container(); P.avvia_dev(); P.scarica(f"http://127.0.0.1:{P.PORTA}/", time.time() + 60)
env = dict(os.environ, NODE_PATH=P.sh("npm root -g").strip())
for _ in range(2):
    subprocess.run(["node", P.CATTURA, f"http://127.0.0.1:{P.PORTA}/", "/tmp/exp4_urls.txt"], env=env, check=True, capture_output=True)
P.URLS[:] = sorted({u.split("?v=")[0] for u in open("/tmp/exp4_urls.txt").read().split()})
P.spegni_dev(cg); time.sleep(1)
t = time.time()
P.sh(f"docker exec -d {P.NOME} bash -c 'cd /app && DEBUG=vite:plugin-transform,vite:time exec npx vite --host 127.0.0.1 --port {P.PORTA} --strictPort > /tmp/v3.log 2>&1'")
P.scarica(f"http://127.0.0.1:{P.PORTA}/", time.time() + 30); t1 = time.time() - t
P.pronto(); tf = time.time() - t
print(f"prima pagina {t1:.2f} s, tutti i file {tf:.2f} s")
log = re.sub(r"\x1b\[[0-9;]*m", "", P.sh(f"docker exec {P.NOME} cat /tmp/v3.log"))
pl, nf = collections.Counter(), collections.Counter()
for l in log.splitlines():
    m = re.search(r"vite:plugin-transform ([\d.]+)ms (\S+)", l)
    if m: pl[m.group(2)] += float(m.group(1)); nf[m.group(2)] += 1
print("tempo di trasformazione per plugin (somma ms, file):")
for k, v in pl.most_common(8): print(f"  {k:30} {v:8.0f} {nf[k]}")
ft = [(float(m.group(1)), m.group(2)) for m in re.finditer(r"vite:time ([\d.]+)ms (\S+)", log)]
print(f"richieste {len(ft)}, somma {sum(x for x,_ in ft):.0f} ms; le più lente:", sorted(ft, reverse=True)[:5])
P.sh(f"docker rm -f {P.NOME} >/dev/null", check=False)
