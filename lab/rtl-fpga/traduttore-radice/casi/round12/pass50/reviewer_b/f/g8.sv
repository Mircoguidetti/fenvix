module g8(input [7:0] a, b, input [3:0] c, input signed [3:0] d, output [8:0] s0, output [7:0] s1, output s2, output [8:0] s3, output [15:0] s4, output [4:0] s5, output s6, s7, output [7:0] s8);
  assign s0 = a + b, s1 = (a + b) >> 1, s2 = a + b > 9'd255, s3 = {a + b}, s4 = {4{c}} * 2, s5 = ~c + 1, s6 = &{~c, d}, s7 = (c - 4'd5) > 0, s8 = c ** 2 + (d ** 3); endmodule
