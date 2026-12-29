module e1(input logic clk, input logic [2:0] p, input logic [15:0] d, output logic [1:0] y); logic [0:15] v; assign v = d; assign y = v[{p, 1'b0} +: 2]; endmodule
module e2(input logic clk, input logic [2:0] p, input logic [15:0] d, output logic [1:0] y); logic [0:15] v; assign v = d; assign y = v[p * 2 +: 2]; endmodule
module e3(input logic clk, input logic [1:0] p, input logic [31:0] d, output logic [7:0] y); logic [0:31] v; assign v = d; assign y = v[{p, 3'b0} +: 8]; endmodule
module e4(input logic clk, input logic [1:0] p, input logic [31:0] d, output logic [7:0] y); logic [0:31] v; assign v = d; assign y = v[p * 8 +: 8]; endmodule
module e5(input logic clk, input logic [1:0] p, input logic [31:0] d, output logic [7:0] y); logic [0:31] v; always_ff @(posedge clk) v[8 * p +: 8] <= d[7:0]; assign y = v[8 * p + 7 -: 8]; endmodule
module e6(input logic clk, input logic [3:0] p, input logic d, output logic q); logic [0:15] v; always_ff @(posedge clk) begin v[p] <= d; q <= v[15 - p]; end endmodule
module e7(input logic clk, input logic [1:0] p, input logic [32:1] v, output logic [7:0] y); assign y = v[{p, 3'b0} + 1 +: 8]; endmodule
module e8(input logic clk, input logic [1:0] p, input logic [32:1] v, output logic [7:0] y); assign y = v[{1'b0, p, 3'b1} +: 8]; endmodule
module e9(input logic clk, input logic [2:0] p, input logic [0:7][3:0] v, output logic [3:0] y, output logic [7:0] z); assign y = v[p]; assign z = v[{p[2:1], 1'b0} +: 2]; endmodule
