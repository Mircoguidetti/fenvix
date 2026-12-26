module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int k=5; always_comb begin y=0; for(int k=0;k<3;k++) y=y+k; y=y+k; end assign r=8;

endmodule
