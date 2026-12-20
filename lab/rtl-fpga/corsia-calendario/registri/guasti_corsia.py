"""Prove dei guasti di prova_corsia.py: errori messi apposta in copie di corsia.v (in /tmp/guasti_corsia); la prova
deve trovarli tutti (uscita diversa da 0). Con Lf 2 e, per le parti che cambiano con Lf 4, con Lf 4. Ci sono anche guasti
di soli tempi (SEND un ciclo dopo: valore, destinazione e ciclo tutti
ritardati insieme, quindi valori giusti e solo il ciclo sbagliato). Uso: python guasti_corsia.py"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
# nome, [(testo giusto, testo sbagliato)], argomenti di prova_corsia.py
G = [('senza_inoltro', [("if (bb == PB + w && pv[K][w] && prd[K][w*12 +: 12] == pa[p2]) x = pr[K][w*17 +: 17];",
                         "x = x;")], []),
     ('senza_inoltro_lf4', [("if (bb == PB + w && wv[w] && wa[w*12 +: 12] == par[p2]) x = wd[w*17 +: 17];", "x = x;")],
      ['--lf', '4']),
     ('lf4_lettura_del_ciclo_sbagliato', [("x = qr[bb][gruppo(p2)];", "x = q[bb][gruppo(p2)];")], ['--lf', '4']),
     ('senza_maschera', [("wire [3:0] m = v[s] ? maschera(op[s*5 +: 5]) : 4'b0;", "wire [3:0] m = v[s] ? 4'b1111 : 4'b0;")],
      []),
     ('una_copia', [("gruppo = (NCOP == 4) ? p % 4 : (NCOP == 2) ? p % 2 : p;", "gruppo = 0;")], []),
     ('arrivo_un_ciclo_dopo', [("assign bw[b]  = host_we ? (host_a[11:8] == b) : av[b];",
                                "reg avr; always @(posedge clk) avr <= av[b];\n"
                                "      assign bw[b]  = host_we ? (host_a[11:8] == b) : avr;")], []),
     ('send_un_ciclo_dopo', [("  integer g, e;", "  integer g, e; reg [S-1:0] svr; reg [S*12-1:0] sdr; reg [S*17-1:0] sdd;"),
                             ("    sv <= ps[K]; sdst <= pds[K];",
                              "    svr <= ps[K]; sdr <= pds[K]; sv <= svr; sdst <= sdr; sd <= sdd;"),
                             ("    for (g = 0; g < S; g = g + 1) sd[g*17 +: 17] <= {1'b0, pr[K][g*17 +: 16]};",
                              "    for (g = 0; g < S; g = g + 1) sdd[g*17 +: 17] <= {1'b0, pr[K][g*17 +: 16]};")], []),
     ('send_un_ciclo_dopo_lf4', [("  integer g, e;", "  integer g, e; reg [S-1:0] svr; reg [S*12-1:0] sdr; reg [S*17-1:0] sdd;"),
                                 ("    sv <= ps[K]; sdst <= pds[K];",
                                  "    svr <= ps[K]; sdr <= pds[K]; sv <= svr; sdst <= sdr; sd <= sdd;"),
                             ("    for (g = 0; g < S; g = g + 1) sd[g*17 +: 17] <= {1'b0, pr[K][g*17 +: 16]};",
                              "    for (g = 0; g < S; g = g + 1) sdd[g*17 +: 17] <= {1'b0, pr[K][g*17 +: 16]};")], ['--lf', '4']),
     ('send_con_riporto', [("{1'b0, pr[K][g*17 +: 16]}", "pr[K][g*17 +: 17]")], [])]
os.makedirs('/tmp/guasti_corsia', exist_ok=True)
testo = open(os.path.join(QUI, 'corsia.v')).read()
male = 0
for nome, cambi, extra in G:
    t = testo
    for a, b in cambi:
        assert t.count(a) == 1, nome
        t = t.replace(a, b)
    f = f'/tmp/guasti_corsia/{nome}.v'
    open(f, 'w').write(t)
    r = subprocess.run([sys.executable, os.path.join(QUI, 'prova_corsia.py'), '--semi', '2', '--cicli', '100',
                        '--verilog', f] + extra, capture_output=True, text=True)
    trovato = r.returncode != 0
    riga = [x for x in r.stdout.splitlines() if 'posti con uscite diverse' in x]
    print(f'{nome}: {"trovato" if trovato else "NON TROVATO"} ({riga[0] if riga else r.stderr[-200:]})')
    male += not trovato
sys.exit(1 if male else 0)
