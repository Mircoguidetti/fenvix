module t5s #(parameter P=1)(input i, output o, output n); assign o = P; assign n = ~i; endmodule
module t5(input clk, input d, output a, output b, output c, output f, output reg q);
  wire w = 1'b1; assign a = w;
  localparam L = 3; assign b = (L > 2);
  t5s #(.P(1)) u(.i(1'b0), .o(c), .n());
  wire x; t5s v(.i(1'b1), .o(x), .n()); assign f = x;
  initial q = 0; always @(posedge clk) q <= d;
endmodule
