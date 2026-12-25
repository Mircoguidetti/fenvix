//--- a1
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] a, r [2], w [2]; assign w[0] = a + 1; assign w[1] = ~a; always @(posedge clk) begin a = d; r <= w; end assign y = r[0] ^ r[1]; endmodule
//--- a2
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] a, r [2], w [2]; assign w[0] = a + 1; assign w[1] = ~a; always @(posedge clk) begin r <= w; a = d; end assign y = r[0] ^ r[1]; endmodule
//--- a3
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] n, r [2], w [2]; assign w[0] = n + 1; assign w[1] = ~n; always_comb begin n = d; r = w; n = b; end assign y = r[0] ^ r[1]; endmodule
//--- a4
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] a [2], r [2]; always @(posedge clk) begin a = '{d, b}; end always @(posedge clk) r <= a; assign y = r[0] ^ r[1]; endmodule
//--- a5
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] a [2], r [2]; always @(posedge clk) begin r <= a; end always @(posedge clk) a = '{d, b}; assign y = r[0] ^ r[1]; endmodule
//--- a6
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] a [2], r [2]; initial r = a; initial a = '{1, 2}; always @(posedge clk) if (d[0]) r <= a; assign y = r[0] ^ r[1]; endmodule
//--- a7
module t(input clk, input e, input [7:0] d, b, output logic [7:0] y); wire [7:0] w [2]; logic [7:0] r [2]; assign w[0] = d; assign w[1] = b; wire g = e & d[0]; always @(posedge g) r <= w; assign y = r[0] ^ r[1]; endmodule
//--- a8
module t(input clk, input [7:0] d, b, output logic [7:0] y); wire [7:0] w [2]; logic [7:0] r [2]; assign w[0] = 5; assign w[1] = 9; initial r = w; always @(posedge clk) if (d[0]) r[b[0]] <= d; assign y = r[0] ^ r[1]; endmodule
//--- a9
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], n [2]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin y <= m[0] + i; m <= n; end end always_ff @(posedge clk) n <= '{d, b}; endmodule
//--- a10
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], n [2]; initial m <= '{3, 4}; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin m[i % 2] <= d + i; end end assign y = m[0] ^ m[1]; endmodule
//--- a11
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], q [2]; always_comb begin m <= '{d, b}; q = m; end assign y = q[0] ^ q[1]; endmodule
//--- a12
module t(input clk, input c, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], q [2]; always_comb begin if (c) m = '{d, b}; end always_ff @(posedge clk) q <= m; assign y = q[0] ^ q[1]; endmodule
//--- a13
module t(input clk, input c, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], q [2]; always_comb begin q = m; if (c) q = '{d, b}; end always_ff @(posedge clk) m <= q; assign y = m[0] ^ q[1]; endmodule
//--- a14
module t(input clk, input c, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], q [2]; always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) begin if (m == q) y <= i; m[0] <= d + i; m[1] <= b; q <= '{b, d}; end end endmodule
//--- a15
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin m[1:1] <= m[0:0]; m[0] <= d + i; end y <= m[1]; end endmodule
