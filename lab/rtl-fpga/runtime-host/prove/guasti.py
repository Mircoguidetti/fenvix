"""I guasti: si rompe una riga alla volta dei sorgenti e le prove se ne devono accorgere.

  python3 prove/guasti.py [--processi N] [--giro G] [file.c ...]

Per ogni riga con del codice sceglie un cambio fra quelli possibili (confronto spostato, e/o scambiati, condizione negata, istruzione
tolta, 1 al posto di 0): `--giro` ne sceglie un altro. Prima le prove normali; se non si accorgono di niente, le stesse con AddressSanitizer e
UBSan. Un guasto non preso, o che non fa finire le prove, si stampa; quelli che non cambiano niente sono in guasti-noti.txt, con il motivo. Esce con 1 se ce n'è uno non
preso e non noto."""
import argparse
import concurrent.futures as cf
import os
import random
import re
import resource
import signal
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
CASA = os.path.join(QUI, '..')
CC = ['gcc', '-std=c11', '-O0', '-w', '-fPIC']
AVVOLGI = ['-Wl,--wrap=malloc,--wrap=calloc,--wrap=realloc,--wrap=free,--wrap=fwrite']
ASAN = ['-g', '-fsanitize=address,undefined', '-fno-sanitize-recover=all']
NOTI = os.path.join(QUI, 'guasti-noti.txt')
# le prove, dalla più adatta al file rotto; pochi semi, in un processo solo
MIRATE = ['programmi', 'confini', 'errori_banco', 'sporco', 'strada_rotta', 'dal_banco', 'condizioni', 'guasti_strada', 'memoria', 'file_foto', 'accessi', 'limiti']
ORDINE = {'json.c': ['json', 'programmi', 'memoria'], 'sha256.c': ['sha256', 'condizioni'], 'derivati.c': ['operazioni', 'sequenze'] + MIRATE}
# errori verosimili che i cambi automatici non fanno: (file, com'è, come diventa)
MIRATI = [
    ('corsa.c', 'n < pezzo ? (uint32_t)n : pezzo', '(uint32_t)n < pezzo ? (uint32_t)n : pezzo'),
    ('corsa.c', '.fine = rt->j + N', '.fine = (uint32_t)rt->j + N'),
    ('stato.c', 'for (uint32_t c = 0; c < x->copie; c++)', 'for (uint32_t c = 0; c < 1; c++)'),
    ('stato.c', 'for (uint32_t c = 0; c < x->copie; c++)', 'for (uint32_t c = 1; c < x->copie; c++)'),
    ('stato.c', 'rt->s.fuori && q < x->np', 'rt->s.fuori && q < 1'),
    ('stato.c', 'u ? rt->j - 1 : rt->j)', 'rt->j)'),
    ('stato.c', 'f->j = rt->j;', 'f->j = (uint32_t)rt->j;'),
    ('derivati.c', 'for (uint32_t k = z->nargs; k--;) {', 'for (uint32_t k = z->nargs < 8 ? z->nargs : 8; k--;) {'),
    ('stato.c', 'f->errore = rt->coda.errore == FNXRT_EBANCO', 'f->errore = 0'),
    ('stato.c', '(rt->gruppo[l->x[z].a - l->x[i].a] & 0xffff)', 'rt->gruppo[l->x[z].a - l->x[i].a]'),
    ('derivati.c', 'confronta(ind, parole32(x->ind.w), &m->voci, 1) < 0', 'ind[0] < m->voci'),
    ('derivati.c', 'pieno = op == SHRS && segno(a, w) ? UINT32_MAX : 0', 'pieno = 0'),
    ('derivati.c', 'if (b[i]) k = w;', ''),
    ('stato.c', 'memset(v, 0, 4 * (size_t)n * p);', 'memset(v, 0, 4 * p);'),
    ('stato.c', '(r = di_chi(rt, d)) && r->derivato', '(r = di_chi(rt, d)) && r->derivato && x->tipo == FNXRT_REGISTRO'),
    ('corsa.c', 'o = esito ? esito : &qui', 'o = esito'),
    ('corsa.c', 'n > UINT64_MAX - rt->j', 'n >= UINT64_MAX - rt->j'),
    ('stato.c', 'f->errore = rt->coda.errore == FNXRT_EBANCO', 'f->errore = rt->coda.errore != 0'),
    ('stato.c', 'bene = scrivi_foto(o, f);', 'scrivi_foto(o, f);'),
    ('derivati.c', 'm->a + ind[0] * m->ppv + q', 'm->a + (ind[0] & 0xfff) * m->ppv + q'),
    ('programma.c', 'x->a = FNX_INDIRIZZO(core, FNX_SP_MEM, base);', 'x->a = FNX_INDIRIZZO(core & 1023, FNX_SP_MEM, base);'),
    ('programma.c', 'i >= r->np && p->fpga == q->fpga && p->ind', 'i >= r->np && p->ind'),
    ('programma.c', 'if (!v) return fnx_memoria(rt), -1;', 'if (!v) return -1;'),
    ('stato.c', 'rt->nbing && g < f->ncoda', 'g < f->ncoda'),
    ('programma.c', 'r->derivato && r->cache == SIZE_MAX', 'y->tipo == FNXRT_REGISTRO && r->derivato && r->cache == SIZE_MAX'),
    ('programma.c', 'o->derivato = rt->reg[rt->parti[n->i].reg].derivato', 'o->derivato = 0'),
    ('programma.c', 'if (rt->cond != ROTTA) rt->cond = DA_CARICARE;', 'rt->cond = DA_CARICARE;'),
    ('programma.c', 'rt->usc[i].banco = rt->s.arriva && !rt->s.arriva(rt->s.x, i) ? FNXRT_NESSUN_POSTO : rt->nbusc', 'rt->usc[i].banco = rt->nbusc'),
]
CORRI = """
import sys
sys.path.insert(0, %r)
import prove
for nome in %r:
    for n, f, a in prove.lavori(%d):
        if n == nome:
            prove.esegui(f, a)
"""


def chiusa(s, i):
    """la posizione della parentesi che chiude quella in i, o -1 se sta su un'altra riga"""
    n = 0
    for k in range(i, len(s)):
        n += (s[k] == '(') - (s[k] == ')')
        if not n:
            return k
    return -1


def cambi(riga):
    """tutte le righe rotte che si ricavano da questa"""
    codice = re.sub(r'"(\\.|[^"\\])*"|\'(\\.|[^\'\\])+\'', lambda m: '_' * len(m[0]), riga)   # niente cambi dentro un testo
    codice = re.sub(r'/\*.*?(\*/|$)', lambda m: ' ' * len(m[0]), codice)
    if not codice.strip() or re.match(r'\s*(#|\*|/\*|static const|enum|struct \w+ \{|typedef|case .*:$)', codice):
        return
    metti = lambda a, b, nuovo: riga[:a] + nuovo + riga[b:]
    for da, a in ((' <= ', ' < '), (' < ', ' <= '), (' >= ', ' > '), (' > ', ' >= '), (' == ', ' != '), (' != ', ' == '), (' && ', ' || '), (' || ', ' && '),
                  (' + 1', ' + 0'), (' - 1', ' - 0'), (' + ', ' - '), (' - ', ' + '), (' * ', ' + '), (' << ', ' >> '), (' >> ', ' << '), (' & ', ' | '), (' | ', ' & '),
                  (' % ', ' / '), (' / ', ' % '), ('++', '--'), (' = 0;', ' = 1;'), (' = 1;', ' = 0;'), (', 0,', ', 1,'), (', 1,', ', 0,'), ('!', ''), ('return 0;', 'return -1;'),
                  ('return 1;', 'return 0;')):
        for m in re.finditer(re.escape(da), codice):
            if da == '!' and codice[m.end():m.end() + 1] == '=':
                continue
            yield metti(m.start(), m.end(), a)
    for m in re.finditer(r'\b(if|while) \(', codice):
        fine = chiusa(codice, m.end() - 1)
        if fine > 0:
            yield metti(m.end(), fine, '!(' + riga[m.end():fine] + ')')
            if m[1] == 'if':
                yield metti(m.end(), fine, '0')
    if re.match(r'\s+(?!return|break|continue|goto|else|case|default|char|int|u?int\d*_t|size_t|const|struct|FILE|long|fnx\w*_\w+ \*?\w+( =|;))[\w*(+-].*;\s*$', codice) and codice.count('(') == codice.count(')') \
            and not re.match(r'\s+\w+ \**\w+( =|;|,)', codice):
        yield re.match(r'\s*', riga)[0] + ';'


def scegli(file, giro):
    with open(os.path.join(CASA, 'src', file), encoding='utf-8') as f:
        righe = f.read().split('\n')
    for i, riga in enumerate(righe):
        c = list(dict.fromkeys(cambi(riga)))
        random.Random(f'{file} {riga} {giro}').shuffle(c)
        if c:
            yield file, i, riga, c, righe


def quale(righe, i):
    """'1' per la prima riga scritta così nel file, '2' per la seconda..."""
    return str(sum(x.strip() == righe[i].strip() for x in righe[:i + 1]))


def mirati():
    for file, da, a in MIRATI:
        with open(os.path.join(CASA, 'src', file), encoding='utf-8') as f:
            righe = f.read().split('\n')
        (i,) = [i for i, riga in enumerate(righe) if da in riga]
        yield file, i, righe[i], [righe[i].replace(da, a)], righe


def collega(t, file, oggetti, opzioni):
    """la libreria delle prove con il file rotto che sta in t"""
    o = os.path.join(t, 'x.so')
    return o, not subprocess.run(CC + opzioni + ['-I', os.path.join(CASA, 'src'), '-shared', '-o', o, os.path.join(t, file)] + [x for x in oggetti if not x.endswith('/' + file + '.o')] + AVVOLGI,
                                 capture_output=True).returncode


def corri(o, prove, semi, resta, asan):
    """'' se le prove passano, 'preso' se una fallisce, 'non finisce' dopo `resta` secondi, 'UCCISO' se le ha fermate il sistema (memoria
    della macchina finita: non dice niente del guasto)"""
    ambiente = dict(os.environ, FNXRT_LIB=o)
    if asan:
        ambiente.update(LD_PRELOAD=asan, PYTHONMALLOC='malloc', ASAN_OPTIONS='detect_leaks=0')
    limite = None if asan else lambda: resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))
    try:
        e = subprocess.run([sys.executable, '-B', '-c', CORRI % (QUI, prove, semi)], env=ambiente, capture_output=True, timeout=resta, preexec_fn=limite).returncode
        return '' if not e else 'UCCISO' if e == -signal.SIGKILL else 'preso'
    except subprocess.TimeoutExpired:
        return 'non finisce'


def prova(file, i, riga, c, righe, oggetti, oggetti_asan, asan):
    """rompe la riga i e fa le prove. Torna (esito, riga rotta)"""
    prove = ORDINE.get(file, MIRATE + ['sequenze'])
    with tempfile.TemporaryDirectory() as t:
        for rotta in c:
            if rotta is None:                   # senza guasto
                with open(os.path.join(CASA, 'src', file), encoding='utf-8') as f:
                    testo = f.read()
            else:
                testo = '\n'.join(righe[:i] + [rotta] + righe[i + 1:])
            with open(os.path.join(t, file), 'w', encoding='utf-8') as f:
                f.write(testo.replace('"../include/', f'"{CASA}/include/').replace('#include "interno.h"', f'#include "{CASA}/src/interno.h"'))
            o, bene = collega(t, file, oggetti, [])
            if bene:
                break
        else:
            return 'non compila', c[0]
        if esito := corri(o, prove, 400, 90, None):
            return esito, rotta
        o, bene = collega(t, file, oggetti_asan, ASAN)
        esito = corri(o, prove, 200, 240, asan) if bene else 'preso'
        return esito + ' con AddressSanitizer' if esito else 'NON PRESO', rotta


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--processi', type=int, default=os.cpu_count())
    p.add_argument('--giro', type=int, default=0)
    p.add_argument('--parte', default='1/1', help='k/n: solo un guasto ogni n')
    p.add_argument('file', nargs='*', default=sorted(x for x in os.listdir(os.path.join(CASA, 'src')) if x.endswith('.c')))
    a = p.parse_args()
    k, n = map(int, a.parte.split('/'))
    noti = set()
    if os.path.exists(NOTI):
        with open(NOTI, encoding='utf-8') as f:
            noti = {tuple(r.rstrip('\n').split('\t')[:4]) for r in f if '\t' in r}
    inizio, conta, male = time.time(), {}, 0
    with tempfile.TemporaryDirectory() as t:
        interi = {}
        for tipo, opzioni in ('normali', []), ('asan', ASAN):
            os.mkdir(os.path.join(t, tipo))
            interi[tipo] = [os.path.join(t, tipo, x + '.o') for x in sorted(os.listdir(os.path.join(CASA, 'src'))) + ['memoria.c'] if x.endswith('.c')]
            for o in interi[tipo]:
                x = os.path.basename(o)[:-2]
                subprocess.run(CC + opzioni + ['-c', '-o', o, os.path.join(QUI if x == 'memoria.c' else os.path.join(CASA, 'src'), x)], check=True)
        asan = subprocess.run(['gcc', '-print-file-name=libasan.so'], capture_output=True, text=True, check=True).stdout.strip()
        tutti = [*(x for x in mirati() if x[0] in a.file), *(x for f in a.file for x in scegli(f, a.giro))][k - 1::n]
        with cf.ThreadPoolExecutor(a.processi) as e:
            # prima, senza guasti, con le stesse prove e gli stessi tempi: se non passano, ogni guasto sembrerebbe preso
            sani = [e.submit(prova, f, 0, '', [None], None, interi['normali'], interi['asan'], asan) for f in sorted({x[0] for x in tutti})]
            if any(s.result()[0] != 'NON PRESO' for s in sani):
                sys.exit('le prove non passano sulla libreria senza guasti')
            for (file, i, riga, _c, _r), (esito, rotta) in zip(tutti, e.map(lambda x: prova(*x, interi['normali'], interi['asan'], asan), tutti)):
                noto = esito == 'NON PRESO' and (file, quale(_r, i), riga.strip(), rotta.strip()) in noti
                conta['noto' if noto else esito] = conta.get('noto' if noto else esito, 0) + 1
                if esito[:3] in ('NON', 'UCC', 'non') and not noto:      # quelli che non finiscono si guardano a mano: la macchina può solo essere lenta
                    male += esito[:3] in ('NON', 'UCC')
                    print(f'{esito} {file}:{i + 1} ({quale(_r, i)})\n    era  {riga.strip()}\n    ora  {rotta.strip()}', flush=True)
    print(f'giro {a.giro}, parte {a.parte}: {conta} in {time.time() - inizio:.0f} s')
    sys.exit(male > 0)


if __name__ == '__main__':
    main()
