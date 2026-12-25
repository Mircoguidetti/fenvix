module ee7_s(input clk, input on, input [7:0] a, output logic [7:0] y); logic [7:0] t; always @(posedge on) t <= 3; assign y = t + 1; endmodule
module ee7(input clk, input [7:0] a, output [7:0] y, z, output logic [7:0] k); ee7_s u(clk, 1'b1, a, y); ee7_s v(clk, 1'b0, a, z); always_ff @(posedge clk) k <= y + z + a; endmodule
