// pieces of AI chips written in other ways
package cfg; localparam int N = 4; typedef enum logic [1:0] {IDLE, LOAD, RUN, DONE} st_e; typedef struct packed {logic valid; logic last; logic signed [7:0] data;} tok_t;
 function automatic logic signed [7:0] sat8(input logic signed [31:0] x); return x > 127 ? 8'sd127 : x < -128 ? -8'sd128 : x[7:0]; endfunction
 function automatic logic signed [31:0] rshr(input logic signed [31:0] x, input logic [4:0] s); logic signed [31:0] r; r = s == 0 ? 32'sd0 : 32'sd1 <<< (s - 1); return (x + r) >>> s; endfunction
 function automatic logic [4:0] clz(input logic [23:0] m); clz = 5'd24; for (int i = 0; i < 24; i++) if (m[i]) clz = 5'(23 - i); endfunction endpackage
module c1 import cfg::*; (input clk, rst_n, input tok_t [N-1:0] in, input signed [N-1:0][7:0] w, input [4:0] sh, input signed [7:0] zp, output logic signed [N-1:0][7:0] o, output logic v);
 logic signed [N-1:0][N-1:0][31:0] acc; logic [N-1:0] vq; genvar r, c;
 generate for (r = 0; r < N; r++) for (c = 0; c < N; c++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc[r][c] <= '0; else if (in[r].valid) acc[r][c] <= (in[r].last ? 32'sd0 : acc[r][c]) + in[r].data * $signed(w[c]); endgenerate
 always_comb for (int k = 0; k < N; k++) o[k] = sat8(rshr(acc[k][k] + acc[k][N-1-k], sh) + zp);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) vq <= 0; else foreach (vq[i]) vq[i] <= in[i].last & in[i].valid; assign v = &vq; endmodule
module c2 import cfg::*; (input clk, input [31:0] a, b, input sub, output logic [31:0] y); // fp add, truncating
 logic [31:0] x, z; logic [7:0] ex, d; logic [24:0] mx, mz; logic [25:0] s; logic [4:0] n; logic sg;
 always_comb begin x = a; z = b ^ {sub, 31'b0}; if (z[30:0] > x[30:0]) begin x = z; z = a; end ex = x[30:23]; d = ex - z[30:23]; mx = {1'b0, |ex, x[22:0]}; mz = d > 24 ? '0 : {1'b0, |z[30:23], z[22:0]} >> d;
  s = x[31] ^ z[31] ? mx - mz : mx + mz; sg = x[31]; n = clz(s[23:0]);
  if (s[24]) y = {sg, 8'(ex + 1), s[23:1]}; else if (n == 24 || ex <= n) y = {sg, 31'b0}; else y = {sg, 8'(ex - n), 23'(s[22:0] << n)}; end endmodule
module c3 (input clk, rst, input push, pop, input [15:0] d, output logic [15:0] q, output logic full, empty, output logic [3:0] cnt); // fifo with skid
 logic [15:0] m [8]; logic [2:0] w, r; assign full = cnt == 8; assign empty = cnt == 0; wire p = push & ~full, o = pop & ~empty;
 always_ff @(posedge clk) begin if (p) m[w] <= d; q <= m[r]; if (rst) {w, r, cnt} <= '0; else begin w <= w + p; r <= r + 3'(o); cnt <= cnt + 4'(p) - 4'(o); end end endmodule
module c4 #(parameter W = 8, D = 16) (input ck1, ck2, rst, input we, input [W-1:0] d, input re, output logic [W-1:0] q, output logic e, f); // async fifo
 localparam A = $clog2(D); logic [W-1:0] m [D]; logic [A:0] wb, wg, rb, rg, w1, w2, r1, r2; wire [A:0] wn = wb + (we & ~f), rn = rb + (re & ~e);
 always_ff @(posedge ck1 or posedge rst) if (rst) {wb, wg, r1, r2} <= '0; else begin wb <= wn; wg <= wn ^ (wn >> 1); {r2, r1} <= {r1, rg}; end
 always_ff @(posedge ck2 or posedge rst) if (rst) {rb, rg, w1, w2} <= '0; else begin rb <= rn; rg <= rn ^ (rn >> 1); {w2, w1} <= {w1, wg}; end
 always_ff @(posedge ck1) if (we && !f) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; assign e = rg == w2; assign f = wg == {~r2[A:A-1], r2[A-2:0]}; endmodule
interface bus_if #(parameter W = 16) (input clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r, clk); modport s(input v, d, clk, output r); endinterface
module stage(bus_if.s i, bus_if.m o, input rst); logic [15:0] b; logic f; assign i.r = ~f | o.r; assign o.v = f; assign o.d = b; always_ff @(posedge i.clk) if (rst) f <= 0; else if (i.r) begin f <= i.v; if (i.v) b <= i.d + 16'h11; end endmodule
module c5 (input clk, rst, input v, input [15:0] d, input rdy, output logic r, ov, output logic [15:0] od); bus_if b[4](clk); assign b[0].v = v; assign b[0].d = d; assign r = b[0].r;
 for (genvar i = 0; i < 3; i++) begin : g stage s(b[i], b[i+1], rst); end assign b[3].r = rdy; assign ov = b[3].v; assign od = b[3].d; endmodule
module c6 (input clk, te, input [7:0] en, input [7:0][15:0] d, input [2:0] s, output logic [15:0] y); logic [7:0][15:0] q; // gated lanes
 for (genvar i = 0; i < 8; i++) begin : l logic g; always_latch if (!clk) g <= en[i] | te; wire ck = clk & g; always_ff @(posedge ck) q[i] <= d[i] ^ (i == 0 ? '0 : q[i == 0 ? 0 : i-1]); end assign y = q[s]; endmodule
module c7 (input clk, rst, input [7:0] req, output logic [7:0] gnt, output logic [2:0] id); logic [7:0] mask; logic [7:0] mr; // round robin
 assign mr = req & mask; always_comb begin gnt = '0; id = 0; if (|mr) begin gnt = mr & -mr; end else gnt = req & (~req + 1); for (int i = 0; i < 8; i++) if (gnt[i]) id |= 3'(i); end
 always_ff @(posedge clk or posedge rst) if (rst) mask <= '1; else if (|req) mask <= ~((gnt << 1) - 8'd1) ; endmodule
module c8 (input clk, input [1:0] bs, input we, input [9:0] wa, ra, input [63:0] d, input [7:0] be, output logic [63:0] q); // two banks, byte enables, wide
 logic [7:0][7:0] m [2][512]; logic [63:0] q0 [2]; logic b; for (genvar k = 0; k < 2; k++) always_ff @(posedge clk) begin if (we && wa[9] == k) for (int i = 0; i < 8; i++) if (be[i]) m[k][wa[8:0]][i] <= d[8*i +: 8]; q0[k] <= m[k][ra[8:0]]; end
 always_ff @(posedge clk) b <= ra[9]; assign q = q0[b] ^ {64{bs[0]}}; endmodule
module c9 (input clk, rst, input [3:0][7:0] a, input [3:0] v, output logic [3:0][7:0] y, output logic [3:0] yv); // compaction with a pointer
 always_ff @(posedge clk) begin int p; p = 0; yv <= '0; for (int i = 0; i < 4; i++) if (v[i]) begin y[p] <= a[i]; yv[p] <= 1; p++; end if (rst) yv <= '0; end endmodule
