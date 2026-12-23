module f #(parameter V=1)(input clk, input r, input [3:0] a, output reg [3:0] o);
  always @(posedge clk or posedge r) if (r) o <= V; else o <= a;
endmodule
module g #(parameter V=1)(input clk, input rn, input [3:0] a, output reg [3:0] o);
  f #(V) u(.clk(clk), .r(~rn), .a(a), .o(o));
endmodule
module q(input clk, input rst_n, input rst, input [3:0] a, output [3:0] o, output [3:0] p, output [3:0] s);
  f #(3) u0(.clk(clk), .r(~rst_n), .a(a), .o(o));
  g #(6) u1(.clk(clk), .rn(rst_n), .a(a), .o(p));
  g #(9) u2(.clk(clk), .rn(~rst), .a(a), .o(s));
endmodule
