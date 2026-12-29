module t(input clk, input [31:0] d, input [1:0] s, output logic [7:0] y); int k; always_comb begin k = s; y = d[k*8 +: 8]; end endmodule
