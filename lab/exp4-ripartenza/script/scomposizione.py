"""Dove va il tempo di ripartenza del dev server (R): docker exec, porta aperta, prima pagina, tutti i file.
Uso: python3 -I scomposizione.py <ripetizioni>. Usa le funzioni di exp3 (prova.py)."""
import sys, time, socket, json
sys.path.insert(0, "/home/user/fenvix/lab/exp3-contro-scaleops/script")
import prova as P

def porta_aperta():
    s = socket.socket(); s.settimeout(0.05)
    try:
        s.connect(("127.0.0.1", P.PORTA)); return True
    except OSError:
        return False
    finally:
        s.close()

def misura(cg):
    t = time.time(); P.avvia_dev(); te = time.time() - t
    while not porta_aperta(): time.sleep(0.005)
    tp = time.time() - t
    P.scarica(f"http://127.0.0.1:{P.PORTA}/", time.time() + 30); t1 = time.time() - t
    P.pronto(); tf = time.time() - t
    t2 = time.time(); P.pronto(); tw = time.time() - t2
    return dict(exec_s=round(te, 3), porta_s=round(tp, 3), prima_pagina_s=round(t1, 3), tutti_file_s=round(tf, 3), di_nuovo_caldo_s=round(tw, 3))

import os, subprocess
os.environ["no_proxy"] = "127.0.0.1,localhost"
for k in ("http_proxy", "https_proxy", "HTTP_PROXY", "HTTPS_PROXY"): os.environ.pop(k, None)
cg = P.avvia_container()
P.avvia_dev(); P.scarica(f"http://127.0.0.1:{P.PORTA}/", time.time() + 60)
env = dict(os.environ, NODE_PATH=P.sh("npm root -g").strip())
for _ in range(2):
    subprocess.run(["node", P.CATTURA, f"http://127.0.0.1:{P.PORTA}/", "/tmp/exp4_urls.txt"], env=env, check=True, capture_output=True)
P.URLS[:] = sorted({u.split("?v=")[0] for u in open("/tmp/exp4_urls.txt").read().split()})
for i in range(int(sys.argv[1])):
    P.spegni_dev(cg); time.sleep(1)
    print(json.dumps(misura(cg)), flush=True)
P.sh(f"docker rm -f {P.NOME} >/dev/null", check=False)
