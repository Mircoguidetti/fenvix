"""circuits of several modules, with structs, unions, enums, interfaces, tasks, functions, memories of structs, concat on the left, derived clocks, loops with break/continue"""
def make(name, r):
    C = r.choice; R = r.random; ri = r.randint
    fw = [C([1, 2, 3, 5, 8, 9, 16, 17]) for _ in range(4)]; nd = C([2, 3, 4]); ew = C([4, 7])
    tot = sum(fw) + nd * ew; dep = C([4, 5, 8, 16]); aw = max(1, (dep - 1).bit_length())
    pk = f"""package pk_{name}; typedef enum logic [1:0] {{S0, S1, S2, S3}} st_t; typedef struct packed {{ {' '.join(f'logic {C(["", "signed "]) if w > 1 else ""}[{w-1}:0] f{k};' for k, w in enumerate(fw))} logic [{nd-1}:0][{ew-1}:0] v; }} s_t;
 typedef union packed {{ s_t s; logic [{tot-1}:0] b; }} u_t; endpackage"""
    F = [(f"f{k}", w) for k, w in enumerate(fw)]
    def leaf(env):
        """an expression of any width made of the names in env [(text, width)]"""
        t, w = C(env)
        if w > 3 and R() < .3: lo = r.randrange(w - 1); return f"{t}[{ri(lo, w-1)}:{lo}]"
        if w > 1 and R() < .15: return f"{t}[{C(['3', '0', '1']) if w > 3 else '0'}]"
        return t
    def ex(env, d=2):
        c = R()
        if d == 0 or c < .2: return leaf(env) if R() < .85 else C(["1'b1", "8'hA5", "-3", "4'd9", "'1", "32'd100", "8'shF0", "0"]) if d else leaf(env)
        a, b = (lambda: ex(env, d - 1)), (lambda: ex(env, d - 1))
        if c < .5: return f"({a()} {C(['+','-','*','&','|','^','+','-'])} {b()})"
        if c < .6: return f"({bo(env, d-1)} ? {a()} : {b()})"
        if c < .68: return f"({a()} {C(['<<','>>','>>>','<<<'])} {leaf(env)})"
        if c < .75: return f"{C(['~','-','$signed','$unsigned'])}({a()})"
        if c < .85: return f"{{{leaf(env)}, {leaf(env)}}}"
        if c < .9: return f"{ri(1, 40)}'({a()})"
        if c < .95: return f"{C(['$countones','$onehot','$onehot0'])}({leaf(env)})"
        return f"({a()} {C(['/', '%'])} {C(['3','5','8\'d7',leaf(env)])})"
    def bo(env, d=1):
        c = R()
        if c < .5: return f"({ex(env, d)} {C(['==','!=','<','>','<=','>='])} {ex(env, d)})"
        if c < .75: return f"{C(['!','|','&','^','~|',''])}({leaf(env)})"
        if c < .85: return f"({leaf(env)} inside {{[2:9], 8'h13}})"
        return f"({bo(env, 0)} {C(['&&','||','^'])} {bo(env, 0)})"
    def mod(k):
        """a module: input struct + clock + reset, output struct"""
        inp = [(f"i.{f}", w) for f, w in F] + [(f"i.v[{j}]", ew) for j in range(nd)] + [("x", 8), ("n", 8)]
        cks = ["clk"]; dec = [f"input logic clk, rst, input s_t i, input logic [7:0] x, output s_t o, output logic [7:0] y"]; b = []
        b.append(f"s_t q, d; u_t u; logic [7:0] n, cnt; s_t mem [{dep}]; st_t st; logic [{aw-1}:0] wp, rp; logic [15:0] acc, w; logic [7:0] arr [4]; logic [3:0] fl;")
        c = R(); ck2 = "clk"
        if c < .2: b.append("logic en_l; always_latch if (!clk) en_l = x[0] | fl[0]; wire gck = clk & en_l;"); ck2 = "gck"
        elif c < .35: b.append("logic dv; always_ff @(posedge clk) if (rst) dv <= 0; else dv <= ~dv;"); ck2 = "dv"
        elif c < .45: ck2 = "~clk" if R() < .3 else "clk"; b.append("")
        env = inp + [(f"q.{f}", w) for f, w in F] + [("cnt", 8), ("acc", 16), ("u.b", tot), ("q", tot), ("q.v", nd * ew)]
        for j in range(nd): env.append((f"q.v[{j}]", ew))
        ar = env + [("arr[x[1:0]]", 8), ("arr[2]", 8), (f"mem[rp].{F[0][0]}", F[0][1]), ("mem[rp].v", nd * ew)]
        rs = C(["posedge {c}", "posedge {c} or posedge rst", "posedge {c}"]).format(c=ck2)
        # function and task
        fn = f"function automatic logic [15:0] fn{k}(input logic [15:0] a, b, input logic [2:0] m); logic [15:0] t; t = a; for (int z=0; z<6; z++) begin if (z=={ri(3,7)}) break; if (b[z]) continue; t = {C(['t + b', 't ^ (b << z)', '{t[14:0], t[15]^b[z]}', 't - (a >> z)'])}; if (t[3:0] == {ri(0,15)}) return t ^ 16'(m); end {C(['return t;', f'fn{k} = t + m;'])} endfunction"
        tk = f"task automatic tk{k}(input logic [7:0] a, inout logic [15:0] g, output logic c); {{c, g}} = g + a; if (a[7]) g[7:0] = ~g[7:0]; else g[11 -: 4] = a[3:0]; endtask"
        b += [fn, tk]
        # combinational
        s = ["d = q;", "n = x;"]
        for _ in range(ri(2, 5)):
            f, w = C(F); z = R()
            if z < .3: s.append(f"if ({bo(ar)}) d.{f} = {ex(ar)};")
            elif z < .45: s.append(f"d.v[{C([str(r.randrange(nd)), 'x[0]'])}] = {ex(ar)};")
            elif z < .55: s.append(f"for (int k=0;k<{nd};k++) d.v[k] {C(['+=','^=','|=','-='])} {ex(ar + [('i.v[k]', ew)], 1)};")
            elif z < .65: s.append(f"{{d.{f}, n}} = {ex(ar)};")
            elif z < .75: s.append(f"n = 8'(fn{k}({ex(ar,1)}, {ex(ar,1)}, {leaf(ar)}));")
            elif z < .85: s.append(f"case (st) S0: d.{f} = {ex(ar,1)}; S1, S2: n = {ex(ar,1)}; default: d.v = {ex(ar,1)}; endcase")
            elif z < .93: s.append(f"begin automatic logic cc; automatic logic [15:0] gg; gg = {ex(ar,1)}; tk{k}({leaf(ar)}, gg, cc); n = gg[8 +: 8] ^ {{8{{cc}}}}; end")
            else: s.append(f"for (int k=7;k>=0;k--) if (x[k]) begin n = 8'(k) + n; {C(['break;','continue;',''])} end")
        b.append("always_comb begin " + " ".join(s) + " end"); b.append(f"assign u.b = {ex(inp + [('cnt', 8), ('acc', 16)])};")
        rst = "q <= '0; st <= S0; cnt <= 0; acc <= '1;"
        t = [f"q <= d;", f"cnt <= {C(['cnt + 1', 'n', 'cnt - x', ex(ar,1)])};"]
        t.append(f"case (st) S0: if ({bo(ar)}) st <= S1; S1: st <= {bo(ar)} ? S2 : S0; S2: begin st <= st_t'({leaf(ar)}); acc <= {ex(ar)}; end default: st <= S0; endcase")
        if R() < .5: t.append(f"if ({bo(ar)}) {{acc[7:0], q.{F[1][0]}}} <= {ex(ar)};")
        if R() < .4: t.append(f"if ({bo(ar)}) q.v[{C(['x[0]', 'cnt[0]'])}] <= {ex(ar,1)};")
        b.append(f"always_ff @({rs}) if (rst) begin {rst} end else begin {' '.join(t)} end")
        wck = C(["clk", ck2, "clk"]); fz = C(F)[0]
        m = [f"if ({bo(env)}) mem[wp] <= {C(['d', 'i', ex(env,1)])};"]
        if R() < .5: m = [f"if ({bo(env)}) begin mem[wp].{fz} <= {ex(env,1)}; mem[wp].v[{C(['0', 'x[0]'])}] <= {ex(env,1)}; end"]
        b.append(f"always_ff @(posedge {wck}) begin {' '.join(m)} if (rst) wp <= 0; else wp <= {C([f'wp == {dep-1} ? 0 : wp + 1', 'wp + x[0]', 'x', 'n'])}; end")
        b.append(f"assign rp = {C(['cnt', 'x', 'wp - 1', 'n'])}; always_ff @({C(['posedge', 'posedge', 'negedge'])} clk) begin {C(['arr[x[1:0]] <= n;', 'arr[cnt[1:0]][x[2:0]] <= x[3];', 'for (int k=3;k>0;k--) arr[k] <= arr[k-1]; arr[0] <= n;', 'if (x[4]) arr[1] <= x; else arr[x[1:0]] <= arr[2];'])} fl <= {{fl[2:0], {bo(env)}}}; end")
        b.append(f"assign w = fn{k}({leaf(ar)}, acc, {leaf(ar)}); assign y = {ex(ar + [('w', 16), ('st', 2), ('fl', 4)])};")
        b.append(f"always_comb begin o = {C(['q', 'd', 'mem[rp]'])}; {C(['', f'o.v = {ex(ar, 1)};', f'if (x[7]) o.{F[2][0]} = {ex(ar, 1)};'])} end")
        return f"module m{k}_{name} import pk_{name}::*; ({dec[0]});\n " + "\n ".join(b) + "\nendmodule"
    n = ri(1, 3); mods = [mod(k) for k in range(n)]; ports = " ".join(f"wire [{tot-1}:0] s{k+1}; wire [7:0] y{k+1}; m{k}_{name} u{k}(.clk, .rst, .i(s{k}), .x(y{k}{C(['', ' ^ x', '']) if k else ''}), .o(s{k+1}), .y(y{k+1}));" for k in range(n))
    return f"{pk}\n" + "\n".join(mods) + f"\nmodule {name}(input logic clk, rst, input logic [{tot-1}:0] s0, input logic [7:0] x, output logic [{tot-1}:0] o, output logic [7:0] y);\n wire [7:0] y0 = x; {ports}\n assign o = s{n}; assign y = y{n};\nendmodule\n"
