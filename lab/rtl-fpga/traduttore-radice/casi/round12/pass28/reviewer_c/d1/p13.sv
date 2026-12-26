











module p13(input signed [7:0] a, input signed [3:0] b, output logic r); always_comb if (|(4'(a ** b))) r = 1; else r = 0; endmodule




