module t(input clk, input [99:0] a, b, input [6:0] n, output logic [99:0] y, output logic c); always_ff @(posedge clk) begin {c, y} <= (a << n) - (b >> n); end endmodule
