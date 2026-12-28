// l8 partial, process reads at start with -O0
module s(input [3:0] a, output [3:0] q); assign q = ~a; endmodule
module t(input clk, input [3:0] a, output [7:0] y, output reg [3:0] n); logic [7:0] v = 8'h34; s u(a, v[3:0]); always @(v) n = n + 1; assign y = v; endmodule
