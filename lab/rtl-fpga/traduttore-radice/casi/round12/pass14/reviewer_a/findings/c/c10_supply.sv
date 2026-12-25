module t(input clk, input [7:0] d, output [7:0] q, output r, s); supply1 v; supply0 g; tri1 x; tri0 y; pullup(x); assign q = {8{v}} & d | {8{g}}; assign r = x; assign s=y; endmodule
