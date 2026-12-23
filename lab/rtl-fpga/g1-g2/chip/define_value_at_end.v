// round 27 (found while fixing): a -D with another value changes what the chip runs at its end
`define SEL NOT_DEFINED_NAME
`define TOGLI `ifdef `SEL `undef TB_N `endif
`define TB_N 5
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`TOGLI
