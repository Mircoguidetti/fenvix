//C clk=2
module s5(input clk, input signed [99:0] a0, input c, output logic [7:0] v10); always_comb begin v10 = c; if (c) v10 = (-(&{1'b1, (a0[85:19] / 67'd29)} ^ (a0[85:19] / 67'd29))); end endmodule
