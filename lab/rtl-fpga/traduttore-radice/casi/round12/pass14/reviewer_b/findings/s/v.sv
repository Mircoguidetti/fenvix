module t_v1(input clk, input rst, input [7:0] d, output reg [7:0] q); //CLK clk=2
always @(posedge clk or rst) if (rst) q <= 0; else q <= d; endmodule
module t_v2(input clk, input [7:0] d, output reg [7:0] q, r); //CLK clk=2
always @(clk) q <= d; always @(clk or d) if (clk) r = d; endmodule
module t_v3(input clk, input [7:0] d, input s, output reg [7:0] q); //CLK clk=2
always @(posedge clk or posedge s) q <= q + 1; endmodule
module t_v4(input clk, input [7:0] d, output reg [7:0] q, r, output [7:0] w); //CLK clk=2
reg [7:0] t; always @(posedge clk) begin t = d; q <= t; t = t + 1; r <= t; end assign w = t; always @(t) $display("%h", t); endmodule
module t_v5(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
reg c2 = 0; always @(posedge clk) c2 = ~c2; always @(posedge c2 or negedge c2) q <= d; endmodule
module t_v6(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
wire p = clk & ~dl; wire dl; not (dl, nn); wire nn; not (nn, clk); always @(posedge p) q <= d; endmodule
module t_v7(input clk, input [7:0] d, output [7:0] q); //CLK clk=2
reg [7:0] m [0:3]; reg [1:0] a; always @(posedge clk) begin a <= a + 1; m[a] <= d; end reg [7:0] y; always @(a) y = m[a]; assign q = y; endmodule
module t_v8(input clk, input [7:0] d, input e, output reg [7:0] q, output reg [7:0] w); //CLK clk=2
reg [7:0] k; always @(posedge clk) k <= k + d; always @(e) q = k; always @(posedge clk) w <= q; endmodule
module t_v9(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
always @(posedge clk) begin repeat (3) q = q + d; while (q > 200) q = q - 100; end endmodule
module t_v10(input clk, input clkb, input [7:0] d, output reg [7:0] q); //CLK clk=2,clkb=2
reg [7:0] t; always @(posedge clk) t = d; always @(posedge clkb) q <= t; endmodule
module t_v11(input clk, input [7:0] d, output reg [7:0] q, output reg g); //CLK clk=2
reg a = 0, b = 0; always @(posedge clk) begin a <= d[0]; b <= d[1]; end wire x = a ^ b; always @(posedge x) q <= q + 1; always @(posedge clk) g <= x; endmodule
module t_v12(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
reg a = 0; wire b = ~a; always @(posedge clk) a <= d[0]; always @(negedge b, posedge a) q <= q + 1; endmodule
