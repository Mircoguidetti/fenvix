module t(input clk, input [7:0] a, output wire [7:0] y);
 supply1 v; supply0 g; assign y = {a[6:0], v} ^ {8{g}};
endmodule
