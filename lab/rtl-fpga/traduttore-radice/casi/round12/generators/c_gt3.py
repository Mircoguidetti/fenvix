"""functions that stay functions: recursive (one or two, mutually), with locals, local arrays, loops, jumps, outputs; called from logic, clocked code, latches, initial, conditions"""
import random
class G:
    def __init__(s,r,name,other,task): s.r=r; s.name=name; s.other=other; s.task=task; s.loops=[]; s.depth=0; s.set=["x","y"]
    def val(s,d=0):
        r=s.r; k=r.random()
        if d>1 or k<.4: return r.choice(s.set+[f"8'd{r.randrange(256)}","8'(n)","T[x[2:0]]","T[3'(n)]"]+[f"8'({l})" for l in s.loops])
        if k<.55: return f"{r.choice(s.set)}[{r.choice(['0','3','n','x[2:0]']+s.loops)}{r.choice([' +: 2',' +: 1',''])}]"
        if k<.65: return f"({s.test()} ? {s.val(d+1)} : {s.val(d+1)})"
        if k<.72: return f"{{{s.val(2)}[3:0], {s.val(2)}[7:4]}}" if 0 else f"({s.val(d+1)} >> {r.choice(['n','1','x[1:0]'])})"
        return f"({s.val(d+1)} {r.choice(['^','+','-','&','|'])} {s.val(d+1)})"
    def test(s): r=s.r; return r.choice([f"x[{r.randrange(8)}]","y[n]","n[0]","x < y",f"{s.val(2)} == {s.val(2)}"]+[f"x[{l}]" for l in s.loops])
    def lhs(s): r=s.r; return r.choice(["v","v","w","x","y",f"v[{r.choice(['n','2','y[2:0]']+s.loops)}]",f"w[{r.choice(['4','{n[0],2\'b0}','y[1:0]'])} +: 4]","m[n[1:0]]","m[x[1:0]][3:0]"])
    def st(s):
        r=s.r; k=r.random()
        if s.depth>1 or k<.5: return f"{s.lhs()} = {s.val()};"
        s.depth+=1
        if k<.7: o=f"if ({s.test()}) begin {s.some()} end"+(f" else begin {s.some()} end" if r.random()<.5 else "")
        elif k<.85:
            l=f"i{len(s.loops)}"; s.loops.append(l); o=f"for (int {l}=0; {l}<{r.choice(['2','3','n','2'])}; {l}++) begin {s.some()} {r.choice(['',f'if ({s.test()}) break;',f'if ({s.test()}) continue;'])} {s.some()} end"; s.loops.pop()
        elif k<.88: o=f"if (n != 0) {s.call()}"
        else: o=(f"if ({s.test()}) begin r = v; return; end" if s.task else f"if ({s.test()}) return {s.val()};") if not (s.loops and r.random()<.7) else f"if ({s.test()}) break;"
        s.depth-=1; return o
    def call(s):
        r=s.r; f=r.choice([s.name,s.other]); t=r.choice(["v","w","m[1]"])
        return f"{f}({s.val()}, {s.val()}, n - 3'd1, {t});" if s.task else f"{t} = {f}({s.val()}, {s.val()}, n - 3'd1);"
    def some(s): return " ".join(s.st() for _ in range(s.r.randint(1,2)))
    def text(s):
        s.set=["x","y"]; head=(f"task automatic {s.name}(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r);" if s.task else f"function automatic [7:0] {s.name}(input [7:0] x, input [7:0] y, input [2:0] n);")
        b=" logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q);"; s.set=["x","y","v","w","m[n[1:0]]","m[2]"]
        base=(" if (n == 0) begin r = x ^ y; return; end " if s.task else " if (n == 0) return x ^ (y >> 1); "); end=f"r = {s.val()};" if s.task else f"return {s.val()};"
        return head+b+base+s.some()+" "+s.call()+" "+s.some()+" "+end+(" endtask" if s.task else " endfunction")
def make(name,r):
    two=r.random()<.3; task=r.random()<.35; f=[G(r,"f","g" if two else "f",task)]+([G(r,"g","f",task)] if two else [])
    d=r.randint(1,2); T="logic [7:0] T[8]; initial for (int i=0;i<8;i++) T[i] = 8'(i*37+5);"
    def use(o,a,b,n): return f"f({a}, {b}, {n}, {o});" if task else f"{o} = f({a}, {b}, {n});"
    n1=r.choice([f"3'd{d}",f"3'd{d}","{2'b0, c[0]}",f"3'(c[1:0] % 3)"]); body=[T,*(x.text() for x in f),"logic [7:0] k, h, s; logic [7:0] ar[2];"]
    body.append(f"always_comb begin {use('k','a','s',n1)} {r.choice(['', 'k = k + 1;', 'if (c[3]) '+use('k','k','b',f'3{chr(39)}d1')])} end")
    body.append(f"always @(posedge clk) begin {use('h',r.choice(['a','k','h']),'b',n1)} {r.choice(['if (c[4])',''])} s <= h ^ k; {r.choice(['',use('ar[c[5]]','s','a',f'3{chr(39)}d1')])} end")
    if r.random()<.3: body.append(f"logic [7:0] l; always_latch if (!clk) begin {use('l','a','b',n1)} end")
    else: body.append("wire [7:0] l = 0;")
    return f"//C clk=2\nmodule {name}(input clk, input [7:0] a, input [7:0] b, input [7:0] c, output [47:0] y);\n"+"\n".join(body)+"\nassign y = {k, h, s, l, ar[0], ar[1]};\nendmodule\n"
if __name__=="__main__":
    import sys; print(make("t",random.Random(int(sys.argv[1]))))
