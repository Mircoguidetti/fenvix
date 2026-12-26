def module(name, r):
    w=r.choice([1,1,2,4]); t=f"logic [{w-1}:0]" if w>1 else "logic"; dv=lambda: r.choice(["","",f" = {w}'d{r.randrange(1<<w)}",f" = '1",f" = {w}'d{(1<<w)-1}"])
    k=r.choice(["logic","logic","wire","var logic"]) ; kt=k+(f" [{w-1}:0]" if w>1 else "")
    use=lambda e: r.choice([f"always_ff @(posedge clk) if ({e}) q <= a;",f"always_ff @(posedge clk) q <= a ^ {e};",f"assign q = {e} ? a : 8'd1;",f"always_ff @(posedge {e}{'[0]' if w>1 else ''}) q <= q + 1;",f"always_latch if ({e}{'[0]' if w>1 else ''}) q = a;",f"logic [7:0] c; initial c = 3; always_ff @(posedge clk) c <= c + {e}; assign q = c;"])
    L=[f"module lf{name}(input clk, input {kt} e{dv()}, input [7:0] a, output logic [7:0] q); {use('e')} endmodule"]
    con=r.choice(["m","m","~m","m ^ v"]); vv=r.choice([f"{t} v; always_ff @(posedge clk) v <= a;",f"{t} v = 0; always_ff @(posedge clk) v <= a;",f"{t} v; assign v = a;"])
    L.append(f"module md{name}(input clk, input {kt} m{dv()}, input [7:0] a, output logic [7:0] q, p); {vv} lf{name} u(.clk(clk), .e({con}), .a(a), .q(q)); lf{name} u2(.clk(clk){r.choice([', .e(v)',', .e(v)','',', .e()'])}, .a(a), .q(p)); endmodule")
    n=r.choice([1,2,2,3]); outs=[]; body=[f"{t} r0; always_ff @(posedge clk) r0 <= a; {t} r1; always_ff @(posedge clk) if (a[0]) r1 <= a >> 2; {t} w0; assign w0 = a >> 1; {t} l0; always_latch if (g) l0 = a;"]
    for i in range(n):
        c=r.choice(["","",", .m()",", .m(r0)",", .m(r1)",", .m(w0)",", .m(a[%d:0])"%(w-1),", .m(l0)",f", .m({w}'d{r.randrange(1<<w)})",", .m(r0 & w0)",", .m(~r1)"]); mod=r.choice(["md","md","lf"]); 
        body.append(f"logic [7:0] q{i}, p{i}; "+(f"md{name} i{i}(.clk(clk){c}, .a(a), .q(q{i}), .p(p{i}));" if mod=="md" else f"lf{name} i{i}(.clk(clk){c.replace('.m(','.e(')}, .a(a), .q(q{i})); assign p{i} = 0;")); outs+=[f"q{i}",f"p{i}"]
    L.append(f"module {name}(input clk, input g, input [7:0] a, {', '.join(f'output [7:0] o{k}' for k in range(len(outs)))});\n"+"\n".join(body)+"\n"+" ".join(f"assign o{k} = {x};" for k,x in enumerate(outs))+"\nendmodule")
    return "\n".join(L)+"\n"


make = module
