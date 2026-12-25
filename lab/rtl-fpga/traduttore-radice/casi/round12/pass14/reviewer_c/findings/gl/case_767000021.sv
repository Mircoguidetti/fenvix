module case_767000021(input clk, c, input [7:0] a, b, output [1:0] o);
 logic [31:0] m;
 initial begin m = 1; for (int i = 0; i < 16; i++) if (i % 3 == 0) m[(i)*2 +: 2] <= 2'(i); end
 always_ff @(posedge clk) if (a[0]) m[(a%16)*2 +: 2] <= b;
 assign o = m[(a%16)*2 +: 2] ^ m[(b%16)*2 +: 2];
endmodule
