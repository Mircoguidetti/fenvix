"""arrays of two and three dimensions: rows written whole, copied, filled with a list, together with single elements and pieces, in one process or more, with = and with <=, with loops, resets and first values"""
def make(name,r):
    P=lambda *x:r.choice(x); w=P(3,8,8,33); A=P(2,3,4); B=P(2,4,4,5); three=r.random()<.25; C=2; L=[]; d3=f"[{C}]" if three else ""
    ab=(A-1).bit_length(); bb=(B-1).bit_length(); T=P(f"logic [{w-1}:0]",f"logic signed [{w-1}:0]","st_t"); pre=""
    if T=="st_t": L.append(f"typedef struct packed {{logic k; logic [{w-2}:0] d;}} st_t;")
    rng=lambda n: P(f"[{n}]",f"[0:{n-1}]",f"[{n-1}:0]")
    ini=P("",""," = '{default: '0}"," = '{default: '1}") if not three else P(""," = '{default: '0}")
    if A==2 and r.random()<.2 and not three: ini=" = '{'{default: "+P("'1","3")+"}, '{default: '0}}"
    ra,rb=rng(A),rng(B); L.append(f"{T} m {ra}{rb}{d3}{ini}; {T} t {P(rng(B),rb)}{d3}; {T} u {rb}{d3};")
    row=lambda: P(str(r.randrange(A)),str(r.randrange(A)),"i" if A==1<<ab else f"i % {ab}'d{A}" if 0 else str(r.randrange(A)))
    val=lambda: P("d","e",f"d + {w}'(i)","~e",f"{w}'(j)"," d ^ e")
    dj="[0]" if three else ""
    seq=r.random()<.7; o="<=" if seq else "="; sfx=P("","[1]") if three else ""
    def lst(): 
        if three: return "'{default: '0}"
        return P("'{default: "+val()+"}","'{default: '0}","'{"+", ".join(val() for _ in range(B))+"}","'{0: "+val()+", default: "+val()+"}")
    def el(o,R=None):
        a=R if R is not None else str(r.randrange(A)); b=P(str(r.randrange(B)),"j" if B==1<<bb else str(r.randrange(B)))
        if R is None and A==1<<ab and r.random()<.4: a="i"
        x=f"m[{a}][{b}]{'['+P('0','1')+']' if three else ''}"
        if r.random()<.25 and T!="st_t": return f"{x}[{r.randrange(w)}] {o} {P('d[0]','f','e[1]')};"
        return f"{x} {o} {val()};"
    def whole(o,R=None):
        a=R if R is not None else str(r.randrange(A)); k=r.random()
        if k<.4: return f"m[{a}] {o} {lst()};"
        if k<.65: return f"m[{a}] {o} m[{r.randrange(A)}];"
        if k<.8: return f"m[{a}] {o} u;"
        return f"for (int q = 0; q < {B}; q++) m[{a}][q]{dj} {o} {P('m['+str(r.randrange(A))+'][q]'+dj,val())};"
    def st(o,R=None,d=0):
        k=r.random()
        if k<.3 and d<2: return f"if ({P('f','d[0]','i == 0','j[0]')}) begin {st(o,R,d+1)} {st(o,R,d+1)} end"+(f" else {st(o,R,d+1)}" if r.random()<.5 else "")
        return whole(o,R) if k<.7 else el(o,R)
    L.append(f"always_ff @(posedge clk) begin {f'u[{r.randrange(B)}]{dj} <= {val()};' if 1 else ''} if (f) u <= m[{r.randrange(A)}]; end" if r.random()<.7 or three else f"always_comb begin u = '{{default: d}}; u[{r.randrange(B)}] = e; end")
    if seq:
        rst=P("",""," or posedge rst"); body=" ".join(st("<=") for _ in range(P(1,2,3)))
        if r.random()<.35 and A>1:   # a process for each row
            R=list(range(A)); r.shuffle(R)
            for a in R[:P(1,2,A)]: L.append(f"always_ff @(posedge clk{rst}) "+(f"if (rst) m[{a}] <= '{{default: '0}}; else " if rst else "")+f"begin {st('<=',str(a))} {st('<=',str(a))} end")
        elif r.random()<.25: L.append(f"for (genvar g = 0; g < {A}; g++) begin : r_ always_ff @(posedge clk{rst}) "+("if (rst) m[g] <= '{default: '0}; else " if rst else "")+f"if (i == g) {whole('<=','g')} else {el('<=','g')} end")
        else: L.append(f"always_ff @(posedge clk{rst}) "+(f"if (rst) m <= '{{default: '0}}; else " if rst and not three else f"if (rst) begin end else " if 0 else "")+f"begin {body} end")
    elif r.random()<.5: L.append(f"always_ff @(posedge clk) begin {' '.join(st('=') for _ in range(P(2,3,4)))} end")
    else: L.append(f"always_comb begin m = '{{default: '0}}; {' '.join(st('=') for _ in range(P(2,3,4)))} end".replace("m = '{default: '0};"," ".join(f"m[{a}] = '{{default: {P('d','e',chr(39)+'0')}}};" for a in range(A)) if r.random()<.6 else "m = '{default: '0};"))
    L[1 if T=="st_t" else 0]=L[1 if T=="st_t" else 0] if seq or "always_comb begin m" not in "".join(L) and "always_comb begin  m" not in "".join(L) else L[1 if T=="st_t" else 0].replace(ini+"; "+T+" t","; "+T+" t",1)
    L.append(f"assign t = m[{r.randrange(A)}]; assign y = m[{'i' if A==1<<ab else r.randrange(A)}][{'j' if B==1<<bb else r.randrange(B)}]{dj}; assign z = t[{r.randrange(B)}]{dj}; always_comb begin x = '0; for (int p = 0; p < {A}; p++) for (int q = 0; q < {B}; q++) x ^= m[p][q]{dj} + {w}'(p * {B} + q); end")
    return f"//C clk=2 rst\nmodule {name}(input clk, rst, f, input [{ab-1 if ab else 0}:0] i, input [{bb-1}:0] j, input [{w-1}:0] d, e, output [{w-1}:0] y, z, output logic [{w-1}:0] x);\n"+"\n".join(L)+"\nendmodule\n"
