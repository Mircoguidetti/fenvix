
module q2(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); always_comb begin r = 0; r[11:4] = a ** b; end endmodule














