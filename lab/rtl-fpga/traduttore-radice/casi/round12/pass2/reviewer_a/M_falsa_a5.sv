module M_falsa_a5(input a, input b, input [15:0] d, input [15:0] e, output reg [15:0] q, output reg [15:0] y);
  always_latch begin if (a) q = d; if (b) q = e; y = q; end
endmodule
