//C clk=2
module case_32000588(input clk, input x, y, z, input [1:0] i2, input [3:0] d, e, output [11:0] o);
  function [3:0] f1(input [3:0] a, input c); logic [3:0] s; begin if (c) s = a; f1 = s; s = ~a; end endfunction
  wire [3:0] q2 = f1(d, (y ^ y));
  logic [3:0] r3; always @(posedge clk) r3 <= q2;
  logic [3:0] m4 [0:3]; logic [3:0] t6; always @* begin m4[3] = (q2 + 1); if (y) t6 = m4[1] ^ d; end wire [3:0] q5 = m4[1] ^ t6;
  assign o = {q2, r3, q5};
endmodule
