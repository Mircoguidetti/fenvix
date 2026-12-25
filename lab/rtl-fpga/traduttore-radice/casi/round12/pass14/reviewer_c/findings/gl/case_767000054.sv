module case_767000054(input clk, c, input [7:0] a, b, output [1:0] o);
 logic [159:0] m;
 initial begin m[(0)*2 +: 2] <= 3; m[(1)*2 +: 2] <= 1; end
 always_ff @(posedge clk) for (int i = 0; i < 80; i++) if (1) m[(i)*2 +: 2] <= 2'(i[0]);
 assign o = m[(a%80)*2 +: 2] ^ m[(b%80)*2 +: 2];
endmodule
