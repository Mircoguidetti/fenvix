"""Shorter cores (L stages) and the fast lane together, on the programs of compiler v4, with the exchange and with deadlines (ISA-v4.md par. 5.4).
The lane scheduler is corsia-lr10/corsia.cpp and its independent check corsia-lr10/ricontrolla.py, both from outside: here a copy of corsia.cpp gets
the number of stages, X for the values sent to other FPGAs, and a deadline for each word that arrives.

  prepare WORK FPGA SEED NX NY N OUT                one FPGA (WORK/fpga<p>.pkl of compila4.py) as the file corsia.cpp reads
  run DIR L LANE(0|1) X ROUNDS [processes=4] [slack|need]   all FPGAs of DIR; round 0 has deadline 0, the others take it from the round before:
                                               slack: the delay that the readers of the word can bear; need: the delay that its send needs
Every schedule is checked: ricontrolla.py for the engine rules, this file for deadlines and exchange. `computation` = VCPL without the exchange.
A word is received by one XRCV, L cycles before its first use, and goes to the lane with one SEND more. Not counted: the slots of those
instructions, and the lane's ports they use (2.4 % of the cycle, table.py), registers of the normal cores, more than 7 batches per pair of FPGAs. The lane is an extra core beside NX x NY."""
import array
import concurrent.futures as cf
import json
import os
import pickle
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
LANE = ['--passi', '300', '--giri-passo', '3', '--pazienza', '40', '--catene', '8', '--nf', '8']


READ = os.environ.get('READ', '1') == '1'      # 0: a received word can be used at once, as in the schedules of compila4.py


def prepare(work, p, seed, nx, ny, n, out):
    sys.path.insert(0, os.environ.get('V4DIR', os.path.join(ROOT, 'compilatore-v4')))
    import percorsi  # noqa: F401
    import compila4
    import dividi4
    sys.path.insert(0, os.path.join(ROOT, 'corsia-lr10'))
    import prepara
    with open(os.path.join(work, f'fpga{p}.pkl'), 'rb') as h:
        q = pickle.load(h)
    W = compila4.senza_non_lette(q)
    div = dividi4.dividi(W, q.esporta, nx, ny, n, seed, 2)
    name = {x: (s['nome'], j) for s in W.stato.values() for j, x in enumerate(s['parole'])}
    base = os.path.join(out, f'fpga{p}')
    with open(base + '.bin', 'wb') as h:
        prepara.intero(W, q.esporta, div).tofile(h)
    with open(base + '.div.pkl', 'wb') as h:
        pickle.dump(dict(NX=nx, NY=ny, mem_core=dict(div.mem_core)), h)
    with open(base + '.pkl', 'wb') as h:
        pickle.dump(dict(W=W, esporta=q.esporta, n=n, nv=len(W.origine), sends={x: name[x] for x in q.esporta}, reads=dict(q.arrivi)), h, protocol=4)


def build(where, lat):
    with open(os.path.join(ROOT, 'corsia-lr10', 'corsia.cpp')) as h:
        s = h.read()
    for old, new in (
            ('const int L = 14, CICLI', f'const int L = {lat}, CICLI'),
            ('static vector<int> genere, uscita, next_di;', 'static vector<int> genere, uscita, next_di, adj, head;   // adj: deadline of an arrival, X - deadline of a send'),
            ('{ return pipe_(z.core) + (manda(z) ? z.h + 1 : 0); }', '{ return z.tipo == XINVIO ? L + adj[z.x] : pipe_(z.core) + (manda(z) ? z.h + 1 : 0); }'),
            ('            bool corsia = c == BASE;', '            bool corsia = c == BASE, sent = false;'),
            ('                    if (corsia) {\n                        nl = legge(n, o);', '                    if (corsia && z.tipo == XINVIO && sent) return false;\n                    if (corsia) {\n                        nl = legge(n, o);'),
            ('                if (corsia) {\n                    posto[n] = s;', '                if (corsia) {\n                    sent |= z.tipo == XINVIO;\n                    posto[n] = s;'),
            ('static bool manda(', f'static int legge(int i, int *o);\nstatic int receive(int c) {{ return {int(READ)} * (c == BASE ? 2 * L + SALTO + 1 : L); }}   // XRCV, and SEND for the lane\nstatic bool manda('),
            ('    extra.assign(N, 0);\n}', '    extra.assign(N, 0); head.assign(N, 0);\n    int o[4]; for (int i = 0; i < N; i++) for (int j = legge(i, o) - 1; j >= 0; j--) '
             'if (genere[o[j]] == INGRESSO) head[i] = max(head[i], adj[o[j]] + receive(nodi[i].core));\n}'),
            ('if (dato_host[x] && genere[x] == g) metti(x, NF);', 'if (dato_host[x] && genere[x] == g) metti(x, g == INGRESSO ? 0 : NF);   // it comes with a SEND'),
            ('prio(N), pronto(N, 0), manca(N);', 'prio(N), pronto(head), manca(N);'),
            ('attesa.push({0, -prio[i], i});', 'attesa.push({head[i], -prio[i], i});'),
            ('v.push_back({z, T[z]});', 'v.push_back({z, T[z] - head[z]});'),
            ('    if (rename(parte.c_str(), nome))', '    vector<int> o = ordine_topologico(), p(nodi.size()), w(genere.size(), 0);\n    for (int i = o.size() - 1; i >= 0; i--) { int z = o[i], l[4]; p[z] = durata(nodi[z]);'
             ' for (int e = s0[z]; e < s0[z + 1]; e++) p[z] = max(p[z], sc[e] + p[sv[e]]);\n        for (int j = legge(z, l) - 1; j >= 0; j--) w[l[j]] = max(w[l[j]], p[z] + receive(nodi[z].core)); }\n'
             '    f = fopen((string(nome) + ".tails").c_str(), "wb"); fwrite(w.data(), 4, w.size(), f); fclose(f);\n    if (rename(parte.c_str(), nome))'),
            ('    fclose(f);\n    for (Parola &s : stato) if (s.fuori)', '    fclose(f);\n    adj.resize(nv); f = fopen((string(argv[2]) + ".adj").c_str(), "rb"); if (!f || (int)fread(adj.data(), 4, nv, f) != nv) '
             'muori("adj"); fclose(f);\n    for (Parola &s : stato) if (s.fuori)')):
        assert s.count(old) == 1, old
        s = s.replace(old, new)
    exe = os.path.join(where, f'corsia-L{lat}')
    with open(exe + '.cpp', 'w') as h:
        h.write(s)
    subprocess.run(['g++', '-O3', '-march=native', '-std=c++17', '-o', exe, exe + '.cpp'], check=True)
    return exe


def one(where, p, exe, lat, lane, X, D, tag):
    """-> dict of numbers of one FPGA, cycle of each send, cycles from each arrival to the end"""
    sys.path.insert(0, os.path.join(ROOT, 'corsia-lr10'))
    import ricontrolla
    base = os.path.join(where, f'fpga{p}')
    with open(base + '.pkl', 'rb') as h:
        d = pickle.load(h)
    adj = array.array('i', [0]) * d['nv']
    for x, w in d['reads'].items():
        adj[x] = D.get(w, 0)
    for x, w in d['sends'].items():
        adj[x] = X - D.get(w, 0)
    cal = f'{base}-{tag}.cal'
    with open(cal + '.adj', 'wb') as h:
        adj.tofile(h)
    r = json.loads(subprocess.run([exe, base + '.bin', cal, '--giri', '30'] + (LANE if lane else []), check=True, capture_output=True, text=True).stdout)
    link = cal[:-4] + '.div.pkl'
    if not os.path.exists(link):
        os.symlink(os.path.abspath(base + '.div.pkl'), link)
    c = ricontrolla.leggi_cal(cal, d['W'], d['esporta'])
    c['L'], k, core = lat, c['NX'] * c['NY'], lambda c0: c['Lf'] if c0 >= c['NX'] * c['NY'] else lat
    period, c['vcpl'] = c['vcpl'], max(t + (lat if kind == 'xinvio' else core(a)) + (0 if kind not in ('invio', 'copia') else 1 + (c['salto'] if max(a, b) >= k else
                                       (b % c['NX'] - a % c['NX']) % c['NX'] + (b // c['NX'] - a // c['NX']) % c['NY'])) for kind, a, b, _k, _x, t in c['nodi'])
    wrong, num = ricontrolla.controlla(d['W'], d['esporta'], c, k, d['n'])
    wrong.pop('vcpl', None)                                         # ricontrolla.py counts Lf for a send of the lane; the end is compared below
    sends = {x: t for kind, _a, _b, _k, x, t in c['nodi'] if kind == 'xinvio'}
    lane_sends = [t for kind, a, _b, _k, _x, t in c['nodi'] if kind == 'xinvio' and a >= k]
    assert set(sends) == set(d['sends'])
    late = sum(t + lat + X - D.get(d['sends'][x], 0) > period for x, t in sends.items()) + len(lane_sends) - len(set(lane_sends)) + (c['vcpl'] > period)
    hosts = {x for s in d['W'].ingressi.values() for x in s['parole']}
    new, early = {x: n for s in d['W'].stato.values() for x, n in zip(s['parole'], s['next'])}, 0
    for kind, a, _b, i, x, t in c['nodi']:
        read = [v for f, v in d['W'].istr[i].items() if f in 'abcd'] if kind == 'op' else [x if kind == 'invio' else new[x]]
        early += any(v in hosts and t < D.get(d['reads'].get(v), 0) + READ * (2 * lat + c['salto'] + 1 if a >= k else lat) for v in read)
    bank = sum(v in hosts and not b < c['nf'] for (_c, v), b in c['banco'].items())
    tails = array.array('i')
    with open(cal + '.tails', 'rb') as h:
        tails.frombytes(h.read())
    for f in (cal, cal + '.adj', cal + '.tails'):
        os.remove(f)
    return dict(fpga=p, period=period, computation=c['vcpl'], limit=r['limite'], last_send=max(sends.values(), default=0), in_lane=r['istruzioni_corsia'],
                heaviest=num['carico_max_normale'], beyond_registers=num['core_oltre_v2'], wrong=dict(wrong, **({'exchange': late + early + bank} if late + early + bank else {})),
                seconds=r['secondi']), {d['sends'][x]: t for x, t in sends.items()}, {w: tails[x] for x, w in d['reads'].items()}


def run(where, lat, lane, X, rounds, processes=4, rule='slack'):
    exe, D, best = build(where, lat), {}, None
    fpgas = sorted(int(f[4:-4]) for f in os.listdir(where) if f.startswith('fpga') and f.endswith('.bin'))
    with cf.ProcessPoolExecutor(processes, max_tasks_per_child=1) as pool:
        for i in range(rounds + 1):
            res = list(pool.map(one, *zip(*[(where, p, exe, lat, lane, X, D, f'L{lat}-{lane}-{X}') for p in fpgas])))
            sent = {w: t for _r, x, _t in res for w, t in x.items()}
            rows = [r for r, _s, _t in res]
            period = max(r['period'] for r in rows)
            print(json.dumps(dict(L=lat, lane=lane, X=X, round=i, rule=rule if D else None, period=period, computation=max(r['computation'] for r in rows),
                                  last_send=max(r['last_send'] for r in rows), wrong=[r['wrong'] for r in rows if r['wrong']], fpgas=rows)), flush=True)
            best = min(best or period, period)
            aim, tails = max(r['computation'] for r in rows), {}
            for _r, _s, t in res:
                for w, v in t.items():
                    tails[w] = max(tails.get(w, 0), v)
            if rule == 'slack':                                     # as late as the readers can bear, half of the cycle at most, rounded down
                D = {w: min(max(0, aim - v), aim // 2) for w, v in tails.items()}
                top = max(D.values())
                D = {w: v * 7 // (top + 1) * top // 7 for w, v in D.items()}
            else:                                                   # as late as the send needs, rounded up
                D = {w: max(0, t + lat + X - aim) for w, t in sent.items()}
                step = -(-max(D.values()) // 6)
                D = {w: -(-v // step) * step if step else 0 for w, v in D.items()}
            assert len(set(D.values())) <= 7                        # at most 7 batches between two FPGAs
    return best


if __name__ == '__main__':
    a = sys.argv
    if a[1] == 'prepare':
        prepare(a[2], *map(int, a[3:8]), a[8])
    else:
        run(a[2], *map(int, a[3:8]), *a[8:])
