module t(input clk, input signed [32:0] a, b, output logic signed [32:0] q, r); always_ff @(posedge clk) begin q <= b == 0 ? 0 : a / b; r <= b == 0 ? 1 : a % b; end endmodule
