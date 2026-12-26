module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin automatic int k=a; k=k+1; y=k; end assign r=a+1;

endmodule
