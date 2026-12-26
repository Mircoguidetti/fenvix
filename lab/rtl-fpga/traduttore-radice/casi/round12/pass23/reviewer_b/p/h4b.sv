module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; repeat(2'(a[1:0]+2'd1)) y=y+1; end assign r=2'(a[1:0]+1);

endmodule
