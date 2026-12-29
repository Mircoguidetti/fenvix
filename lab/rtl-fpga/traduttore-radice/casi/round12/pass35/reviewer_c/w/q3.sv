module t(input clk, input [1:0] a, input [1:0] d, output logic [3:0] y); logic [3:0] m[4]; always_comb begin for (int i=0;i<4;i++) m[i] = {a,d}; m[a][3 +: 2] = d; y = m[1]; end endmodule
