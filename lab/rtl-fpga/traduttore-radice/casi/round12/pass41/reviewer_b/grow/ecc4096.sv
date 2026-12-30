module ecc4096(input logic [4095:0] d, output logic [12:0] p, output logic [4095:0] y, input logic [12:0] s); always_comb begin p='0; for (int i=0;i<4096;i++) for (int j=0;j<13;j++) if ((i+1) >> j & 1) p[j] = p[j] ^ d[i]; for (int i=0;i<4096;i++) y[i] = d[i] ^ (s == 13'(i+1)); end
endmodule
