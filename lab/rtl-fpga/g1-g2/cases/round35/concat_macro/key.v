`ifndef KEY
`define KEY {"A",8'h01}
`endif
module key(input wire clk, output reg [15:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + `KEY;
endmodule
