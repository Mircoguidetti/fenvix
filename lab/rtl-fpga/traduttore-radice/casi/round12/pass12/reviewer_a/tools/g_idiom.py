"""random modules made of idioms of written-by-hand RTL: structs, functions with locals, tasks, loops, queues of registers, names with numbers, latches, several clocks, parameters"""
import random
def gen(seed, name):
    r = random.Random(seed); C = r.choice; R = r.randint
    W = C([4, 7, 8, 12, 16, 31, 32, 33, 40, 64, 65, 72, 96]); N = C([2, 4, 4, 8]); K = max(1, (N - 1).bit_length())
    two = r.random() < .35; rst = C(["", "sync", "async"]); L = []
    p = L.append
    p(f"package pk_{name}; typedef enum logic [1:0] {{A, B, C, D}} st_t; typedef struct packed {{ logic v; logic [{N-1}:0][{W-1}:0] d; logic [3:0] t; st_t s; }} pkt_t;")
    p(f" function automatic logic [{W-1}:0] rot(input logic [{W-1}:0] x, input int n); return {W} == 1 ? x : (x << n) | (x >> ({W} - n)); endfunction endpackage")
    # leaf module
    p(f"module leaf_{name} #(parameter int P = 1, parameter W = 8) (input logic clk, rst, en, input logic signed [W-1:0] a, b, output logic signed [W-1:0] q, q_1, output logic f);")
    p(f" logic signed [W-1:0] q_2, n; logic [W:0] c; assign c[0] = P[0]; for (genvar g = 0; g < W; g++) begin : G assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g])); end")
    p(C([" always_comb begin n = a ^ b ^ c[W-1:0]; if (c[W] != c[W-1]) begin automatic logic signed [W-1:0] m; m = {1'b1, {(W-1){1'b0}}}; n = n[W-1] ? ~m : m; end end",
         " always_comb begin n = a; for (int i = 0; i < W; i++) if (c[i+1]) n[i] = b[W-1-i]; if (en) n = n - P; end",
         " always_comb begin n = b; if (a > b) begin n = a; if (en) n = a >>> P; end else if (c[W]) n = n + 1; end"]))
    ed = "always_ff @(posedge clk or posedge rst) if (rst)" if rst == "async" else "always_ff @(posedge clk) if (rst)"
    p(f" {ed} begin q <= '0; q_1 <= P; q_2 <= '0; end else if (en) begin q <= n; q_1 <= q; q_2 <= q_1 {C('+-^')} b; end")
    p(f" assign f = ^q_2 ^ (q_1 {C(['<', '>=', '==', '!='])} q); endmodule")
    # top
    X = [f"d[{W-1}:0]"]
    p(f"module {name} import pk_{name}::*; (input logic clk, {'clk2, ' if two else ''}rst, input logic [{W-1}:0] d, e, input logic [{K-1}:0] i, j, input logic [3:0] op, input logic signed [5:0] sh, output logic [{W-1}:0] o0, o1, o2, o3, output logic [3:0] fl, output pkt_t po);")
    p(f" logic [{W-1}:0] m [0:{N-1}]; logic [{W-1}:0] x_1, x, x_2, w, u; pkt_t s, t; logic [{N-1}:0][{W-1}:0] v; logic [{N*W-1}:0] flat; logic [3:0] cnt; logic [1:0] ff; st_t st; logic lq, g;")
    small = [f"d", "e", f"m[i]", f"m[{R(0,N-1)}]", "x", "x_1", "x_2", "w", f"v[j]", f"flat[i*{W}+:{W}]", "s.d[i]", f"s.d[{R(0,N-1)}]", "o0"]
    def ex(k=2, avoid=()):
        if k == 0 or r.random() < .15:
            return C([y for y in small if y not in avoid])
        a, b = ex(k-1, avoid), ex(k-1, avoid); q = R(0, 17)
        if q < 6: return f"({a} {C(['+','-','&','|','^','~^'])} {b})"
        if q == 6: return f"({a} {C(['<<','>>'])} {C(['op','sh','cnt', str(R(0,W-1))])})"
        if q == 7: return f"{W}'($signed({a}) >>> {C(['op','cnt','i'])})"
        if q == 8: return f"({C(['op[0]','lq','s.v','|cnt', f'({a}) > ({b})', f'$signed({a}) <= $signed({b})'])} ? {a} : {b})"
        if q == 9: return f"{W}'({{{b}, {a}}} >> {C(['op','i', str(R(0,W))])})"
        if q == 10: return f"rot({a}, {C(['int\'(i)', str(R(1,W-1)), 'op & 3'])})"
        if q == 11: return f"(~{a})"
        if q == 12: return f"{W}'($countones({a}) + {C(['cnt','op'])})"
        if q == 13: return f"{W}'(({a}) {C(['==','!=','<','>='])} ({b}))"
        if q == 14: return f"{W}'($signed({W//2+1}'({a})) * $signed({W//2+1}'({b})))"
        if q == 15: return f"{{<<{{{a}}}}}" if False else f"(-{a})"
        if q == 16: return f"{W}'({{{R(1,3)}{{{a}}}}} {C('+^-')} {b})"
        return f"(op inside {{{R(0,7)}, [{R(2,5)}:{R(6,12)}]}} ? {a} : {b})"
    comb = lambda *a: ex(2, ("w", "o0", *a))
    # combinational: no reads of what is made later
    p(f" for (genvar g0 = 0; g0 < {N}; g0++) begin : gv if (g0 % 2) assign v[g0] = m[g0] ^ {R(0,255)}; else assign v[g0] = m[{N-1}-g0] + s.d[g0]; end")
    p(f" always_comb begin flat = '0; for (int k = 0; k < {N}; k++) begin if (op[k%4]) flat[k*{W} +: {W}] = m[k]; else flat[k*{W} +: {W}] = {{s.d[k]}}; if (k == {R(0,N)}) {C(['break', 'continue'])}; flat[k*{W}] = ^s.d[k]; end end")
    p(f" always_comb begin logic [{W-1}:0] tmp; w = {comb()}; if ({C(['op[1]','s.v','d > e'])}) begin tmp = {comb()}; w = tmp {C('+-^|')} w; end {C(['unique ','priority ',''])}case (st) A: u = w; B: u = {comb()}; C, D: begin u = w; u[{R(0,W-1)}] = lq; end default: u = '0; endcase end")
    if r.random() < .5: p(f" always_latch if ({C(['!clk','op[3]'])}) lq = {C(['cnt[0]','op[0]','s.v'])};")
    else: p(" always_ff @(negedge clk) lq <= cnt[1] ^ op[0];")
    p(f" task automatic push(input logic [{W-1}:0] a, inout logic [3:0] c, output logic full); full = c == {N}; if (!full) c = c + 1; endtask")
    p(f" function automatic logic [{W-1}:0] pick(input pkt_t a, input logic [{K-1}:0] n); for (int k = 0; k < {N}; k++) if (k == n) return a.d[k]; return {{{W}{{a.v}}}}; endfunction")
    hd = "always_ff @(posedge clk or posedge rst) if (rst)" if rst == "async" else "always_ff @(posedge clk) if (rst)" if rst else "always_ff @(posedge clk) if (1'b0)"
    p(f" {hd} begin x <= '0; x_1 <= '1; x_2 <= {R(0,9)}; st <= A; cnt <= 0; ff <= 0; end else begin logic full; logic [3:0] c; c = cnt; push(d, c, full); cnt <= op[2] ? c : cnt - 1; ff <= {{ff[0], full}}; x <= {ex()}; x_1 <= x; if (op[0]) x_2 <= {ex()}; else x_2[{R(0,W//2)} +: {W//2}] <= x_1; {C(['case','casez'])} (op[2:0]) 3'b000: st <= B; 3'b01{C('01')}: st <= st_t'(st + 1); 3'd6: st <= st == D ? A : D; default: ; endcase end")
    p(f" always_ff @({C(['posedge','posedge','negedge'])} {'clk2' if two else 'clk'}) begin {C([f'm[i] <= {ex()};', f'if (op[1]) m[i] <= {ex()}; if (op[2]) m[j] <= d;', f'for (int k = {N-1}; k > 0; k--) m[k] <= m[k-1]; m[0] <= {ex()};', f'foreach (m[k]) if (k == i || op == 4) m[k] <= {ex()};', f'm[i][{R(0,W-1)}] <= ^d; if (op[3]) m[{R(0,N-1)}] <= e;'])} end")
    p(f" always_ff @(posedge clk) begin s.v <= op[3]; s.t <= op; s.s <= st; {C([f's.d[i] <= {ex()};', f's.d <= {{s.d, d}};', f'for (int k = 0; k < {N}; k++) s.d[k] <= k == j ? d : s.d[k] {C(chr(94)+chr(43))} e;'])} if (op == {R(0,15)}) s <= po; end")
    p(f" always_comb begin t = s; t.d[j] = {ex(1)}; if (cnt > 3) t.t = t.t + cnt; if (op[1:0] == st) t = '{{v: 1'b1, d: v, t: cnt, s: st}}; end assign po = t;")
    en = C(["op[0]", "1'b1", "lq"]); p(f" wire [{W-1}:0] q0, q1, q2, q3; wire f0, f1;")
    p(f" leaf_{name} #(.P({R(0,3)}), .W({W})) l0(.clk, .rst, .en({en}), .a(x), .b({ex(1)}), .q(q0), .q_1(q1), .f(f0)); leaf_{name} #({R(1,3)}, {W}) l1(.clk({'clk2' if two else 'clk'}), .rst(rst), .en(op[1]), .a(e), .b(q0), .q(q2), .q_1(q3), .f(f1));")
    p(f" assign o0 = {C(['u','w ^ x','pick(s, i)'])} ^ q0; always_ff @(posedge clk) o1 <= {ex()} + pick(s, j); assign o2 = q1 ^ q2 ^ {ex(1, ('o0',))}; assign o3 = {ex(2)} | q3; assign fl = {{f0, f1, ff[1], g}}; assign g = ^{{x_1, x_2}} & lq;")
    p("endmodule"); return "\n".join(L) + "\n", name, "clk=2" + (C([",clk2=6@1", ",clk2=2", ",clk2=4", ",clk2=10@3"]) if two else "")
