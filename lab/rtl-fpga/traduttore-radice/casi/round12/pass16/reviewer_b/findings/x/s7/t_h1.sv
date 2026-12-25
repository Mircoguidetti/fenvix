module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
module t_h1(input clk, input [3:0] a, b, input [1:0] s, output logic [3:0] y, output logic [3:0] z); logic [3:0] aa [4], bb [4], cc [4]; logic en; always_comb begin for (int i = 0; i < 4; i++) begin aa[i] = a + i; bb[i] = a ^ i; cc[i] = b - i; end y = en ? aa[s] ^ bb[s] : cc[s]; en = b[0]; end assign z = cc[0]; endmodule
