module t(input clk, input [31:0] a, output logic full, none); wire [5:0] n = $countones(a); always_ff @(posedge clk) begin full <= n == 32; none <= n >= 31; end endmodule
