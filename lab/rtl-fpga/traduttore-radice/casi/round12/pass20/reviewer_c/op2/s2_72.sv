module c(input [7:0] x, a, output [7:0] y); assign y = x == 8'hf ? a : ~a; endmodule
module t_s2_72(input clk, input [7:0] a, b, output logic [7:0] o); logic [15:0] k; logic [7:0] z; logic [4:0] p; logic signed [7:0] mn, m1; logic [7:0] ar [3]; logic [3:0] ix; assign k = 16'hf731; assign z = 0; assign p = 13; assign mn = 8'h80; assign m1 = 8'hff; assign ar = '{8'h11, 8'h22, 8'hff}; assign ix = 3;
 function automatic [7:0] f(input [7:0] x); if (x[0]) return b / z; return x; endfunction always_comb o = f(a); endmodule
