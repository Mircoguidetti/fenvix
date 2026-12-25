module not_compare_ext(input clk, input [7:0] a, b, output [31:0] q, output [63:0] r, output [40:0] t, output [95:0] w);
  assign q = ~32'(a == b); assign r = 64'(~32'(a < b)); assign t = {~32'(a > b), 9'h0}; assign w = {~32'(a != b), ~32'(a >= b), 32'd5};
endmodule
