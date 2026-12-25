module c_tri_pull(input clk, input en, input [3:0] a, output [3:0] y, z); tri1 [3:0] p; tri0 [3:0] q; assign p = en ? a : 4'bz; assign q = en ? a : 4'bz; assign y = p; assign z = q; endmodule
