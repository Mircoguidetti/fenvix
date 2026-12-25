module case_767000052(input clk, c, input [7:0] a, b, output [0:0] o);
 logic [39:0] m;
 initial for (int i = 0; i < 40; i++) m[i] <= 1'(i >> 1);
 always_ff @(posedge clk) for (int i = 0; i < 40; i++) if (c) m[i] <= a[i%8];
 assign o = m[a%40] ^ m[b%40];
endmodule
