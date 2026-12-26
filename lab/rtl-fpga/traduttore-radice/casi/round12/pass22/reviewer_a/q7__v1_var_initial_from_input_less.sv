// v1 var initial from input-less const, wire init
module t(input clk, input [7:0] a, output [7:0] g, h); logic [7:0] x = 5; logic [7:0] y = x + 1; always_ff @(posedge clk) begin x <= x + a; y <= y + a; end assign g = y - x; assign h = 1; endmodule
