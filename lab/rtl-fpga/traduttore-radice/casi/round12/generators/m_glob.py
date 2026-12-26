"""state that lives far from who uses it: variables of packages and of $unit, static variables of functions, tasks and blocks, registers read and written through hierarchical names (down, up, into generate blocks and arrays of instances), modules put in with `bind`, tasks and functions called through an instance"""
def make(name,r):
    P=lambda *x:r.choice(x); i=name; two=r.random()<.5; ck=["clk","ck"][:1+two]; w=P(4,8,8,17); n=P(2,3,4); L=[]; W=f"[{w-1}:0]"
    E=lambda: P("a","b","a ^ b","a + b",f"{w}'(a[2:0])","~a",f"pg_{i}::gv","cu_"+i,"r",f"pg_{i}::ga[a[0]]")
    pin=P("",""," = 5"," = '1")
    pre=f"""package pg_{i}; logic {W} gv{pin}; logic {W} ga [2]; typedef struct packed {{logic {W} x; logic [1:0] m;}} s_t; s_t gs{P('',f" = '{{x: 3, m: 1}}")}; int unsigned cn{P('',' = 3')};
function {P('automatic','automatic','static') if 0 else 'automatic'} logic {W} rd(input logic {W} k); return {P('gv ^ k','gs.x + k','k - gv')}; endfunction
task automatic wr(input logic {W} k, input logic s); if (s) gs.x <= k; else gs.m <= gs.m + 2'd1; endtask endpackage
logic {W} cu_{i}{P(''," = '1")};
"""
    c=[P("posedge ","posedge ","negedge ")+P(*ck) for _ in range(6)]
    # the leaf
    sv=P("static logic [2:0] sc = 0; sc++;","static int sc; sc = sc + 1;"," automatic logic [2:0] sc = a[2:0]; sc += 1;")
    pre+=f"""module lf_{i} #(parameter K = 1) (input clk, input {W} a, output logic {W} q); logic {W} r; logic [1:0] w [2]; logic lt; always_ff @(posedge clk) begin r <= a + {w}'(K); {P('q <= r;','q <= pg_'+i+'::rd(r);','q <= r ^ pg_'+i+'::gv;')} end
always_ff @(posedge clk) begin : bk {sv} w[a[0]] <= 2'(sc); end function automatic logic {W} peek(input logic {W} k); return r + k; endfunction task automatic poke(input logic {W} k); w[1] <= k[1:0]; endtask always_latch if (a[1]) lt = a[0]; endmodule
"""
    if r.random()<.5: pre+=f"module mo_{i} #(parameter Z = 0) (input clk, input {W} x, output logic {W} m); always_ff @({P('posedge','negedge')} clk) m <= m + x + {w}'(Z); endmodule\nbind lf_{i} mo_{i} #(.Z(K)) mo (.clk, .x({P('r','q ^ r','a')}), .m());\n"; bd=True
    else: bd=False
    ports="input clk, "+("input ck, " if two else "")+f"input e, input [{(n-1).bit_length()-1}:0] s, input {W} a, b, output {W} y, z, output logic {W} x, output [3:0] t"
    L.append(f"logic {W} r; always_ff @({c[0]}) r <= {E()};")
    L.append(f"logic {W} q [{n}]; for (genvar g = 0; g < {n}; g++) begin : gb logic {W} h; if (g == {r.randrange(n)}) begin : sp always_ff @({c[1]}) h <= {E()}; end else begin : sp assign h = {P('gb['+str(0)+'].u.r' if 0 else 'u.r','a ^ u.q')}; end lf_{i} #(g{P('',' + 1',' * 3')}) u (.clk({P(*ck)}), .a({P('a','b','r')}), .q(q[g])); end")
    k=lambda: r.randrange(n)
    # who writes the global things: each in one process, or two on the same clock
    a1=P("",f" if (e)")
    L.append(f"always_ff @({c[2]}){a1} pg_{i}::gv <= {P('a','b + pg_'+i+'::gv','gb['+str(k())+'].h','gb['+str(k())+'].u.r')};")
    L.append(f"always_ff @({c[3]}) begin if (e) pg_{i}::ga[a[0]] <= {P('b','r','cu_'+i)}; {P('','pg_'+i+'::cn <= pg_'+i+'::cn + 1;','pg_'+i+'::cn++;')} end")
    L.append(P(f"always_ff @({c[4]}) pg_{i}::wr(a, e);",f"always_ff @({c[4]}) begin pg_{i}::gs <= '{{x: b, m: a[1:0]}}; if (e) pg_{i}::wr(b, a[0]); end",f"always_comb begin pg_{i}::gs.x = a ^ r; pg_{i}::gs.m = b[1:0]; end"))
    L.append(P(f"always_ff @({c[5]}) cu_{i} <= {P('gb['+str(k())+'].u.peek(a)','pg_'+i+'::rd(b)','a')};",f"assign cu_{i} = {P('a & b','r')};",f"always_latch if (e) cu_{i} = {P('a','r')};").replace("assign cu","always_comb cu") if "= '1" not in pre.split("cu_")[1][:12] else f"always_ff @({c[5]}) cu_{i} <= {P('gb['+str(k())+'].u.peek(a)','pg_'+i+'::rd(b)','a')};")
    L.append(f"assign y = {P('q[s]' if n in(2,4) else 'q[0]','gb['+str(k())+'].h ^ gb['+str(k())+'].u.r')} + pg_{i}::rd(a); assign z = pg_{i}::gs.x ^ cu_{i} ^ {w}'(pg_{i}::cn); assign t = {{pg_{i}::gs.m, gb[{k()}].u.w[{P('a[0]','1')}]}};")
    L.append(f"always_comb begin x = pg_{i}::ga[b[0]] ^ r; {' '.join(f'x ^= gb[{g}].u.r + {w}{chr(39)}({g});' for g in range(n))} {'x += gb['+str(k())+'].u.mo.m;' if bd else ''} x[0] ^= gb[{k()}].u.lt; end")
    per=f"clk=2,ck={P('4@1','6@1','4@0','2@0','10@3')}" if two else "clk=2"
    return f"//C {per}\n{pre}module {name}({ports});\n"+"\n".join(L)+"\nendmodule\n"
