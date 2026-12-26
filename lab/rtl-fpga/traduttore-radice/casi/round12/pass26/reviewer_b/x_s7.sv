//C clk=2
module s7(input clk, input signed [99:0] a0, output logic [7:0] v10); always_comb begin v10 = 0; if (a0[(8'(a0) % 80) +: 21] >>> 20) v10 = 8'hff; end endmodule
