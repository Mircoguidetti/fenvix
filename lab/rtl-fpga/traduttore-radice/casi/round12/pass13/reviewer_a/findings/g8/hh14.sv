module hh14_u(input clk, rn, input [7:0] a, output logic [7:0] y); always @(posedge clk or negedge rn) if (!rn) y <= 8'h33; else y <= y + a; endmodule
module hh14(input clk, input [7:0] a, output [7:0] y, z); wire t; assign t = 1'b0; hh14_u u(clk, ~t, a, y); hh14_u v(clk, t, a, z); endmodule
