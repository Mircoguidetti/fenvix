module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin int k; k=0; y=0; forever begin if (k==8) break; if (a[k]) y=y+1; k++; end end assign r=$countones(a);

endmodule
