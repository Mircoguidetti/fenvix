module s #(parameter V=6)(input c, input r, input [3:0] d, output [3:0] o); reg [3:0] a = 4'd9; always @(posedge c or posedge r) if (r) a <= V; else a <= d; assign o = a; endmodule
module sn(input c, input r, input [3:0] d, output [3:0] o); wire rn = ~r; reg [3:0] a = 4'd9; always @(posedge c or negedge rn) if (!rn) a <= 4'd4; else a <= d; assign o = a; endmodule
module bufg(input I, output O, output OB); assign O = I; assign OB = ~I; endmodule
module q(input clk, input rst_n, input rst, input [3:0] d, output [3:0] o, output [3:0] o2, output [3:0] o3, output [3:0] o4, output [3:0] o5);
  wire c2, c2b, rr, rrn; bufg b(.I(clk), .O(c2), .OB(c2b)); bufg b2(.I(rst_n), .O(rrn), .OB(rr));
  s u(.c(clk), .r(~rst_n), .d(d), .o(o));
  s #(5) u2(.c(c2), .r(rst), .d(d), .o(o2));
  sn u3(.c(clk), .r(~rst_n), .d(d), .o(o3));
  sn u4(.c(clk), .r(rst), .d(d), .o(o4));
  s #(3) u5(.c(c2), .r(rr), .d(d), .o(o5));
endmodule
