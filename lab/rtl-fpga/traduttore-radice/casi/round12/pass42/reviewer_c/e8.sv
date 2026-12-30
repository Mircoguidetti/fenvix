// t - -
module t(input s, input [1:0][7:0] a, b, output [1:0][7:0] y); logic [7:0] n [2];
 always_comb for (int i=0;i<2;i++) if (s) begin n[i][7:4] = a[i][7:4]; n[i][3:0] = b[i][3:0]; end else begin n[i][7:4] = b[i][7:4]; n[i][3:0] = a[i][3:0]; end
 assign y = {n[1], n[0]}; endmodule
