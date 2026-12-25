module stream_wide(input clk, input [99:0] a, output [99:0] r, s, output [66:0] t);
  assign r = {<<7{a}}; assign s = {<<32{a}}; assign t = {<<16{a[66:0]}};
endmodule
