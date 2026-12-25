module t(input clk, input [63:0] s, output logic [15:0] y);
 always_comb begin y=0; for (int i=0;i<64;i++) y = y + s[i]; end
endmodule
