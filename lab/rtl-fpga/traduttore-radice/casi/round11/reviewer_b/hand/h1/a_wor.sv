//C clk=2
module a_wor(input clk, input [3:0] a, input [3:0] b, input [3:0] c, output [3:0] y, output [3:0] z);
 wor [3:0] w; wand [3:0] v; assign w = a; assign w = b; assign w = c & a; assign v = a; assign v = b | c; assign y = w; assign z = v;
endmodule
