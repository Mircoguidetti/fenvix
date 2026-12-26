// t - clk=2
module t(input clk, input [3:0][11:0] b, input [11:0] a, output logic [3:0] s);
 always_comb for(int i=0;i<4;i++) s[i] = a[11:10]==b[i][11:10]; endmodule
