module i1(input signed [2:0] p, input [15:0] a, output logic [15:0] y); always_comb begin y = a; y[((p >> 1) << 1) +: 2] = 2'b11; end endmodule
module i4(input signed [2:0] p, input [15:0] a, output logic [15:0] y); always_comb begin y = a; y[((p >> 1) << 1)] = 1'b1; end endmodule
