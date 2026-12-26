def module(name, r):
    W=r.choice([5,6,8,8,12,16,40,70]); up=r.random()<.25; lo=r.choice([0,0,0,2,3]); rng=f"[{lo}:{lo+W-1}]" if up else f"[{lo+W-1}:{lo}]"; sg=r.choice(["","","signed "])
    v=r.getrandbits(W)|1<<(W-1); n=r.choice([1,2,3,4,5]); lim=[lo+W-n,lo+W-n+1,lo+W-1,lo+W-2,lo+W,lo-1,lo,lo+1,lo+W//2]; p=r.choice(lim)
    sel=lambda x: r.choice([f"{x}[{p} +: {n}]",f"{x}[{p} -: {n}]",f"{x}[{p}]", f"{x}[{max(p,0)}+N-1 -: N]",f"{x}[K +: N]",f"{x}[$clog2({1<<max(p,0)}) +: {n}]"])
    dec=f"localparam int K = {p}; localparam N = {n};"
    k=r.randrange(8); D=f"localparam logic {sg}{rng} V = {W}'h{v:x};"; y="localparam logic [15:0] R = %s; assign y = R;"
    if k==0: b=D+dec+y%sel("V")
    elif k==1: b=D+dec+f"assign y = {sel('V')};"
    elif k==2: b=D+dec+f"assign y = a ^ {sel('V')};"
    elif k==3: b=dec+f"function automatic logic [15:0] f(input logic {rng} x); return {sel('x')}; endfunction "+(y%f"f({W}'h{v:x})")
    elif k==4: b=dec+f"function automatic logic [15:0] f(input logic {rng} x); f = 0; for (int i = 0; i < 2; i++) f[i*{n} +: {n}] = {sel('x')} ^ i; endfunction "+r.choice([y%f"f({W}'h{v:x})","assign y = f(a);"])
    elif k==5: b=dec+f"logic {rng} s; assign s = {{5{{a}}}}; generate if (1) begin : G assign y = {sel('s')}; end endgenerate"
    elif k==6: b=D+dec+f"logic [{r.choice([7,15,63])}:0] s; always_comb begin s = 0; s[{sel('V')}] = 1; end assign y = s;"
    else: b=D+dec+f"generate if ({sel('V')} != 0) begin assign y = a; end else begin assign y = ~a; end endgenerate"
    return f"module {name}(input clk, input [15:0] a, output [15:0] y);\n{b}\nendmodule\n"


make = module
