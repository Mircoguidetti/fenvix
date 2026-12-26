module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y = {w,w} << w; assign r = w>=64?0:{w,w}<<w[5:0];

endmodule
