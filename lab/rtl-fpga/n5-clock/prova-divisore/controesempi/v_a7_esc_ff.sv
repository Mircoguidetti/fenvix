module s(input clk, input [3:0] x, output [3:0] y);
  logic [3:0] t;
  always_ff @(posedge clk) t <= x;
  assign y = t; endmodule module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1); logic [3:0] \t , k;
  s u(.clk(clk), .x(x), .y(o1));
  always_ff @(posedge clk) if (c) \t  <= 4'd4;
  assign o0 = \t ;
endmodule
