

module q3(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); assign r = {8'h0, a ** b}; endmodule













