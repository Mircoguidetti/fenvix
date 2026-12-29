module s(input clk, output logic [99:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [99:0] y); logic [99:0] w = 100'd7; s u(clk, w); assign y = w; endmodule
