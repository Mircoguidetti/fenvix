module e7(input clk, input [511:0] d, input [3:0] s, input v, output logic [511:0] q); always_ff @(posedge clk) if (v) q <= d >> (32 * s); else q[32*s +: 32] <= q[32*s +: 32] ^ d[31:0]; endmodule
