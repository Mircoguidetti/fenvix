module w5(input clk, input [7:0] a, input [2:0] n, input [63:0] b, output [63:0] y0, y1, y2, y3, y4, y5, output [63:0] y6, y7);
assign y0 = {8{a}} ; assign y1 = {<<8{b}}; assign y2 = {<<{b}}; assign y3 = {<<7{b}}; assign y4 = {<<8{a, b[23:0]}}; assign y5 = {<<4{a}}; assign y6 = {<<16{b}}; assign y7 = {<<5{a, b[54:0]}};
endmodule
