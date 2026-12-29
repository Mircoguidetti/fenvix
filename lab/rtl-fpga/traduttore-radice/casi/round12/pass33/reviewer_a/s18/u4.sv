module t(input clk, input signed [2:0] i, input [7:0] d, output logic [-4:3] v); always_ff @(posedge clk) v[i] <= d[0]; endmodule
