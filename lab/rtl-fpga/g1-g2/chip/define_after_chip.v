// round 28 (gstack, MEDIUM: a bench macro makes the chip define a macro for the files after)
// a bench macro (TB_LUNGO, named through SCELTA) makes the chip define TB_N for the files after it; nothing in the chip text changes
`define SCELTA TB_LUNGO
`define FORSE `ifdef `SCELTA `define TB_N 5 \
`endif
`FORSE
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
