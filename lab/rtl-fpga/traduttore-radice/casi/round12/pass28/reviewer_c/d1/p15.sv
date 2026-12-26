













module p15(input signed [7:0] a, input signed [3:0] b, output logic [3:0] r); always_comb begin r = 0; r[2:0] = a ** b; end endmodule


