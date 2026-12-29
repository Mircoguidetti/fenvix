module t(input clk, input [31:0] a, b, c, input s, output logic y, z); always_ff @(posedge clk) begin y <= s && a == b && a > c; z <= s && a == b && $signed(a) <= $signed(c); end endmodule
