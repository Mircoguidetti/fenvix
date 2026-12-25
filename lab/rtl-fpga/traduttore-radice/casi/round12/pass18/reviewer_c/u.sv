//--- g1
module t(input clk, input [3:0] a, b, input [1:0] i, output logic [3:0] y, z); logic [3:0] n [4]; always_comb begin n[0] = a; n[0] = n[0] + b; n[1] = b; n[2] = a ^ b; y = n[3]; n[3] = a; end assign z = n[i]; endmodule
//--- g2
module t(input clk, input [3:0] a, b, output logic [3:0] y, z); logic [3:0] n [2][2]; always_comb begin y = n[1][1]; n[0][0] = a; n[0][1] = b; n[1][0] = a; n[1][1] = b; end assign z = n[1][0]; endmodule
//--- g3
module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; n[0] = b; w[0] = n[1]; w[1] = n[0]; n[1] = a; end assign z = w[0] ^ w[1]; endmodule
//--- g4
module t(input clk, input [3:0] a, b, input s, output logic [3:0] z); logic [3:0] n [2], w; always_comb begin n[0] = a; n[0] = b; if (s) w = n[1]; else w = 0; n[1] = a; z = w; end endmodule
//--- g5
module t(input clk, input [3:0] a, b, input s, output logic [3:0] z); logic [3:0] n [2]; always_comb begin n[0] = a; if (s) n[0] = b; z = n[1] ^ n[0]; n[1] = a; end endmodule
//--- g6
module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [7:0] n; always_comb begin n[3:0] = a; n[3:0] = b; z = n[7:4]; n[7:4] = a; end endmodule
//--- g7
module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [3:0] n [2]; always_comb begin z = n[1]; n[0] = a; n[0] = b; n[1] = a; end endmodule
//--- g8
module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [3:0] n [2]; always_comb begin for (int i=0;i<2;i++) n[0] = a + i; z = n[1]; n = '{a, b}; end endmodule
