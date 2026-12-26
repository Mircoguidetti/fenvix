module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; for(int k=0;k<4;k++) begin automatic int u; u=u+k; y=y*3+u; end end assign r=((0*3+1)*3+2)*3+3;

endmodule
