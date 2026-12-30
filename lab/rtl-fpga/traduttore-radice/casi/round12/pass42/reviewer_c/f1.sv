// t - -
module t(input s, input [7:0] a, b, output [7:0] y); logic [7:0] n [2]; assign n[1]=a;
 always_comb if (s) begin n[0][7:6] = 0; n[0][5:3] = 0; n[0][2:0] = 0; end else begin n[0][7:6] = a[7:6]; n[0][5:3] = a[5:3]; n[0][2:0] = b[2:0]; end
 assign y = n[0]; endmodule
