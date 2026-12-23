`define F "sub/x.vh"
module q(input clk, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] r;
  always @(posedge clk) r <= d;
  assign o0 = r;
`include `F
endmodule
