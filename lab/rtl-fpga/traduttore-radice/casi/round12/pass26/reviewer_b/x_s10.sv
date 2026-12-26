//C clk=2
module s10(input clk, input [99:0] a0, output logic [7:0] v10, input c); always_comb begin v10 = 1; if (c) v10 = -(&{1'b1, (a0[85:19] / 67'd29)} ^ (a0[85:19] / 67'd29)); v10[7:4] += 48'(a0[(8'(a0) % 10) +: 87]); end endmodule
