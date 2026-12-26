module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q,s; always_comb begin {<<{q,s}}={a,b}; y={q,s}; for(int k=0;k<16;k++) r[k]=k<8?a[7-k]:b[15-k]; r[63:16]=0; end

endmodule
