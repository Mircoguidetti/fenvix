module t_g1(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w, output logic [31:0] v);
  logic [7:0] m [4]; logic [3:0] p, q; logic [3:0][7:0] k; always_comb begin for (int n = 0; n < 4; n++) m[n] = a + n; {m[i], m[j]} = {m[j], m[i]}; v = {m[0], m[1], m[2], m[3]}; {p, q} = a; {p, q} = {q, p}; y = {p, q}; z = a; {z[3:0], z[7:4]} = z; k = {4{a}} ^ 32'h01020304; {k[i], k[i ^ 1]} = {k[i ^ 1], k[i]}; w = k[0] ^ {k[1][3:0], k[1][7:4]} ^ (k[2] + k[3] * 3); end
endmodule
module t_g2(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  logic [7:0] m [4]; logic [1:0] k; always_ff @(posedge clk) begin k = i; {k, m[k]} = {j, a}; y <= m[i]; z <= m[j]; w <= k; end
endmodule
module t_g3(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  logic [7:0] m [4]; logic [1:0] k; always_ff @(posedge clk) begin k <= k + 1; m[k] <= a; m[k + 2'd1] <= ~a; {y, z} <= {m[i], y}; w[k] <= a[0]; w[k ^ 1 +: 2] <= a[2:1]; end
endmodule
module t_g4(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  function automatic void sw(inout logic [7:0] p, inout logic [7:0] q); logic [7:0] t; t = p; p = q; q = t; endfunction always_comb begin y = a; z = {i, j, 4'd3}; sw(y, z); sw(z, y); sw(y, y); w = 5; sw(w[3:0], w[7:4]); end
endmodule
module t_g5(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  task tk(output logic [7:0] p, input logic [7:0] q, output logic [7:0] r); p = q + 1; r = q + y; endtask always_comb begin y = 3; tk(y, y ^ a, z); w = y; tk(.r(w), .q(w), .p(y)); end
endmodule
module t_g6(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  logic [7:0] m [4]; function automatic logic [7:0] rd(input [1:0] k); return m[k]; endfunction always_ff @(posedge clk) begin m[i] <= a; y <= rd(j); m[j] = 8'd7; z <= rd(i); end always_comb w = m[0];
endmodule
module t_g7(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  logic [7:0] s; always_ff @(posedge clk) begin s = a; y <= s; s = s + 1; z <= s; s <= 0; end always_ff @(posedge clk) w <= y;
endmodule
module t_g8(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  logic [7:0] x = 1; always_ff @(posedge clk) begin x <= x + a; if (i == 1) x <= 3; if (j[0]) x[3:0] <= a[3:0]; {y[0 +: 4], y[4 +: 4]} <= x; end assign z = x ^ y; assign w = {y[0], z[7:1]};
endmodule
module t_g9(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  always @* begin : b reg [7:0] t; integer n; t = a; for (n = 7; n >= 0; n = n - 1) t = {t[6:0], t[7] ^ t[n]}; y = t; z = n; w = t[n[2:0]]; end
endmodule
module t_ga(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  int n; always_comb begin y = 0; n = 0; do begin y = y + a[n]; n++; end while (n < 5 && a[n]); z = n; w = 0; for (int p = 0, q = 7; p < q; p++, q--) w[p] = a[q]; end
endmodule
module t_gb(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  logic [7:0] m [2][3]; always_ff @(posedge clk) begin m[i[0]][j] <= a; m[~i[0]][2] <= m[i[0]][0]; end assign y = m[0][0] ^ m[1][2]; assign z = m[i[1]][1]; assign w = {m[0][2][3:0], m[1][1][7 -: 4]};
endmodule
module t_gc(input clk, input signed [7:0] a, input [1:0] i, j, output logic [7:0] y, z, w);
  localparam signed [7:0] T [4] = '{-8'sd3, 5, -7, 8'h80}; localparam logic [3:0] U [0:1][0:1] = '{'{1, 2}, '{3, 4}}; assign y = T[i] >>> 1; assign z = (T[j] * a) >>> 3; assign w = U[i[0]][j[0]] + (T[i] < a);
endmodule
module t_gd(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  always_ff @(posedge clk or posedge rst) if (rst) begin y <= 8'hff; z <= a; end else begin y <= y - a; z <= y; end
endmodule
module t_ge(input clk, input rst, set, input [7:0] a, output logic [7:0] y);
  always @(posedge clk, negedge rst, posedge set) if (!rst) y <= 0; else if (set) y <= 8'hff; else y <= a;
endmodule
module t_gf(input clk, input en, input [7:0] a, output logic [7:0] y, z);
  logic l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) y <= a; always_ff @(negedge clk) z <= y;
endmodule
module t_gg(input clk, input [7:0] a, output logic [7:0] y, z); logic [2:0] c; always_ff @(posedge clk) c <= c + 1; always_ff @(posedge c[1]) y <= a; always_ff @(negedge c[2]) z <= y + c; endmodule
