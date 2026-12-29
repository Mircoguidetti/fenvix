module t(input clk, input [1:0] a, input [7:0] d, output [31:0] o);
 logic [3:0] m [0:3]; always_comb begin m[a] = d[3:0]; m[a][3 +: 2] = d[5:4]; for (int i=0;i<4;i++) if (i != a) m[i] = 0; end assign o = m[a];
endmodule
