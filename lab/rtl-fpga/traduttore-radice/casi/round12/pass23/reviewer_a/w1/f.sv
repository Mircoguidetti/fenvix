//# f
module t(input clk, input [7:0] a, output [7:0] o); supply1 v; supply0 g; wire [3:0] x = {v, g, v, a[0]}; tri0 [3:0] z; assign z = a[7:4]; assign o = {x, z}; endmodule
