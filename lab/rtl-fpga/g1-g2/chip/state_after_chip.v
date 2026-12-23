// round 27 (external, MEDIUM): a bench macro changes what the chip leaves to the files after it, not the chip text
// the chip leaves TB_N to the bench after; a bench macro (TB_LUNGO) removes it, through a name taken from a macro
`define SCELTA TB_LUNGO
`define TOGLI `ifdef `SCELTA `undef TB_N `endif
`define TB_N 5
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`TOGLI
