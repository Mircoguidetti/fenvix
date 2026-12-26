// m3 write slices
module t(input clk, input [31:0] s, input [1:0] i, output logic [31:0] g, h); logic [0:3][7:0] n; always_comb begin n = '0; n[i[0] +: 2] = s[15:0]; n[3][i +: 3] = 3'b101; end assign g = n; always_comb begin h = 0; if (i[0]) h[23:8] = s[15:0]; else h[31:16] = s[15:0]; h[i +: 3] = 3'b101; end endmodule
