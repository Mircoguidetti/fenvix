module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] g,d; assign g=a^(a>>1); always_comb for(int k=0;k<8;k++) d[k]=^(g>>k); assign y=d; assign r=a;

endmodule
