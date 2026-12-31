module g5(input signed [7:0] a, b, input [7:0] c, input [2:0] s, output [15:0] y, z, w, v, output [3:0] u, output [15:0] t);
  assign y = s[0] ? a : b, z = s[0] ? a : c, w = s[0] ? a : 8'sd3, v = (s[0] ? a : 8'd3) + 16'd0, u = a % b, t = a / (b == 0 ? 8'sd1 : b);
endmodule
