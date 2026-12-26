//C clk=2
module r2(input clk, input [99:0] a0, input c, output logic [7:0] y); always_comb begin y = 0; if (c) y = a0[85:19] / 67'd29; end endmodule
