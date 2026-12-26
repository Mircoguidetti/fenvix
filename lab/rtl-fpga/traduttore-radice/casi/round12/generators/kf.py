"""memories that stay memories (32 to 300 words): many ports, byte and bit enables, two clocks, words of structs, arrays of banks, first values, reads in logic and registered, read-modify-write, stacks, delay lines, histograms, tables with a second index"""
from kit import K
def ad(k,n,i):
    b=(n-1).bit_length(); e=k.V(b)
    return f"{b}'({e})" if n==1<<b else k.p(f"({b}'({e}) % {n})",f"({b}'({e}) < {n} ? {b}'({e}) : {b}'d0)",f"{b}'({e})")
def ram(k):
    i=k.id("rm"); n=k.p(32,64,100,256); w=k.p(1,8,16,36,64,72,130); c,c2=k.ck(),k.ck(); b=(n-1).bit_length(); g=k.p(*[x for x in (1,4,8,9,16) if w%x==0]); L=w//g; rg=k.p(f"[{n}]",f"[0:{n-1}]",f"[{n-1}:0]")
    ini=k.p("","",f"initial for (int j = 0; j < {n}; j++) {i}m[j] = {w}'(j * {k.p(3,7,'j')});",f"initial begin foreach ({i}m[j]) {i}m[j] = '1; {i}m[{k.r.randrange(n)}] = 5; end")
    wr=[]
    form=k.p(0,1,2,3,4)
    if form==0: wr.append(f"if ({k.bit()}) {i}m[{i}a] <= {k.V(w)};")
    if form==1: wr.append(f"for (int j = 0; j < {L}; j++) if ({i}be[j]) {i}m[{i}a][j*{g} +: {g}] <= {i}d[j*{g} +: {g}];")
    if form==2: wr.append(f"if ({k.bit()}) {i}m[{i}a] <= ({i}m[{i}a] & ~{i}d) | ({w}'({k.E(16)}) & {i}d);")
    if form==3: wr.append(f"if ({k.bit()}) {i}m[{i}a] <= {i}d; if ({k.bit()}) {i}m[{i}b] <= {i}m[{i}a] {k.p('+','^','-')} 1;")
    if form==4: wr.append(f"if ({k.bit()}) {i}m[{i}a][{(w-1).bit_length() or 1}'({k.E(4)}){f' % {w}' if w&(w-1) or w==1 else ''}] <= {k.bit()}; else if ({k.bit()}) {i}m[{i}b] <= ~{i}d;")
    port2=f"always_ff @(posedge {c}) if ({k.bit()}) {i}m[{i}b] <= {k.V(w)};" if form in(0,3) and 0 else ""
    k.body.append(f"""logic [{w-1}:0] {i}m {rg}; {ini} wire [{b-1}:0] {i}a = {ad(k,n,i)}, {i}b = {ad(k,n,i)}; wire [{L-1}:0] {i}be = {k.V(L)}; wire [{w-1}:0] {i}d = {k.V(w)}; logic [{w-1}:0] {i}q, {i}r; always_ff @({k.edge(c)}) begin {' '.join(wr)} {k.p('',f'{i}q <= {i}m[{i}a];',f'if ({k.bit()}) {i}q <= {i}m[{i}b];')} end
{k.p(f'always_ff @({k.edge(c2)}) {i}r <= {i}m[{i}b];',f'assign {i}r = {i}m[{i}b];',f'logic [{b-1}:0] {i}ar; always_ff @(posedge {c2}) {i}ar <= {i}b; assign {i}r = {i}m[{i}ar];',f'always_comb begin {i}r = {i}m[{i}b]; if ({i}a == {i}b && {k.bit()}) {i}r = {i}d; end',f'logic {i}le; always_latch if (!{c2}) {i}r = {i}m[{i}b];')}""")
    k.add(i+"r",w); 
    if f"{i}q <=" in k.body[-1]: k.add(i+"q",w)
def banks(k):
    i=k.id("bk"); B=k.p(2,4); n=k.p(32,48); w=k.p(8,24); c=k.ck(); bb=B.bit_length()-1; b=(n-1).bit_length()
    k.body.append(f"""typedef struct packed {{logic p; logic [{w-2}:0] d;}} {i}t; {i}t {i}m [{B}][{n}]; wire [{bb-1}:0] {i}s = {k.V(bb)}; wire [{b-1}:0] {i}a = {ad(k,n,i)}; {i}t {i}q [{B}]; {i}t {i}o; {k.p(f"for (genvar g = 0; g < {B}; g++) begin : {i}g always_ff @(posedge {c}) begin if ({k.bit()} && {i}s == g) {i}m[g][{i}a] <= {k.V(w)}; {i}q[g] <= {i}m[g][{i}a]; end end assign {i}o = {i}q[{i}s];",
     f"always_ff @(posedge {c}) begin if ({k.bit()}) {i}m[{i}s][{i}a].d <= {k.V(w-1)}; if ({k.bit()}) {i}m[{i}s][{i}a].p <= {k.bit()}; for (int g = 0; g < {B}; g++) {i}q[g] <= {i}m[g][{i}a]; end always_comb begin {i}o = '0; for (int g = 0; g < {B}; g++) {i}o ^= {i}q[g]; end")} wire [{w-1}:0] {i}y = {i}o; wire {i}p = {i}m[{i}s][{i}a].p;"""); k.add(i+"y",w); k.B.append(i+"p"); k.add(i+"p",1)
def hist(k):
    i=k.id("hs"); n=k.p(32,64); w=k.p(6,12); c=k.ck(); b=(n-1).bit_length()
    k.body.append(f"""logic [{w-1}:0] {i}m [0:{n-1}]; logic [{b-1}:0] {i}c, {i}p; logic {i}cl = 1, {i}v; logic [{w-1}:0] {i}r; wire [{w-1}:0] {i}y = {i}m[{k.V(b)[:0]}{b}'({k.E(6)})]; always_ff @(posedge {c}) if (rst) begin {i}cl <= 1; {i}c <= 0; {i}v <= 0; end else if ({i}cl) begin {i}m[{i}c] <= '0; {i}c <= {i}c + 1'b1; if (&{i}c) {i}cl <= 0; end else begin {i}v <= {k.bit()}; {i}p <= {k.V(b)}; {i}r <= {i}m[{i}p]; if ({i}v) {k.p(f'if ({i}m[{i}p] != ' + "'1) ",'')}{i}m[{i}p] <= {i}m[{i}p] + {k.p('1',i+'p',"1'b1")}; end"""); k.add(i+"y",w); k.add(i+"r",w)
def stack(k):
    i=k.id("sk"); n=k.p(32,50,64); w=k.p(8,33); c=k.ck(); b=n.bit_length()
    k.body.append(f"""logic [{w-1}:0] {i}m [{n}]; logic [{b-1}:0] {i}sp; wire {i}pu = {k.bit()} && {i}sp < {n}, {i}po = {k.bit()} && {i}sp != 0; wire [{w-1}:0] {i}t = {i}sp == 0 ? '0 : {i}m[{i}sp - 1]; always @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) {i}sp <= 0; else begin case ({{{i}pu, {i}po}}) 2'b10: begin {i}m[{i}sp] <= {k.V(w)}; {i}sp <= {i}sp + 1; end 2'b01: {i}sp <= {i}sp - 1; 2'b11: {i}m[{i}sp - 1'b1] <= {k.p(k.V(w),i+'t + 1')}; endcase end"""); k.add(i+"t",w); k.add(i+"sp",b)
def rom(k):
    i=k.id("ro"); n=k.p(32,64,128); w=k.p(8,16,40); b=n.bit_length()-1; c=k.ck()
    k.body.append(f"""function automatic logic [{w-1}:0] {i}f(input int x); logic [{w-1}:0] v; v = {w}'(x * {k.p(7,13)} + {k.r.randrange(99)}); for (int j = 0; j < {k.p(2,5)}; j++) v = (v << 3) ^ (v >> {k.p(2,5)}) ^ {w}'(x); return v; endfunction typedef logic [{w-1}:0] {i}a [{n}]; function automatic {i}a {i}g(); for (int j = 0; j < {n}; j++) {i}g[j] = {i}f(j); endfunction localparam {i}a {i}T = {i}g(); logic [{w-1}:0] {i}q; {k.p(f'always_ff @(posedge {c})','always_comb')} {i}q = {i}T[{b}'({k.E(8)})];""".replace(f"{i}q = {i}T",f"{i}q <= {i}T") if k.r.random()<0 else f"""logic [{w-1}:0] {i}T [{n}]; initial for (int j = 0; j < {n}; j++) begin {i}T[j] = {w}'(j * {k.p(7,13)} + {k.r.randrange(99)}); if (j % {k.p(3,5)} == 0) {i}T[j] = ~{i}T[j]; else {i}T[j][{w-1} -: 4] = j[3:0] ^ 4'd9; end logic [{w-1}:0] {i}q; {k.p(f'always_ff @(posedge {c}) {i}q <=',f'assign {i}q =')} {i}T[{b}'({k.E(8)})];"""); k.add(i+"q",w)
ALL=[ram,ram,ram,ram,banks,hist,stack,rom]
def make(name,r): return K(name,r).text(ALL,2,4)
