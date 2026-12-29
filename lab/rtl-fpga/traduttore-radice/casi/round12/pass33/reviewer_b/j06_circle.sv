module t(input clk, input [10:0] x, y, cx, cy, input [10:0] r, output logic in);
  wire signed [11:0] dx = $signed({1'b0, x}) - $signed({1'b0, cx}), dy = $signed({1'b0, y}) - $signed({1'b0, cy}); always_ff @(posedge clk) in <= dx * dx + dy * dy <= 24'(r) * r;
endmodule
