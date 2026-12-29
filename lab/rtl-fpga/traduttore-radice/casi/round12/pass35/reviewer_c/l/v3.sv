module m #(parameter [3:0] I = 1)(input clk, input [3:0] a, output logic [3:0] y); initial y = I; always @(posedge clk) y <= y + a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); m #(.I(5)) u(clk, a, y); m v(clk, y, z); endmodule
