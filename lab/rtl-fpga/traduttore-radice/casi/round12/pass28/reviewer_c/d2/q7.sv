





module q7(input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); logic signed [7:0] m[2]; always_comb begin m[0] = a ** b; m[1] = -m[0]; end assign r = m[1]; endmodule









