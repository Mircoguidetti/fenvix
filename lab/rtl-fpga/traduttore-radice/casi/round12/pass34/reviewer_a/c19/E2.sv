module t(input clk, input signed [3:0] m, input d, output logic [0:7] q); always_ff @(posedge clk) q[3'(m)] <= d; endmodule
