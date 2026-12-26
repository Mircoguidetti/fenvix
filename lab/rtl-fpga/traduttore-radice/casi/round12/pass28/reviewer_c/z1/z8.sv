module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule







module z8(input [15:0] a, output [15:0] o, p); wire [15:0] w; assign {>>4{w}} = {<<4{a}}; assign o = w; assign p = {<<byte{a}} ^ {<<{a[7:0], a[15:8]}}; endmodule












