module wa(input clk, input [3:0] x, y, output [4:0] a, b, c, d, output [3:0] e, f);
 wor [4:0] w1; assign w1 = 5'b00001; assign w1 = 5'b00100; wand [4:0] w2; assign w2 = 5'b10111; assign w2 = 5'b11101; trior [4:0] w3; assign w3 = {1'b0, x}; assign w3 = 5'b10010; triand [4:0] w4; assign w4 = 5'b01101; assign w4 = {1'b1, y};
 wor [3:0] w5; assign w5 = x; assign w5 = y; wand logic [3:0] w6; assign w6 = x; assign w6 = y; assign {a, b, c, d, e, f} = {w1, w2, w3, w4, w5, w6};
endmodule
