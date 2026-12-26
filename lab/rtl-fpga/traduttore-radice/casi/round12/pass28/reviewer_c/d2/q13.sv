











module q13(input signed [15:0] a, input signed [3:0] b, output logic signed [31:0] r); always_comb begin r = 0; r[15:0] = a ** b; end endmodule



