module i_const_reg(input clk, input [3:0] d, output [3:0] o, output [3:0] p); reg [3:0] c = 4'd6; reg [3:0] e; assign o = d + c; assign p = d + e; endmodule
