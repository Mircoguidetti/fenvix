module g4(input signed [7:0] a, b, input [2:0] s, input [7:0] c, output signed [15:0] y, output [15:0] z, w, output [7:0] v, u, output lt, output [11:0] t);
  assign y = (a <<< s) + b, z = (a >>> s) + c, w = $signed(c) >>> s, v = -a >>> 1, u = (a + b) >>> 1, lt = (a - b) < 0, t = {a >>> s} + $signed({1'b0, c}) ;
endmodule
