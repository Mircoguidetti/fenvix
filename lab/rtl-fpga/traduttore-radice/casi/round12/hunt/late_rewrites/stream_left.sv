module stream_left(input clk, input [22:0] a, input [69:0] b, output [22:0] q, r, output [69:0] s, t);
  assign q = {<<{a}}; assign r = {<<5{a}}; assign s = {<<8{b}}; assign t = {<<16{b}};
endmodule
