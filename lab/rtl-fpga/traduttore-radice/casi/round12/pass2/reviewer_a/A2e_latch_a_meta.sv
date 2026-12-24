module A2e_latch_a_meta(input clk, input [7:0] a, input en, output reg [3:0] q, output reg p);
  // banco di latch a nibble, con un nibble trasparente
  reg [7:0] l; always @* if (en) l[7:4] = a[7:4]; always @* begin l[3:0] = a[3:0]; q = l[7:4] ^ l[3:0]; p = ^l; end
endmodule
