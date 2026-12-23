// round 26 (external, LOW): a // comment ending in a backslash inside a multi-line macro
`define PIU_UNO(a) \
  // aggiunge uno \
  ((a) + 8'd1)
module cm2(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `PIU_UNO(d);
endmodule
