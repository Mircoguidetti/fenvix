"""one process (clocked or combinational) that mixes = and <= on arrays, vectors and locals, with loops, tasks, jumps; other processes around it"""
import random
def make(name, r):
    W=4; D=r.choice([3,4,4]); pk=r.random()<.3
    arr = f"logic [{D-1}:0][{W-1}:0] m;" if pk else f"logic [{W-1}:0] m [{D}];"
    ptr=lambda: r.choice(["a","b","a^b","2'd0","2'd1","2'd2","v[1:0]","t[1:0]","2'(a+1)"])
    bit=lambda: r.choice(["c[1:0]","c[2:1]","v[1:0]","2'd3","2'd0","t[1:0]"])
    cond=lambda: r.choice(["c[0]","c[1]","c[2]","a==b","v[0]","t[1]","|d","m[a][0]","c[0]&&c[1]","v==t"])
    def ex(k=2):
        if k==0 or r.random()<.3: return r.choice(["d","v","t",f"m[{ptr()}]","{2{a}}","4'h5","{b,a}","w","~d", f"m[{ptr()}]"])
        return r.choice([lambda:f"({ex(k-1)} + {ex(k-1)})",lambda:f"({ex(k-1)} ^ {ex(k-1)})",lambda:f"({cond()} ? {ex(k-1)} : {ex(k-1)})",lambda:f"({ex(k-1)} & {ex(k-1)})",lambda:f"({ex(k-1)} >> {bit()})",lambda:f"{{3'b0,m[{ptr()}][{bit()}]}}",lambda:f"f({ex(k-1)},a)"])()
    clocked=r.random()<.75
    ban=set()
    def asg(var,op):
        if var=="m":
            q=r.random()
            if q<.4: return f"m[{ptr()}] {op} {ex()};"
            if q<.65: return f"m[{ptr()}][{bit()}] {op} {cond()};"
            if q<.8: return f"m[{ptr()}][{r.choice(['1:0','3:2','2:1'])}] {op} 2'({ex(1)});"
            if q<.9: return f"m[{ptr()}][{r.choice(['c[1:0]','v[0]','1'])}+:2] {op} 2'({ex(1)});"
            return f"{{m[{ptr()}],{'v' if op=='<=' and not vb or op=='=' and vb else 't' if op=='=' else 'm['+ptr()+']'}}} {op} 8'({ex(1)}+{ex(1)});"
        q=r.random()
        if q<.5: return f"{var} {op} {ex()};"
        if q<.75: return f"{var}[{bit()}] {op} {cond()};"
        if q<.9: return f"{var}[2:1] {op} 2'({ex(1)});"
        return f"{var}[{r.choice(['c[1:0]','a'])}+:2] {op} 2'({ex(1)});"
    vb=(not clocked) or r.random()<.4   # v written with =
    mk=r.choice(["both","<=","="]) if clocked else "="
    if pk and mk=="both": mk="<="
    def st(k,loop=False,jump=None):
        q=r.random()
        if q<.45 or k==0:
            var=r.choice(["m","m","v","t"])
            op="=" if var=="t" else ("=" if vb else "<=") if var=="v" else (mk if mk!="both" else r.choice(["=","<="]))
            return asg(var,op)
        body=lambda n=2: " ".join(st(k-1,loop,jump) for _ in range(r.randint(1,n)))
        if q<.7: return f"if ({cond()}) begin {body()} end"+(f" else begin {body()} end" if r.random()<.5 else "")
        if q<.8: return f"case ({r.choice(['a','b','c[1:0]'])}) 0: begin {body(1)} end 1,2: begin {body(1)} end {'default: begin '+body(1)+' end' if r.random()<.6 else 'default: ;'} endcase"
        if q<.88 and not loop: loop=True; return f"for (int i=0;i<{r.choice([2,3,D])};i++) begin {body()} {'m[i%%%d]'%D+' = '+ex(1)+';' if mk!='<=' else ''} end"
        if q<.93 and loop: return f"if ({cond()}) {r.choice(['break','continue'])};"
        if q<.97 and jump: return f"if ({cond()}) return;"
        return f"if ({cond()}) begin {body()} end"
    body="\n    ".join(st(2,jump=True) for _ in range(r.randint(2,6)))
    pre="" 
    if not clocked: pre=("foreach (m[i]) m[i]=4'(i)^d; " if not pk else "m='0; ")+"v=w; "
    task=f"  task automatic go(); logic [3:0] t; t = {r.choice(['d','4\'h0','{a,b}'])}; {pre}\n    {body}\n    {'v=v^t;' if vb else 'v<=v^t;' if r.random()<.5 else ''}\n  endtask"
    init="".join(f"m[{i}]={r.randrange(16)}; " for i in range(D)) if clocked and r.random()<.3 else ""
    drv = r.choice(["always @(posedge clk) go();","always_ff @(posedge clk or negedge rn) if (!rn) begin v"+("=" if vb else "<=")+"4'h3; "+("for (int i=0;i<%d;i++) m[i]"%D+("<=" if mk!="=" else "=")+"4'h9;" if mk!="both" else "")+" end else go();"]) if clocked else "always @* go();"
    if clocked and "rn" in drv: drv=drv.replace("always_ff","always")
    other="  always @(posedge clk) w <= v ^ m[b];" if r.random()<.6 or clocked else "  always @(negedge clk) w <= w + d;"
    return f"""//C clk=2
module {name}(input clk, rn, input [1:0] a, b, input [2:0] c, input [3:0] d, output [3:0] o, ov, output [{4*D-1}:0] all);
  {arr} logic [3:0] v, w; {'initial begin '+init+'end' if init else ''}
  function automatic logic [3:0] f(input logic [3:0] x, input logic [1:0] y); if (x[0]) return x+y; f = {{x[2:0],y[1]}}; if (y==1) f[2]=1; endfunction
{task}
  {drv}
{other}
  assign o = m[a]; assign ov = v; assign all = {{{','.join(f'm[{i}]' for i in range(D))}}};
endmodule
"""
