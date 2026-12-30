module scat32(input clk, input [31:0] v, input [31:0][$clog2(32)-1:0] x, input [31:0][15:0] d, output logic [31:0][15:0] y); always_comb begin y='0; for(int i=0;i<32;i++) if (v[i]) y[x[i]] = y[x[i]] + d[i]; end
endmodule
