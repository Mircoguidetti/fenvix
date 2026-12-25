module t(input clk, input signed [7:0] d, e, output logic signed [15:0] q, output logic signed [7:0] r); always_ff @(posedge clk) begin q <= d / e; r <= d % e; end endmodule
