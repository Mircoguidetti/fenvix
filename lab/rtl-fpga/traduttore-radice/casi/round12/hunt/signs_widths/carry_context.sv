module carry_context(input clk, input [7:0] a, b, output [7:0] avg, avg2, output c, output [8:0] s, output [7:0] cat);
  assign avg = (a + b) >> 1; assign avg2 = (a + b + 0) >> 1;
  assign {c, cat} = a + b; assign s = {a + b};
endmodule
