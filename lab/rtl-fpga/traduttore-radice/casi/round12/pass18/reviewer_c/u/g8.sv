module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [3:0] n [2]; always_comb begin for (int i=0;i<2;i++) n[0] = a + i; z = n[1]; n = '{a, b}; end endmodule
