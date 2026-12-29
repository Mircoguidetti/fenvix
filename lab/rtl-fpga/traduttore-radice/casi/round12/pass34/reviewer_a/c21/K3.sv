module t(input clk, input signed a, b, output logic signed [3:0] q, output logic r); always_ff @(posedge clk) begin q <= a / b; r <= a % b; end endmodule
