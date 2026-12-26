





module e7(input clk, input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); for (genvar g = 0; g < 2; g++) always_ff @(posedge clk) r[8*g +: 8] <= a ** b; endmodule



