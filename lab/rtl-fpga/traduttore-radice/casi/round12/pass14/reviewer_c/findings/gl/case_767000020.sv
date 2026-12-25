module case_767000020(input clk, c, input [7:0] a, b, output [0:0] o);
 logic [15:0] m;
 initial m <= 3;
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) if (1) m[i] <= a[i%8];
 assign o = m[a%16] ^ m[b%16];
endmodule
