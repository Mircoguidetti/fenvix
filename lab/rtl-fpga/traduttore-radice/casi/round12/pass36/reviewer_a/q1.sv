module q1(input logic clk, input logic signed [31:0] a, b, output logic signed [31:0] q); always_ff @(posedge clk) q <= a / b; endmodule
