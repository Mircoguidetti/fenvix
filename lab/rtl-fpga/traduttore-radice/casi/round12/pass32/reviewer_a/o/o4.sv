// o4 value on the output, inside generate
module s(input clk, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [7:0] y); for (genvar g = 0; g < 2; g++) begin : G logic [3:0] w; initial w = g + 1; s u(clk, a + g, w); assign y[g*4 +: 4] = w; end endmodule
