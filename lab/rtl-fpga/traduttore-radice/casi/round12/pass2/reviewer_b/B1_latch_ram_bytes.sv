//clk latram clk=2
module latram(input clk, input [1:0] we, input [2:0] a, b, input [15:0] d, output [15:0] q); logic [15:0] m [0:7]; always_latch if (clk & we[0]) m[a][7:0] = d[7:0]; always_latch if (clk & we[1]) m[a][15:8] = d[15:8]; assign q = m[b]; endmodule
