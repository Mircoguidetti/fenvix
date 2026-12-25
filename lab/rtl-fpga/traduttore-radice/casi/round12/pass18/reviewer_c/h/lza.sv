module t(input clk, input [7:0] a, output logic [31:0] o, p); logic [31:0] x[4]; always_comb begin for (int i=0;i<4;i++) x[i] = 60 / i; o = x[0] + 3; p = x[1] + a; end endmodule
