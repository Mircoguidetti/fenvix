module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y = (a+b)>>1; assign r=({56'b0,a}+{56'b0,b})>>1;

endmodule
