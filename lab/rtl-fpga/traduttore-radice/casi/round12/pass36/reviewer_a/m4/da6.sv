module da6(input logic clk, input logic signed [99:0] a, b, output logic signed [99:0] q, r); always_ff @(posedge clk) begin q <= a / b; r <= a % b; end endmodule
