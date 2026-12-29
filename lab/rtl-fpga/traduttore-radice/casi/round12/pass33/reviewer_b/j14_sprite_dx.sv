// the same window, written with the two distances
module t(input clk, input [10:0] x, y, sx, sy, input [23:0] c, bg, output reg [23:0] rgb); wire signed [11:0] dx = $signed({1'b0, x}) - $signed({1'b0, sx}), dy = $signed({1'b0, y}) - $signed({1'b0, sy}); wire on = dx >= 0 && dx < 16 && dy >= 0 && dy < 16; always @(posedge clk) rgb <= on ? c ^ {dx[3:0], 16'd0, dy[3:0]} : bg; endmodule
