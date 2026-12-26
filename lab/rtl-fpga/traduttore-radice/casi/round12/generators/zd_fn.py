"""functions/tasks whose result, outputs or locals are written whole on a path and in pieces on another"""
import re
def made(r):
    w=r.choice([5,7,8,12,17,31,33,37,63,64,65,70]); auto=r.choice(["","","","automatic "]); reg=r.choice(["logic","reg","logic signed","bit"])
    T=f"{reg} [{w-1}:0]"; kind=r.randrange(5)  # result, output arg, local, inout, struct
    tgt={0:"f",1:"o",2:"l",3:"o",4:"l"}[kind]
    def e(k=0): return r.choice(["x","y","x ^ y","x + y","~x","x - y",f"{{x[0], x[{w-1}:1]}}","x >> 1","'0","'1","{y}","-x"])
    def piece(L):
        k=r.randrange(8); c=r.randrange(1,w)
        if k==0: return f"for (k = 0; k < {w}; k = k + 1) {L}[k] = x[{w-1} - k];"
        if k==1: return f"begin {L}[{c-1}:0] = {e()}; {L}[{w-1}:{c}] = {e()}; end"
        if k==2: return f"begin {L}[{w-1}:{c}] = {e()}; {L}[{c-1}:0] = {e()}; end"
        if k==3: return f"begin {L} = {e()}; {L}[{c}] = m; end"
        if k==4: return f"for (k = {w-1}; k >= 0; k = k - 1) {L}[k] = x[k] ^ y[{w-1} - k];"
        if k==5: return f"begin for (k = 0; k < {w}; k = k + 1) if (x[k]) {L}[k] = y[k]; else {L}[k] = m; end"
        if k==6: return f"begin {L}[{c-1}:0] = {e()}; if (m) {L}[{w-1}:{c}] = {e()}; else {L}[{w-1}:{c}] = '0; end"
        return f"{{{L}[{w-1}:{c}], {L}[{c-1}:0]}} = {e()};"
    def st(L): return f"{L} = {e()};" if r.random()<.4 else piece(L)
    def body(L):
        k=r.randrange(5)
        if k==0: return f"if (s[0]) {st(L)} else {st(L)}"
        if k==1: return f"case (s) 0: {st(L)} 1: {st(L)} default: {st(L)} endcase"
        if k==2: return st(L)
        if k==3: return f"begin {st(L)} if (s[1]) {st(L)} end"
        return f"if (s[0]) begin if (s[1]) {st(L)} else {st(L)} end else {st(L)}"
    args=f"input {T} x, y, input m, input [1:0] s"
    if kind==0: F=f"function {auto}{T} f({args}); integer k; begin {body('f')} end endfunction"
    elif kind==2: F=f"function {auto}{T} f({args}); integer k; {T} l; begin {body('l')} f = l; end endfunction"
    elif kind==4: F=f"function {auto}{T} f({args}); integer k; {T} l; begin {body('l')} f = {e()} ^ l; if (m) {st('l')} f = f + l; end endfunction"
    else:
        d="output" if kind==1 else "inout"; F=f"function {auto}void g({args}, {d} {T} o); integer k; begin {body('o')} end endfunction"
        F+=f" function {auto}{T} f({args}); {T} q; begin q = x; g(x, y, m, s, q); f = q; end endfunction" if auto or 1 else ""
    c="f(a, b, m, s)"; c2=r.choice(["f(b, a, m, s)","f(a, b, ~m, s)","f(b, b, m, ~s)","f(a ^ b, a, m, s + 1)"])
    W=w+r.randrange(1,12); uses=[f"{c} == b",f"{c} + {W}'d1",f"{{1'b0, {c}}} + {c2}",f"{c} > {c2}",f"{c} >> s",f"{{{c}, {c2}}} >> {r.randrange(w)}",f"m ? {c} : {c2}",f"^{c}",f"{c} * 3",f"{W}'({c}) - {W}'({c2})",f"$countones({c})",f"&{c}",f"{c} < {w}'d9",f"~{c}",f"(|{c}) ? {c2} : a",f"$signed({c}) >>> 2"]
    u=r.sample(uses,3); pl=r.randrange(7); O=f"output reg [{W-1}:0] p, q, output [{W-1}:0] v"; I=f"input clk, input [{w-1}:0] a, b, input m, input [1:0] s"
    if pl==0: M=f"module t({I}, {O}); {F} always @(posedge clk) begin p <= {u[0]}; q <= {u[1]}; end assign v = {u[2]}; endmodule"
    elif pl==1: M=f"package pk; {F} endpackage module t({I}, {O}); import pk::*; always @(posedge clk) begin p <= {u[0]}; q <= {u[1]}; end assign v = {u[2]}; endmodule"
    elif pl==2: M=f"module u({I}, {O}); {F} always @(posedge clk) if (m) begin p <= {u[0]}; q <= {u[1]}; end else p <= {u[1]}; assign v = {u[2]}; endmodule module t({I}, {O}, output [{W-1}:0] p2, q2, v2); u i(.*); u j(clk, b, a, ~m, s, p2, q2, v2); endmodule"
    elif pl==3: M=f"module t({I}, {O}); for (genvar g = 0; g < 1; g++) begin : G {F} always @(posedge clk) begin p <= {u[0]}; q <= {u[1]}; end assign v = {u[2]}; end endmodule"
    elif pl==4: M=f"interface ifc(input clk); {F} endinterface module t({I}, {O}); ifc i(clk); always @(posedge clk) begin p <= {u[0].replace('f(','i.f(')}; q <= {u[1].replace('f(','i.f(')}; end assign v = {u[2].replace('f(','i.f(')}; endmodule"
    elif pl==5: M=f"module t({I}, {O}); {F} reg [{w-1}:0] h; always @(posedge clk) begin h = {c}; p <= h == b; q <= h + {c2}; end reg [{W-1}:0] z; always @* z = {u[2]}; assign v = z; endmodule"
    else: M=f"module t({I}, {O}); {F} always @(posedge clk) begin case ({c}) a: p <= 1; b: p <= {u[0]}; default: p <= {u[1]}; endcase if ({c} == {c2}) q <= q + 1; end assign v = {u[2]}; endmodule"
    return M


def make(name, r): return re.sub(r"\bmodule t\b", f"module {name}", made(r)) + "\n"
