// v2 initial order
module t(input clk, input [7:0] a, output [7:0] g, h); logic [7:0] x, y; initial begin x = 5; y = x + 1; x = 7; end always_ff @(posedge clk) begin x <= x + a; y <= y + a; end assign g = x - y; assign h = 1; endmodule
