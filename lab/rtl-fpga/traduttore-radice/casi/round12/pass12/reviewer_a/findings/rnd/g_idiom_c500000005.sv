package pk_c500000005; typedef enum logic [1:0] {A, B, C, D} st_t; typedef struct packed { logic v; logic [4:0][30:0] d; logic [3:0] t; st_t s; } pkt_t;
 function automatic logic [30:0] rot(input logic [30:0] x, input int n); return 31 == 1 ? x : (x << n) | (x >> (31 - n)); endfunction endpackage
module leaf_c500000005 #(parameter int P = 1, parameter W = 8) (input logic clk, rst, en, input logic signed [W-1:0] a, b, output logic signed [W-1:0] q, q_1, output logic f);
 logic signed [W-1:0] q_2, n; logic [W:0] c; assign c[0] = P[0]; for (genvar g = 0; g < W; g++) begin : G assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g])); end
 always_comb begin n = a ^ b ^ c[W-1:0]; if (c[W] != c[W-1]) begin automatic logic signed [W-1:0] m; m = {1'b1, {(W-1){1'b0}}}; n = n[W-1] ? ~m : m; end end
 always_ff @(posedge clk) if (rst) begin q <= '0; q_1 <= P; q_2 <= '0; end else if (en) begin q <= n; q_1 <= q; q_2 <= q_1 - b; end
 assign f = ^q_2 ^ (q_1 < q); endmodule
module c500000005 import pk_c500000005::*; (input logic clk, clk2, rst, input logic [30:0] d, e, input logic [2:0] i, j, input logic [3:0] op, input logic signed [5:0] sh, output logic [30:0] o0, o1, o2, o3, output logic [3:0] fl, output pkt_t po);
 logic [30:0] m [0:4]; logic [30:0] x_1, x, x_2, w, u; pkt_t s, t; logic [4:0][30:0] v; logic [154:0] flat; logic [3:0] cnt; logic [1:0] ff; st_t st; logic lq, g;
 for (genvar g0 = 0; g0 < 5; g0++) begin : gv if (g0 % 2) assign v[g0] = m[g0] ^ 88; else assign v[g0] = m[4-g0] + s.d[g0]; end
 always_comb begin flat = '0; for (int k = 0; k < 5; k++) begin if (op[k%4]) flat[k*31 +: 31] = m[k]; else flat[k*31 +: 31] = {s.d[k]}; if (k == 1) continue; flat[k*31] = ^s.d[k]; end end
 always_comb begin logic [30:0] tmp; w = 31'($countones(31'((flat[i*31+:31]) == (x))) + cnt); if (s.v) begin tmp = (op inside {6, [2:10]} ? 31'($signed(16'(v[j])) * $signed(16'(s.d[0]))) : (x - m[i])); w = tmp - w; end priority case (st) A: u = w; B: u = 31'($signed(16'((x_1 ~^ flat[i*31+:31]))) * $signed(16'(e))); C, D: begin u = w; u[1] = lq; end default: u = '0; endcase end
 always_latch if (!clk) lq = s.v;
 task automatic push(input logic [30:0] a, inout logic [3:0] c, output logic full); full = c == 5; if (!full) c = c + 1; endtask
 function automatic logic [30:0] pick(input pkt_t a, input logic [2:0] n); for (int k = 0; k < 5; k++) if (k == n) return a.d[k]; return {31{a.v}}; endfunction
 always_ff @(posedge clk) if (rst) begin x <= '0; x_1 <= '1; x_2 <= 3; st <= A; cnt <= 0; ff <= 0; end else begin logic full; logic [3:0] c; c = cnt; push(d, c, full); cnt <= op[2] ? c : cnt - 1; ff <= {ff[0], full}; x <= rot(31'($countones(w) + cnt), op & 3); x_1 <= x; if (op[0]) x_2 <= (x ^ (x_1 << 15)); else x_2[4 +: 15] <= x_1; casez (op[2:0]) 3'b000: st <= B; 3'b010: st <= st_t'(st + 1); 3'd6: st <= st == D ? A : D; default: ; endcase end
 always_ff @(posedge clk2) begin if (op[1]) m[i] <= (lq ? (x ~^ x_1) : 31'($signed(x) >>> op)); if (op[2]) m[j] <= d; end
 always_ff @(posedge clk) begin s.v <= op[3]; s.t <= op; s.s <= st; s.d <= {s.d, d}; if (op == 12) s <= po; end
 always_comb begin t = s; t.d[j] = (op inside {3, [2:9]} ? s.d[i] : m[1]); if (cnt > 3) t.t = t.t + cnt; if (op[1:0] == st) t = '{v: 1'b1, d: v, t: cnt, s: st}; end assign po = t;
 wire [30:0] q0, q1, q2, q3; wire f0, f1;
 leaf_c500000005 #(.P(2), .W(31)) l0(.clk, .rst, .en(lq), .a(x), .b(o0), .q(q0), .q_1(q1), .f(f0)); leaf_c500000005 #(3, 31) l1(.clk(clk2), .rst(rst), .en(op[1]), .a(e), .b(q0), .q(q2), .q_1(q3), .f(f1));
 assign o0 = u ^ q0; always_ff @(posedge clk) o1 <= s.d[0] + pick(s, j); assign o2 = q1 ^ q2 ^ (~s.d[0]); assign o3 = ((op inside {0, [3:8]} ? d : m[i]) - 31'((x) == (m[1]))) | q3; assign fl = {f0, f1, ff[1], g}; assign g = ^{x_1, x_2} & lq;
endmodule
