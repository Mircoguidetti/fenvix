







module p9(input signed [31:0] a, input signed [31:0] b, input c, output r); assign r = c ? (a ** b) : 0; endmodule








