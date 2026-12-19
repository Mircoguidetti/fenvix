# Prova: 400 coppie di file finti a caso (chiavi doppie, org e parola a caso, -1, vuoti, 0, 00, 03, +3, file vecchio
# vuoto ogni 37 casi, stesso file due volte ogni 41); i due modi
# del confronto GitHub devono dare gli stessi numeri per ogni voce. Uso (da lab/rtl-fpga/mercato):
#   python3 -I ricontrollo/prova_confronta_github.py "$(mktemp -d)"
import random, subprocess, re, sys, os
T = sys.argv[1]
def num_py(o):
    g = lambda pat: int(re.search(pat, o).group(1))
    fv = re.search(r'fallite nella vecchia:\n  (\d+)', o).group(1); fn = re.search(r'fallite nella nuova:\n  (\d+)', o).group(1)
    un = re.search(r'fallite in una sola delle due:\n  (\d+)', o).group(1)
    m = re.search(r'righe lette: vecchie (\d+), nuove (\d+); chiavi doppie: vecchie (\d+), nuove (\d+)', o).groups()
    so = re.search(r'solo vecchie (\d+), solo nuove (\d+)', o).groups()
    ch = re.search(r'chiavi vecchie (\d+), nuove (\d+), in comune (\d+)', o).groups()
    return tuple(map(int, (*m, *ch, *so, fv, fn, un, g(r'da 0 a >0: (\d+)'), g(r'da >0 a 0: (\d+)'), g(r'totale cambiato: (\d+)'), g(r'repo dei primi 10 cambiati: (\d+)'), g(r'file dei primi 10 cambiati: (\d+)'))))
def num_awk(o):
    m = re.search(r'righe lette: vecchie (\d+), nuove (\d+); chiavi doppie: vecchie (\d+), nuove (\d+)', o).groups()
    ch = re.search(r'chiavi vecchie (\d+), nuove (\d+), in comune (\d+)', o).groups()
    a = re.search(r'solo vecchie (\d+), solo nuove (\d+); fallite: nella vecchia (\d+), nella nuova (\d+), in una sola (\d+)', o).groups()
    b = re.search(r'da 0 a >0 (\d+), da >0 a 0 (\d+)', o).groups()
    c = re.search(r'totale cambiato (\d+), repo dei primi 10 cambiati (\d+), stessi repo ma file cambiati (\d+)', o).groups()
    return tuple(map(int, (*m, *ch, *a, *b, *c)))
random.seed(1)
vals = ['0', '3', '5', '7', '-1', '', '00', '03', '+3']
files = ['o/p:x', 'o/p:y', 'o/q:x', 'o/r:z']
def riga(k):
    v = random.choice(vals); f = ' | '.join(random.sample(files, random.randint(1, 3))) if v not in ('0', '00', '-1', '') else ''
    return f"{k};{random.choice('oq')};{random.choice('vc')};{v};{f}"
diff = 0
for caso in range(400):
    stesso = caso % 41 == 0  # lo stesso file passato due volte
    for nome in ('v',) if stesso else ('v', 'n'):
        keys = [random.choice('ABCDEFG') for _ in range(random.randint(0, 8))]
        with open(f'{T}/{nome}.csv', 'w') as h:
            if not (nome == 'v' and caso % 37 == 0): h.write('azienda;org;parola;risultati;file\n' + ''.join(riga(k) + '\n' for k in keys))
    nuovo = f'{T}/v.csv' if stesso else f'{T}/n.csv'
    p = subprocess.run(['python3', '-I', 'ricontrollo/confronta_github.py', f'{T}/v.csv', nuovo], capture_output=True, text=True).stdout
    a = subprocess.run(['awk', '-F;', '-f', 'ricontrollo/confronta_github.awk', f'{T}/v.csv', nuovo], capture_output=True, text=True).stdout
    if num_py(p) != num_awk(a): diff += 1; print('DIVERSO caso', caso, num_py(p), num_awk(a))
print('casi 400, diversi', diff)
