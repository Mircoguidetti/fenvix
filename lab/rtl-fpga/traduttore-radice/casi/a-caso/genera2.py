"""secondo generatore: indici piu' difficili (scelte, divisioni, resti, concatenazioni, impaccati, strutture, enum, due indici, scritture nello stesso blocco)"""
import random, sys, os
def rng(r, wmax=20):
    w = r.choice([2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13, 16, wmax]); lo = r.choice([0, 0, 0, 1, 2, 3, 5, 8]); return (lo + w - 1, lo) if r.random() < .6 else (lo, lo + w - 1)
V = [f'i{w}{s}' for w in (1, 2, 3, 4, 5, 6, 7) for s in 'us']
def e(r, p=0):
    a = r.choice(V); k = r.random()
    if p > 2 or k < .22: return a
    b = e(r, p + 1); c = e(r, p + 1)
    return r.choice([f'({b} + {c})', f'({b} - {c})', f'({b} & {c})', f'({b} | {c})', f'({b} ^ {c})', f'(~{b})', f'(-{b})', f'({a}[0] ? {b} : {c})', f'(d[9] ? {b} : {c})', f'({b} >> {r.randint(0,3)})', f'({b} >>> {r.randint(0,3)})',
        f'({b} << {r.randint(0,3)})', f'({b} * {r.choice([2, 3, 4, 5, 8])})', f'({b} % {r.choice([3, 4, 8, 10])})', f'({b} / {r.choice([2, 3, 4])})', f'{{{a}, {r.choice(V)}}}', f'{{2{{{a}}}}}', f'({b} + {r.randint(0,9)})', f'({b} - {r.randint(0,9)})',
        f'({r.randint(0,20)} - {b})', f'$signed({b})', f'$unsigned({b})', f"{r.randint(2,7)}'({b})", f'({b} < {c})', f'(^{a})', f"({b} + 3'd{r.randint(0,7)})", f"({b} - 4'sd{r.randint(0,7)})", f"({b} & {r.choice([3, 7, 15, 12])})", f'n', f'(n + {b})', f'by', f'(by - {b})', f'fz({b})',
        f'({b} >> {r.choice(V)})', f'({b} && {c})', f'(!{b})', f'mi[{a}]', f'fp[{b}]'])
def modulo(nome, r, tipo, n):
    p = ['input clk'] + [f'input {"signed " if s == "s" else ""}[{w-1}:0] i{w}{s}' for w in range(1, 8) for s in 'us'] + ['input int n', 'input byte by', 'input [7:0] fp', 'input [63:0] d']
    d = ['  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;', '  reg [4:0] mi [0:9];', '  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction']; b = ['    mi[d[3:0] % 10] <= d[12:8];']; o = []
    for k in range(n):
        h, l = rng(r); w = abs(h - l) + 1; t = r.choice(['pr', 'pw', 'sr', 'sw', 'er', 'ew', 'dr', 'dw', 'vr', 'vw', 'mr', 'mw', 'cw', 'bw']) if tipo == 'mix2' else r.choice(['er', 'ew', 'vr', 'vr', 'vw', 'vw', 'mr', 'mw', 'cw', 'cw', 'bw', 'bw']) if tipo == 'mix3' else tipo; i, j = e(r), e(r); h2, l2 = rng(r, 5); w2 = abs(h2 - l2) + 1; el = r.choice([1, 2, 3, 4, 5, 8]); s0 = min(h, l); s2 = min(h2, l2)
        giro = f'{s0} + (d[23:16] % {w})'; giro2 = f'{s2} + (d[31:24] % {w2})'; sg = r.choice(['', '', 'signed '])
        if t == 'pr': d.append(f'  logic [{h}:{l}][{el-1}:0] x{k};'); b += [f'    x{k}[{q}] <= d[{(q * 7) % 50} +: {el}];' for q in range(min(h, l), max(h, l) + 1)] + [f'    q{k} <= x{k}[{i}];']; o.append((k, el))
        elif t == 'pw': d.append(f'  logic [{h}:{l}][{el-1}:0] x{k};'); o.append((k, w * el)); b += [f'    x{k}[{i}] <= d[{el-1}:0];', f'    q{k} <= x{k};']
        elif t == 'sr': d.append(f'  st x{k} [{h}:{l}];'); b += [f'    x{k}[{giro}] <= d[7:0];', f'    q{k} <= x{k}[{i}];']; o.append((k, 8))
        elif t == 'sw': d.append(f'  st x{k} [{h}:{l}];'); b += [f'    x{k}[{i}]{r.choice(["", ".a", ".b"])} <= d[7:0];', f'    q{k} <= x{k}[{giro}];']; o.append((k, 8))
        elif t == 'er': d.append(f'  en x{k} [{h}:{l}];'); b += [f'    x{k}[{giro}] <= en\'(d[1:0]);', f'    q{k} <= x{k}[{i}];']; o.append((k, 2))
        elif t == 'ew': d.append(f'  en x{k} [{h}:{l}];'); b += [f'    x{k}[{i}] <= en\'(d[1:0]);', f'    q{k} <= x{k}[{giro}];']; o.append((k, 2))
        elif t == 'dr': d.append(f'  reg [{el-1}:0] x{k} [{h}:{l}][{h2}:{l2}];'); b += [f'    x{k}[{giro}][{giro2}] <= d[{el-1}:0];', f'    q{k} <= x{k}[{i}][{j}];']; o.append((k, el))
        elif t == 'dw': d.append(f'  reg [{el-1}:0] x{k} [{h}:{l}][{h2}:{l2}];'); b += [f'    x{k}[{i}][{j}] <= d[{el-1}:0];', f'    q{k} <= x{k}[{giro}][{giro2}];']; o.append((k, el))
        elif t == 'vr': c = r.choice(['+', '-']); el = min(el, w); d.append(f'  reg {sg}[{h}:{l}] x{k};'); b += [f'    x{k} <= d;', f'    q{k} <= x{k}[{i} {c}: {el}];']; o.append((k, el))
        elif t == 'vw': c = r.choice(['+', '-']); el = min(el, w); o.append((k, 1, h, l, sg)); b.append(f'    if (d[{r.randint(0,63)}]) q{k}[{i} {c}: {el}] <= d[{el-1}:0];')
        elif t == 'mr': d.append(f'  reg [{h2}:{l2}] x{k} [{h}:{l}];'); b += [f'    x{k}[{giro}] <= d;', f'    q{k} <= x{k}[{i}][{j}];']; o.append((k, 1))
        elif t == 'mw': d.append(f'  reg [{h2}:{l2}] x{k} [{h}:{l}];'); b += [f'    x{k}[{giro}] <= d;', f'    x{k}[{i}][{j}] <= d[60];', f'    q{k} <= x{k}[{giro}];']; o.append((k, w2))
        elif t == 'cw': d.append(f'  reg [{h}:{l}] x{k};'); o.append((k, w)); c = f'always @(*) begin x{k} = {w}\'d0; x{k}[{i}] = 1; x{k}[{j}] = d[{r.randint(0,63)}]; end'; d.append('  ' + c); b.append(f'    q{k} <= x{k};')
        elif t == 'bw': d.append(f'  reg [{h}:{l}] x{k};'); o.append((k, w)); b += [f'    x{k} = d; x{k}[{i}] = d[40]; x{k}[{i} + 1] = d[41]; x{k}[{j}] = ~x{k}[{j}];', f'    q{k} <= x{k};']
    outs = [f'output reg [{x[1]-1}:0] q{x[0]}' if len(x) == 2 else f'output reg [{x[2]}:{x[3]}][{x[1]-1}:0] q{x[0]}' if len(x) == 4 else f'output reg {x[4]}[{x[2]}:{x[3]}] q{x[0]}' for x in o]
    return f'module {nome}(' + ', '.join(p + outs) + ');\n' + '\n'.join(d) + '\n  always @(posedge clk) begin\n' + '\n'.join(b) + '\n  end\nendmodule\n'
if __name__ == '__main__':
    dove, tipo, quanti, n, seme = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:6]); os.makedirs(dove, exist_ok=True)
    for k in range(quanti):
        nm = f'{tipo}_{seme+k}'; open(f'{dove}/{nm}.sv', 'w').write(modulo(nm, random.Random(f'{tipo}{seme+k}'), tipo, n))
