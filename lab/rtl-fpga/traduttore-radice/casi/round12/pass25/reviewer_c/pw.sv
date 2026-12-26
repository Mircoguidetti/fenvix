module top(input [15:0] a, input signed [3:0] m, output [15:0] y1,y2,y3,y4,e, output y5,y6);
  assign y1 = int'(a + m ** 2);
  assign y2 = signed'(a + m ** 2);
  assign y3 = $signed(a + m ** 2);
  assign y4 = a + m ** 2;
  assign e = a + {12'd0,m} * {12'd0,m};
endmodule
