// tr3 supply
module t(input [7:0] a, output [7:0] g, h); supply1 [3:0] v; supply0 w; assign g = {v, w} ^ a; assign h = 8'h1e ^ a; endmodule
