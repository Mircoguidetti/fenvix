module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin unique case(a[1:0]) 0: y=1; 1: y=2; endcase end always_comb if (a[1:0]==0) r=1; else if (a[1:0]==1) r=2;

endmodule
