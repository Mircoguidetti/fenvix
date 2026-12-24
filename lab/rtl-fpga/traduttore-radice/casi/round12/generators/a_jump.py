"""random circuits: processes with jumps (disable, return, break, continue), over arrays, packed arrays, structs, in clocked and combinational processes, functions and tasks"""
def make(r, name):
    out=[]; ports=[]; types=[]
    N=3
    for u in range(r.choice((2,3,3))):
        n=r.choice((2,2,3,4)); kind=r.choice(("arr","arr","arr","arr2","pk","st","starr","vec")); W=r.choice((8,8,5,1,12)) if kind in("arr","pk") else 8
        if kind=="arr2" : n=4
        v=f"v{u}"
        decl={"arr":f"logic [{W-1}:0] {v} [0:{n-1}]","arr2":f"logic [7:0] {v} [2][2]","pk":f"logic [{n-1}:0][{W-1}:0] {v}","st":f"st_t {v}","starr":f"st_t {v} [{n}]","vec":f"logic [{8*n-1}:0] {v}"}[kind]
        proc=r.choice(("ff","ff","ffb","comb","comb","task","func")) 
        if proc in("func",) and kind in("arr","arr2","starr"): proc="comb"
        lhs=v; locs=[]
        def idx(m,var=.4):
            if r.random()<var:
                c=[x for x in loops]+["i","k","j"]
                x=r.choice(c)
                if m==2: return r.choice((f"{x}[0]","s[2]",f"{x}[0]^s[1]"))
                return r.choice((x,x,f"({x}+1)",f"({x}^2'd1)")) if r.random()<.5 else f"2'({x}{r.choice(('','+1','^s[1:0]'))})"
            return str(r.randrange(m))
        def el(var=.4):
            """(text, width) of a place in the container"""
            if kind=="arr": t=f"{lhs}[{idx(n,var)}]"; w=W
            elif kind=="arr2": t=f"{lhs}[{idx(2,var)}][{idx(2,var)}]"; w=8
            elif kind=="pk": t=f"{lhs}[{idx(n,var)}]"; w=W
            elif kind=="vec":
                if r.random()<.2: return f"{lhs}",8*n
                return f"{lhs}[{r.choice(('8*'+str(r.randrange(n)), '8*2\'('+idx(n,1)+')' , str(r.randrange(8*n-7)))) if var else 8*r.randrange(n)}{'+:8'}]",8
            elif kind in("st","starr"):
                b=lhs if kind=="st" else f"{lhs}[{idx(n,var)}]"
                f=r.choice(("",".p",".q",".q",".w",".w[1]",".w[i[0]]",".g")); return b+f,{"":15,".p":1,".q":4,".w":8,".w[1]":4,".w[i[0]]":4,".g":2}[f]
            if w>3 and r.random()<.25:
                l=r.randrange(w-1); h=r.randrange(l,w); return f"{t}[{h}:{l}]",h-l+1
            if w>3 and r.random()<.1: return f"{t}[k]",1
            return t,w
        reads=[True]
        def ex(d=0):
            x=r.random()
            if d>2 or x<.35: return r.choice(("a","b","{4'd0,s}","{b[3:0],a[7:4]}","8'd"+str(r.randrange(256)),"8'(k)","8'(i)"))
            if x<.55 and reads[0]: return f"8'({el()[0]})"
            if x<.6 and locs: return r.choice(locs)
            if x<.65 and loops: return f"8'({r.choice(loops)})"
            if x<.8: return f"({ex(d+1)}{r.choice('+-^&|')}{ex(d+1)})"
            if x<.85: return f"({ex(d+1)}>>{r.choice(('k','2','i'))})"
            if x<.9: return f"8'($signed({ex(d+1)})>>>{r.choice(('k','3'))})"
            if x<.95: return f"({co()} ? {ex(d+1)} : {ex(d+1)})"
            return f"8'(4'({ex(d+1)}))"
        def co():
            return r.choice(("s[0]","s[1]","s[2]","s[3]","a[0]","b[7]","i==2'd1","k==3'd2",f"{ex(2)}<{ex(2)}",f"s=={r.randrange(16)}",f"$signed({ex(2)})<0","!s[1]","(s[0]&&!b[1])"))
        loops=[]; labels=[]; cnt=[0]
        nb="<=" if proc in("ff","task") else "="
        def st(d):
            x=r.random(); pad="  "
            if x<.42 or d>3:
                if locs and r.random()<.2: return f"{r.choice(locs)} = {ex()};"
                t,w=el(); return f"{t} {nb} {ex()};"
            if x<.6:
                e=f" else begin {bl(d+1)} end" if r.random()<.5 else ""; return f"if ({co()}) begin {bl(d+1)} end{e}"
            if x<.68: return f"case ({r.choice(('i','s[1:0]','k[1:0]'))}) 2'd0: begin {bl(d+1)} end 2'd{r.choice((1,2))}: begin {bl(d+1)} end default: begin {bl(d+1)} end endcase"
            if x<.8 and len(loops)<2:
                q=f"l{u}_{cnt[0]}"; cnt[0]+=1; loops.append(q); body=bl(d+1); loops.pop(); lo,hi=0,r.choice((2,3,n)); h=f"for (int {q}=0; {q}<{hi}; {q}++)" if r.random()<.7 else f"for (int {q}={hi-1}; {q}>=0; {q}--)"
                return f"{h} begin {body} end"
            c=co() if r.random()<.93 else None
            j=[]
            if loops: j+=["break;","continue;","break;"]
            if labels: j+=[f"disable {labels[-1]};"]*2
            if proc=="func": j+=["return x;","return lv;"]
            if proc=="task": j+=["return;","return;"]
            if not j: return f"if ({co()}) begin {bl(d+1)} end"
            jj=r.choice(j)
            return f"if ({c or 's[0]'}) {jj}" if r.random()<.6 else f"if ({c or 's[1]'}) begin {st(9)} {jj} end"
        def bl(d): return " ".join(st(d) for _ in range(r.choice((1,2,2,3)) if d else r.choice((3,4,5,6))))
        full={"arr":f"{v} = '{{default: a}};","arr2":f"{v} = '{{default: '{{default: b}}}};","pk":f"{v} = '1;","vec":f"{v} = {{{n}{{a}}}};","st":f"{v} = '0;","starr":f"{v} = '{{default: '0}};"}[kind]
        if kind in("arr","starr") and r.random()<.5: full=" ".join(f"{v}[{q}] = {'a' if kind=='arr' else '15\'(b)'};" for q in range(n))
        types.append("")
        lt=f"lt{u}"; locs.append(lt)
        if proc in("ff","ffb"):
            labels.append(f"blk{u}"); out.append(f"  {decl};\n  always_ff @({r.choice(('posedge clk','posedge clk','negedge clk'))}) begin : blk{u} logic [7:0] {lt}; {lt} = a; {bl(0)} end")
        elif proc=="comb":
            labels.append(f"blk{u}"); out.append(f"  {decl};\n  always_comb begin : top{u} logic [7:0] {lt}; {lt} = b; {full}\n   begin : blk{u} {bl(0)} end {'' if r.random()<.6 else st(1)} end")
        elif proc=="task":
            out.append(f"  {decl};\n  task automatic tk{u}(); logic [7:0] {lt}; {lt} = b; {bl(0)} endtask\n  always_ff @(posedge clk) tk{u}();")
        else:
            wd={"pk":n*W,"vec":8*n,"st":15}[kind]; ty={"pk":f"logic [{n-1}:0][{W-1}:0]","vec":f"logic [{8*n-1}:0]","st":"st_t"}[kind]
            lhs="lv"; b=bl(0); lhs=v
            out.append(f"  {decl};\n  function automatic {ty} fn{u}(input {ty} x); {ty} lv; logic [7:0] {lt}; {lt} = b; lv = x; {b} return lv; endfunction\n  always_ff @(posedge clk) {v} <= fn{u}({v});")
        nn={"arr":n,"arr2":4,"starr":n}.get(kind,1); ww={"arr":W,"arr2":8,"pk":n*W,"st":15,"starr":15,"vec":8*n}[kind]
        for q in range(nn):
            ports.append(f"output [{ww-1}:0] o{u}_{q}"); out.append(f"  assign o{u}_{q} = {v}{'' if nn==1 and kind not in('arr','arr2','starr') else f'[{q}]' if kind!='arr2' else f'[{q//2}][{q%2}]'};")
    head=f"module {name}(input clk, input [7:0] a, b, input [3:0] s, input [1:0] i, j, input [2:0] k, {', '.join(ports)});\n  typedef struct packed {{logic p; logic [3:0] q; logic [1:0][3:0] w; logic [1:0] g;}} st_t;\n"
    return head+"\n".join(out)+"\nendmodule\n","clk=2"
