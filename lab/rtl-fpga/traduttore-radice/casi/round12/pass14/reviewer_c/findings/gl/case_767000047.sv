module case_767000047(input clk, c, input [7:0] a, b, output [0:0] o);
 logic [7:0] m;
 initial for (int i = 0; i < 8; i++) m[i] <= 1'(i >> 1);
 always_ff @(posedge clk) if (a[0]) m[a%8] <= b;
 assign o = m[a%8] ^ m[b%8];
endmodule
