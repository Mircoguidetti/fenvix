//C clk=2
module case_32005885(input clk, input x, y, z, input [1:0] i2, input [0:0] d, e, output [1:0] o);
  logic [0:0] r1; always @(posedge clk) r1 <= e;
  logic b2; always @(posedge clk) b2 <= y;
  function [0:0] f3(input [0:0] a, input c); logic [0:0] s; begin if (c) s = a; f3 = s; s = ~a; end endfunction
  wire [0:0] q4 = f3(r1, (y ^ y));
  assign o = {r1, q4};
endmodule
