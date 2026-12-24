//C clk=2
module case_32000225(input clk, input x, y, z, input [1:0] i2, input [0:0] d, e, output [2:0] o);
  logic [0:0] m1 [0:3] = '{default: 1}; logic [0:0] t3; always @* begin if (d[0]) m1[3] = e; m1[2] = e; end wire [0:0] q2 = m1[{z,y}] ^ t3;
  function [0:0] f4(input [0:0] a, input c); logic [0:0] s [0:1]; begin if (c) s[a[0]] = a; f4 = s[c]; s[1] = a; end endfunction
  wire [0:0] q5 = f4(t3, (y ^ y)) ^ f4((t3 ^ t3), (z ^ z));
  logic [0:0] q6; logic [0:0] m7 [0:3]; always_latch if ((x & x)) m7[0] = q2; always @(posedge clk) q6 <= m7[i2];
  assign o = {q2, q5, q6};
endmodule
