module r1(input logic clk, rst, input logic [5:0] wa, ra, input logic we, input logic [31:0] d, output logic [31:0] q); // write first bypass ram with parity
  (* ram_style = "block" *) logic [32:0] m [0:63]; logic [32:0] rd, by; logic hit; always_ff @(posedge clk) begin if (we) m[wa] <= {^d, d}; rd <= m[ra]; hit <= we && wa == ra; by <= {^d, d}; end wire [32:0] x = hit ? by : rd; assign q = (^x) ? 32'hdead_beef : x[31:0]; endmodule
module r2(input logic clk, rst, input logic signed [7:0] x, output logic signed [18:0] y); // fir transposed with symmetric coefs
  localparam logic signed [7:0] C [0:7] = '{8'sd3, -8'sd9, 8'sd27, 8'sd100, 8'sd100, 8'sd27, -8'sd9, 8'sd3}; logic signed [18:0] z [0:7];
  always_ff @(posedge clk) begin z[7] <= rst ? '0 : x * C[7]; for (int i = 0; i < 7; i++) z[i] <= rst ? '0 : z[i+1] + x * C[i]; end assign y = z[0]; endmodule
module r3(input logic clk, input logic [7:0] n, output logic [15:0] r, output logic signed [15:0] s, t); // reciprocal by a table, rounding and shifts
  function automatic logic [15:0] rec(input int k); return k == 0 ? 16'hffff : 16'((65536 + k / 2) / k); endfunction logic [15:0] tb [256]; initial foreach (tb[i]) tb[i] = rec(i);
  always_ff @(posedge clk) begin r <= tb[n]; s <= $signed({1'b0, n}) - 16'sd100 >>> 1; t <= -$signed({8'b0, n}) / 16'sd7 + $signed(n) % 8'sd5; end endmodule
module r4(input logic clk, rst_n, input logic [3:0] a, output logic [3:0] g, output logic [15:0] c); // clock divided and gated, async reset synchronised
  logic [1:0] rs; logic r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) rs <= 0; else rs <= {rs[0], 1'b1}; assign r = rs[1]; logic en; always_latch if (!clk) en <= a[0]; wire ck = clk & en;
  always_ff @(posedge ck or negedge r) if (!r) c <= 0; else c <= c + 1; always_ff @(negedge clk or negedge r) if (!r) g <= '0; else g <= g ^ {c[0], a[3:1]}; endmodule
module r5 #(parameter int unsigned W = 24, parameter int L = $clog2(W))(input logic [W-1:0] x, input logic sg, output logic [L-1:0] lz, output logic z, output logic [W-1:0] nm, output logic [7:0] fexp, output logic [22:0] fr); // int to float
  logic [2*W-2:0] t; logic [W-1:0] v; logic [W-1:0][L-1:0] ix; always_comb begin v = sg && x[W-1] ? -x : x; z = v == 0; lz = '0; for (int unsigned i = 0; i < W; i++) ix[i] = L'(W - 1 - i); for (int unsigned i = 0; i < W; i++) if (v[i]) lz = ix[i]; t = {v, {(W-1){1'b0}}} >> (W - 1 - lz); nm = v << lz; fexp = z ? 0 : 8'd127 + 8'(W) - 8'd1 - 8'(lz); fr = 23'(nm[W-2:0]); end endmodule
module r6(input logic clk, input logic [1:0] s, input logic [127:0] d, input logic [15:0] k, output logic [127:0] q, output logic [31:0] w); // byte mask, transposition, indexed parts with structs
  typedef struct packed {logic [3:0][3:0][7:0] m;} mat; mat a, b; assign a = d; always_comb begin for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) b.m[i][j] = k[4*i + j] ? a.m[j][i] : 8'h80; w = b.m[s]; w[8*s +: 8] = a.m[s][3 - s]; end
  always_ff @(posedge clk) q <= {b.m[2 +: 2], b.m[1:0]}; endmodule
module r7(input logic clk, rst, vi, li, ro, input logic [7:0] di, output logic ri, vo, lo, output logic [31:0] doo, output logic [3:0] ko); // width converter
  logic [3:0][7:0] b; logic [1:0] c; logic f, l; assign ri = !f || ro; assign vo = f; assign lo = l; assign doo = b; always_comb for (int i = 0; i < 4; i++) ko[i] = !l || c > i || c == 0;
  always_ff @(posedge clk) if (rst) begin c <= 0; f <= 0; l <= 0; b <= '0; end else begin if (vi && ri) begin if (f) b <= '0; b[f ? 0 : c] <= di; c <= (f ? 2'd0 : c) + 1; f <= li || (!f && c == 3); l <= li; end else if (ro && f) begin f <= 0; c <= 0; b <= '0; l <= 0; end end endmodule
