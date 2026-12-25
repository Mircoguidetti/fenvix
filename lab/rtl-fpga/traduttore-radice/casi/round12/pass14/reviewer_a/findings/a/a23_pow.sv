module t(input clk, input [7:0] d, output logic [31:0] q, output logic [63:0] r); always_ff @(posedge clk) begin q <= 3 ** d[3:0]; r <= 64'(d) ** 3; end endmodule
