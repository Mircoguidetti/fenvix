module case_767000033(input clk, c, input [7:0] a, b, output [0:0] o);
 logic [15:0] m;
 initial for (int i = 0; i < 16; i++) m[i] <= 1'(i >> 1);
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) if (a[i%8]) m[i] <= m[(i+1)%16];
 assign o = m[a%16] ^ m[b%16];
endmodule
