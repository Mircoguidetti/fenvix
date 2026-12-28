// b29 latch
module s(input en, input [3:0] a, output logic [3:0] q); always_latch if (en) q = a; endmodule
module t(input clk, input en, input [3:0] a, output [3:0] y); logic [3:0] w = 4'd2; s u(en, a, w); assign y = w; endmodule
