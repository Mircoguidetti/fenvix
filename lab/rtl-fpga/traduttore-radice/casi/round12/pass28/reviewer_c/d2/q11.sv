









module q11(input signed [7:0] a, input signed [3:0] b, output logic signed [15:0] r); assign r = $signed({a ** b}); endmodule





