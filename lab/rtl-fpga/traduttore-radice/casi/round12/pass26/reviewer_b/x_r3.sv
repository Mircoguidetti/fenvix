//C clk=2
module r3(input clk, input [99:0] a0, input [128:0] a1, input c, output logic [7:0] y); always_comb begin y = 0; if (c) y = a0[7:0]; y[7:4] += 48'(a1[8'(a0) % 43 +: 87]); end endmodule
