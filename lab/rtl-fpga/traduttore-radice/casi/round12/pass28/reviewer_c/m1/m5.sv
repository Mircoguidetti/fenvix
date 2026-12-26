module _b1 #(parameter type T = logic [7:0], parameter T RST = '0)(input clk, rst, input T d, output T q); always_ff @(posedge clk or posedge rst) if (rst) q <= RST; else q <= d; endmodule


module _cnt #(parameter W = 4, parameter logic [W-1:0] MAX = W'(2 ** W - 2))(input clk, rst_n, output logic [W-1:0] c, output t); always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else if (c == MAX) c <= 0; else c <= c + 1'b1; assign t = c == MAX; endmodule

module _arb #(parameter N = 4)(input clk, rst, input [N-1:0] r, output logic [N-1:0] g); logic [$clog2(N)-1:0] p; always_comb begin g = 0; for (int k = 0; k < N; k++) if (r[(p + k) % N]) begin g[(p + k) % N] = 1; break; end end always_ff @(posedge clk) if (rst) p <= 0; else for (int k = 0; k < N; k++) if (g[k]) p <= k == N - 1 ? 0 : k + 1; endmodule

module _fifo #(parameter D = 4, W = 8, localparam A = $clog2(D))(input clk, rst, w, r, input [W-1:0] d, output logic [W-1:0] q, output e, f); logic [W-1:0] m [D]; logic [A:0] wp, rp; assign e = wp == rp; assign f = wp[A-1:0] == rp[A-1:0] && wp[A] != rp[A]; always_ff @(posedge clk) if (rst) begin wp <= '0; rp <= '0; end else begin if (w && !f) begin m[wp[A-1:0]] <= d; wp <= wp + 1; end if (r && !e) begin q <= m[rp[A-1:0]]; rp <= rp + 1'b1; end end endmodule
module m5(input clk, rst, w, r, input [15:0] d, output [7:0] q, output [15:0] q2, output e, f, e2, f2); _fifo u(clk, rst, w, r, d[7:0], q, e, f); _fifo #(8, 16) v(clk, rst, w, r, d, q2, e2, f2); endmodule
module _crc #(parameter W = 8, POLY = 8'h07)(input clk, input [7:0] d, output logic [W-1:0] c); function automatic logic [W-1:0] nx(input logic [W-1:0] c, input logic [7:0] d); for (int k = 7; k >= 0; k--) c = {c[W-2:0], 1'b0} ^ ((c[W-1] ^ d[k]) ? W'(POLY) : '0); return c; endfunction always_ff @(posedge clk) c <= nx(c, d); endmodule

module _sh #(parameter N = 3, W = 8)(input clk, input [W-1:0] d, output [W-1:0] q); logic [N-1:0][W-1:0] p; always_ff @(posedge clk) p <= {p[N-2:0], d}; assign q = p[N-1]; endmodule

module _enc #(parameter N = 8)(input [N-1:0] a, output logic [$clog2(N)-1:0] y, output v); always_comb begin y = '0; for (int k = N-1; k >= 0; k--) if (a[k]) y = k[$clog2(N)-1:0]; end assign v = |a; endmodule

module _reg #(parameter N = 4)(input clk, we, input [7:0] ad, input [31:0] d, output logic [31:0] q); logic [31:0] r [N]; always_ff @(posedge clk) if (we && ad[7:2] < N) r[ad[7:2]] <= d; always_comb q = ad[7:2] < N ? r[ad[7:2]] : 32'hdead; endmodule

module _gray #(parameter W = 4)(input [W-1:0] b, output [W-1:0] g, c); assign g = b ^ (b >> 1); for (genvar k = 0; k < W; k++) assign c[k] = ^g[W-1:k]; endmodule

module _mux #(parameter N = 4, W = 8)(input [N*W-1:0] a, input [$clog2(N)-1:0] s, output [W-1:0] y); wire [W-1:0] m [N]; for (genvar k = 0; k < N; k++) assign m[k] = a[k*W +: W]; assign y = m[s]; endmodule

