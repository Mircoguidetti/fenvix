module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 logic [7:0] m [16]; initial for (int i=0;i<16;i++) m[i] = 8'(i*17);
 always_ff @(posedge clk2) m[a] <= m[a] + 1; always_ff @(posedge clk iff m[a][0]) y <= m[a][7:4];
endmodule
