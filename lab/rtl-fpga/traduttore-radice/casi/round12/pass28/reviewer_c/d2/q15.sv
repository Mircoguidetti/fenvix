













module q15(input signed [15:0] a, input signed [3:0] b, output logic signed [63:0] r); always_comb begin r = 0; r[47:32] = a ** b; end endmodule

