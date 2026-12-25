module t(input clk, input [7:0] d, input [3:0] a, output logic [-2:5] q, output logic [7:0] m[3:10]); always_ff @(posedge clk) begin q[$signed(a)] <= d[0]; m[a] <= d; end endmodule
