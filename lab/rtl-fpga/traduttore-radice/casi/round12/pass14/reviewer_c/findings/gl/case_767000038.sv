module case_767000038(input clk, c, input [7:0] a, b, output [1:0] o);
 logic [159:0] m;
 initial for (int i = 0; i < 80; i++) m[(i)*2 +: 2] <= 2'(i >> 1);
 always_ff @(posedge clk) if (a[0]) m[(a%80)*2 +: 2] <= b;
 assign o = m[(a%80)*2 +: 2] ^ m[(b%80)*2 +: 2];
endmodule
