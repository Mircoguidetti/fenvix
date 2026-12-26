






module p8(input signed [31:0] a, input signed [31:0] b, output [7:0] r); assign r = (a ** b) & 8'h0f; endmodule









