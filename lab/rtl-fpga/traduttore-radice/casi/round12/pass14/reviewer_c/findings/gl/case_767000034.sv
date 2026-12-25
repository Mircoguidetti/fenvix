module case_767000034(input clk, c, input [7:0] a, b, output [1:0] o);
 logic [15:0] m;
 initial begin m[(0)*2 +: 2] <= 1; m[(1)*2 +: 2] = 1; end
 always_ff @(posedge clk) for (int i = 0; i < 8; i++) if (1) m[(i)*2 +: 2] <= a[i%8];
 assign o = m[(a%8)*2 +: 2] ^ m[(b%8)*2 +: 2];
endmodule
