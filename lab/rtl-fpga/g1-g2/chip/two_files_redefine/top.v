// file 2: its own W
`define W 8'd2
module wt(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] e;
  ws u(.a(d), .b(e));
  initial q = 8'h00;
  always @(posedge clk) q <= e + `W;
endmodule
