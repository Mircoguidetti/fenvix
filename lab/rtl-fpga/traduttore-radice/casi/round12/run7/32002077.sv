//C clk=2
module case_32002077(input clk, input x, y, z, input [1:0] i2, input [1:0] d, e, output [3:0] o);
  function [1:0] f1(input [1:0] a, input c); logic [1:0] s; begin if (c) s = a; f1 = s; s = ~a; end endfunction
  logic [1:0] q2; always_comb begin q2 = f1(e, (x ^ x)); if ((y & z)) q2 = f1(d, clk); end
  logic [1:0] m3 [0:1]; logic [1:0] t5; always_latch begin if (!z) m3[i2] = d; m3[{z,x}] = (e ^ d); if (clk) m3[i2] = d; m3[1] = q2; end wire [1:0] q4 = m3[1] ^ t5;
  assign o = {q2, q4};
endmodule
