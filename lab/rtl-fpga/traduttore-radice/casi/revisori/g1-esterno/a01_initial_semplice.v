module q(input clk, input we, input [3:0] a, output [3:0] o);
  reg [3:0] h; initial h = 4'd6;
  always @(posedge clk) if (we) h <= a;
  assign o = h;
endmodule
