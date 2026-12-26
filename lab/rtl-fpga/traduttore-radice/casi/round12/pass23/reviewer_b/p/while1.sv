module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin int k; k=0; y=0; do begin y=y+a[k]; k++; end while (k<8); r=$countones(a); end

endmodule
