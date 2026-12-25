"""Random circuits in the style of a modern design: arrays of packed structs, small state machines, functions, loops kept as loops, constant wires, gated clocks, sub-modules with parameters."""
import random,sys
def make(s):
    r=random.Random(s); c=r.choice; n=c((3,4,5,8)); idx=lambda: c(("p","q0","a[2:0]","p+1","q0-1","p^a[2:0]","{a[1:0],e}","p+q0"))
    dt=lambda: c(("a","b","a+b","a-b","a^st","{b[3:0],a[7:4]}","f(a)","f(b^a)","m[%s].d"%idx(),"$signed(a)>>>b[2:0]","k","kk^a","a*b","a%(b|1)","m[%s].t"%idx(),"cnt[%d]"%r.randrange(4)))
    cond=lambda: c(("e","!e","a>b","st==S1","m[%s].v"%idx(),"m[%s].v&&e"%idx(),"$signed(a)<$signed(b)","a inside {[3:90],8'hf0}","^b","kn","p==q0","&m[%s].t[1:0]"%idx()))
    def stm(d,nb):
        o="<=" if nb else "="
        k=r.randrange(9 if d else 5)
        if k==0: return f"m{'' if nb else 'n'}[{idx()}] {o} '{{v:{cond()}, t:{dt()}, d:{dt()}}};"
        if k==1: return f"m{'' if nb else 'n'}[{idx()}].{c(('d','t'))} {o} {dt()};"
        if k==2: return f"m{'' if nb else 'n'}[{idx()}].v {o} {cond()};"
        if k==3: return f"{'cnt' if nb else 'cn'}[{c(('a[1:0]','p[1:0]','2','e'))}] {o} {dt()};"
        if k==4: return f"m{'' if nb else 'n'}[{idx()}].d[{c(('3:0','7:4','b[2:0]','5','b[1:0]+:3'))}] {o} {dt()};"
        if k==5: return f"if ({cond()}) begin {stm(d-1,nb)} {stm(d-1,nb)} end else {stm(d-1,nb)}"
        if k==6: return f"unique case (a[1:0]) 0: {stm(d-1,nb)} 1,2: {stm(d-1,nb)} default: {stm(d-1,nb)} endcase"
        if k==7: i=c("ij"); return f"for (int {i}=0;{i}<{c((3,8,'a[2:0]'))};{i}++) begin if ({cond()}) {c(('continue;','break;',';',';'))} m{'' if nb else 'n'}[{i}].{c(('d','t'))}{c(('','[%s]'%i))} {o} {dt()}; end"
        return f"if ({cond()}) {stm(d-1,nb)}"
    comb=r.random()<.6; clk2=c(("clk","clk","gc","clk"))
    L=[f"module sub{s} #(parameter int W=8, parameter logic [W-1:0] R=3)(input clk, input rst_n, input [W-1:0] i, output logic [W-1:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o<=R; else o<=o{c('+^-')}i; endmodule",
       "module t(input clk, input rst_n, input e, input [7:0] a, b, output [7:0] o, output [2:0] o2, output [7:0] o3, output [7:0] o4);",
       "typedef struct packed {logic v; logic [7:0] t; logic [7:0] d;} en_t; typedef enum logic [1:0] {S0,S1,S2=3} st_t; st_t st;",
       f"{c(('en_t m [8]; en_t mn [8];','en_t [7:0] m; en_t [7:0] mn;'))} logic [2:0] p, q0; logic [3:0][7:0] cnt, cn; wire [7:0] k = 8'h{r.randrange(256):x}; wire [7:0] kk = ~k + 1; wire kn = {c(('kk[0]','!kk[1]',chr(94)+'k'))};",
       "function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] y; y = x; for (int i=0;i<3;i++) y = {y[6:0], y[7]^y[%d]}; return y; endfunction"%r.randrange(7),
       "logic le; always_latch if (!clk) le = e | a[0]; wire gc = clk & le;"]
    if comb: L.append(f"always_comb begin mn = m; cn = cnt; {stm(2,0)} {stm(2,0)} end always_ff @(posedge {clk2}) begin m <= mn; cnt <= cn; end")
    else: L.append(f"always_ff @(posedge {clk2}) begin {stm(2,1)} {stm(2,1)} {stm(1,1)} end")
    L.append(f"always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; p <= 0; q0 <= {r.randrange(8)}; end else begin case (st) S0: if ({cond()}) st <= S1; S1: st <= {c(('S2','st.next()','S0'))}; default: st <= st_t'({c(('0','1','3'))}); endcase if ({cond()}) p <= {c(('p+1','p-1','a[2:0]'))}; if (e) q0 <= q0 + {c(('1','2','b[1:0]'))}; end")
    L.append(f"sub{s} #({c(('8,9','.R(8'+chr(39)+'hf0)','8'))}) u(clk,rst_n,{dt()},o3); sub{s} v({c(('gc','clk','~clk'))},rst_n,o3,o4);")
    L.append(f"assign o = m[{idx()}].d ^ cnt[p[1:0]]; assign o2 = p ^ q0 ^ st; endmodule")
    return "\n".join(L)+"\n"
if __name__=="__main__":
    for s in range(int(sys.argv[2]),int(sys.argv[2])+int(sys.argv[3])): open(f"{sys.argv[1]}/g{s}.sv","w").write(make(s))
