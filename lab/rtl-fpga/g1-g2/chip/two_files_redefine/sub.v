// round 27 (external, LOW): two files define W, the chip is normal
// file 1 of a two-file chip: a local macro W, redefined by the next file (no `undef)
`define W 8'd1
module ws(input [7:0] a, output [7:0] b);
  assign b = a + `W;
endmodule
