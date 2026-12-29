module t(input clk, input signed [2:0] n, input [1:0] d, output logic [2:9][1:0] q); always_ff @(posedge clk) q[n] <= d; endmodule
