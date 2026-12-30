module scat64(input clk, input [63:0] v, input [63:0][$clog2(64)-1:0] x, input [63:0][15:0] d, output logic [63:0][15:0] y); always_comb begin y='0; for(int i=0;i<64;i++) if (v[i]) y[x[i]] = y[x[i]] + d[i]; end
endmodule
