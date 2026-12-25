module t(input clk, input [255:0] x, output logic [8:0] n); always_comb begin n = 256; for (int i=0;i<256;i++) if (x[i]) n = 255-i; end endmodule
