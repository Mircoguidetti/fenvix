module scat16(input clk, input [15:0] v, input [15:0][$clog2(16)-1:0] x, input [15:0][15:0] d, output logic [15:0][15:0] y); always_comb begin y='0; for(int i=0;i<16;i++) if (v[i]) y[x[i]] = y[x[i]] + d[i]; end
endmodule
