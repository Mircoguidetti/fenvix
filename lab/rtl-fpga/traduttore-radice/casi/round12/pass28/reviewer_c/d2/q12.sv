










module q12(input signed [7:0] a, input signed [3:0] b, input [2:0] i, output logic signed [15:0] r); always_comb begin r = 0; r[i +: 8] = a ** b; end endmodule




