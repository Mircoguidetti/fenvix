"""Prove dei guasti di prova_corsia.py: quattro errori messi apposta in copie di corsia.v (in /tmp/guasti_corsia);
la prova deve trovarli tutti (uscita diversa da 0). Uso: python guasti_corsia.py"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
G = [('senza_inoltro', "if (bb == PB + w && pv[LF-1][w] && prd[LF-1][w*12 +: 12] == pa[p2]) x = pr[LF-1][w*17 +: 17];",
      "x = x;"),
     ('senza_maschera', "wire [3:0] m = v[s] ? maschera(op[s*5 +: 5]) : 4'b0;", "wire [3:0] m = v[s] ? 4'b1111 : 4'b0;"),
     ('una_copia', "gruppo = (NCOP == 4) ? p % 4 : (NCOP == 2) ? p % 2 : p;", "gruppo = 0;"),
     ('arrivo_un_ciclo_dopo', "assign bw[b]  = host_we ? (host_a[11:8] == b) : av[b];",
      "reg avr; always @(posedge clk) avr <= av[b];\n      assign bw[b]  = host_we ? (host_a[11:8] == b) : avr;")]
os.makedirs('/tmp/guasti_corsia', exist_ok=True)
testo = open(os.path.join(QUI, 'corsia.v')).read()
male = 0
for nome, a, b in G:
    assert testo.count(a) == 1, nome
    f = f'/tmp/guasti_corsia/{nome}.v'
    open(f, 'w').write(testo.replace(a, b))
    r = subprocess.run([sys.executable, os.path.join(QUI, 'prova_corsia.py'), '--semi', '2', '--cicli', '100',
                        '--verilog', f], capture_output=True, text=True)
    trovato = r.returncode != 0
    print(f'{nome}: {"trovato" if trovato else "NON TROVATO"} ({r.stdout.splitlines()[-9] if r.stdout else r.stderr[-200:]})')
    male += not trovato
sys.exit(1 if male else 0)
