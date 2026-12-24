`define MOD(n) module n(input wire clk, output reg [7:0] q);
`define PFX(n) core_``n
`define ENDM endmodule
`define W 8'd1
`MOD(`PFX(top))
  initial q = 0;
  always @(posedge clk) q <= q + `W;
`ENDM
