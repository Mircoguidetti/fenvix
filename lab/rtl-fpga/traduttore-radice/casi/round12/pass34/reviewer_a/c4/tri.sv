module t(input [3:0] a, b, input oa, ob, output [3:0] y); wire [3:0] bus; assign bus = oa ? a : 'z; assign bus = ob ? b : 4'bz; assign y = bus; endmodule
