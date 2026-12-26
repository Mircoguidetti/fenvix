module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
genvar g; generate for(g=3;g>=-2;g--) begin: G assign y[(g+2)*8+:8]=a+g; assign r[(g+2)*8+:8]=a-8'(2-(g+2)); end endgenerate assign y[63:48]=0,r[63:48]=0;

endmodule
