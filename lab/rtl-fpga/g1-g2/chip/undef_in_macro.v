// round 26 (gstack, LOW): an `undef inside a macro body, used at the end of the chip
`define TOGLI `undef TB_LUNGO
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`TOGLI
