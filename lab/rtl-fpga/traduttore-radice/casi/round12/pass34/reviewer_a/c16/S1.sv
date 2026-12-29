module t(input clk, input signed [3:0] m, input d, output logic [0:15] q); always_ff @(posedge clk) q[m] <= d; endmodule
