












module p14(input signed [7:0] a, input signed [3:0] b, output logic [1:0] r); always_comb case (2'(a ** b)) 1: r = 1; 3: r = 2; default: r = 0; endcase endmodule



