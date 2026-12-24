// round 28 (gstack, MEDIUM: a multi-line macro whose second line is a define)
// the chip leaves A_N to the bench after, and a multi-line macro whose second line is a `define
`define A_N 5
`define CFG_DEFAULTS \
`define BUS_W 8
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
