module m(input clk, input [3:0] start = 9, output logic [3:0] q);
  logic [3:0] r;
  function [3:0] f(input [3:0] x); static logic [3:0] k = start; f = x + k; endfunction
  initial r = f(1);
  always_ff @(posedge clk) r <= f(r);
  assign q = r;
endmodule
module t(input clk, output [3:0] q);
  m u(.clk(clk), .start(4'd2), .q(q));
endmodule
