module s(input clk, input [3:0] d, output logic [3:0] q); always_latch if (clk) q = d; endmodule
module t(input clk, input [3:0] d, output [3:0] y); logic [3:0] w = 4'd7; s u(clk, d, w); assign y = w; endmodule
