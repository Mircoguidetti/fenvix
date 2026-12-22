module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t = 0; reg [3:0] v = 0;
  always @(posedge clk) begin t <= x; v <= (t); end
  assign y = v;
endmodule
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s u(.clk(clk), .x(x), .y(o1));
`line 3 "@SELF@" 0
  int                                       t;
`line 10 "@SELF@" 0
  always_ff @(posedge clk) if (c) t <= 4;
  assign o0 = t[3:0];
endmodule
