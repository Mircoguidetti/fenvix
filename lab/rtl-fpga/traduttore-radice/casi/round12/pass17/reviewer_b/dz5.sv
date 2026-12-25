module sub5(input [7:0] n, input [7:0] d, input [7:0] x, output [7:0] a, b, c, e, g, h, output p, q);
  assign a = (n / d) + 8'd5;  assign b = (n % d) + 8'd5;  assign c = x + n / d;  assign e = d != 0 ? n / d : 8'd77;
  assign g = (n / d) == 8'd0 ? 8'd1 : 8'd2;  assign h = {4'd3, 4'(n / d)};  assign p = !(n / d); assign q = (n/d) < 8'd3;
endmodule
module dz5(input clk, input [7:0] x, output [7:0] a, b, c, e, g, h, output p, q);
  sub5 u(8'd100, 8'd0, x, a, b, c, e, g, h, p, q);
endmodule
