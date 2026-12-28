// o5 combinational child, parent initial: ordinary?
module s(input [3:0] a, output logic [3:0] q); always_comb q = a + 1; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; initial w = 4'd2; s u(a, w); assign y = w; endmodule
