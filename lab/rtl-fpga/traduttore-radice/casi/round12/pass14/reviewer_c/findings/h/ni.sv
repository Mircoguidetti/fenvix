module ni(input clk, c, input [7:0] a, b, output [7:0] o); supply1 s; supply0 z; assign o = {a[5:0], s, z}; endmodule
