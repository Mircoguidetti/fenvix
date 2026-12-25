module case_767000003(input clk, c, input [7:0] a, b, output [1:0] o);
 logic [31:0] m;
 initial for (int i = 0; i < 16; i++) m[(i)*2 +: 2] <= 2'(i);
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) if (1) m[(i)*2 +: 2] <= a[i%8];
 assign o = m[(a%16)*2 +: 2] ^ m[(b%16)*2 +: 2];
endmodule
