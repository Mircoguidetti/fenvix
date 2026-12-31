module sub(a, y); parameter W = 4; input [W-1:0] a; output [W-1:0] y; assign y = ~a; endmodule
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
sub u(a, y); defparam u.W = 32;
endmodule
