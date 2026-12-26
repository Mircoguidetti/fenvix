module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [15:0] c; assign c=(sa*16'sd77+16'sd32)>>>6; assign y=c; logic signed [31:0] t; assign t=sa*77+32; logic signed [15:0] u; assign u=t[21:6]; assign r=u;

endmodule
