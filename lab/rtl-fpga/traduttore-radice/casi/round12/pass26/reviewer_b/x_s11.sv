//C clk=2
module s11(input clk, input [99:0] a0, output logic [7:0] v10, input c); always_comb begin v10 = 1; if (a0[(8'(a0) % 80) +: 21] >>> 20) v10 = -(&{1'b1, (a0[85:19] / 67'd29)} ^ (a0[85:19] / 67'd29));  end endmodule
