module sd_ext_chain(input clk, input signed [3:0] a, output signed [15:0] y); wire signed [15:0] x; assign x = {8'($signed(x[7:4])), 4'($signed(x[3:2])), a}; assign y = x; endmodule
