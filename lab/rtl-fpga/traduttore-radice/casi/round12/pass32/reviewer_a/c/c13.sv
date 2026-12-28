// c13 vector: initial writes also driven bits
module s(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [3:0] a, output [7:0] y); logic [7:0] m = 8'h12; s u(a, m[3:0]); initial m = 8'h97; assign y = m; endmodule
