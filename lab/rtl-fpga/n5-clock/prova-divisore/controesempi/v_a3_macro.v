`define DICH_T reg [3:0] t;
module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t;
  always @(posedge clk) t <= x;
  assign y = t; endmodule module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1); `DICH_T
  s u(.clk(clk), .x(x), .y(o1));
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
endmodule
