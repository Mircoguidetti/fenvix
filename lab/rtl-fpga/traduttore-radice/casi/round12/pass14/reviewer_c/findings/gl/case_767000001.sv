module case_767000001(input clk, c, input [7:0] a, b, output [0:0] o);
 logic [15:0] m;
 initial begin m = 1; for (int i = 0; i < 16; i++) if (i % 3 == 0) m[i] <= 1'(i >> 1); end
 always_ff @(posedge clk) if (a[0]) m[a%16] <= b;
 assign o = m[a%16] ^ m[b%16];
endmodule
