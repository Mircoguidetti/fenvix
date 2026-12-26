














module q16(input signed [31:0] a, input signed [3:0] b, output logic signed [63:0] r); assign r = {a ** b, a}; endmodule
