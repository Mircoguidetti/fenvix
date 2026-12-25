package pk_c500000013; typedef enum logic [1:0] {A, B, C, D} st_t; typedef struct packed { logic v; logic [2:0][39:0] d; logic [3:0] t; st_t s; } pkt_t;
 function automatic logic [39:0] rot(input logic [39:0] x, input int n); return 40 == 1 ? x : (x << n) | (x >> (40 - n)); endfunction endpackage
module leaf_c500000013 #(parameter int P = 1, parameter W = 8) (input logic clk, rst, en, input logic signed [W-1:0] a, b, output logic signed [W-1:0] q, q_1, output logic f);
 logic signed [W-1:0] q_2, n; logic [W:0] c; assign c[0] = P[0]; for (genvar g = 0; g < W; g++) begin : G assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g])); end
 always_comb begin n = a ^ b ^ c[W-1:0]; if (c[W] != c[W-1]) begin automatic logic signed [W-1:0] m; m = {1'b1, {(W-1){1'b0}}}; n = n[W-1] ? ~m : m; end end
 always_ff @(posedge clk) if (rst) begin q <= '0; q_1 <= P; q_2 <= '0; end else if (en) begin q <= n; q_1 <= q; q_2 <= q_1 ^ b; end
 assign f = ^q_2 ^ (q_1 == q); endmodule
module c500000013 import pk_c500000013::*; (input logic clk, rst, input logic [39:0] d, e, input logic [1:0] i, j, input logic [3:0] op, input logic signed [5:0] sh, output logic [39:0] o0, o1, o2, o3, output logic [3:0] fl, output pkt_t po);
 logic [39:0] m [0:2]; logic [39:0] x_1, x, x_2, w, u; pkt_t s, t; logic [2:0][39:0] v; logic [119:0] flat; logic [3:0] cnt; logic [1:0] ff; st_t st; logic lq, g;
 for (genvar g0 = 0; g0 < 3; g0++) begin : gv if (g0 % 2) assign v[g0] = m[g0] ^ 62; else assign v[g0] = m[2-g0] + s.d[g0]; end
 always_comb begin flat = '0; for (int k = 0; k < 3; k++) begin if (op[k%4]) flat[k*40 +: 40] = m[k]; else flat[k*40 +: 40] = {s.d[k]}; if (k == 0) break; flat[k*40] = ^s.d[k]; end end
 always_comb begin logic [39:0] tmp; w = ((d - e) >> 11); if (op[1]) begin tmp = ((d ~^ flat[i*40+:40]) | v[j]); w = tmp | w; end priority case (st) A: u = w; B: u = e; C, D: begin u = w; u[32] = lq; end default: u = '0; endcase end
 always_latch if (op[3]) lq = s.v;
 task automatic push(input logic [39:0] a, inout logic [3:0] c, output logic full); full = c == 3; if (!full) c = c + 1; endtask
 function automatic logic [39:0] pick(input pkt_t a, input logic [1:0] n); for (int k = 0; k < 3; k++) if (k == n) return a.d[k]; return {40{a.v}}; endfunction
 always_ff @(posedge clk) if (rst) begin x <= '0; x_1 <= '1; x_2 <= 3; st <= A; cnt <= 0; ff <= 0; end else begin logic full; logic [3:0] c; c = cnt; push(d, c, full); cnt <= op[2] ? c : cnt - 1; ff <= {ff[0], full}; x <= (op inside {2, [4:6]} ? 40'({1{e}} + x_1) : (d & x_1)); x_1 <= x; if (op[0]) x_2 <= m[i]; else x_2[15 +: 20] <= x_1; case (op[2:0]) 3'b000: st <= B; 3'b010: st <= st_t'(st + 1); 3'd6: st <= st == D ? A : D; default: ; endcase end
 always_ff @(posedge clk) begin foreach (m[k]) if (k == i || op == 4) m[k] <= (op inside {0, [5:6]} ? ((o0) > (e) ? o0 : e) : 40'($signed(w) >>> op)); end
 always_ff @(posedge clk) begin s.v <= op[3]; s.t <= op; s.s <= st; for (int k = 0; k < 3; k++) s.d[k] <= k == j ? d : s.d[k] + e; if (op == 4) s <= po; end
 always_comb begin t = s; t.d[j] = 40'({1{m[i]}} + s.d[i]); if (cnt > 3) t.t = t.t + cnt; if (op[1:0] == st) t = '{v: 1'b1, d: v, t: cnt, s: st}; end assign po = t;
 wire [39:0] q0, q1, q2, q3; wire f0, f1;
 leaf_c500000013 #(.P(2), .W(40)) l0(.clk, .rst, .en(1'b1), .a(x), .b((op inside {4, [4:11]} ? m[i] : x_1)), .q(q0), .q_1(q1), .f(f0)); leaf_c500000013 #(1, 40) l1(.clk(clk), .rst(rst), .en(op[1]), .a(e), .b(q0), .q(q2), .q_1(q3), .f(f1));
 assign o0 = pick(s, i) ^ q0; always_ff @(posedge clk) o1 <= 40'((40'($signed(s.d[2]) >>> op)) >= (o0)) + pick(s, j); assign o2 = q1 ^ q2 ^ rot(m[i], op & 3); assign o3 = (40'({2{m[2]}} + s.d[i]) << 5) | q3; assign fl = {f0, f1, ff[1], g}; assign g = ^{x_1, x_2} & lq;
endmodule
