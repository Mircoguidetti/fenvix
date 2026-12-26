module top(input [15:0] a, output [15:0] y, y2, y3);
  assign y = $signed('1); assign y2 = $signed(1'b1); assign y3 = a + $signed('1);
endmodule
