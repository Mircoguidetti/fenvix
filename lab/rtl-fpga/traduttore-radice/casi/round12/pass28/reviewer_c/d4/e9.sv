







module e9(input clk, input signed [7:0] a, input signed [3:0] b, input c, output logic [7:0] r); always_ff @(posedge clk) if (c) r <= a ** b; endmodule

