`define F "sub/y.vh"
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [7:0] d = 8'd0;
  always @(posedge clka) begin
`include `F
  end
  assign o0 = d;
  assign o1 = a;
endmodule
