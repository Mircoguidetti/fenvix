module t(input clk, input [255:0] a, b, input s, output logic e, l); always_ff @(posedge clk) begin e <= a == b; l <= s && $signed(a) < $signed(b); end endmodule
