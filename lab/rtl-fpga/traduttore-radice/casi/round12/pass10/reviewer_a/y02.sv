module y02(input clk, input [15:0] a, b, output [15:0] q, r, output reg [15:0] s);
  wire [15:0] c = a;
  assign q = a / c;
  function [15:0] f(input [15:0] x, y);
    f = x / y;
  endfunction
  assign r = f(a, a) + f(a, b);
  always @(posedge clk) begin
    s <= (b + 1) / (b + 1);
  end
endmodule
