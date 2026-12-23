module s(input clk, input rst, input [3:0] x, output reg [3:0] n); always @(posedge clk or posedge rst) if (rst) n <= 4'd9; else n <= x; endmodule
module s2(input clk, input rst_n, input [3:0] x, output reg [3:0] n); always @(posedge clk or negedge rst_n) if (!rst_n) n <= 4'd9; else n <= x; endmodule
module t(input clk, input rst_n, input [3:0] x, output [3:0] y, z, w); wire r1 = !rst_n; s u(clk, ~rst_n, x, y); s v(clk, r1, x, z); s2 q(clk, ~r1, x, w); endmodule
