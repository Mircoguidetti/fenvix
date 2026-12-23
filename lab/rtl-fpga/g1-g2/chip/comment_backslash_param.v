// round 26 (external, MEDIUM): a // comment ending in a backslash inside a multi-line macro, then an `ifdef on
// a parameter
`define OPZ(nome, si, no) \
  // vale si se la macro nome e' definita, no altrimenti \
  `ifdef nome si `else no `endif
module ma(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
`undef OPZ
