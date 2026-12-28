// c16 process with a list over partly driven
module s(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input e, input [3:0] a, output [7:0] y, output reg [3:0] n); logic [7:0] m = 8'h12; s u(a, m[3:0]); always_ff @(posedge clk) if (e) m[7:4] <= a; always @(posedge m[4]) n <= n + 1; assign y = m; endmodule
