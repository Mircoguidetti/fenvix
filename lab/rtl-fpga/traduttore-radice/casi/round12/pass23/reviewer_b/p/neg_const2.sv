module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y = {a > -1, sa > -1, a - 9 < 0, sa-9<0,$signed({1'b0,a})-9<0}; assign r={1'b0,!sa[7],1'b0,sa[7]||sa<9,a<9};

endmodule
