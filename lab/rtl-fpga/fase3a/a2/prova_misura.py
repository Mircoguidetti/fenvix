"""Prova delle parti di a2/misura.py che non si vedono nelle uscite (giro 8, 08c aperti):
  1. rimescola: stessi id, stessi registri, ordine cambiato, nome cambiato solo a quelli scelti, circuito uguale
     (rimessi nomi e ordine, lo stesso testo);
  2. fissa_per: i pozzi vanno nella FPGA di oggi per nome (anche dopo il cambio di nome), i registri nuovi nella FPGA
     dei loro contatori, gli anticipa/<n> per l'ordine dei loro n; si ferma se un pozzo non ha FPGA o se le letture
     anticipate sono di numero diverso;
  3. vcpl_senza: il VCPL di prima solo per le FPGA in cui lo spostamento è stato tenuto;
  4. carica: una divisione salvata su un altro FNX-IR ferma la misura;
  5. con KaHyPar (python di /home/claude/strumenti/venv, se c'è), sul caso a mano: oggi a a0, oggi a a1 (stessa
     divisione, quindi stesse parole), A2 b s2 a k 96 e poi a k 80 (la divisione si riusa: stessa matrice).
Uso: python3 -I prova_misura.py
"""
import copy
import os
import shutil
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
import misura as MS  # noqa: E402
import prova_impacchetta as PI  # noqa: E402

ok = True


def errore(m):
    global ok
    ok = False
    print('ERRATO: ' + m)


def main():
    try:
        corpo()
    except Exception as e:                       # una rottura a metà è un ERRATO, non una traccia
        errore(f'la prova si è rotta: {type(e).__name__}: {e}')
    finally:
        for t in TEMP:
            shutil.rmtree(t, ignore_errors=True)
    print('PROVA MISURA: ' + ('OK' if ok else 'FALLITA'))
    sys.exit(0 if ok else 1)


TEMP = []


def corpo():
    # 1. rimescola
    g = fnx.leggi_testo(PI.caso())
    h, rin = MS.rimescola(copy.deepcopy(g), 1, lambda n: MS.CONTATORE in n)
    if set(h.regs) != set(g.regs) or list(h.regs) == list(g.regs):
        errore('rimescola: id diversi o ordine uguale')
    cambiati = {d['nome'] for d in h.regs.values()} - {d['nome'] for d in g.regs.values()}
    if cambiati != set(rin) or any(MS.CONTATORE not in rin[n] for n in rin) or len(rin) != 18:
        errore(f'rimescola: nomi cambiati sbagliati {sorted(cambiati)[:3]}')
    for i in h.regs:
        h.regs[i]['nome'] = rin.get(h.regs[i]['nome'], h.regs[i]['nome'])
    h.regs = {i: h.regs[i] for i in g.regs}
    if fnx.leggi_testo(h.testo()).testo() != g.testo():      # rimessi nomi e ordine: deve tornare lo stesso testo
        errore('rimescola cambia il circuito: rimessi i nomi e l\'ordine, il testo non è quello di prima')
    # 2. fissa_per, su un FNX-IR piccolo fatto qui
    f = fnx.Fnx()
    f.nome, f.clock = 't', 'clk'
    a = f.registro('a', 1, 0)
    c = f.registro('c_r1', 1, 0)
    p = f.registro('x/tl2axi4/count_pacco_0', 4, 0)
    an5, an9 = f.registro('anticipa/10', 1, 0, True), f.registro('anticipa/9', 1, 0, True)   # 9 < 10 per numero, non per testo
    m = f.memoria('m', 1, 2, 'v')
    for r in (a, c, p, an5, an9):
        f.prossimo(r, r)
    f.scrivi(m, a, a, c)
    f.uscita('o', a)
    oggi = {'blocco_pozzo': {('r', 'a'): 1, ('r', 'c'): 2, ('m', 'm'): 3, ('o', 0): 4,
                             ('r', 'anticipa/77'): 6, ('r', 'anticipa/80'): 7},
            'anticipa': [6, 7]}
    fs = MS.fissa_per(f, oggi, {'c_r1': 'c'}, {'x/tl2axi4/count_pacco_0': 5})
    atteso = {('r', 'a'): 1, ('r', 'c_r1'): 2, ('r', 'x/tl2axi4/count_pacco_0'): 5, ('m', 'm'): 3, ('o', 0): 4,
              ('r', 'anticipa/9'): 6, ('r', 'anticipa/10'): 7}
    if fs != atteso:
        errore(f'fissa_per: {fs}')
    # registro nuovo rinominato (a1/a2 di A2): va nella FPGA del suo nome di prima
    f.regs[p]['nome'] = 'x/tl2axi4/count_pacco_0_r1'
    fs = MS.fissa_per(f, oggi, {'c_r1': 'c', 'x/tl2axi4/count_pacco_0_r1': 'x/tl2axi4/count_pacco_0'},
                      {'x/tl2axi4/count_pacco_0': 5})
    if fs.get(('r', 'x/tl2axi4/count_pacco_0_r1')) != 5:
        errore(f'fissa_per: registro nuovo rinominato {fs}')
    f.regs[p]['nome'] = 'x/tl2axi4/count_pacco_0'
    for nome, args in (('pozzo senza FPGA', (f, oggi, {}, {'x/tl2axi4/count_pacco_0': 5})),
                       ('letture anticipate diverse', (f, dict(oggi, anticipa=[6]), {'c_r1': 'c'},
                                                       {'x/tl2axi4/count_pacco_0': 5}))):
        try:
            MS.fissa_per(*args)
            errore(f'fissa_per non si ferma: {nome}')
        except MS.ErroreMisura:
            pass
    # 3. vcpl_senza
    info = {'vcpl_fpga': [100, 90, 80], 'sposta': [(0, {'vcpl_prima': 120}, True), (1, {'vcpl_prima': 95}, False)]}
    if MS.vcpl_senza(info) != 120:
        errore(f'vcpl_senza: {MS.vcpl_senza(info)} invece di 120')
    if MS.vcpl_senza({'vcpl_fpga': [100, 90], 'sposta': [(0, {'vcpl_prima': 150}, False)]}) != 100:
        errore('vcpl_senza conta uno spostamento non tenuto')
    # 4. carica
    t = tempfile.mkdtemp()
    TEMP.append(t)
    MS.salva(f'{t}/d.pkl', {'fnx_sha': 'aaa', 'blocco_pozzo': {}})
    try:
        MS.carica(f'{t}/d.pkl', 'bbb')
        errore('carica accetta una divisione di un altro FNX-IR')
    except MS.ErroreMisura:
        pass
    # 5. con KaHyPar, sul caso a mano
    py = '/home/claude/strumenti/venv/bin/python'
    if os.path.exists(py):
        open(f'{t}/mano.fnx', 'w').write(PI.caso())
        out = {}
        for c in ('oggi 96 a a0', 'oggi 96 a a1', 'A2 96 b s2', 'A2 80 b s2'):
            o = f"{t}/{c.replace(' ', '-')}.txt"
            r = subprocess.run([py, '-I', os.path.join(QUI, 'misura.py'), f'{t}/mano.fnx', *c.split(),
                                '--divisione-oggi', f'{t}/div-oggi.pkl', '--uscita', o], capture_output=True, text=True)
            if r.returncode != 0:
                errore(f'misura {c}: {r.stdout[-300:]} {r.stderr[-300:]}')
                continue
            out[c] = {x.split()[0]: x.split()[1:] for x in open(o) if x.strip()}
        # (b): la divisione salvata di un altro FNX-IR diviso ferma con 2 (stesso file d'ingresso, impronta diversa)
        import pickle
        sb = f'{t}/div-A2-s2.pkl'
        x = pickle.load(open(sb, 'rb')) if os.path.exists(sb) else None
        if x is None:
            errore('(b): la divisione salvata di A2 s2 non c\'è')
        else:
            MS.salva(sb, dict(x, impronta='altra'))
            r = subprocess.run([py, '-I', os.path.join(QUI, 'misura.py'), f'{t}/mano.fnx', 'A2', '80', 'b', 's2',
                                '--divisione-oggi', f'{t}/div-oggi.pkl', '--uscita', f'{t}/y.txt'],
                               capture_output=True, text=True)
            if r.returncode != 2 or 'MISURA SI FERMA' not in r.stdout:
                errore(f'(b): divisione salvata con un\'altra impronta non ferma: {r.returncode} {r.stdout[-200:]}')
            MS.salva(sb, x)
        if len(out) == 4:
            coppie = lambda c: [out[c][f'coppie_da_{q}'] for q in range(8)]
            if coppie('oggi 96 a a0') != coppie('oggi 96 a a1'):
                errore('oggi a a1 ha una divisione diversa da a0')
            if coppie('A2 96 b s2') != coppie('A2 80 b s2') or 'riusata' not in ' '.join(out['A2 80 b s2']['metodo']):
                errore('A2 b s2: k 80 non riusa la divisione di k 96')
            if out['A2 96 b s2']['registri_nuovi'] != ['2']:
                errore('A2: registri nuovi diversi da 2')
            print('misura sul caso a mano: a1 = a0 per la divisione, (b) riusata fra i k')
        # la divisione salvata, data a un altro FNX-IR, ferma
        open(f'{t}/altro.fnx', 'w').write(PI.caso().replace('modulo mano', 'modulo altro'))
        r = subprocess.run([py, '-I', os.path.join(QUI, 'misura.py'), f'{t}/altro.fnx', 'oggi', '96', 'a', 'a0',
                            '--divisione-oggi', f'{t}/div-oggi.pkl', '--uscita', f'{t}/x.txt'],
                           capture_output=True, text=True)
        if r.returncode != 2 or 'altro FNX-IR' not in r.stdout:
            errore(f'misura non si ferma con la divisione di un altro FNX-IR: {r.returncode} {r.stdout[-200:]}')
    else:
        errore('KaHyPar non c\'è (/home/claude/strumenti/venv/bin/python): parte 5 non provata')


if __name__ == '__main__':
    main()
