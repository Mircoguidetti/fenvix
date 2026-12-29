// box against box
module t(input clk, input [9:0] ax, ay, bx, by, input [5:0] w, h, input [15:0] pts, output reg hit, output reg [15:0] score); wire [9:0] dx = ax > bx ? ax - bx : bx - ax, dy = ay > by ? ay - by : by - ay; wire o = dx < w && dy < h && dx + dy > 4; always @(posedge clk) begin hit <= o; if (o) score <= score + pts; end endmodule
