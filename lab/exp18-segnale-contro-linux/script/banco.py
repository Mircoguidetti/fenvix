"""Banco della prova 18: una prova = una condizione con un valore della manopola, su tutte le sandbox insieme.

  1. cancella i container fx* rimasti; svuota la cache della macchina (drop_caches, salvo --no-drop);
  2. avvia una sandbox per traiettoria (immagine SWE-rebench-V2, rete docker --internal, runtime OpenHands 0.62 da
     /opt/ohrt in sola lettura) e il server delle azioni; aspetta che risponda e poi 30 s da fermo;
  3. mette i limiti fissi (A: per sandbox, Apadre: sul padre `docker`), avvia il regolatore e il campionatore;
  4. avvia un solo rigiocatore (un thread per sandbox) che importa OpenHands e scrive PRONTO; poi parte la misura
     (t0_rigioco) e il file VIA. Quando una traiettoria finisce (file passi_<id>.json), ferma la sandbox, la svuota
     (force_empty, uguale per tutte le condizioni, cosi' la sua cache non passa al padre) e la cancella;
  5. ferma tutto, rimette il limite del padre a illimitato, scrive meta.json, campioni.csv e i file dei passi.

Uso: python3 banco.py CONDIZIONE PARAMETRO SCALA CARTELLA [--no-drop] [--picchi FILE] [--solo i,j,...]
CONDIZIONE: N, A, Apadre, Binatt, Bpress, C, Cpre (vedi regolatori.py).
Per A il file --picchi da' il picco di RAM (byte) di ogni instance_id in N; per Apadre la RAM media di ognuna.
"""
import argparse
import csv
import hashlib
import json
import os
import subprocess
import sys
import threading
import time

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, '..'))
TRAIETTORIE = os.path.join(RADICE, 'dati', 'traiettorie.json')
FENVIXD = os.path.abspath(os.path.join(RADICE, '..', 'exp9-densita-vera', 'script', 'fenvixd.py'))
PY_RT = '/opt/ohrt/env/bin/python'
MEM = '/sys/fs/cgroup/memory/docker'
CPU = '/sys/fs/cgroup/cpuacct/docker'
RETE = 'fxnet'
TETTO_PROVA_S = 3 * 3600


def sh(*a, **k):
    return subprocess.run(a, check=True, capture_output=True, text=True, **k).stdout.strip()


def leggi(p):
    with open(p) as f:
        return f.read()


def scrivi(p, v):
    with open(p, 'w') as f:
        f.write(v)


def stat(cg):
    v = {}
    for riga in leggi(cg + '/memory.stat').splitlines():
        k, x = riga.split()
        v[k] = int(x)
    return v


def hash_file(*ps):
    h = hashlib.sha256()
    for p in ps:
        h.update(open(p, 'rb').read())
    return h.hexdigest()[:16]


def avvia_sandbox(i, tr):
    nome = f'fx{i}'
    img = tr['immagine'].replace('docker.io/', '')
    # PATH dell'immagine intatto: il Python del runtime non deve finire davanti a quello dell'ambiente (nelle
    # immagini ufficiali di OpenHands sta in /openhands/micromamba, fuori dal PATH). Al server serve solo tmux, che
    # si aggiunge in fondo al PATH da una cartella che contiene solo tmux.
    sh('docker', 'run', '-d', '--name', nome, '--network', RETE, '-v', '/opt/ohrt:/opt/ohrt:ro',
       '-e', 'LOCAL_RUNTIME_MODE=1', '-e', 'OPENHANDS_REPO_PATH=/workspace', img, 'sleep', 'infinity')
    wd = sh('docker', 'inspect', '-f', '{{.Config.WorkingDir}}', img) or '/'
    sh('docker', 'exec', nome, 'sh', '-c', f'mkdir -p /workspace && ln -sfn {wd} {tr["cartella_traccia"]}')
    sh('docker', 'exec', '-d', nome, 'sh', '-c',
       'cd /workspace && PATH="$PATH:/opt/ohrt/tmuxbin" exec /opt/ohrt/env/bin/python -u -m openhands.runtime.action_execution_server 8000 '
       '--working-dir /workspace --plugins agent_skills jupyter --username root --user-id 0 '
       '--no-enable-browser > /tmp/server.log 2>&1')
    cid = sh('docker', 'inspect', '-f', '{{.Id}}', nome)
    ip = sh('docker', 'inspect', '-f', '{{.NetworkSettings.Networks.' + RETE + '.IPAddress}}', nome)
    return {'nome': nome, 'cid': cid, 'ip': ip, 'mem': f'{MEM}/{cid}', 'cpu': f'{CPU}/{cid}',
            'instance_id': tr['instance_id']}


def aspetta_server(sb, limite_s=240):
    import urllib.request
    op = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    t = time.time()
    while time.time() - t < limite_s:
        try:
            if b'ok' in op.open(f'http://{sb["ip"]}:8000/alive', timeout=2).read():
                return time.time() - t
        except Exception:
            pass
        time.sleep(2)
    raise RuntimeError(f'server di {sb["nome"]} non pronto: ' + sh('docker', 'exec', sb['nome'], 'tail', '-5', '/tmp/server.log'))


class Campionatore(threading.Thread):
    CAMPI = ('total_rss', 'total_cache', 'total_swap', 'total_pgmajfault', 'total_workingset_refault_file',
             'total_workingset_refault_anon')

    def __init__(self, sbs, percorso):
        super().__init__(daemon=True)
        self.sbs, self.fermo = sbs, threading.Event()
        self.f = open(percorso, 'w', newline='')
        self.w = csv.writer(self.f)
        self.w.writerow(['t', 'chi', 'usage'] + list(self.CAMPI))

    def run(self):
        while not self.fermo.is_set():
            t = time.time()
            for chi, cg in [('padre', MEM)] + [(s['instance_id'], s['mem']) for s in self.sbs]:
                try:
                    u = int(leggi(cg + '/memory.usage_in_bytes'))
                    v = stat(cg)
                except OSError:
                    continue
                self.w.writerow([f'{t:.3f}', chi, u] + [v[k] for k in self.CAMPI])
            self.fermo.wait(max(0.0, 0.2 - (time.time() - t)))
        self.f.close()


def vmstat():
    v = {}
    for riga in leggi('/proc/vmstat').splitlines():
        k, x = riga.split()
        if k in ('pswpin', 'pswpout', 'pgmajfault'):
            v[k] = int(x)
    c = leggi('/proc/stat').splitlines()[0].split()[1:]
    v['cpu_occupata_jiffies'] = sum(int(x) for x in c) - int(c[3]) - int(c[4])
    return v


def pulisci():
    vecchi = sh('docker', 'ps', '-aq', '--filter', 'name=^fx')
    if vecchi:
        subprocess.run(['docker', 'rm', '-f'] + vecchi.split(), capture_output=True)
    scrivi(MEM + '/memory.limit_in_bytes', '-1')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('condizione')
    ap.add_argument('parametro')
    ap.add_argument('scala', type=float)
    ap.add_argument('cartella')
    ap.add_argument('--no-drop', dest='drop', action='store_false', help='non svuotare la cache (predefinito: si svuota)')
    ap.add_argument('--picchi')
    ap.add_argument('--solo')
    a = ap.parse_args()
    os.makedirs(a.cartella, exist_ok=True)
    trs = json.load(open(TRAIETTORIE))
    indici = [int(x) for x in a.solo.split(',')] if a.solo else list(range(len(trs)))
    if subprocess.run(['docker', 'network', 'inspect', RETE], capture_output=True).returncode:
        sh('docker', 'network', 'create', '--internal', RETE)
    pulisci()
    if a.drop:
        os.sync()
        scrivi('/proc/sys/vm/drop_caches', '3')
    meta = {'condizione': a.condizione, 'parametro': a.parametro, 'scala': a.scala, 'drop_caches': a.drop,
            'indici': indici, 'versione': hash_file(__file__, os.path.join(QUI, 'rigioca.py'),
                                                    os.path.join(QUI, 'regolatori.py'), FENVIXD),
            'swappiness': leggi('/proc/sys/vm/swappiness').strip(), 'inizio': time.time()}
    sbs = []
    sock = os.path.join('/tmp', f'fx18-{os.getpid()}.sock')
    try:
        for i in indici:
            sbs.append(avvia_sandbox(i, trs[i]))
        meta['avvio_s'] = {s['instance_id']: aspetta_server(s) for s in sbs}
        time.sleep(30)
        if a.condizione == 'A':
            picchi = json.load(open(a.picchi))
            for s in sbs:
                scrivi(s['mem'] + '/memory.limit_in_bytes', str(int(float(a.parametro) * picchi[s['instance_id']])))
        if a.condizione == 'Apadre':
            medie = json.load(open(a.picchi))
            lim = int(float(a.parametro) * sum(medie[s['instance_id']] for s in sbs))
            scrivi(MEM + '/memory.limit_in_bytes', str(lim))
            meta['limite_padre'] = lim
        meta['limiti'] = {s['instance_id']: int(leggi(s['mem'] + '/memory.limit_in_bytes')) for s in sbs}
        sbp = os.path.join(a.cartella, 'sandbox.json')
        json.dump({s['instance_id']: {'mem': s['mem'], 'cpu': s['cpu']} for s in sbs}, open(sbp, 'w'))
        sock = os.path.join('/tmp', f'fx18-{os.getpid()}.sock')
        if os.path.exists(sock):
            os.unlink(sock)
        reg = subprocess.Popen([PY_RT, os.path.join(QUI, 'regolatori.py'), a.condizione, a.parametro, sbp, sock,
                                os.path.join(a.cartella, 'regolatore.json')],
                               stdout=open(os.path.join(a.cartella, 'regolatore.log'), 'w'), stderr=subprocess.STDOUT)
        # un solo rigiocatore: importa OpenHands, scrive PRONTO e aspetta VIA (gli import restano fuori dalla misura)
        lavoro = os.path.join(a.cartella, 'lavoro.json')
        json.dump([{'indice': i, 'instance_id': s['instance_id'], 'url': f'http://{s["ip"]}:8000', 'mem': s['mem']}
                   for i, s in zip(indici, sbs)], open(lavoro, 'w'), indent=1)
        pronto, via = os.path.join(a.cartella, 'PRONTO'), os.path.join(a.cartella, 'VIA')
        for f in (pronto, via):
            if os.path.exists(f):
                os.unlink(f)
        rig = subprocess.Popen([PY_RT, os.path.join(QUI, 'rigioca.py'), lavoro, sock, str(a.scala), a.cartella,
                                pronto, via],
                               stdout=open(os.path.join(a.cartella, 'rigioca.log'), 'w'), stderr=subprocess.STDOUT)
        t = time.time()
        while not os.path.exists(pronto):
            if rig.poll() is not None or time.time() - t > 300:
                raise RuntimeError('rigiocatore non pronto: vedi rigioca.log')
            time.sleep(0.1)
        while not os.path.exists(sock):  # il regolatore e' pronto quando il socket esiste
            if reg.poll() is not None or time.time() - t > 300:
                raise RuntimeError(f'regolatore morto all avvio (codice {reg.poll()}): vedi regolatore.log')
            time.sleep(0.1)
        camp = Campionatore(sbs, os.path.join(a.cartella, 'campioni.csv'))
        v0 = vmstat()
        meta['padre_usage_t0'] = int(leggi(MEM + '/memory.usage_in_bytes'))
        meta['memavailable_t0_kib'] = next(int(r.split()[1]) for r in leggi('/proc/meminfo').splitlines()
                                           if r.startswith('MemAvailable:'))
        meta['t0_rigioco'] = time.time()
        camp.start()
        open(via, 'w').close()
        meta['fine_sandbox'], meta['oom_kill'], meta['esito_sandbox'] = {}, {}, {}
        attivi = {s['instance_id']: s for s in sbs}
        while attivi:
            rig_finito = rig.poll() is not None
            if reg.poll() is not None and 'regolatore_morto' not in meta:
                meta['regolatore_morto'] = {'t': time.time(), 'codice': reg.returncode}
            for iid, s in list(attivi.items()):
                if os.path.exists(os.path.join(a.cartella, f'passi_{iid}.json')):
                    esito = 'finita'
                elif os.path.exists(os.path.join(a.cartella, f'errore_{iid}.json')):
                    esito = 'thread_morto'
                elif rig_finito:
                    esito = f'rigiocatore_uscito_{rig.returncode}'
                elif time.time() - meta['t0_rigioco'] > TETTO_PROVA_S:
                    esito = 'tetto'
                else:
                    continue
                meta['esito_sandbox'][iid] = esito
                meta['fine_sandbox'][iid] = time.time()
                oc = dict(r.split() for r in leggi(s['mem'] + '/memory.oom_control').splitlines())
                meta['oom_kill'][iid] = int(oc.get('oom_kill', 0))
                # prima si fermano i processi, poi si svuota (force_empty su processi vivi dipende dalla condizione)
                subprocess.run(['docker', 'kill', s['nome']], capture_output=True)
                try:
                    scrivi(s['mem'] + '/memory.force_empty', '0')
                except OSError:
                    pass
                subprocess.run(['docker', 'rm', '-f', s['nome']], capture_output=True)
                del attivi[iid]
            time.sleep(0.2)
        meta['t1_rigioco'] = time.time()
        v1 = vmstat()
        meta['vmstat'] = {k: v1[k] - v0[k] for k in v0}
        camp.fermo.set()
        camp.join()
        if rig.poll() is None:
            rig.kill()
        meta['codice_rigiocatore'] = rig.wait(timeout=30)
        if reg.poll() is None:
            reg.terminate()
        meta['codice_regolatore'] = reg.wait(timeout=60)
    finally:
        for nome in ('rig', 'reg'):
            p = locals().get(nome)
            if p is not None and p.poll() is None:
                p.kill()
        if os.path.exists(sock):
            os.unlink(sock)
        pulisci()
        meta['fine'] = time.time()
        json.dump(meta, open(os.path.join(a.cartella, 'meta.json'), 'w'), indent=1)


if __name__ == '__main__':
    main()
