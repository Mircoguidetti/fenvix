module q(input clk, input we, input [3:0] a, output [3:0] o);
  reg [3:0] h; initial h = 4'd6;
  always @(posedge clk) if (we) h[1:0] <= a[1:0];
  always @(posedge clk) if (we) h[3:2] <= a[3:2];
  assign o = h;
endmodule
