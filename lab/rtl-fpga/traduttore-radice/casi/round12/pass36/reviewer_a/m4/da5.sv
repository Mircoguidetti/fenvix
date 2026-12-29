module da5(input logic clk, input logic signed [15:0] a, b, c, output logic signed [31:0] q); always_ff @(posedge clk) q <= (a * b * 2) / c; endmodule
