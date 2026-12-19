# Prova: 400 coppie di file finti a caso (chiavi doppie, org e parola a caso, -1, vuoti, 0, 00, 03, file vecchio
# vuoto ogni 37 casi, stesso file due volte ogni 41; righe fuori formato o BOM in alcuni casi: lì tutti e due devono
# fermarsi con codice 2); i due modi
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
vals = ['0', '3', '5', '7', '-1', '', '00', '03']
# righe fuori formato: tutti e due i programmi devono fermarsi con codice 2
fuori = ['A;o;v;+3;', 'A;o;v;1_000;', 'A;o;v', 'A;o;v;5;o/p:x;y', 'A;o;v;5;"o/p:x"', 'A;o;v;5;o/p:x\r', 'A;o;v;5;o/p (fork):x',
         'A;o;v;5;10 | 1e1', 'A;o;v;5;o/p:x |  | o/q:y', '', ' ', 'A;o;v;9999999999999999;o/p:x', 'A;o;v;\u0665;o/p:x',
         '"A";o;v;5;o/p:x', 'A;o;"v";5;o/p:x', 'Caf\udce9;o;v;5;o/p:x', 'A;o;v;5;o/p:x\u00e9', 'A\to;o;v;5;o/p:x']
files = ['o/p:x', 'o/p:y', 'o/q:x', 'o/r:z']
def riga(k):
    v = random.choice(vals); f = ' | '.join(random.sample(files, random.randint(1, 3))) if v not in ('0', '00', '-1', '') else ''
    return f"{k};{random.choice('oq')};{random.choice('vc')};{v};{f}"
diff = fermati = 0
for caso in range(400):
    stesso = caso % 41 == 0  # lo stesso file passato due volte
    for nome in ('v',) if stesso else ('v', 'n'):
        keys = [random.choice('ABCDEFG') for _ in range(random.randint(0, 8))]
        with open(f'{T}/{nome}.csv', 'w', encoding='utf-8', errors='surrogateescape') as h:  # \udce9 = byte Latin-1 0xE9
            if not (nome == 'v' and caso % 37 == 0):
                righe = [riga(k) for k in keys]
                if caso % 7 == 3 and nome == random.choice('vn'): righe.insert(random.randint(0, len(righe)), random.choice(fuori))
                if caso == 1 and nome == 'n': righe.append('Caf\udce9;o;v;5;o/p:x')  # caso fisso: byte 0xE9 vero, senza toccare la sequenza a caso
                testa = '\ufeff' if caso % 53 == 5 and nome == 'n' else ''
                h.write(testa + 'azienda;org;parola;risultati;file\n' + ''.join(x + '\n' for x in righe))
    nuovo = f'{T}/v.csv' if stesso else f'{T}/n.csv'
    P = subprocess.run(['python3', '-I', 'ricontrollo/confronta_github.py', f'{T}/v.csv', nuovo], capture_output=True, text=True)
    A = subprocess.run(['awk', '-F;', '-f', 'ricontrollo/confronta_github.awk', f'{T}/v.csv', nuovo], capture_output=True, text=True)
    if P.returncode == 2 and A.returncode == 2: fermati += 1; continue
    if P.returncode or A.returncode or num_py(P.stdout) != num_awk(A.stdout):
        diff += 1; print('DIVERSO caso', caso, P.returncode, A.returncode, P.stderr[-200:], A.stderr[-200:])
print('casi 400, fermati tutti e due (fuori formato)', fermati, ', diversi', diff)
