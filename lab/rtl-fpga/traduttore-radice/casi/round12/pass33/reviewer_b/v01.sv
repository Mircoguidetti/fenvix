module t(input clk, input signed [11:0] i, input [15:0] d, output logic [3:0][15:0] q); always_ff @(posedge clk) q[2'(i)] <= d; endmodule
