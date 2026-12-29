"""random small accelerators: blocks of the kinds seen in AI chips joined by valid/data streams, in different styles. gen(seed) -> source, top is t"""
import random
def gen(seed):
    r=random.Random(seed); C=r.choice; R=r.randint
    clks=["clk"] if r.random()<.5 else ["clk","ckb"]; mods=[]; body=[]; ports=[f"input logic {c}" for c in clks]+["input logic rst_n","input logic te"]; outs=[]; streams=[]
    st=r.random
    def rst(style,q,v,d,en=None,ck="clk"):
        """a register in one of several styles"""
        d=f"if ({en}) {q} <= {d};" if en else f"{q} <= {d};"
        if style==0: return f"always_ff @(posedge {ck} or negedge rst_n) if (!rst_n) {q} <= {v}; else begin {d} end"
        if style==1: return f"always @(posedge {ck}) if (~rst_n) {q} <= {v}; else begin {d} end"
        if style==2: return f"always_ff @(posedge {ck}, negedge rst_n) begin if (rst_n == 1'b0) begin {q} <= {v}; end else {d} end"
        return f"always @(posedge {ck}) begin {d} if (!rst_n) {q} <= {v}; end"
    for k in range(R(1,3)):
        w=C([4,8,9,16,24,32,40,64,72,128]); ck=C(clks); ports+= [f"input logic iv{k}",f"input logic {C(['','signed '])}[{w-1}:0] in{k}"]; streams.append((f"iv{k}",f"in{k}",w,ck))
    en=[f"en{i}" for i in range(3)]; ports+=[f"input logic {e}" for e in en]+["input logic [15:0] cfg"]
    def mac(i,s):
        v,d,w,ck=s; l=C([2,3,4,8]); a=C([4,5,8]); aw=C([12,16,20,24,33,48]); sg=C(["signed ",""]); sg2=C(["signed ",""]); sty=C([0,1,2,3]); ce=C([None,v,f"{v} & {C(en)}"])
        body.append(f"logic {sg}[{a-1}:0] a{i} [{l}]; logic {sg2}[{a-1}:0] b{i} [{l}]; logic {sg}[{aw-1}:0] ac{i} [{l}]; logic signed [{aw+3}:0] s{i};")
        form=C([f"a{i}[g] * b{i}[g]",f"$signed(a{i}[g]) * $signed({{1'b0, b{i}[g]}})",f"{aw}'(a{i}[g]) * b{i}[g]",f"(a{i}[g] * b{i}[g]) >>> cfg[2:0]",f"cfg[4] ? a{i}[g] * b{i}[g] : a{i}[g] - b{i}[g]"]); f=C(["+","-"])
        body.append(f"for (genvar g=0;g<{l};g++) begin : mac{i} assign a{i}[g] = {d}[(g*{a}) % {max(1,w-a+1)} +: {min(a,w)}]; assign b{i}[g] = cfg[g%8 +: {a}]; {rst(sty,f'ac{i}[g]',C(['0',chr(39)+'1',chr(39)+'0']),f'cfg[15] ? '+chr(39)+f'0 : ac{i}[g] {f} ({form})',ce,ck)} end")
        body.append(C([f"always_comb begin s{i} = '0; for (int j=0;j<{l};j++) s{i} += ac{i}[j]; end",f"assign s{i} = "+" + ".join(f"ac{i}[{j}]" for j in range(l))+";",f"always @* begin : acc{i} integer j; s{i} = ac{i}[0]; for (j=1;j<{l};j=j+1) s{i} = s{i} + $signed(ac{i}[j]); end"]))
        return (C([v,f"(|s{i}[1:0])"]),f"s{i}",aw+4,ck)
    def sat(i,s):
        v,d,w,ck=s; o=C([4,7,8,16]); 
        if w<=o+1: return s
        body.append(f"wire signed [{w-1}:0] x{i} = {d}; logic signed [{o-1}:0] y{i}; wire [{C([3,4,5])-1}:0] sh{i} = cfg[7:3];")
        rd=C([f"x{i} >>> sh{i}",f"(x{i} + (sh{i} == 0 ? 0 : ({w}'sd1 <<< (sh{i} - 1)))) >>> sh{i}",f"(x{i} >>> sh{i}) + $signed({{1'b0, sh{i} != 0 && x{i}[sh{i} - 1]}})"])
        body.append(C([f"wire signed [{w-1}:0] z{i} = {rd}; always_comb if (z{i} > {(1<<o-1)-1}) y{i} = {(1<<o-1)-1}; else if (z{i} < -{1<<o-1}) y{i} = {{1'b1, {{{o-1}{{1'b0}}}}}}; else y{i} = z{i}[{o-1}:0];",
            f"wire signed [{w-1}:0] z{i} = {rd}; assign y{i} = (&z{i}[{w-1}:{o-1}] | ~|z{i}[{w-1}:{o-1}]) ? z{i}[{o-1}:0] : {{z{i}[{w-1}], {{{o-1}{{~z{i}[{w-1}]}}}}}};",
            f"function automatic logic signed [{o-1}:0] fs{i}(input logic signed [{w-1}:0] q); if (q > {w}'sd{(1<<o-1)-1}) return {(1<<o-1)-1}; if (q < -{w}'sd{1<<o-1}) return -{1<<o-1}; return q; endfunction wire signed [{w-1}:0] z{i} = {rd}; always_comb y{i} = fs{i}(z{i});"]))
        return (v,f"y{i}",o,ck)
    def fifo(i,s):
        v,d,w,ck=s; n=C([2,3,4,5,8]); p=max(1,(n-1).bit_length()); sty=C([0,1,2]); pop=C(en); cb=C(["m","p"]); two=len(clks)>1 and n in (4,8) and r.random()<.4
        body.append(f"logic [{w-1}:0] {'m%d [%d]'%(i,n) if cb=='m' else ''}{'' if cb=='m' else ''}{'' if cb=='m' else 'dm%d'%i};" if cb=="m" else f"logic [{n-1}:0][{w-1}:0] m{i};")
        inc=lambda x: f"{x} == {n-1} ? '0 : {x} + 1'b1" if r.random()<.6 or n&(n-1) else f"{x} + 1"
        body.append(f"logic [{p-1}:0] wp{i}, rp{i}; logic [{p}:0] n{i}; wire full{i} = n{i} == {n}; wire ne{i} = n{i} != 0; wire pu{i} = {v} & ~full{i}; wire po{i} = {pop} & ne{i};")
        body.append(rst(sty,f"wp{i}","0",inc(f"wp{i}"),f"pu{i}",ck)); body.append(rst(sty,f"rp{i}","0",inc(f"rp{i}"),f"po{i}",ck)); body.append(rst(sty,f"n{i}","'0",C([f"n{i} + pu{i} - po{i}",f"pu{i} == po{i} ? n{i} : pu{i} ? n{i} + 1'b1 : n{i} - 1'b1"]),None,ck))
        body.append(f"always @(posedge {ck}) if (pu{i}) m{i}[wp{i}] <= {d};"); return (f"ne{i}",f"m{i}[rp{i}]",w,ck)
    def named(i,s):
        v,d,w,ck=s
        if "[" not in d: return s
        body.append(f"wire [{w-1}:0] nm{i} = {d};"); return (v,f"nm{i}",w,ck)
    def sram(i,s):
        v,d,w,ck=s; a=C([2,3,4,5]); by=C([1,1,4,8]) if w%8==0 else 1; bw=w//by; ck2=C(clks); reg=C([0,1,2]); wf=r.random()<.3
        body.append(f"(* ram_style = \"block\" *) logic [{w-1}:0] sm{i} [{C([f'0:{(1<<a)-1}',f'{1<<a}',f'{(1<<a)-1}:0'])}]; logic [{a-1}:0] wa{i}, ra{i}; logic [{w-1}:0] rq{i}, r2{i};"); body.append(rst(C([0,1,2]),f"wa{i}","0",f"wa{i} + 1",v,ck)); body.append(f"assign ra{i} = cfg[{a+2}:3]{C(['',f' ^ wa{i}'])};")
        wr=f"if ({v}) sm{i}[wa{i}] <= {d};" if by==1 else C([f"for (int b=0;b<{by};b++) if ({v} & cfg[b]) sm{i}[wa{i}][b*{bw} +: {bw}] <= {d}[b*{bw} +: {bw}];",f"if ({v}) begin "+" ".join(f"if (cfg[{b}]) sm{i}[wa{i}][{b*bw+bw-1}:{b*bw}] <= {d}[{b*bw+bw-1}:{b*bw}];" for b in range(by))+" end"])
        if wf and by==1: body.append(f"always @(posedge {ck}) begin if ({v}) sm{i}[wa{i}] = {d}; rq{i} <= sm{i}[ra{i}]; end")
        elif r.random()<.5: body.append(f"always @(posedge {ck}) {wr} always @(posedge {ck2}) if ({C(en)}) rq{i} <= sm{i}[ra{i}];"); ck=ck2
        else: body.append(f"always @(posedge {ck}) begin {wr} if ({C(en)}) rq{i} <= sm{i}[ra{i}]; end")
        body.append(f"always @(posedge {ck}) r2{i} <= rq{i};"); return (v if r.random()<.5 else f"^rq{i}",f"r{C('q2')}{i}",w,ck)
    def gated(i,s):
        v,d,w,ck=s; n=C([1,2,4]); wl=w//n
        if not wl: return s
        style=C([f"always_latch if (!{ck}) l = {v} | te;",f"always @(*) if (~{ck}) l = {v} | te;",f"always_latch begin if ({ck} == 1'b0) l <= {v} & cfg[g];  end"])
        body.append(f"logic [{w-1}:0] gq{i}; for (genvar g=0;g<{n};g++) begin : cg{i} logic l; wire gc; {style} assign gc = {ck} & l; always_ff @(posedge gc{C(['',' or negedge rst_n'])}) {{}} gq{i}[g*{wl} +: {wl}] <= {d}[g*{wl} +: {wl}] {C(['',f'^ gq{i}[g*{wl} +: {wl}]','+ 1'])}; end".replace("{}", "") if False else
          f"logic [{n*wl-1}:0] gq{i}; for (genvar g=0;g<{n};g++) begin : cg{i} logic l; wire gc; {style} assign gc = {ck} & l; " + (f"always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq{i}[g*{wl} +: {wl}] <= g; else " if r.random()<.5 else "always_ff @(posedge gc) ") + f"gq{i}[g*{wl} +: {wl}] <= {d}[g*{wl} +: {wl}] {C(['',f'^ gq{i}[g*{wl} +: {wl}]','+ 1'])}; end")
        return (v,f"gq{i}",n*wl,ck)
    def cdc(i,s):
        v,d,w,ck=s; c2=C(clks); body.append(f"logic tg{i}; logic [2:0] sy{i}; logic [{w-1}:0] hd{i}, cq{i}; {rst(0,f'tg{i}','0',f'~tg{i}',v,ck)} always @(posedge {ck}) if ({v}) hd{i} <= {d}; {rst(0,f'sy{i}','0',f'{{sy{i}[1:0], tg{i}}}',None,c2)} always @(posedge {c2}) if (^sy{i}[2:1]) cq{i} <= hd{i};"); return (f"(^sy{i}[2:1])",f"cq{i}",w,c2)
    def norm(i,s):
        v,d,w,ck=s; w2=min(w,C([8,16,24,28,64])); k=w2.bit_length()
        body.append(f"logic [{k-1}:0] lz{i}; logic [{w2-1}:0] nn{i}; wire [{w2-1}:0] nx{i} = {d}[{w2-1}:0]; "+C([f"always_comb begin lz{i} = {w2}; for (int j=0;j<{w2};j++) if (nx{i}[j]) lz{i} = {w2-1}-j; end",f"always_comb begin lz{i} = '0; for (int j={w2-1};j>=0;j--) begin if (nx{i}[j]) break; lz{i} = lz{i} + 1; end end",f"function automatic logic [{k-1}:0] fz{i}(input logic [{w2-1}:0] x); fz{i} = {w2}; for (int j={w2-1};j>=0;j--) if (x[j]) return {w2-1} - j; endfunction assign lz{i} = fz{i}(nx{i});"])+f" assign nn{i} = {C([f'nx{i} << lz{i}',f'nx{i} << lz{i} >> cfg[1:0]',f'{{nx{i}, nx{i}}} >> ({w2} - lz{i})'])};"); return (v,f"nn{i}",w2,ck)
    def fsm(i,s):
        v,d,w,ck=s; e=C(["logic [1:0] {I%d, L%d, X%d, D%d}","logic [3:0] {I%d=1, L%d=2, X%d=4, D%d=8}","logic [2:0] {I%d=3, L%d=5, X%d=0, D%d=6}"])%(i,i,i,i); q=C(["unique case","case","priority case"]); c=C([4,5,8])
        body.append(f"typedef enum {e} st{i}_t; st{i}_t cs{i}, ns{i}; logic [{c-1}:0] ct{i}; logic go{i}; always_comb begin ns{i} = cs{i}; go{i} = 1'b0; {q} (cs{i}) I{i}: if ({v}) ns{i} = L{i}; L{i}: ns{i} = {C(en)} ? X{i} : L{i}; X{i}: begin go{i} = 1; if (ct{i} == cfg[{c-1}:0]) ns{i} = D{i}; end D{i}: ns{i} = I{i}; default: ns{i} = I{i}; endcase end {rst(C([0,1,2]),f'cs{i}',f'I{i}',f'ns{i}',None,ck)} always @(posedge {ck}) if (cs{i} == I{i}) ct{i} <= 0; else if (go{i}) ct{i} <= ct{i} + 1; logic [{w-1}:0] fd{i}; always @(posedge {ck}) if (cs{i} inside {{I{i}, L{i}}}) fd{i} <= {d}; else if (go{i}) fd{i} <= {{fd{i}[0], fd{i}}} >> 1;"); return (f"go{i}",f"fd{i}",w,ck)
    def arb(i,s):
        v,d,w,ck=s; n=C([3,4,5,8]); 
        if w<n: return s
        body.append(f"logic [{n-1}:0] mk{i}; wire [{n-1}:0] rq{i}x = {d}[{n-1}:0]; wire [{n-1}:0] hi{i} = rq{i}x & mk{i}; wire [{n-1}:0] pk{i} = |hi{i} ? hi{i} : rq{i}x; logic [{n-1}:0] gt{i}; "+C([f"assign gt{i} = pk{i} & -pk{i};",f"always_comb begin gt{i} = '0; for (int j={n-1};j>=0;j--) if (pk{i}[j]) gt{i} = {n}'(1) << j; end",f"assign gt{i} = pk{i} & (~pk{i} + 1);"])+f" {rst(C([0,2]),f'mk{i}',chr(39)+'1',f'~(gt{i} | (gt{i} - 1))',f'{v} & |gt{i}',ck)}"); return (f"(|gt{i})",f"gt{i}",n,ck)
    def struc(i,s):
        v,d,w,ck=s
        if w<8: return s
        a=R(1,w//2); b=R(1,w-a-1) if w-a>1 else 1; c=w-a-b
        if c<1: return s
        body.append(f"typedef struct packed {{ logic {C(['signed ',''])}[{a-1}:0] x; logic {C(['signed ',''])}[{b-1}:0] y; logic {C(['signed ',''])}[{c-1}:0] z; }} t{i}; t{i} [1:0] p{i}; t{i} o{i}; always_ff @(posedge {ck}) begin if ({v}) p{i} <= {{p{i}[0], t{i}'({d})}}; o{i}.x <= p{i}[1].x + p{i}[0].y; o{i}.y <= p{i}[cfg[0]].y {C(['>>>','+','^','*'])} p{i}[0].x; o{i}.z <= p{i}[0].x > p{i}[1].z ? p{i}[1].z : -p{i}[0].y; end"); return (v,f"o{i}",w,ck)
    def pipe(i,s):
        v,d,w,ck=s; n=C([2,3,4]); en_=C([None,C(en)]); body.append(C([f"logic [{n-1}:0] pv{i}; logic [{w-1}:0] pd{i} [{n}]; {rst(0,f'pv{i}','0',f'{{pv{i}[{n-2}:0], {v}}}',en_,ck)} always @(posedge {ck}) {'if (%s) '%en_ if en_ else ''}begin pd{i}[0] <= {d}; for (int j=1;j<{n};j++) pd{i}[j] <= pd{i}[j-1]; end",
           f"logic [{n-1}:0] pv{i}; logic [{n-1}:0][{w-1}:0] pd{i}; {rst(2,f'pv{i}','0',f'pv{i} << 1 | {v}',en_,ck)} always @(posedge {ck}) {'if (%s) '%en_ if en_ else ''}pd{i} <= {{pd{i}[{n-2}:0], {w}'({d})}};"])); return (f"pv{i}[{n-1}]",f"pd{i}[{n-1}]",w,ck)
    blocks=[mac,sat,fifo,sram,gated,cdc,norm,fsm,arb,struc,pipe]
    for i in range(R(3,8)):
        s=C(streams[-3:]); f=C(blocks); q=named(f"q{i}",f(i,named(i,s))); streams.append(q)
        if r.random()<.6 or i==0: outs.append(q)
    outs.append(streams[-1])
    for k,(v,d,w,ck) in enumerate(outs): ports+=[f"output logic ov{k}",f"output logic [{w-1}:0] od{k}"]; body.append(f"assign ov{k} = {v}; "+(f"assign od{k} = {d};" if r.random()<.6 else f"always_ff @(posedge {ck}) od{k} <= {d};"))
    return "module t(\n  "+",\n  ".join(ports)+");\n  "+"\n  ".join(body)+"\nendmodule\n"


def make(name, r): return gen(r.getrandbits(32)).replace("module t(", f"module {name}(", 1)
