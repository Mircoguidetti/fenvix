module case_767000045(input clk, c, input [7:0] a, b, output [3:0] o);
 logic [159:0] m;
 initial begin m = 1; for (int i = 0; i < 40; i++) if (i % 3 == 0) m[(i)*4 +: 4] <= 4'(i); end
 always_ff @(posedge clk) for (int i = 0; i < 40; i++) if (i == a) m[(i)*4 +: 4] <= a[i%8];
 assign o = m[(a%40)*4 +: 4] ^ m[(b%40)*4 +: 4];
endmodule
