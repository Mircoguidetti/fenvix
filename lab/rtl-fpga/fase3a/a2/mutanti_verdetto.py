"""Mutanti di a2/verdetto.py: ognuno cambia una riga (le regole dei punti 1-7, i controlli dell'ingresso, la
simulazione "per caso") e deve far fallire a2/prova_verdetto.sh. Raccoglie i mutanti dei revisori del giro 6
(docs/rtl-fpga/fase3a/a2/gstack/06*.md) e altri. Lavora in una cartella temporanea, non cambia niente nel repo.
Uso: python3 -I mutanti_verdetto.py [processi]   (circa 1 min per mutante e per processo)"""
import os, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
SRC = os.path.dirname(os.path.abspath(__file__))
TMP = tempfile.mkdtemp(prefix='mutanti-verdetto-')
os.makedirs(f'{TMP}/fase2/numeri')
shutil.copy(f'{SRC}/../../fase2/numeri/dati.txt', f'{TMP}/fase2/numeri/')
orig = open(f'{SRC}/verdetto.py').read()
CHK = "if v[0] <= 0 or v[1] > v[2]:"
M = {
 'M1 meglio >=': ("return 'meglio' if a2[0] > oggi[1]", "return 'meglio' if a2[0] >= oggi[1]"),
 'M2 peggio <=': ("else 'peggio' if a2[1] < oggi[0]", "else 'peggio' if a2[1] <= oggi[0]"),
 'M3 parita max basso': ("return 'a' if pa[1] > pb[1] else 'b'", "return 'a' if pa[1] < pb[1] else 'b'"),
 'M4 parita finale b': ("        return 'a' if pa[1] > pb[1] else 'b'\n    return 'a'", "        return 'a' if pa[1] > pb[1] else 'b'\n    return 'b'"),
 'M5 tutte e due': ("    if not ok:\n", "    if len(ok) < 2:\n"),
 'M6 leggero ignorato': ("g[d][0] == 'meglio' and g[d][1] != 'peggio'", "g[d][0] == 'meglio'"),
 'M7 oggi b senza a0': ("(['a0'] if (c, d) == ('oggi', 'b') else []) + ATTESI[(c, d)]", "ATTESI[(c, d)]"),
 'M8 sempre a': ("return True, scegli(a2a, a2b), g", "return True, 'a', g"),
 'M8b sempre b': ("return True, scegli(a2a, a2b), g", "return True, 'b', g"),
 'M9 solo k96': ("tutti = tutti and ok", "tutti = ok"),
 'M9b solo k80': ("tutti = tutti and ok", "tutti = ok if k == '80' else tutti"),
 'M9c any k': ("tutti = tutti and ok", "tutti = tutti or ok"),
 'M10 oggi col leggero': ("pa, pb = campo(ma, 0), campo(mb, 0)", "pa, pb = campo(ma, 1), campo(mb, 1)"),
 'M11 scambiati': ("out.append((250 * (ciclo - tp) / v, 250 * (ciclo - tl) / v))", "out.append((250 * (ciclo - tl) / v, 250 * (ciclo - tp) / v))"),
 'M12 2 decimali': ("out.append((250 * (ciclo - tp) / v, 250 * (ciclo - tl) / v))", "out.append((round(250 * (ciclo - tp) / v, 2), round(250 * (ciclo - tl) / v, 2)))"),
 'M12b 3 decimali': ("out.append((250 * (ciclo - tp) / v, 250 * (ciclo - tl) / v))", "out.append((round(250 * (ciclo - tp) / v, 3), round(250 * (ciclo - tl) / v, 3)))"),
 'M12c vcpl aggiunto': ("out.append((250 * (ciclo - tp) / v, 250 * (ciclo - tl) / v))", "out.append((250 * ciclo / v - tp, 250 * ciclo / v - tl))"),
 'M13 no righe doppie': ("        if (c, k, d, i) in righe:\n", "        if False:\n"),
 'M14 no leggero>pesante': (CHK, "if v[0] <= 0:"),
 'M14b no t_x minimo': ("        if v[1] < TX_MIN_NS:\n", "        if False:\n"),
 'M14d t_x minimo 0': ("TX_MIN_NS = 1000\n", "TX_MIN_NS = 0\n"),
 'M14e leggero fino a 1,5 volte': (CHK, "if v[0] <= 0 or v[1] > 1.5 * v[2]:"),
 'M14c no isfinite': ("        if not all(math.isfinite(x) for x in v):\n", "        if False:\n"),
 'M15 max prima': ("    if pa[0] != pb[0]:\n        return 'a' if pa[0] > pb[0] else 'b'", "    if pa[1] != pb[1]:\n        return 'a' if pa[1] > pb[1] else 'b'"),
 'M15b media': ("pa, pb = campo(ma, 0), campo(mb, 0)", "pa, pb = (lambda x: (sum(y[0] for y in x)/3,)*2)(ma), (lambda x: (sum(y[0] for y in x)/3,)*2)(mb)"),
 'M16 per_caso 0': ("    return n / prove, sa, sn, sb", "    return 0.0, sa, sn, sb"),
 'M17 per_caso oggi a': ("oggi = xa if scegli(xa, xb) == 'a' else xb", "oggi = xa"),
 'M17b per_caso sb ignorato': ("math.sqrt(max(0.0, db * db - da * da))", "0.0"),
 'M17c per_caso A2a nuova div': ("a2a = [mg(q1 + r.gauss(0, sn)) for _ in range(3)]", "a2a = [mg(r.gauss(0, sb) + r.gauss(0, sn)) for _ in range(3)]"),
 'M17e per_caso A2 col rumore di oggi': ("    sa, sn, sb = rumori(oa, ob, na)\n", "    sa, sn, sb = rumori(oa, ob, na)\n    sn = sa\n"),
 'M17f per_caso abs': ("math.sqrt(max(0.0, db * db - da * da))", "math.sqrt(abs(db * db - da * da))"),
 'M17g per_caso 1000 prove': ("def per_caso(oa, ob, na, prove=100000, seme=1):", "def per_caso(oa, ob, na, prove=1000, seme=1):"),
 'M17i per_caso A2 (b) col rumore di oggi': ("a2b = [mg(r.gauss(0, sb) + r.gauss(0, sn)) for _ in range(3)]", "a2b = [mg(r.gauss(0, sb) + r.gauss(0, sa)) for _ in range(3)]"),
 'M17h per_caso senza seme': ("    r = random.Random(seme)\n", "    r = random.Random()\n"),
 'M17d per_caso b senza a0': ("xb = [xa[0], mg(q2 + r.gauss(0, sa)), mg(q3 + r.gauss(0, sa))]", "xb = [mg(q1 + r.gauss(0, sa)), mg(q2 + r.gauss(0, sa)), mg(q3 + r.gauss(0, sa))]"),
 'M18 oggi min basso': ("return 'a' if pa[0] > pb[0] else 'b'", "return 'a' if pa[0] < pb[0] else 'b'"),
 'M19 solo A2 a': ("for d in 'ab' if g[d][0]", "for d in 'a' if g[d][0]"),
 'M20 no VCPL>0': (CHK, "if v[1] > v[2]:"),
 'M21 ciclo x1.01': ("return 1e9 / hz", "return 1.01e9 / hz"),
 'M22 obiettivo 0 ok': ("if not math.isfinite(hz) or hz <= 0:", "if False:"),
 'M23 meglio vs min': ("return 'meglio' if a2[0] > oggi[1]", "return 'meglio' if a2[0] > oggi[0]"),
 'M24 peggio minA2': ("else 'peggio' if a2[1] < oggi[0]", "else 'peggio' if a2[0] < oggi[0]"),
 'M25 peggio vs max': ("else 'peggio' if a2[1] < oggi[0]", "else 'peggio' if a2[1] < oggi[1]"),
 'M26 leggero uguale': ("g[d][1] != 'peggio'", "g[d][1] == 'uguale'"),
 'M27 leggero meglio': ("g[d][1] != 'peggio'", "g[d][1] == 'meglio'"),
 'M28 oggi sempre a': ("so = scegli(m[('oggi', 'a')], m[('oggi', 'b')])", "so = 'a'"),
 'M29 oggi sempre b': ("so = scegli(m[('oggi', 'a')], m[('oggi', 'b')])", "so = 'b'"),
 'M30 ids sottoinsieme': ("            if got != sorted(ids):", "            if not set(ids) <= set(got):"),
 'M31 leggero vs pesante': ("giudizio(campo(m, 1), campo(oggi, 1))", "giudizio(campo(m, 1), campo(oggi, 0))"),
 'M32 campo mediana': ("    return min(x), max(x)", "    return sorted(x)[1], sorted(x)[1]"),
 'M33 campo 2 di 3': ("    return min(x), max(x)", "    return sorted(x)[0], sorted(x)[1]"),
 'M34 oggi a due': ("ATTESI = {('oggi', 'a'): ['a0', 'a1', 'a2']", "ATTESI = {('oggi', 'a'): ['a0', 'a1']"),
 'M35 A2b due semi': ("('A2', 'b'): ['s1', 's2', 's3']", "('A2', 'b'): ['s2', 's3']"),
 'M36 no avviso': ("m[(c, 'a')]}) == 1:", "m[(c, 'a')]}) == 0:"),
 'M36b avviso sempre': ("m[(c, 'a')]}) == 1:", "m[(c, 'a')]}) >= 1:"),
 'M36c avviso con 2 uguali': ("m[(c, 'a')]}) == 1:", "m[(c, 'a')]}) <= 2:"),
 'M36d avviso solo oggi': ("        for c in ('oggi', 'A2'):\n            if len(", "        for c in ('oggi',):\n            if len("),
 'M38 circuito non controllato': ("if c not in ('oggi', 'A2') or k not in ('80', '96') or d not in ('a', 'b'):", "if False:"),
 'M38b k non controllato': ("or k not in ('80', '96') or", "or"),
 'M39 campi in piu': ("        if len(r) != 7:", "        if len(r) < 7:"),
 'M40 commenti non tolti': ("r = r.split('#')[0].split()", "r = r.split()"),
 'M41 margine non finito': ("        if not all(math.isfinite(x) for x in out[-1]):\n", "        if False:\n"),
 'M42 utf-8': ("    except (OSError, UnicodeDecodeError) as e:\n        ferma(f'non si legge {nome}", "    except OSError as e:\n        ferma(f'non si legge {nome}"),
}
def una(item):
    nome, (a, b) = item
    if orig.count(a) != 1:
        return f'NON APPLICATO {nome} ({orig.count(a)})'
    d = f'{TMP}/fase3a/{nome.split()[0]}'
    os.makedirs(d, exist_ok=True)
    open(f'{d}/verdetto.py', 'w').write(orig.replace(a, b))
    shutil.copy(f'{SRC}/prova_verdetto.sh', d)
    r = subprocess.run(['bash', f'{d}/prova_verdetto.sh'], capture_output=True, text=True)
    righe = [l for l in r.stdout.splitlines() if l.startswith('ERRATO')]
    return f"{'PRESO' if r.returncode != 0 else 'SFUGGE':6} {nome}: {righe[:1]}"
# prima la prova sul programma vero: deve passare, se no un mutante "preso" non vuol dire niente
r = subprocess.run(['bash', f'{SRC}/prova_verdetto.sh'], capture_output=True, text=True)
if r.returncode != 0 or 'PROVA VERDETTO: OK' not in r.stdout:
    print('la prova non passa sul programma vero: mutanti non provati'); print(r.stdout); shutil.rmtree(TMP); sys.exit(1)
print('programma vero: PROVA VERDETTO: OK')
presi = 0
with ThreadPoolExecutor(int(sys.argv[1]) if len(sys.argv) > 1 else 4) as ex:
    for x in ex.map(una, M.items()):
        print(x, flush=True)
        presi += x.startswith('PRESO')
print(f'mutanti presi: {presi} su {len(M)}')
shutil.rmtree(TMP)
sys.exit(0 if presi == len(M) else 1)
