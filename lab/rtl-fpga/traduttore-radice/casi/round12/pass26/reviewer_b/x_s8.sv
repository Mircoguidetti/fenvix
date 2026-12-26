//C clk=2
module s8(input clk, input [99:0] a0, input [128:0] a1, output logic [7:0] v10); always_comb begin v10 = 0; if (a0[(8'(a0) % 80) +: 21] >> 20) v10 = a0[7:0]; v10[7:4] += 48'(a1[(8'(a0) % 43) +: 87]); end endmodule
