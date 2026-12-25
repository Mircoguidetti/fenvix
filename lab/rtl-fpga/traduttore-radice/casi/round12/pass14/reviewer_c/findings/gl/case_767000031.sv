module case_767000031(input clk, c, input [7:0] a, b, output [1:0] o);
 logic [79:0] m;
 initial for (int i = 0; i < 40; i++) m[(i)*2 +: 2] <= 2'(i >> 1);
 always_ff @(posedge clk) for (int i = 0; i < 40; i++) if (c) m[(i)*2 +: 2] <= a[i%8];
 assign o = m[(a%40)*2 +: 2] ^ m[(b%40)*2 +: 2];
endmodule
