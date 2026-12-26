module c(input [7:0] x, a, output [7:0] y); assign y = x == 8'hf ? a : ~a; endmodule
module t_s1_152(input clk, input [7:0] a, b, output logic [7:0] o); logic [15:0] k; logic [7:0] z; logic [4:0] p; logic signed [7:0] mn, m1; logic [7:0] ar [3]; logic [3:0] ix; assign k = 16'hf731; assign z = 0; assign p = 13; assign mn = 8'h80; assign m1 = 8'hff; assign ar = '{8'h11, 8'h22, 8'hff}; assign ix = 3;
 always_comb begin o = a; for (int i = 0; i < 8; i++) if (i < (b % z)) o = o + 3; end endmodule
