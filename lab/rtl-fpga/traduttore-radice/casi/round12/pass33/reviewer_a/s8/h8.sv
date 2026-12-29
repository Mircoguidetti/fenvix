module s(input clk, input logic [3:0] d = 4'd6, output logic [3:0] q); always_latch if (!clk) q = d; endmodule
module t(input clk, input [3:0] a, output [3:0] y); s u(clk, a, y); endmodule
