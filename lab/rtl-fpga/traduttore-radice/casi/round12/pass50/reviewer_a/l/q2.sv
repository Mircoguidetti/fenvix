module t(input clk, input [1:0] r, input [5:0] i, input a, input [255:0] d, output logic y, output logic [3:0][64:0] s);
 for (genvar k=0;k<4;k++) assign s[k][63:0] = d[64*k+:64];
 always_comb begin y = s[r][7'd64 - {1'b0, i << 3}]; for (int k=0;k<4;k++) s[k][64] = a; end
endmodule
