module da1(input logic clk, input logic signed [31:0] a, output logic signed [31:0] q); always_ff @(posedge clk) q <= a / -1; endmodule
