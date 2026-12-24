module M_falsa_a8(input clk, input rst, input en, input [7:0] d, output [7:0] q);
  // latch with a reset, read in the same process
  reg [7:0] l, o; always @* begin if (en) l = d; if (rst) l = 8'h0; o = l ^ 8'h55; end assign q = o;
endmodule
