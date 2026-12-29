module t(input clk, input [2999:0] a, input [11:0] i, output logic q, output logic [2999:0] r); always_ff @(posedge clk) begin q <= a[i]; r <= {r[2998:0], ^a}; end endmodule
